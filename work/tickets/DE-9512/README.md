# DE-9512: Diagnostic Results Duplicate Cleanup & Outlier

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Bug |
| Status | To do |
| Created | 2026-12-09 |
| Reporter | Chase Sommer |
| Assignee | George Ciobanu (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-9512 |

## Summary

Request to clean up historical duplicate diagnostic results. A previous fix (PR #433 in DiagnosticResultService, merged Feb 3, 2026) prevented new duplicates, but historical data was never cleaned up.

**Current State:** Still seeing duplicates both before AND after the fix date.

## Key Findings / Learnings

1. **Historical data not cleaned**: The Feb 2026 fix only prevented new duplicates — historical data with duplicates remains in the system.

2. **Query to identify duplicates**:
   ```sql
   WITH ilayer_results AS (
       SELECT
           ec.event_component_host_number AS observation_id,
           pd.product_description_code AS biomarker_code,
           pd.product_description AS biomarker_name,
           ect_range.event_component_text AS range_condition,
           dr.event_started_at AS result_date
       FROM ilayer.event AS dr
       JOIN ilayer.event_subtype AS es 
           ON dr.event_subtype_id = es.event_subtype_id 
           AND es.event_subtype_description = 'Kafka Diagnostic Result'
       -- ... full query in ticket description
   )
   ```

## Related SQL Files

Query provided in ticket description — full detection query for identifying all duplicates.

## Confluence Pages

- [Diagnostic Results Duplicates - Investigation Findings](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6538002443)

## Related Tickets

- DSRBI-3090 (Original investigation ticket)
- PR #433 in DiagnosticResultService (original fix)
