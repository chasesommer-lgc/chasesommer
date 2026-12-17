# DE-8392: Need Program Services Data in iLayer

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Created | 2026-05-27 |
| Reporter | Chase Sommer |
| Assignee | Gayah Fahnbulleh (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-8392 |

## Summary

Request to add Program Services data to iLayer for the DSRBI-3053 report. The data was consumed by an internal tool but not available in iLayer.

**Fields Needed:**
1. Allow announcement 7 day window
2. Program Descriptor
3. Health plan residual expiry date
4. PCP Results Notification strategy (V2-Only efax)

## Key Findings / Learnings

1. **Source locations discovered** (with help from Neil):
   - **Announcement Window**: Program Service DynamoDB `program` table, path `shipping_configuration.announcement_window`. Value 7 = enabled, 0 = disabled.
   - **Program Descriptor**: Core DB tables `core.dbo.program_descriptor_configuration` and `core.dbo.program_descriptors`.
   - **Health Plan Residual Expiry Date**: Program Service DynamoDB, path `details.health_plan_residual_expiry_date`.
   - **PCP Strategy V2**: Result Letter Notification Service, Mongo collection `domain_configuration`, field `pcp_strategy_id`.

2. **Kafka topics identified**:
   - `b2b-program-integration-events` for Program Service data
   - `resultletternotification-snapshots` for eFax strategy

3. **iLayer mappings after implementation**:
   - `feature_subtype_id = 22`: Announcement Window
   - `feature_subtype_id = 23`: Program Descriptor
   - `feature_subtype_id = 24`: PCP Results Notification Strategy V2
   - `agreement_date_type_id = 4`: Health Plan Residual Expiry Date
   - `source_type_id = 82, 83`: B2B Program Service EU/US

4. **Detailed field mappings**: Provided comprehensive breakdown of Kafka fields, Avro paths, and joining logic to DE team.

## Related SQL Files

None — this was a Data Engineering request.

## Confluence Pages

- [Program Services Data in iLayer - Data Warehouse](https://letsgetchecked.atlassian.net/wiki/spaces/DWH/pages/6018007045/ProgramServicesDatainiLayer)

## Related Tickets

- DSRBI-3053 (Original request that spawned this)
- DE-8815 (Follow-up for Patient Results Notification Strategy)
- DE-8880 (Fix for duplicate active features)
- DE-8885 (Fix for missing active EU data)
