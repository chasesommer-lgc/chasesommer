# DE-9245: Comprehensive Data Quality Audit

**Author:** Chase Sommer  
**Date:** 2026-12-11  
**Status:** 🔴 CRITICAL ISSUES FOUND

---

## Executive Summary

This audit investigated whether the `geo` field can reliably determine US vs EU region for the cross-source program configuration query. 

**Verdict: NO — The geo field is fundamentally broken.**

The root cause is that `sqlrds_us` and `sqlrds_eu` Core tables are **complete mirrors** containing identical data. The `geo` field cannot distinguish regions because both tables have the same geo values (99.8% = 'US').

---

## Evidence: PROD vs STG Comparison

### Core Tables Are Identical Mirrors

| Environment | Source Table | Total Programs | geo='US' | geo='EU' | Notes |
|-------------|--------------|----------------|----------|----------|-------|
| **PROD** | sqlrds_us | 10,711 | 10,691 (99.8%) | 20 (0.2%) | |
| **PROD** | sqlrds_eu | 10,711 | 10,691 (99.8%) | 20 (0.2%) | **IDENTICAL** |
| **STG** | sqlrds_us | 7,195 | 7,139 (99.2%) | 56 (0.8%) | |
| **STG** | sqlrds_eu | 7,195 | 7,139 (99.2%) | 56 (0.8%) | **IDENTICAL** |

**Query that proves this:**
```sql
select
      count(distinct us.program_id) as us_programs
    , count(distinct eu.program_id) as eu_programs  
    , count(case when us.program_id = eu.program_id then 1 end) as matching_ids
    , count(case when us.geo = eu.geo then 1 end) as matching_geo
from sqlrds_us.core_dbo_payer_program us
full outer join sqlrds_eu.core_dbo_payer_program eu
    on us.program_id = eu.program_id
where us.is_active = true or eu.is_active = true;

-- PROD Result: 10,711 | 10,711 | 10,711 | 10,711 (100% match)
```

### iLayer target_audience Is Also Inverted

**PROD iLayer:**
| source_type_id | Description | target_audience | Count |
|----------------|-------------|-----------------|-------|
| 83 | B2B Program EU | US | 10,516 |
| 83 | B2B Program EU | EU | 4 |

**Key observation:** PROD only has B2B EU source (83), no B2B US (82). And 99.96% of B2B EU programs have `target_audience='US'`.

---

## Field Coverage Analysis

### Melissa's Required Fields (from Jira DE-9245)

| # | Field | Feature ID | PROD (B2B) | PROD (Core) | STG (B2B) | Status |
|---|-------|------------|------------|-------------|-----------|--------|
| 1 | target_audience | 35 | 10,520 | N/A | 9,147 | ⚠️ Inverted values |
| 2 | requires_opt_in | 17 | **0** | 10,711 | **0** | ❌ Missing in B2B |
| 3 | announcement_window | 22 | 5,381 | ? | 1,090 | ⚠️ Partial |
| 4 | pcp_strategy | 24 | **0** | 504 | **0** | ❌ Missing in B2B |
| 5 | patient_strategy | 29 | **0** | 23 | **0** | ❌ Missing in B2B |
| 6 | hp_residual_expiry | date 4 | 2,268 | ? | 432 | ⚠️ Partial |
| 7 | outbound_logo_path | 56 | 5,225 | ? | 3,257 | ⚠️ Partial |
| 8 | dispatch_code | prod_id 3 | ? | ? | ? | Not audited |

### Critical Gaps

1. **requires_opt_in** — 0 programs in B2B source, but 10,711 in Core source
2. **pcp_strategy** — 0 programs in B2B source, but 504 in Core source  
3. **patient_strategy** — 0 programs in B2B source, but 23 in Core source

**Root cause:** These fields are populated from Core, not B2B Program Service. The current query architecture joins from B2B first, missing Core-only fields.

---

## Root Cause Analysis

### Problem 1: Mirrored Core Tables

The `sqlrds_us` and `sqlrds_eu` schemas are not separate regional databases — they are **identical replicas**. This breaks any logic that assumes:
- Programs in `sqlrds_us` are US programs
- Programs in `sqlrds_eu` are EU programs

**Impact:** Cannot use source schema to determine region.

### Problem 2: geo Field Values Don't Match Source

Even if the tables were separate, the `geo` field has the wrong values:
- 99.8% of programs in `sqlrds_eu` have `geo='US'`
- Only 20 programs (0.2%) in `sqlrds_eu` have `geo='EU'`

**Impact:** Cannot use `geo` field to determine region.

### Problem 3: B2B source_type_id Is EU-Only in PROD

iLayer PROD only has `source_type_id = 83` (B2B EU). There is no B2B US source (82).

**Impact:** Using B2B as "source of truth" for region will label everything as EU.

### Problem 4: Some Fields Only Exist in Core

`requires_opt_in`, `pcp_strategy`, and `patient_strategy` have 0 coverage in B2B sources but do exist in Core sources. The current query starts from B2B and may miss these.

---

## Recommended Solution Architecture

### Option A: Use source_type_id as Region Indicator (Recommended)

**Logic:**
```sql
case
    when source_type_id in (2, 83) then 'EU'  -- Core EU, B2B EU
    when source_type_id in (5, 82) then 'US'  -- Core US, B2B US
end as derived_region
```

**Pros:**
- source_type_id is set by the data pipeline, not user input
- Reflects which Kafka topic or database the data came from
- Cannot be incorrectly entered by users

**Cons:**
- Assumes the pipeline correctly routes data to US vs EU sources
- Current PROD only has B2B EU, so all programs would be EU

### Option B: Fix the geo Field at Source

**What needs to happen:**
1. Data Engineering investigates why Core US and EU tables are mirrors
2. Determine the actual source of truth for regional data
3. Fix the data pipeline to populate `geo` correctly
4. Backfill historical programs

**Questions for DE:**
- When programs are created, what sets the geo value?
- Why are `sqlrds_us` and `sqlrds_eu` identical?
- Is there a separate US Core instance that's not being replicated?

### Option C: Cross-Reference with Another Field

Look for another field that reliably indicates region:
- Currency code?
- Country code?
- S3 bucket path prefix?
- Reseller/payer information?

---

## Validation Queries

### Query 1: Core Table Mirror Check
```sql
-- Run in both PROD and STG to verify tables are mirrors
select
      count(distinct us.program_id) as us_programs
    , count(distinct eu.program_id) as eu_programs  
    , count(case when us.program_id = eu.program_id then 1 end) as matching_ids
    , count(case when us.geo = eu.geo then 1 end) as matching_geo
from sqlrds_us.core_dbo_payer_program us
full outer join sqlrds_eu.core_dbo_payer_program eu
    on us.program_id = eu.program_id
where us.is_active = true or eu.is_active = true;
```

### Query 2: Geo Field Distribution
```sql
-- Check geo field values per source table
select
      'sqlrds_us' as source_table
    , upper(trim(geo)) as geo_value
    , count(*) as cnt
from sqlrds_us.core_dbo_payer_program
where is_active = true
group by 1, 2

union all

select
      'sqlrds_eu' as source_table
    , upper(trim(geo)) as geo_value
    , count(*) as cnt
from sqlrds_eu.core_dbo_payer_program
where is_active = true
group by 1, 2
order by 1, 3 desc;
```

### Query 3: iLayer Feature Coverage by Source
```sql
-- Check which fields are populated per source type
select
      agi.source_type_id
    , st.source_type_description
    , f.feature_subtype_id
    , fs.feature_subtype_description
    , count(distinct agi.agreement_identification_number) as program_count
from ilayer.agreement_identification as agi
inner join ilayer.source_type as st
    on st.source_type_id = agi.source_type_id
inner join ilayer.agreement_feature as agf
    on agf.agreement_id = agi.agreement_id
    and agf.is_active = true
inner join ilayer.feature as f
    on f.feature_id = agf.feature_id
inner join ilayer.feature_subtype as fs
    on fs.feature_subtype_id = f.feature_subtype_id
where agi.is_active = true
    and agi.agreement_identification_type_id = 2
    and agi.source_type_id in (2, 5, 82, 83)
    and f.feature_subtype_id in (17, 22, 24, 29, 35, 56)
group by 1, 2, 3, 4
order by 3, 1;
```

---

## Updated Cross-Source Query Architecture

The current query in `DE-9245_program_config_cross_source.sql` needs restructuring:

### Current Flow (Problematic):
```
B2B Programs (target_audience) → Join Core → Aggregate
```
**Problem:** Starts from B2B, misses Core-only fields.

### Recommended Flow:
```
Core Programs (all fields) → LEFT JOIN B2B (target_audience) → Aggregate
```

### Key Changes:
1. Start from Core sources (which have more fields)
2. LEFT JOIN to B2B for target_audience
3. Derive region from source_type_id, NOT geo field
4. Aggregate across both US and EU Core sources

---

## Questions for Data Engineering

1. **Why are sqlrds_us and sqlrds_eu identical?**
   - Is this intentional (dev/test data)?
   - Is there a replication issue?
   - Are these actually the same underlying database?

2. **What is the source of truth for US vs EU programs?**
   - If not geo, what field determines region?
   - Is there a separate system that tracks this?

3. **Why is there no B2B US data in PROD iLayer?**
   - Only source_type_id 83 (EU) exists
   - Is B2B US pipeline disabled?

4. **Can geo be fixed at the source (Core)?**
   - What application sets geo when programs are created?
   - Is there validation that geo matches the deployment region?

---

## Next Steps

### Immediate (Blocking Query Delivery):
1. [ ] DE confirms: Can source_type_id be used as region indicator?
2. [ ] DE confirms: Why is geo field unreliable?
3. [ ] Update query to derive region from source_type_id

### Short-Term:
4. [ ] Investigate why Core US/EU tables are mirrors
5. [ ] Determine if geo field should be fixed at source
6. [ ] Add data quality checks for new programs

### Long-Term:
7. [ ] Create data quality monitoring for geo field
8. [ ] Consider adding NOT NULL constraint to geo in Core
9. [ ] Document the authoritative source for region

---

## References

- **Jira:** [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245)
- **Parent Epic:** [DE-8469](https://letsgetchecked.atlassian.net/browse/DE-8469) (iLayer Program Service Enhancement)
- **Related Bugs:**
  - [DE-9476](https://letsgetchecked.atlassian.net/browse/DE-9476) - Versioning mechanism bug
  - [DE-9487](https://letsgetchecked.atlassian.net/browse/DE-9487) - Program Details Updated event missing
- **SQL Files:**
  - `dbeaver/DE-9245_program_validation_list.sql` — Original validation (flawed)
  - `dbeaver/DE-9245_program_config_cross_source.sql` — Query being developed
  - `dbeaver/DE-9245_geo_field_audit_for_data_engineering.sql` — Audit queries
