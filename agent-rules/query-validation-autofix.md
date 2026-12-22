---
inclusion: auto
name: Query Validation Auto-Fix
description: Automatic correction rules for common SQL errors. Applied after validation detects issues in iLayer queries.
---

# Query Validation Auto-Fix Rules

When validation detects an error with a known deterministic fix, apply it automatically and re-validate.

## Auto-Fix Table

### Column Name Corrections

| If query uses | Replace with | Confidence |
|---------------|--------------|------------|
| `event.event_key` | `event.host_event_number` | 100% |
| `event.event_date` | Remove (use `event_date.event_date_value` via join) | 100% |
| `event.program_id` | Remove (use `event_agreement → program` join) | 100% |
| `event.event_status_id` | Remove (use `event_status` table join) | 100% |
| `event_component.event_component_key` | `event_component.event_component_host_number` | 100% |
| `event_component.event_date` | Remove (use date table join) | 100% |
| `event_date.event_date` | `event_date.event_date_value` | 100% |
| `event_status.event_date` | `event_status.event_status_started_at` | 100% |
| `event_related.event_id_related` | `event_related.event_related_id` | 100% |
| `party_identification.party_identification_value` | `party_identification.party_identification_number` | 100% |
| `product_batch_item_identification.*_value` | `product_batch_item_identification.*_number` | 100% |
| `event_component_metric.event_metric_label` | `event_component_metric.event_component_metric_text_value` | 100% |
| `program.program_key` | Remove (does not exist) | 100% |
| Any `fact_table.*_description` | Remove (join to `*_type` table instead) | 100% |

### Pattern Corrections

| If query uses | Replace with | Confidence |
|---------------|--------------|------------|
| `LIKE 'pattern'` on text columns | `ILIKE 'pattern'` | 100% |
| `UPPER(col) LIKE 'PATTERN'` | `col ILIKE 'pattern'` | 100% |
| `WHERE fact.*_description = 'X'` | `JOIN *_type t ... WHERE t.*_description = 'X'` | 100% |
| Missing `is_active = TRUE` on required tables | Add filter | 100% |

### Tables Requiring is_active Filter

Auto-add `AND table_alias.is_active = TRUE` when joining these tables without the filter:

- `event_agreement`
- `event_party`
- `event_date`
- `event_status` (except for status history queries)
- `event_related`
- `event_component_related`
- `event_identification`
- `event_text`
- `event_class`
- `event_component_class`
- `event_component_product`
- `party_identification`
- `program`
- `product_description`
- `organization`
- `agreement_identification`
- `party_agreement`
- `contact_event_class`
- `contact_event_metric`

### Tables That Do NOT Have is_active

Do NOT add `is_active` filter to these (it doesn't exist):

- `event`
- `event_component`
- `agreement`
- `product`
- `product_batch_item`
- `product_batch_item_identification`
- `event_component_product_batch_item`
- `event_component_contact_event`
- `contact_event`
- `contact_event_date`
- `contact_event_text`
- `contact_event_party`
- `contact_event_class_value`
- All type/lookup tables (`*_type`, `*_subtype`)

---

## Auto-Fix Workflow

```
1. Run validation checklist
2. For each error:
   a. Look up in auto-fix table
   b. If 100% confidence fix exists → apply it
   c. If no auto-fix → collect for manual review
3. If any fixes applied → re-run validation
4. Repeat until:
   - All errors fixed, OR
   - Only manual-review errors remain, OR
   - Max 3 iterations reached
5. Report final status with any remaining issues
```

---

## Fix Application Rules

1. **Apply fixes in order** — column names first, then patterns, then filters
2. **Preserve formatting** — maintain query structure and indentation
3. **Add comments** — when a fix is non-obvious, add inline comment explaining it
4. **Track changes** — report what was auto-fixed so user is aware

### Fix Report Format

```
🔧 AUTO-FIXES APPLIED:

1. Line 15: event.event_key → event.host_event_number
2. Line 23: Added is_active = TRUE to event_agreement join
3. Line 45: LIKE → ILIKE for case-insensitive match

⚠️ MANUAL REVIEW NEEDED:

1. Line 67: Correlated subquery — needs restructure to CTE + LEFT JOIN
2. Line 89: event_subtype_id = 99 — value not found in reference data, verify correct ID

Re-validating after auto-fixes...
```

---

## Escaping Auto-Fix

If auto-fix produces incorrect results:

1. User can override with `-- NO-AUTOFIX` comment on the line
2. User can specify intended behavior in requirements
3. Auto-fix will not modify code inside `-- BEGIN CUSTOM` / `-- END CUSTOM` blocks
