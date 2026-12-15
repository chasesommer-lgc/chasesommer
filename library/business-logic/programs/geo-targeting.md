# Geo Targeting: US vs EU Program Classification

## Question
How do I determine if a program is US or EU?

## Key Insight
Use **target_audience** (feature_subtype_id = 35) from B2B Program Service in iLayer. This field correctly identifies program regions:
- **8,804 US programs** (staging, Dec 2026)
- **39 EU programs** (staging, Dec 2026)

**Do NOT use** the `geo` field from Core replicas (sqlrds_us/sqlrds_eu) — they are mirrors with identical data due to Redshift replication.

## Common Mistake

### Wrong Approach
Querying `sqlrds_us.dbo.program` vs `sqlrds_eu.dbo.program` and expecting different data. These replicas are mirrors — they contain the same programs.

### Correct Approach
Query iLayer's B2B Program data for the target_audience field:

```sql
select
      upper(trim(agf.agreement_feature_text_value)) as target_audience
    , count(distinct agi.agreement_identification_number) as program_count
from ilayer.agreement_identification as agi
inner join ilayer.agreement_feature as agf
    on agf.agreement_id = agi.agreement_id
    and agf.is_active = true
inner join ilayer.feature as f
    on f.feature_id = agf.feature_id
    and f.feature_subtype_id = 35  -- Geographic Target Audience
where agi.is_active = true
    and agi.source_type_id in (82, 83)  -- B2B Program US/EU
    and agi.agreement_identification_type_id = 2  -- Program External ID
group by 1
order by 2 desc
;
```

## Field Coverage by Region

Analysis from QA page (staging, December 2026):

| Field | US Programs | EU Programs | Status |
|-------|-------------|-------------|--------|
| Target Audience | 8,804 ✅ | 39 ✅ | ✅ Working |
| Requires Opt-In | 2,036 ✅ | 2,707 ✅ | ✅ Working |
| Announcement Window | 0 ❌ | 1,056 ✅ | ⚠️ US missing |
| PCP Strategy V2 | 30 ✅ | 0 ❌ | ⚠️ EU missing |
| Patient Strategy V2 | 8 ✅ | 0 ❌ | ⚠️ EU missing |
| Health Plan Residual Expiry | 0 ❌ | 432 ✅ | ⚠️ US missing |
| Outbound Logo Path | 0 ❌ | 7,389 ✅ | ⚠️ US missing |

**Why the gaps?** EU is the primary program setup location (per Angie). Different features are configured in different regions based on business needs.

## Sources

### Jira Tickets
- [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245) - Main geo field audit and correction

### Confluence
- [DE-9245: Cross-Source Program Join Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571)
- [DE-9245 QA Analysis: B2B Program iLayer Fields](https://letsgetchecked.atlassian.net/wiki/spaces/ds/pages/6529384539)

### SQL Files
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_geo_field_audit_for_data_engineering.sql` - Full corrected analysis with queries

### Ticket Folders
- [DE-9245](../../work/tickets/DE-9245/)

## Related
- [Data Lineage](./data-lineage.md) - How program data flows through systems
