# CIA-6660: Payer Program MV to Data Mart Migration Spike

**Ticket:** [CIA-6660](https://letsgetchecked.atlassian.net/browse/CIA-6660)  
**Type:** Technical Spike  
**Author:** Chase Sommer  
**Created:** 2026-12-18

---

## Summary

This spike scopes the migration from `dal.mv_commercial_bp_payer_program` (alias: mcbpp) to `data_mart.commercial.commercial_bp_payer_program` (alias: cbpp). The migration is part of CROS-484 initiative to consolidate data sources.

**Verdict: NOT READY for migration** — 3 critical blockers must be resolved first.

---

## Key Findings

| Metric | mcbpp (Source) | cbpp (Target) | Status |
|--------|----------------|---------------|--------|
| Total Rows | 18,856,385 | 18,870,737 | ⚠️ +14,352 extra in cbpp |
| Total Columns | 191 | 178 | ⚠️ 13 fewer in cbpp |
| Distinct opt_in_item_id | 17,335,806 | 17,335,356 | ⚠️ 450 missing in cbpp |
| Distinct registration_id | 14,933,670 | 14,921,857 | ⚠️ 11,813 missing in cbpp |
| Distinct payer_program_id | 6,624 | 6,624 | ✅ Match |
| Data Freshness (max date_dispatch) | 2026-12-18 00:04 | 2026-12-17 20:43 | ⚠️ ~3-4 hours behind |

---

## Critical Blockers

### ❌ Blocker 1: `date_opted_in` is 100% NULL in cbpp

| Table | Total Rows | Non-Null | Min Date | Max Date |
|-------|------------|----------|----------|----------|
| mcbpp | 18,856,385 | 54,198 (0.3%) | 2019-11-01 | 2026-12-17 |
| cbpp | 18,870,737 | **0 (0.0%)** | NULL | NULL |

**Impact:** Any Looker view or dashboard filtering on opt-in date will break.  
**Action:** Data mart ETL must be fixed to populate this field.

### ❌ Blocker 2: `member_letter_underlivery_qty` Typo + Data Mismatch

The column is both misspelled ("underlivery" instead of "undelivered") AND has incorrect data:

| opt_in_item_id | mcbpp value | cbpp value |
|----------------|-------------|------------|
| 1442149 | 1 | 0 |
| 1685641 | 1 | 0 |
| 4285846 | 1 | 0 |
| (all sampled) | >0 | 0 |

**Impact:** Letter tracking metrics will be completely wrong.  
**Action:** Fix column name and ETL logic to match source data.

### ❌ Blocker 3: Critical Columns Missing (100% populated in source)

| Column | Population in mcbpp | Exists in cbpp? |
|--------|---------------------|-----------------|
| `dispatch_or_ingestion_reseller_id` | 100.0% (18.9M rows) | ❌ No |
| `opt_in_code` | 100.0% (18.9M rows) | ❌ No |
| `replaced` | 100.0% (18.9M rows) | ❌ No |

**Impact:** Reseller reporting, opt-in tracking, and replacement tracking will break.  
**Action:** Add these columns to data mart or confirm they're no longer needed.

---

## Schema Comparison

### Column Summary

| Category | Count | Notes |
|----------|-------|-------|
| Common columns | 165 | Same name and compatible type |
| Renamed columns | 3 | Date fields with naming convention change |
| Missing in cbpp | 21 | Some critical (see below) |
| New in cbpp | 8 | SCD fields + extra address fields |
| Type mismatches | 3 | 1 may truncate data |

### Missing Columns (21 total)

| Column | % Populated | Impact |
|--------|-------------|--------|
| `dispatch_or_ingestion_reseller_id` | 100% | **CRITICAL** - Reseller reporting |
| `opt_in_code` | 100% | **CRITICAL** - Opt-in tracking |
| `replaced` | 100% | **CRITICAL** - Replacement tracking |
| `current_optin_status_timestamp` | 92% | **HIGH** - Status tracking |
| `dispatch_code` | 85% | **HIGH** - Dispatch tracking |
| `lgc_code_replacement` | <1% | Low - Replacement detail |
| `replacement_reason` | <1% | Low - Replacement detail |
| `pcp_updated_date` | 28% | Medium - PCP tracking |
| `pcp_letter_sent_qty` | 11% | Medium - Letter tracking |
| `pcp_letter_undelivered_qty` | <1% | Low - Letter tracking |
| `member_middle_name_src_customer` | <1% | Low - Rarely used |
| `hdc_clinic_name` | <1% | Low - Clinic detail |
| `date_test_result_version_max/min` | 16% | Medium - Test result detail |
| `date_test_result_resultedtime_max/min` | 16% | Medium - Test result detail |
| `date_test_result_observationtime_max/min` | 15% | Medium - Test result detail |

### Renamed Columns

| mcbpp Column | cbpp Column | Status |
|--------------|-------------|--------|
| `date_lab_accessionedtime_min` | `date_lab_accessioned_min` | ✅ Data matches |
| `date_lab_accessionedtime_max` | `date_lab_accessioned_max` | ✅ Data matches |
| `member_letter_undelivered_qty` | `member_letter_underlivery_qty` | ❌ **TYPO + DATA MISMATCH** |

### Type Mismatches

| Column | mcbpp Type | cbpp Type | Risk |
|--------|------------|-----------|------|
| `member_letter_sent_qty` | bigint | integer | ⚠️ May truncate large values |
| `order_status_core` | smallint | integer | ✅ Safe (wider type) |
| `order_status_frontend` | smallint | integer | ✅ Safe (wider type) |

### New Columns in cbpp

| Column | Type | Purpose |
|--------|------|---------|
| `updated_at` | timestamp | SCD tracking |
| `valid_from` | timestamp | SCD tracking |
| `valid_to` | timestamp | SCD tracking |
| `dispatch_address_line3` | varchar | Additional address field |
| `dispatch_country` | varchar | Additional address field |

---

## Dependent Views

### Redshift Database Views (4 views)

| Schema | View Name |
|--------|-----------|
| dal | mv_commercial_bp_payer_program (self) |
| dal | mv_commercial_bp_payer_program_member_detail_cigna |
| dal | mv_commercial_bp_payer_program_member_detail_uhg |
| dal | mv_commercial_bp_payer_program_notification |

### Looker Views (27 views)

Identified via grep in ds-util-looker repo:

**Critical Priority (External DB Views):**
1. `ext_view_payer_program_dal.view.lkml` - Published as DB view, external dependencies
2. `ext_view_hedis_v2.view.lkml` - Client HEDIS reporting
3. `ext_view_member_activity.view.lkml` - Published as DB view
4. `ext_view_patient_engagement.view.lkml` - Published as DB view
5. `ext_view_optum_custom_engagement.view.lkml` - Published as DB view

**High Priority (Core Business Views):**
1. `results_b2b_programs.view.lkml` - Primary view for B2B results, 11+ dashboards
2. `sla_audit.view.lkml` - SLA compliance tracking
3. `engagement_all_calls_with_historical.view.lkml` - Engagement tracking

**Medium Priority (Supporting Views):**
- `dal_commercial_bp_payer_program.view.lkml`
- `agent_attribution.view.lkml` / `agent_attribution_kit_return.view.lkml`
- `engagement_all_calls.view.lkml` / `engagement_call_outcome_combined.view.lkml`
- `sla_target.view.lkml` / `sla_shipping.view.lkml` / `sla_call_metric.view.lkml`
- `pofo_order_flow.view.lkml`
- `member_details.view.lkml`

**Low Priority:**
- `util.view.lkml`
- `engagement_scrub.view.lkml`
- `direct_call.view.lkml` (GEHA specific)
- `sla_partial_results.view.lkml`
- `ext_view_sync_visits.view.lkml`
- `lob_optin_patient.view.lkml`
- `all_calls.view.lkml`
- `call_monitoring.view.lkml`
- `call_outcome_b2b_programs.view.lkml`

---

## Data Validation Results

### Key Coverage

| Metric | Value |
|--------|-------|
| opt_in_item_ids in mcbpp only | 451 |
| opt_in_item_ids in cbpp only | 1 |
| Rows per opt_in_item_id (avg) | 1.09 (both tables) |

### Data Freshness

cbpp is approximately **3-4 hours behind** mcbpp:
- mcbpp max date_dispatch: 2026-12-18 00:04:33
- cbpp max date_dispatch: 2026-12-17 20:43:42

### MV Staleness

| MV Name | Is Stale | State | Auto-refresh |
|---------|----------|-------|--------------|
| mv_commercial_bp_payer_program | Yes | 0 | No |
| mv_commercial_bp_payer_program_notification | Yes | 1 | No |
| mv_commercial_bp_payer_program_member_detail_uhg | Yes | 0 | Yes |
| mv_commercial_bp_payer_program_member_detail_cigna | Yes | 0 | Yes |

---

## Recommendation

### Migration Readiness: **NOT READY** (~65%)

**Before migration:**
1. File bug ticket for `date_opted_in` being NULL in data mart (CRITICAL)
2. File bug ticket for `member_letter_underlivery_qty` typo and data mismatch (CRITICAL)
3. Confirm with stakeholders which of the 21 missing columns are needed:
   - `dispatch_or_ingestion_reseller_id` (100% populated — likely needed)
   - `opt_in_code` (100% populated — likely needed)
   - `replaced` (100% populated — likely needed)
4. Address data latency (cbpp is 3-4 hours behind)

**After fixes:**
1. Re-run this audit to verify blockers are resolved
2. Complete shadow query validation (compare query results between sources)
3. Update Looker views with column renames
4. Phased rollout: start with low-priority views, monitor, then critical views

### Estimated Effort After Fixes

| Task | Effort |
|------|--------|
| Update 27 Looker views with column renames | Medium (2-3 days) |
| Update 4 downstream Redshift views | Low (1 day) |
| Shadow query validation | Medium (2-3 days) |
| **Total** | **5-7 days** after blockers resolved |

---

## Links

- **Jira:** [CIA-6660](https://letsgetchecked.atlassian.net/browse/CIA-6660)
- **SQL File:** `/Users/chase.sommer/ds-ilayer-queries/dbeaver/CIA-6660_payer_program_mv_to_datamart_spike.sql`
- **Related Tickets:**
  - [CIA-6604](https://letsgetchecked.atlassian.net/browse/CIA-6604) - Parent Epic
  - [CIA-6614](https://letsgetchecked.atlassian.net/browse/CIA-6614) - Dashboard Audit (prior work)
  - [CIA-6615](https://letsgetchecked.atlassian.net/browse/CIA-6615) - Query Validation
  - [CIA-6616](https://letsgetchecked.atlassian.net/browse/CIA-6616) - Schema Parity Audit
  - [CROS-484](https://letsgetchecked.atlassian.net/browse/CROS-484) - Initiative

---

*Report generated: 2026-12-18*
