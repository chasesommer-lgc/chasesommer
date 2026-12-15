# USPS Billing vs Core Dispatch

## Question
Why do USPS bills show charges for orders that haven't shipped yet?

## Key Insight
USPS bills when labels are **created** (manifested), not when orders are **dispatched**. Orders at status 1 (TestKitsRequested) with USPS bills are expected behavior — they have shipping labels created but haven't physically shipped yet.

## Business Logic

### Billing Timeline
1. **Label created** → USPS charges appear (manifested)
2. **Order dispatched** → Kit physically ships
3. **Gap is normal** → Some orders have labels but haven't shipped

### Reconciliation Pattern
When reconciling USPS charges against Core dispatch data:
- Match on tracking number
- Expect some charges for orders at status 1 (labels exist, not yet shipped)
- Overbilling = charges for tracking numbers that don't exist in Core at all

### Tracking Number Structure
- **Mailer ID (MID)**: Digits 6-14 of inbound tracking number (1-based)
- Example: In `92022903511286XXXXXXXX`, the MID is `903511286`
- Used for fraud investigations to identify tracking numbers by mailer

## iLayer Type IDs
| Type | ID | Description |
|------|-----|-------------|
| event_subtype_id | 3 | Core Shipment |
| event_subtype_id | 4 | Core Registration |
| event_identification_type_id | 37 | Core Shipment Inbound Tracking Number |

## Sources

### Jira Tickets
- [DSRBI-3268](https://letsgetchecked.atlassian.net/browse/DSRBI-3268) - USPS Shipping Data vs Core (main investigation)
- [DSRBI-3278](https://letsgetchecked.atlassian.net/browse/DSRBI-3278) - Validate USPS bill with Core/iLayer
- [CIA-6553](https://letsgetchecked.atlassian.net/browse/CIA-6553) - USPS fraud investigation (Mailer ID extraction)

### Confluence
- [USPS Billing vs Core Dispatch - Reference Guide](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6457360409)

### SQL Files
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/CIA-6553_usps_fraud_batch_items.sql` - Tracking number extraction with MID filter

### Ticket Folders
- [DSRBI-3268](../../work/tickets/DSRBI-3268/)
- [CIA-6553](../../work/tickets/CIA-6553/)

## Related
- [Kit Return Rate](./kit-return-rate.md) - Engagement strategy analysis
