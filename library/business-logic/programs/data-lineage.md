# Program Data Lineage: Core vs B2B Program Service

## Question
Where does program configuration data come from, and how do I join data across sources?

## Key Insight
Programs have **different agreement_ids per source** (Core US, Core EU, B2B US, B2B EU) but share the same **program_external_id**. To get all configuration fields for a program, you must collect ALL agreement_ids for a program_external_id and aggregate features across sources.

## Data Sources

### Source Systems
| Source | source_type_id | Data |
|--------|----------------|------|
| Core US | 5 | Program basics, some features |
| Core EU | 2 | Program basics, some features |
| B2B Program Service US | 82 | Target audience, announcement window, logo path |
| B2B Program Service EU | 83 | Target audience, announcement window, logo path |

### Key Finding
**Core replicas (sqlrds_us/sqlrds_eu) are mirrors** in Redshift — they appear identical. This is a replication artifact, NOT the source of truth for region.

For US vs EU classification, use **iLayer's target_audience** (feature_subtype_id = 35) from B2B Program Service.

## Cross-Source Join Pattern

```sql
-- Step 1: Get region from B2B (source of truth for target_audience)
with b2b_programs as (
    select distinct
          upper(agi.agreement_identification_number) as program_external_id
        , upper(trim(agf.agreement_feature_text_value)) as target_audience
    from ilayer.agreement_identification as agi
    inner join ilayer.agreement_feature as agf
        on agf.agreement_id = agi.agreement_id
        and agf.is_active = true
    inner join ilayer.feature as f
        on f.feature_id = agf.feature_id
        and f.feature_subtype_id = 35  -- Geographic Target Audience
    where agi.agreement_identification_type_id = 2
        and agi.source_type_id in (82, 83)  -- B2B Program US/EU
        and agi.is_active = true
)

-- Step 2: Get ALL agreement_ids per program (from all sources)
, all_agreements as (
    select 
          upper(agreement_identification_number) as program_external_id
        , agreement_id
        , source_type_id
    from ilayer.agreement_identification
    where agreement_identification_type_id = 2
        and is_active = true
)

-- Step 3: Aggregate features from any source using MAX/BOOL_OR
select
      b.program_external_id
    , b.target_audience
    , max(p.program_name) as program_name
    , bool_or(agf_opt.agreement_feature_indicator) as requires_opt_in
from b2b_programs as b
inner join all_agreements as a
    on a.program_external_id = b.program_external_id
...
group by 1, 2
```

## iLayer Feature Type IDs
| feature_subtype_id | Field |
|--------------------|-------|
| 17 | Requires Opt-In |
| 22 | Announcement Window |
| 23 | Program Descriptor |
| 24 | PCP Results Notification Strategy V2 |
| 29 | Patient Results Notification Strategy V2 |
| 35 | Geographic Target Audience (US/EU) |
| 56 | Outbound Client Logo Path |

## Known Issues

### Versioning Bugs (mostly fixed)
- **DE-8880**: Duplicate active features (fixed v10.9.8)
- **DE-8885**: EU Program Descriptor missing active data (fixed v10.9.17)
- Both caused by ETL `LEAD()` partitioning logic

### Regional Data Gaps
Some fields only exist in one region (expected based on where programs are configured):
- **EU-only**: Announcement Window, Health Plan Residual Expiry, Outbound Logo Path
- **US-only**: PCP Strategy V2, Patient Strategy V2

The cross-source aggregation pattern handles this by pulling from whichever source has the data.

## Sources

### Jira Tickets
- [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245) - Cross-source join investigation
- [DE-8392](https://letsgetchecked.atlassian.net/browse/DE-8392) - Original Program Services in iLayer request
- [DE-8815](https://letsgetchecked.atlassian.net/browse/DE-8815) - Patient Results Notification Strategy addition
- [DE-8880](https://letsgetchecked.atlassian.net/browse/DE-8880) - Duplicate active features fix
- [DE-8885](https://letsgetchecked.atlassian.net/browse/DE-8885) - EU Program Descriptor fix

### Confluence
- [Program Data Lineage: Core vs B2B Program Service](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548520995)
- [DE-9245: Cross-Source Program Join Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571)

### SQL Files
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_program_config_cross_source.sql` - Full cross-source query
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_program_validation_list.sql` - Validation list for stakeholders

### Ticket Folders
- [DE-9245](../../work/tickets/DE-9245/)
- [DE-8392](../../work/tickets/DE-8392/)
- [DE-8815](../../work/tickets/DE-8815/)
- [DE-8880](../../work/tickets/DE-8880/)
- [DE-8885](../../work/tickets/DE-8885/)

## Related
- [Geo Targeting](./geo-targeting.md) - US vs EU classification details
