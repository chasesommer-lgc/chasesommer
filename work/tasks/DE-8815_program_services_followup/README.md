# DE-8815: Follow Up: Program Services Data in iLayer

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-08-12 |
| Reporter | Chase Sommer |
| Assignee | Gayah Fahnbulleh (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-8815 |

## Summary

Follow-up to DE-8392 requesting one additional field: Patient Results Notification Strategy V2 - Only eFax (similar to the PCP strategy already added).

## Key Findings / Learnings

1. **New feature_subtype_id**: `feature_subtype_id = 29` represents Patient Result Notification Strategy V2.

2. **Query pattern** (same as PCP but different subtype):
   ```sql
   SELECT
       af.agreement_id_hash,
       af.feature_id_hash,
       f.feature_subtype_id,
       f.feature_description,
       af.agreement_feature_text_value AS patient_result_notification_strategy,
       af.source_type_id,
       af.is_active
   FROM ilayer.agreement_feature af
   JOIN ilayer.feature f ON f.feature_id = af.feature_id
   WHERE f.feature_subtype_id = 29
     AND af.source_type_id IN (54, 55);
   ```

3. **QA completed**: Gayah completed QA on both Feature and Agreement Feature mappings with no mismatches.

## Related SQL Files

None — this was a Data Engineering request.

## Confluence Pages

None specific — references DE-8392 documentation.

## Related Tickets

- DE-8392 (Original Program Services request)
