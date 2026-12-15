# DSRBI-3053: Need a report that shows new fields in Core

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Blocked |
| Created | 2026-05-18 |
| Reporter | Angela Kincaide |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3053 |

## Summary

Create a report to audit new programs in Core. Angela audits every new program setup and needs visibility into new configuration fields that aren't in the existing TechOps script.

**Missing Fields (original request):**
- Allow announcement 7 day window
- Program Descriptor
- Health plan residual expiry date
- PCP Results Notification strategy (V2-Only efax)

**Additional fields added 2026-08-27:**
- Dispatch Code
- Outbound Client Logo Path

## Key Findings / Learnings

1. **Blocking issue**: Missing eFax data for US programs (United Health).

2. **Child ticket created**: This request spawned DE-8392 to get Program Services data into iLayer, which was completed.

3. **Ongoing work**: DE-9245 is building the query to return all these fields from iLayer.

## Related SQL Files

None directly — work is captured in DE-9245 queries.

## Confluence Pages

None specific to this ticket.

## Related Tickets

- DE-8392 (Need Program Services Data in iLayer — completed)
- DE-9245 (Prepare query with required data points)
- DE-8815 (Follow-up for Patient Results Notification Strategy)
