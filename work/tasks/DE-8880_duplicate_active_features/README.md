# DE-8880: Duplicate active features for Program Services (iLayer)

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-08-27 |
| Reporter | Chase Sommer |
| Assignee | Ricardo Monteiro (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-8880 |

## Summary

Bug report: After adding 4 new Program Services fields to iLayer, 2 of them had duplicate active features by `agreement_id`.

**Affected Fields:**
- Announcement Window (feature_subtype_id = 22): many duplicates
- Program Descriptor (feature_subtype_id = 23): a couple duplicates

**Not Affected:**
- eFax (feature_subtype_id = 24): no duplicates
- Health Plan Residual Expiry Date: no duplicates

## Key Findings / Learnings

1. **Root cause identified by Gayah**: The Feature ID in B2B Program Service middleware is derived using `feature_subtype_id + host_feature_number`. When the Announcement Window value changes, it creates a different `feature_id`, and the history update's `LEAD()` is partitioned by `agreement_id, feature_id, source_type_id` — so different feature_ids are handled separately and the previous record isn't closed.

2. **Specific example**: Agreement `4984687314464982878` had two active Agreement Feature records for Announcement Window, resolving to separate Feature records (`host_feature_number = 0` and `7`).

3. **Fix deployed**: Release `v10.9.8`. QA confirmed the duplicate check now returns 0 rows.

## Related SQL Files

None — this was a bug report with investigation queries in the ticket description.

## Confluence Pages

None specific to this ticket.

## Related Tickets

- DE-8392 (Original Program Services implementation)
