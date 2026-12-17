# DSRBI-2029: Add Reporting for Orders Returned to Sender

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Blocked |
| Priority | High (P2) |
| Created | 2025-10-29 |
| Reporter | Nathan Brinkley |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-2029 |

## Summary

Create reporting for orders returned to sender on the Dispatch Overall Dashboard. This supports analysis of a business bottleneck around undeliverable orders.

**Background:** Fulfillment Hub is being built to allow dispatchers to capture order "Returned to Sender" via scanning. A new `ReturnedToSender` status has been added to Core.

**Fields Required:**
- Order Number
- Reseller
- Technical Program
- Test Kit Type
- Outbound Carrier
- Address Updated log present (Yes/No)
- Reason for Return to Sender (from ShipAndTrack Service)

## Key Findings / Learnings

1. **New status added**: `ReturnedToSender` status now exists in Core. This is an end-of-journey status for kits.

2. **Important consideration**: Report should not impact Test Kits Dispatched figures — need to show delta between dispatched and returned to sender.

3. **Blocking dependency**: Waiting for prod data to come through before publishing a chart. Prep v1 queries ready, but need testing once live data is available.

4. **Status available on staging**: Confirmed available at staging URL as of August 2026.

## Related SQL Files

None tracked in repo — prep queries mentioned but not committed.

## Confluence Pages

- [RTS Documentation](https://letsgetchecked.atlassian.net/wiki/spaces/2FT/pages/4858085377)
