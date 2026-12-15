# DSRBI-3310: Investigate Table Replacement in Diagnostic Results

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Created | 2026-12-04 |
| Parent | DSRBI-3025 |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3310 |

## Summary

Investigate whether the `diagnostic_results_biomarker` Looker view can replace `dal.fct_test_result` as its data source. The goal is to migrate to iLayer tables for consistency with other views.

**Key Questions:**
1. What columns from `dal.fct_test_result` are actually used in Looker?
2. Are those columns available in the iLayer-based view?
3. What would break if we migrated?

## Key Findings / Learnings

1. **Analysis approach**: Check the Looker repo codebase to see references to `dal.fct_test_result` — which columns are used, what tables/joins use it, what information would be missing post-migration.

2. **Related to DSRBI-3090**: The duplicate diagnostic results issue affects this migration decision since both touch the same data.

3. **GitHub Reference**: View definition at `ds-util-looker/redshift/views/03_derived_views/ilayer/diagnostic_results/diagnostic_results_biomarker.view.lkml`

## Related SQL Files

- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DSRBI-3310_table_replacement_investigation.sql` — Investigation queries comparing DAL vs iLayer sources

## Confluence Pages

- [DSRBI-3310: Table Replacement Investigation - Can iLayer Replace DAL?](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6554812418)

## Related Tickets

- DSRBI-3090 (Diagnostic Results Duplicates)
- DSRBI-3025 (Support Commercial 2026 - parent epic)
