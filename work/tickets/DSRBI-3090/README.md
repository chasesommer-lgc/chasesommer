# DSRBI-3090: Investigate Duplicated entries inside the Diagnostic Results

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Blocked |
| Priority | High (P2) |
| Created | 2026-06-09 |
| Reporter | Protim Ganguly |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3090 |

## Summary

Investigate why certain biomarkers have duplicated entries in diagnostic results. Originally flagged for 4 biomarkers, but investigation revealed 16 biomarkers affected with 404 total duplicate rows.

**Root Cause**: The join on `event_component_text_type_id = 6` fans out rows when labs send multiple reference ranges per observation.

## Key Findings / Learnings

1. **Scope broader than expected**: Original ticket flagged 4 biomarkers (`0065`, `0062`, `0099`, `0095`), but the same root cause affects 16 biomarkers.

2. **Previously "fixed" but not cleaned**: A PR (#433 in DiagnosticResultService) was merged on Feb 3, 2026 to prevent NEW duplicates, but historical data was never cleaned up. This made it appear as a "new" bug.

3. **Technical root cause**: `event_component_text_type_id = 6` join creates row multiplication when labs send multiple reference ranges per observation.

4. **Next steps**: DE needs to clean historical data. Created DE-9512 for cleanup.

## Related SQL Files

- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DSRBI-3090_diagnostic_results_qa.sql` — QA verification queries for finding all duplicates

## Confluence Pages

- [Diagnostic Results Duplicates - Investigation Findings](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6538002443)

## Related Tickets

- DE-9512 (Cleanup ticket created from this investigation)
- DE-8418 (Originally blocking, closed Dec 2026)
- DSRBI-3310 (Table replacement depends on this being resolved)
