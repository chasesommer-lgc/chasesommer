# DSRBI-3222: Investigate why Program Name field displays non-program name value

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-09-10 |
| Reporter | Nathan Brinkley |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3222 |

## Summary

Revenue Dashboard showing incorrect values in Program Name field — displaying client/reseller names instead of actual program names for bulk orders (e.g., "Molina Healthcare", "Optum Housecalls Bulk").

**Impact:** Forces Finance to manually dig into bulk order details to calculate line-item quantities during reconciliation.

## Key Findings / Learnings

1. **Issue resolved**: After waiting for the October billing cycle, the update was confirmed working — no more "dodge reseller names" in the data.

2. **Collaboration with Ray**: Chatted with Ray Crotty during investigation.

## Related SQL Files

None tracked in repo.

## Confluence Pages

None.
