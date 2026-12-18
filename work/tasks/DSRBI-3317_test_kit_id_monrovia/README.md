# DSRBI-3317: Test Kit ID Data Request - Monrovia Lab

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Priority | Medium (P3) |
| Created | 2026-12-16 |
| Reporter | Sam Jones |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3317 |

## Summary

Data pull for all kits received at the Monrovia lab (InSource Diagnostics) in 2025 and 2026 YTD. Data to be used for labor and forecast modeling.

**Deliverable**: CSV with LGC Code, Alpha Code, and Test Kit ID for ~2.2 million kits.

## Key Findings / Learnings

1. **Monrovia lab identification**: "Monrovia lab" = InSource Diagnostics (lab_id = 7 in `core_dbo_lab`). InSource Diagnostics is headquartered in Monrovia, California.

2. **Data source choice**: Used `core_dbo_registration_activity_log` with activity = "Samples received at Lab." instead of `registration_status_history` status = 14 (ReceivedAtLab) because:
   - Activity log covers Jan-Feb 2025 data that status history was missing
   - Activity log provides the actual timestamp when lab received the sample
   - Total: 2.2M kits vs 1.5M using status history alone

3. **LGC Code formatting**: `replace(concat('LGC-', to_char(barcoded_id, 'FM0000-0000-0000')), ' ', '')`
   - FM prefix removes leading spaces in format mask
   - replace() handles any remaining whitespace

4. **Core tables used**:
   - `sqlrds_us.core_dbo_registration` — links batch_item to lab
   - `sqlrds_us.core_dbo_registration_activity_log` — "Samples received at Lab." event
   - `sqlrds_us.core_dbo_batch_item` — alpha_code and barcoded_id
   - `sqlrds_us.core_dbo_lab` — lab_id = 7 is InSource (Monrovia)

## Related SQL Files

- `DSRBI-3317_test_kit_id_monrovia.sql` — Production query for data export
- Also saved to `ds-ilayer-queries/dbeaver/` for DBeaver execution

## Data Export

| File | Location | Rows |
|------|----------|------|
| DSRBI-3317_test_kit_id_monrovia.csv | ~/Downloads/ | ~2.2M |

**Columns**:
- LGC Code — Formatted barcode (LGC-XXXX-XXXX-XXXX)
- Alpha Code — 6-character alphanumeric code
- Test Kit ID — Numeric barcode identifier (barcoded_id)
- Date Received At Lab — Timestamp when sample was received

## Confluence Pages

None — straightforward ad-hoc data request.

## Outcome

Pending — query ready, awaiting export completion.
