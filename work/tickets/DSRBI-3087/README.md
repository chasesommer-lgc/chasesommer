# DSRBI-3087: Looker - Monrovia Barcode Summary Call Logs

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-06-08 |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3087 |

## Summary

Monrovia Barcode Summary report showing 0 call attempts for 511 samples that Luka confirmed had call attempts made.

**Dashboard:** [Monrovia Lab Holds](https://looker.letsgetchecked-ds.com/dashboards/LetsGetChecked::monrovia_lab_holds)

## Key Findings / Learnings

1. **Root cause**: Items with 'temp' in campaign names were being excluded. The data comes from Salesforce `sf_task` table.

2. **Dashboard working as expected from BI side**: The filtering logic was intentional, but business needed temp campaigns included.

## Related SQL Files

None — LookML investigation.

## Confluence Pages

None.

## Related Tickets

- DSRBI-3091 (Fix to add temp campaign)
- OM-20983 (Original issue)
