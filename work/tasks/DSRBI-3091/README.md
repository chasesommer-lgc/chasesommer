# DSRBI-3091: Add Temp Campaign into Looker db logic

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-06-09 |
| Reporter | Jacob Roberts |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3091 |

## Summary

Add temp campaign `LabHolds_IVR_File_SelfService_3A_0DTemp` to the Monrovia Lab Holds dashboard logic.

**Context:** Discovered in OM-20826 that a temp campaign was not included in the dashboard where it would be useful.

**Normal campaigns in logic:**
- `Lab_Holds_Outbound`
- `LabHolds_IVR_File_3A_0D`
- `LabHolds_IVR_File_SelfService_3A_0D`

## Key Findings / Learnings

1. **Quick fix**: Added temp campaign to dashboard logic.

## Related SQL Files

None — LookML change.

## Confluence Pages

None.

## Related Tickets

- OM-20826 (Original issue discovery)
- DSRBI-3087 (Related Monrovia barcode issue)
