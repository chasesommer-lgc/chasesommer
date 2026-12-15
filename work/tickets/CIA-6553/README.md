# CIA-6553: USPS Fraud - Report of BatchItems with Inbound Tracking Numbers

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-11-18 |
| Parent | CIA-6460 |
| Reporter | Nathan Brinkley |
| Jira | https://letsgetchecked.atlassian.net/browse/CIA-6553 |

## Summary

Generate an exhaustive list of Inbound Tracking Numbers and Barcodes containing a specific USPS Mailer ID ("903511286") for a fraud investigation. The Mailer ID is extracted from positions 6-14 of the inbound tracking number.

**Key Requirements:**
- Date range: May 1, 2025 to November 18, 2026
- Exclude registrations already in "Results Available" status (tracking already used)
- Output: tracking numbers + barcodes for USPS investigation

## Key Findings / Learnings

1. **Mailer ID extraction**: The Mailer ID is always digits 6-14 of an inbound tracking number (1-based indexing). Example: in `92022903511286XXXXXXXX`, the MID is `903511286`.

2. **iLayer Type IDs used**:
   - `event_subtype_id = 3`: Core Shipment
   - `event_subtype_id = 4`: Core Registration
   - `event_component_type_id = 3`: Core Batch Item
   - `event_component_type_id = 16`: Core Shipment Item
   - `event_identification_type_id = 37`: Core Shipment Inbound Tracking Number
   - `product_batch_item_identification_type_id = 2`: Barcoded Id
   - `event_status_type_id = 60, 130`: Results Available (US, EU)

3. **Duplicate diagnosis**: Created a separate diagnostic query to understand join multiplication at each step.

## Related SQL Files

- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/CIA-6553_usps_fraud_batch_items.sql` — Main query extracting tracking numbers with specific MID
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/CIA-6553_diagnose_duplicates.sql` — Diagnostic query to find multiplication factors at each join

## Confluence Pages

None — ad-hoc data request completed quickly.

## Outcome

Data shared with USPS on 2026-11-19. Ticket confirmed complete by Nathan Brinkley.
