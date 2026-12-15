# Table Replacement: DAL to iLayer Migration

## Question
Can the `diagnostic_results_biomarker` Looker view replace `dal.fct_test_result` with iLayer tables?

## Key Insight
**Yes, migration is ~85-90% ready.** All 19 columns in `dal.fct_test_result` can be replicated from iLayer, but 8 columns need additional joins or derivations in the view definition.

## Column Analysis

### Ready (11 columns)
- test_code, test_name, color, value, kind
- range_condition, range_lower_bound, range_upper_bound
- range_lower_bound_inclusive, range_upper_bound_inclusive
- updated_at

### Need Work (8 columns)
| Column | iLayer Source | Notes |
|--------|---------------|-------|
| registration_id | event_related → event_identification | Join via event_related_type_id = 4 |
| test_id | product.product_host_number | Biomarker product |
| unit | event_component_metric_unit_type | New join needed |
| gene | event_component_text type 11 | New join needed |
| genotype | event_component_text type 13 | New join needed |
| phenotype | event_component_text type 19 | New join needed |
| phenotype_description | event_component_text type 20 | New join needed |
| region_sk | Derived from source_type_id | 5=US, 2=EU |

## Downstream Impact
Migrating this view affects **~17 files** in the Looker repo:
- 4 views directly use `diagnostic_results_biomarker`
- 10+ explores use `fct_test_result`
- 3 extended/derived views

## Blockers
- **DSRBI-3090**: Duplicate rows from multiple reference ranges must be addressed during migration

## Recommendation
Expand `diagnostic_results_biomarker` view with the missing joins. Address the duplicate issue (DSRBI-3090) as part of the migration.

## Sources

### Jira Tickets
- [DSRBI-3310](https://letsgetchecked.atlassian.net/browse/DSRBI-3310) - Main investigation ticket
- [DSRBI-3090](https://letsgetchecked.atlassian.net/browse/DSRBI-3090) - Duplicate issue (blocker)

### Confluence
- [DSRBI-3310: Table Replacement Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6554812418)

### SQL Files
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DSRBI-3310_table_replacement_investigation.sql` - Column mapping and investigation queries

### Code References
- [diagnostic_results_biomarker.view.lkml](https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/03_derived_views/ilayer/diagnostic_results/diagnostic_results_biomarker.view.lkml)
- [fct_test_result.layer.lkml](https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/02_refined_views/fct_test_result.layer.lkml)

### Ticket Folders
- [DSRBI-3310](../../work/tickets/DSRBI-3310/)
- [DSRBI-3090](../../work/tickets/DSRBI-3090/)

## Related
- [Duplicates](./duplicates.md) - Root cause of migration blocker
