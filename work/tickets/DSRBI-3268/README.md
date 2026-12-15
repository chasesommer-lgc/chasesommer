# DSRBI-3268: USPS Shipping Data vs Core

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Closed |
| Priority | High (P2) |
| Created | 2026-10-17 |
| Reporter | Raymond Crotty |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3268 |

## Summary

Reconcile USPS shipping charges against Core dispatch data to identify potential overbilling. USPS was charging for labels created (manifested), and Finance needed to verify these charges matched actual dispatches.

**Deliverable**: Report showing tracking numbers where USPS billed but Core doesn't show equivalent orders, including transaction date and amount.

## Sub-tasks

- **DSRBI-3278**: Validate USPS bill with Core/iLayer
- **DSRBI-3279**: Build process to prevent/catch overbilling in future
- **DSRBI-3280**: Validate and confirm Core <> iLayer data for dispatch dates

## Key Findings / Learnings

1. **Billing vs Dispatch timing**: USPS bills when labels are created (manifested), not when orders are dispatched. Orders at status 1 (TestKitsRequested) with USPS bills are expected — they have labels but haven't shipped yet.

2. **Overbilling confirmed**: Ray sent an email to USPS after suspicions of overbilling were confirmed through the analysis.

3. **Ongoing work**: Continuing validation and thinking about how to prevent overbilling in the future.

## Related SQL Files

None tracked in the ds-ilayer-queries repo for this specific ticket.

## Confluence Pages

- [USPS Billing vs Core Dispatch - Reference Guide](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6457360409)

## Related Tickets

- DSRBI-3278, DSRBI-3279, DSRBI-3280 (sub-tasks)
