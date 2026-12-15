# DSRBI-3294: Signify Client Data Request

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Closed |
| Priority | High (P2) |
| Created | 2026-11-12 |
| Reporter | Sam Jones |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3294 |

## Summary

Pull a list of LGC codes from all 2026 Signify programs with corresponding ParticipantId for a client-facing report.

**Deliverable**: CSV with LGC codes (format `LGC-0000-0000-0000`) and best available ParticipantId for all 2026 Signify program opt-ins.

## Key Findings / Learnings

1. **ParticipantId priority**: Query returns the best available ID in this order:
   - Order Flow Program Participant ID
   - Order Flow Participant External ID
   - Order Flow Participant ID
   - Core Patient ID

2. **iLayer Type IDs used**:
   - `event_subtype_id = 1`: Core Opt-in
   - `event_subtype_id = 4`: Core Registration
   - `event_party_role_type_id = 17`: Patient
   - `party_identification_type_id = 1`: Core Patient Id
   - `party_identification_type_id = 41`: Order Flow Participant Id
   - `party_identification_type_id = 79`: Order Flow Participant External Id
   - `party_identification_type_id = 89`: Order Flow Program Participant Id
   - `product_batch_item_identification_type_id = 2`: Barcoded Id

3. **Program filtering**: Filters for programs with "SIGNIFY" in name or reseller, with 2026 activity.

## Related SQL Files

- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DSRBI-3294_signify_lgc_codes_participants.sql` — Query extracting LGC codes and ParticipantIds

## Confluence Pages

None — straightforward ad-hoc data request.

## Outcome

Data confirmed good by Sam Jones on 2026-11-18.
