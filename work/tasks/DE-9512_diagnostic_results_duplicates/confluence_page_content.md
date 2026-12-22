# DE-9512: Diagnostic Results Duplicate Investigation

**Status:** ⚠️ Duplicates still being created post-fix (Feb 3, 2026)

**Jira:** [DE-9512](https://letsgetchecked.atlassian.net/browse/DE-9512)
**Related:** [DE-9108](https://letsgetchecked.atlassian.net/browse/DE-9108), [DE-9546](https://letsgetchecked.atlassian.net/browse/DE-9546)
**GitHub:** [Task folder](https://github.com/chasesommer-lgc/chasesommer/tree/main/work/tasks/DE-9512_diagnostic_results_duplicates)

---

## Summary

Despite a fix deployed Feb 3, 2026 ([PR #433](https://github.com/LetsGetChecked/DiagnosticResultService/pull/433)), duplicate diagnostic results persist in iLayer.

| Period | Unique Observations with Dups | Total Duplicate Rows |
|--------|-------------------------------|----------------------|
| Pre-fix (before Feb 3) | 181 | 544 |
| Post-fix (Feb 3+) | 47 | 314 |

---

## Root Cause Analysis

Found **4 distinct duplicate patterns** in post-fix data:

### 1. Same condition repeated (31 observations)

**Source:** Duplicate rows in `event_component_text` or multiple `product_id` values in `event_component_product` for the same biomarker.

**Example - GLUCOSE** (`0dfa6ed2-60c3-4226-8488-9a1913cd97ca`):
- `event_component_text` has 3 identical rows for `event_component_id = 11604534148302497985`
- All say "Non available"

**Example - GONORRHOEA** (`1401b2ae-d10b-4616-89ce-dc8ec9c850ac`):
- `event_component_product` has 2 different `product_id` values (both `is_active = true`)
- Both map to biomarker code "0002" (GONORRHOEA)
- Creates cartesian product on join

### 2. Real range + "Non available" (12 observations)

**Source:** Same `event_component_id` has both a real range value AND "Non available" in `event_component_text`.

**Example - LDL** (`0363db16-fcea-44f8-bf49-f09a0b735a89`):
- Has both `<100` and `Non available` for type_id=6

### 3. Gender switch - Male/Female (1 observation)

**Source:** Patient changed gender, creating both Male and Female range records.

**Example** (`4fb2d98f-ac74-4860-a1db-52ac3da75b79`):
- Has both `Female` and `Male` range conditions
- **Known issue** - [~accountId:712020:ef4efe28-d302-4af1-8ab5-ec0adb655310] confirmed this is expected but needs `is_active` flag
- **Fix:** [DE-9546](https://letsgetchecked.atlassian.net/browse/DE-9546) will add `is_active` to identify latest version

### 4. Other patterns (3 observations)

Need further investigation.

---

## Sample Post-Fix Observation IDs

```
0363db16-fcea-44f8-bf49-f09a0b735a89  -- LDL with <100 + Non available
0afb35aa-33bc-4746-870f-573cab9c8eb2  -- HDL with >= 50 + Non available
0dfa6ed2-60c3-4226-8488-9a1913cd97ca  -- GLUCOSE with 3x "Non available" rows
1401b2ae-d10b-4616-89ce-dc8ec9c850ac  -- GONORRHOEA with multiple product_ids
109fcdc4-e63c-4a04-85f8-a54f24515257  -- Cholesterol ratio with <5.0 + Non available
12ad7b0b-a203-4212-a6c8-fcf016c6e7bb  -- LDL with 2x <100 rows
14ff4abd-e11c-49d8-ac8a-0ff876571d51  -- GLUCOSE with 65-139 + Non available
4fb2d98f-ac74-4860-a1db-52ac3da75b79  -- Free Androgen Index with Male/Female (gender switch)
```

---

## Biomarkers Most Affected (Post-Fix)

| Biomarker | Code | Observations | Total Rows |
|-----------|------|--------------|------------|
| Cholesterol/HDL Ratio | 0237 | 5 | 12 |
| HDL | 0050 | 5 | 12 |
| Cholesterol | 0042 | 5 | 12 |
| LDL | 0052 | 4 | 9 |
| Triglycerides | 0058 | 4 | 9 |
| Glucose | 0087 | 4 | 10 |
| Syphilis | 0004 | 2 | 32 |
| Chlamydia | 0001 | 2 | 32 |
| Gonorrhoea | 0002 | 2 | 32 |

---

## Recommendations

1. **For `event_component_text` duplicates:** Dedup logic needed — take latest or first by some ordering
2. **For `event_component_product` duplicates:** Similar dedup logic, or investigate why multiple product_ids map to same biomarker
3. **For range conflicts** (real + Non available): Prefer real range over "Non available"
4. **For gender switches:** DE-9546 will add `is_active` flag

---

## Query

See full investigation SQL on GitHub: [DE-9512_duplicate_investigation.sql](https://github.com/chasesommer-lgc/chasesommer/blob/main/work/tasks/DE-9512_diagnostic_results_duplicates/DE-9512_duplicate_investigation.sql)

---

*Last updated: 2026-12-22*
