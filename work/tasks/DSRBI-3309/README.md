# DSRBI-3309: Validate Query for B2B Programs and Core

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Created | 2026-12-03 |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3309 |

## Summary

BI-side validation for the DE-9245 query that joins B2B Program Service and Core data in iLayer. Specifically validating that programs can be accurately classified by region (US vs EU).

## Key Findings / Learnings

1. **Region classification challenge**: Many programs are replicated in both EU & US, making it hard to definitively say "Program X is a US program."

2. **Collaboration with Melissa**: Met with Melissa Rodrigues to discuss data architecture.

3. **Next steps**: Prep a query for Angie to verify region classification accuracy.

## Related SQL Files

None specific to this ticket yet — work involves validating DE-9245 queries.

## Confluence Pages

None — relies on DE-9245 documentation.

## Related Tickets

- DE-9245 (Main query development ticket)
