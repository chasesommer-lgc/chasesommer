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

---

## Stakeholder Summary (Plain English)

### What This Data Contains
A list of every test kit that was physically received at the Monrovia lab (InSource Diagnostics) from January 1, 2025 through December 18, 2026.

### Key Numbers

| Metric | Value |
|--------|-------|
| **Total Rows** | 2,186,149 |
| **Unique Test Kits** | 2,176,937 |
| **Date Range** | Jan 1, 2025 → Dec 18, 2026 |

**By Year:**
| Year | Kits Received | Avg Per Month |
|------|---------------|---------------|
| 2025 | 948,481 | ~79,000 |
| 2026 | 1,237,668 | ~103,000 |

### Why More Rows Than Unique Kits?
About 9,200 kits (~0.4%) appear multiple times because they were received at the lab more than once (re-tests, samples needing re-processing). This is normal lab operations.

### Column Descriptions

| Column | Description | Example |
|--------|-------------|---------|
| LGC Code | Barcode printed on kit label | LGC-1418-4487-1246 |
| Alpha Code | 6-character code on kit | DQNNKG |
| Test Kit ID | Numeric barcode value | 141844871246 |
| Date Received At Lab | When sample arrived at Monrovia | 2026-12-18 20:14:08 |

### Data Quality Notes
- ✅ No NULL values in any field
- ✅ All LGC Codes properly formatted (LGC-XXXX-XXXX-XXXX)
- ✅ Date range covers full 2025 and 2026 YTD as requested
- ✅ Only includes kits that actually reached the lab (excludes cancelled, never-returned, etc.)

---

## Ticket Audit

### Requirements Check

| Requirement | Status | Notes |
|-------------|--------|-------|
| LGC Code | ✅ | Formatted as LGC-XXXX-XXXX-XXXX |
| Alpha Code | ✅ | 6-character alphanumeric |
| Test Kit ID | ✅ | Numeric barcoded_id |
| Monrovia lab only | ✅ | lab_id = 7 (InSource Diagnostics) |
| 2025 data | ✅ | Jan 1 - Dec 31, 2025 (948K kits) |
| 2026 YTD | ✅ | Jan 1 - Dec 18, 2026 (1.2M kits) |

### Ticket Did NOT Request (but we added)
- **Date Received At Lab** — Added for context since labor/forecast modeling likely needs timing

---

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

Pending — query ready, awaiting export completion and stakeholder confirmation.
