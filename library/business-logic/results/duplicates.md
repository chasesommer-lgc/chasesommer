# Diagnostic Results Duplicates

## Question
Why do some biomarkers have duplicate rows in iLayer diagnostic results?

## Key Insight
Duplicates occur when labs send **multiple reference ranges** per observation. The join on `event_component_text_type_id = 6` (reference range) fans out rows — one row per reference range instead of one row per observation.

## Root Cause

### Technical Details
- Labs send HL7 messages with multiple OBX segments containing reference ranges
- iLayer stores each reference range as a separate `event_component_text` record
- Joining on `event_component_text_type_id = 6` multiplies rows

### Scope
- **16 biomarkers affected** (original ticket flagged only 4)
- **404 duplicate rows** in historical data
- **Fix deployed Feb 3, 2026** (PR #433) but duplicates still being created

### Affected Biomarkers (top by duplicate count)
| Code | Name | Duplicates |
|------|------|------------|
| 0095 | LUTEINISING HORMONE (LH) | 46 |
| 0050 | HIGH-DENSITY LIPOPROTEIN | 44 |
| 0042 | CHOLESTEROL | 44 |
| 0064 | OESTRADIOL | 43 |
| 0087 | GLUCOSE | 42 |

### Current Status
⚠️ **NOT FIXED** — 31 new duplicates created after the supposed fix (March-December 2026). The fix is not fully effective.

## Impact on Queries
When writing diagnostic results queries:
- Use `DISTINCT` on observation_id to deduplicate
- Or filter to a single reference range type
- Avoid joining `event_component_text_type_id = 6` without deduplication

## Sources

### Jira Tickets
- [DSRBI-3090](https://letsgetchecked.atlassian.net/browse/DSRBI-3090) - Main investigation ticket
- [DE-9512](https://letsgetchecked.atlassian.net/browse/DE-9512) - DE cleanup ticket (created from investigation)
- [CIA-6553](https://letsgetchecked.atlassian.net/browse/CIA-6553) - Duplicate diagnosis during fraud investigation

### Confluence
- [Diagnostic Results Duplicates - Investigation Findings](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6538002443)

### SQL Files
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DSRBI-3090_diagnostic_results_qa.sql` - Full duplicate identification queries
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/CIA-6553_diagnose_duplicates.sql` - Join multiplication diagnostics

### Ticket Folders
- [DSRBI-3090](../../work/tickets/DSRBI-3090/)
- [DE-9512](../../work/tickets/DE-9512/)
- [CIA-6553](../../work/tickets/CIA-6553/)

## Related
- [Table Replacement](./table-replacement.md) - Migration blocked by this issue
