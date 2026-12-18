# DE-9245: Query Version 2 Deep Audit

**Author:** Chase Sommer (via Kiro)  
**Date:** 2026-12-17  
**Query Version:** Version 2 (posted by DE in second Jira comment)  
**Status:** 🟡 ISSUES FOUND — FIXABLE

---

## Executive Summary

This audit reviews the second version of the DE-9245 query that joins B2B Program Service data with Core program configuration. The query is **largely correct** but has one **critical bug** causing duplicate rows.

### Verdict

| Category | Assessment |
|----------|------------|
| Type IDs | ✅ All verified correct |
| Join Logic | ✅ Correctly maps B2B region to Core source |
| Field Coverage | ✅ All required fields present |
| Data Quality | 🟡 Duplicate rows from dispatch_code join |
| Test Data | ⚠️ 3 of 4 test programs don't exist in PROD |

---

## Critical Bug: Duplicate Rows

### Problem

The B2B CTE produces **11,919 rows for 10,524 distinct programs** due to the LEFT JOIN to `agreement_product` and `product_identification` for `dispatch_code_id`. When a program has multiple products/dispatch codes, the CTE returns multiple rows.

### Evidence

```
B2B CTE rows:        11,919
Distinct programs:   10,524
Duplicates:          ~1,395 (13% inflation)
```

### Impact

The duplicate rows carry through to the final query output:
- **Final output rows:** 11,920
- **Expected rows:** 10,524
- **Excess rows:** 1,396

### Recommended Fix

Add aggregation to the B2B CTE to prevent duplicates. Use `LISTAGG()` or pick one dispatch code:

```sql
-- Option A: Aggregate dispatch codes into comma-separated list
, LISTAGG(DISTINCT pr.product_identification_number, ',') 
    WITHIN GROUP (ORDER BY pr.product_identification_number) AS dispatch_code_ids

-- Option B: Pick first/max dispatch code
, MAX(pr.product_identification_number) AS dispatch_code_id
```

Or add `GROUP BY` to the CTE if only one value is expected.

---

## Type ID Validation

All type IDs used in the query are **verified correct** against current PROD reference data:

| Type ID | Description | Used In |
|---------|-------------|---------|
| **agreement_identification_type_id** | | |
| 1 | Payer Program Id | Main query WHERE |
| 2 | Payer Program External Id | B2B CTE, Join condition |
| **source_type_id** | | |
| 2 | Core EU | Main query WHERE |
| 5 | Core US | Main query WHERE |
| 82 | Kafka Program Service US | B2B CTE WHERE |
| 83 | Kafka Program Service EU | B2B CTE WHERE |
| **feature_subtype_id** | | |
| 17 | Requires Opt-In | Main query INNER JOIN |
| 22 | Announcement Window | B2B CTE LEFT JOIN |
| 23 | Program Descriptor | Main query LEFT JOIN |
| 24 | PCP Result Notification Strategy V2 | Main query LEFT JOIN |
| 29 | Patient Result Notification Strategy V2 | Main query LEFT JOIN |
| 35 | Geographic Target Audience | B2B CTE INNER JOIN |
| 56 | Outbound Client Logo Path | B2B CTE LEFT JOIN |
| **agreement_date_type_id** | | |
| 4 | Health Plan Residual Expiry Date | B2B CTE LEFT JOIN |
| **product_identification_type_id** | | |
| 3 | Dispatch Code Id | B2B CTE LEFT JOIN |

---

## Field Coverage Analysis

Based on query output validation:

| Field | Coverage | Notes |
|-------|----------|-------|
| target_audience | 100% | All rows have value (from B2B) |
| requires_opt_in | 100% | All rows have value (from Core) |
| announcement_window | 55% | 6,558 of 11,920 rows |
| program_descriptor | 13% | 1,552 of 11,920 rows |
| pcp_strategy_id | 5% | 545 of 11,920 rows |
| patient_strategy_id | 0.2% | 28 of 11,920 rows |
| health_plan_residual_expiry_date | 22% | 2,566 of 11,920 rows |
| requires_outbound_logo | 51% | 6,035 rows = 'TRUE' |
| outbound_client_logo_path | 51% | 6,035 of 11,920 rows |
| dispatch_code_id | 69% | 8,184 of 11,920 rows |

### Field Source Mapping

| Field | Source | Feature/Date Type |
|-------|--------|-------------------|
| target_audience | B2B (82/83) | feature_subtype_id = 35 |
| requires_opt_in | Core (2/5) | feature_subtype_id = 17 |
| announcement_window | B2B (82/83) | feature_subtype_id = 22 |
| program_descriptor | Core (2/5) | feature_subtype_id = 23 |
| pcp_strategy_id | Core (2/5) | feature_subtype_id = 24 |
| patient_strategy_id | Core (2/5) | feature_subtype_id = 29 |
| health_plan_residual_expiry_date | B2B (82/83) | agreement_date_type_id = 4 |
| requires_outbound_logo | B2B (82/83) | Derived from feature 56 |
| outbound_client_logo_path | B2B (82/83) | feature_subtype_id = 56 |
| dispatch_code_id | B2B (82/83) | product_identification_type_id = 3 |

---

## Improvement from Version 1

The key change from Version 1 to Version 2:

**dispatch_code_id moved from main query to B2B CTE**

This is **correct** because dispatch codes only exist in B2B source (82/83), NOT in Core source (2/5):

| Source | Programs with Dispatch Code |
|--------|---------------------------|
| Core (2/5) | 0 |
| B2B (82/83) | 6,788 |

---

## Join Logic Analysis

### Cross-Source Join Pattern

The query correctly implements the cross-source join:

1. **B2B CTE** extracts programs from B2B source (82/83) with `target_audience` from feature 35
2. **Main query** starts from Core source (2/5) using `agreement_identification_type_id = 1` (Payer Program Id)
3. **Join** matches on `program_external_id` AND maps `target_audience` to Core source:
   - `target_audience = 'US'` → Core US (source_type_id = 5)
   - `target_audience = 'EU'` → Core EU (source_type_id = 2)

### Region Alignment

Verified that all programs exist in the correct Core source based on B2B target_audience:

| B2B Region | Core Source | Programs |
|------------|-------------|----------|
| US | Core US (5) | 10,520 |
| EU | Core EU (2) | 4 |

Note: Programs also exist in the "opposite" Core source (Core US/EU are mirrors), but the join correctly selects the matching one.

---

## Data Scope

### Programs Included

- **In query results:** 10,524 unique programs
- **Total in Core:** 10,715 programs
- **Total in B2B:** 10,524 programs

### Programs Excluded

- **191 programs** exist in Core but NOT in B2B
- These are excluded because query requires B2B data for `target_audience`
- This may be expected behavior (ask DE to confirm)

---

## Test Data Issues

The query includes a WHERE clause filtering to 4 specific programs:

```sql
AND agi2.agreement_identification_number IN (
    'B18F1C43-4FBA-4074-B667-52C029B6648D',
    '8F9030BB-35D7-4145-AF77-37EF1247E38B',
    '3A7294E2-1164-43E8-AEBD-859CB84A711F',
    '9F0FD556-40B4-4EBF-A2ED-A3002C1AEEC2'
)
```

**Only 1 of these 4 programs exists in PROD** (`B18F1C43...`). The other 3 may be STG-only test data.

---

## Minor Issues

### 1. Missing `is_active` Filter on B2B agi1

The B2B CTE doesn't filter `agi1.is_active = TRUE`. While all current records happen to be active, this should be added for safety:

```sql
WHERE agi1.agreement_identification_type_id = 2
  AND agi1.source_type_id IN (82, 83)
  AND agi1.is_active = TRUE  -- Add this
```

### 2. Inconsistent `is_active` Placement

In the main query, the `requires_opt_in` join has `agf1.is_active = TRUE` but references `agi1.is_active`:

```sql
-- Current (from Version 1 comment, appears to be a typo):
INNER JOIN ilayer.agreement_feature agf1 ON agf1.agreement_id = agi1.agreement_id AND agi1.is_active = TRUE

-- Should be:
INNER JOIN ilayer.agreement_feature agf1 ON agf1.agreement_id = agi1.agreement_id AND agf1.is_active = TRUE
```

The Version 2 query posted in the Jira has the correct `agf1.is_active = TRUE`.

### 3. `requires_outbound_logo` Returns String

The field returns `'TRUE'` or `'FALSE'` as strings, not booleans. Consider:

```sql
CASE 
    WHEN agf2.agreement_feature_text_value IS NOT NULL THEN TRUE 
    ELSE FALSE 
END AS requires_outbound_logo
```

---

## Recommendations

### Must Fix

1. **Add aggregation to B2B CTE** to prevent duplicate rows from dispatch_code joins
   - Either use `GROUP BY` with `MAX()` for dispatch_code_id
   - Or use `LISTAGG()` if multiple values should be preserved

### Should Fix

2. **Add `is_active = TRUE` filter** on B2B CTE's `agi1` table
3. **Change `requires_outbound_logo`** to return boolean instead of string

### Consider

4. **Document exclusion** of 191 Core-only programs (no B2B match)
5. **Update test programs** in WHERE clause to include programs that exist in PROD

---

## Corrected Query (Fully Tested — No Duplicates)

**Validation Results:**
| Version | Total Rows | Unique Programs | Status |
|---------|------------|-----------------|--------|
| Melissa's V2 (original) | 11,920 | 10,524 | ❌ 1,396 duplicates |
| Chase's Fix (GROUP BY in both CTEs) | 10,524 | 10,524 | ✅ No duplicates |

**Root cause of duplicates:**
1. B2B CTE: Multiple `agreement_product` rows per program
2. Main query: Multiple `program_descriptor` rows (feature 23) for some programs

```sql
-- =============================================================================
-- DE-9245: B2B Program Config Query - FULLY CORRECTED VERSION
-- =============================================================================
-- Changes from Melissa's Version 2:
--   1. Added GROUP BY to B2B CTE to prevent duplicates from dispatch_code joins
--   2. Added is_active = TRUE filter on B2B CTE's agi1 table  
--   3. Changed requires_outbound_logo to return BOOLEAN instead of string
--   4. Added GROUP BY to main query for program_descriptor, pcp_strategy, patient_strategy
--      (some programs have multiple values for these features)
-- =============================================================================

WITH b2b_program_service_data_points AS (
    SELECT 
        agi1.agreement_id,
        agf1.agreement_feature_text_value AS target_audience,
        UPPER(agi1.agreement_identification_number) AS program_external_id,
        agi1.agreement_identification_started_at AS created_at,
        MAX(agd.agreement_date_value) AS health_plan_residual_expiry_date,
        CASE 
            WHEN MAX(agf2.agreement_feature_text_value) IS NOT NULL THEN TRUE 
            ELSE FALSE 
        END AS requires_outbound_logo,
        MAX(agf2.agreement_feature_text_value) AS outbound_client_logo_path,
        MAX(agf3.agreement_feature_quantity) AS announcement_window,
        MAX(pr.product_identification_number) AS dispatch_code_id
    FROM ilayer.agreement_identification agi1
    INNER JOIN ilayer.agreement_feature agf1 
        ON agf1.agreement_id = agi1.agreement_id 
        AND agf1.is_active = TRUE 
    INNER JOIN ilayer.feature f1 
        ON f1.feature_id = agf1.feature_id 
        AND f1.feature_subtype_id = 35 -- Geographic Target Audience
    LEFT JOIN ilayer.agreement_date agd 
        ON agd.agreement_id = agi1.agreement_id 
        AND agd.agreement_date_type_id = 4 
        AND agd.is_active = TRUE -- Health Plan Residual Expiry Date
    LEFT JOIN (
        ilayer.agreement_feature agf2 
        INNER JOIN ilayer.feature f2 
            ON f2.feature_id = agf2.feature_id 
            AND f2.feature_subtype_id = 56 -- Outbound Client Logo Path
    ) ON agf2.agreement_id = agi1.agreement_id 
      AND agf2.is_active = TRUE
    LEFT JOIN (
        ilayer.agreement_feature agf3 
        INNER JOIN ilayer.feature f3
            ON f3.feature_id = agf3.feature_id 
            AND f3.feature_subtype_id = 22 -- Announcement Window
    ) ON agf3.agreement_id = agi1.agreement_id 
      AND agf3.is_active = TRUE
    LEFT JOIN ( 
        ilayer.agreement_product agp 
        INNER JOIN ilayer.product_identification pr
            ON pr.product_id = agp.product_id
            AND pr.product_identification_type_id = 3 -- Dispatch Code Id
    ) ON agp.agreement_id = agi1.agreement_id
      AND agp.is_active = TRUE 
    WHERE agi1.agreement_identification_type_id = 2 -- Payer Program External Id
      AND agi1.source_type_id IN (82, 83) -- B2B Program Service EU/US
      AND agi1.is_active = TRUE  -- Added safety filter
    GROUP BY 
        agi1.agreement_id,
        agf1.agreement_feature_text_value,
        UPPER(agi1.agreement_identification_number),
        agi1.agreement_identification_started_at
)

SELECT 
    agi1.agreement_id,
    b.target_audience,
    agi1.source_type_id,
    agi1.agreement_identification_number AS program_id,
    agi2.agreement_identification_number AS program_external_id,
    MAX(p.program_name) AS program_name,
    agi1.agreement_identification_started_at AS created_at,
    BOOL_OR(COALESCE(agf1.agreement_feature_indicator, FALSE)) AS requires_opt_in,
    MAX(b.announcement_window) AS announcement_window,
    MAX(agf2.agreement_feature_text_value) AS program_descriptor,
    MAX(agf3.agreement_feature_text_value) AS pcp_strategy_id,
    MAX(agf4.agreement_feature_text_value) AS patient_strategy_id,
    MAX(b.health_plan_residual_expiry_date) AS health_plan_residual_expiry_date,
    BOOL_OR(b.requires_outbound_logo) AS requires_outbound_logo,
    MAX(b.outbound_client_logo_path) AS outbound_client_logo_path,
    MAX(b.dispatch_code_id) AS dispatch_code_id
FROM ilayer.agreement_identification agi1
INNER JOIN ilayer.agreement_identification agi2 
    ON agi2.agreement_id = agi1.agreement_id 
    AND agi2.agreement_identification_type_id = 2 -- Payer Program External Id
INNER JOIN ilayer.program p 
    ON p.agreement_id = agi1.agreement_id 
    AND p.is_active = TRUE 
INNER JOIN b2b_program_service_data_points AS b 
    ON b.program_external_id = UPPER(agi2.agreement_identification_number)
    AND agi2.source_type_id = CASE 
        WHEN b.target_audience = 'US' THEN 5
        WHEN b.target_audience = 'EU' THEN 2
    END
INNER JOIN ilayer.agreement_feature agf1 ON agf1.agreement_id = agi1.agreement_id AND agf1.is_active = TRUE
INNER JOIN ilayer.feature f1 ON f1.feature_id = agf1.feature_id AND f1.feature_subtype_id = 17 -- Requires Opt-In 
LEFT JOIN (
    ilayer.agreement_feature agf2 
    INNER JOIN ilayer.feature f2
        ON f2.feature_id = agf2.feature_id 
        AND f2.feature_subtype_id = 23 -- Program Descriptor
) ON agf2.agreement_id = agi1.agreement_id 
  AND agf2.is_active = TRUE
LEFT JOIN (
    ilayer.agreement_feature agf3 
    INNER JOIN ilayer.feature f3
        ON f3.feature_id = agf3.feature_id 
        AND f3.feature_subtype_id = 24 -- PCP Result Notification Strategy V2
) ON agf3.agreement_id = agi1.agreement_id 
  AND agf3.is_active = TRUE
LEFT JOIN (
    ilayer.agreement_feature agf4 
    INNER JOIN ilayer.feature f4
        ON f4.feature_id = agf4.feature_id 
        AND f4.feature_subtype_id = 29 -- Patient Result Notification Strategy V2
) ON agf4.agreement_id = agi1.agreement_id 
  AND agf4.is_active = TRUE    
WHERE agi1.agreement_identification_type_id = 1 -- Payer Program Id 
  AND agi1.source_type_id IN (5, 2) -- Core US/EU
GROUP BY
    agi1.agreement_id,
    b.target_audience,
    agi1.source_type_id,
    agi1.agreement_identification_number,
    agi2.agreement_identification_number,
    agi1.agreement_identification_started_at
;
```

---

## Melissa's Original Query (Version 2) — For Reference

```sql
WITH b2b_program_service_data_points AS (

    SELECT 

        agf1.agreement_feature_text_value AS target_audience,

        agi1.agreement_identification_number,

        agi1.agreement_id,

        UPPER(agi1.agreement_identification_number) AS program_external_id,

        agi1.agreement_identification_started_at AS created_at,

        agd.agreement_date_value AS health_plan_residual_expiry_date,

        CASE 

            WHEN agf2.agreement_feature_text_value IS NOT NULL THEN 'TRUE' 

            ELSE 'FALSE' 

        END AS requires_outbound_logo,

        agf2.agreement_feature_text_value AS outbound_client_logo_path,

        agf3.agreement_feature_quantity AS announcement_window,

        pr.product_identification_number AS dispatch_code_id

    FROM ilayer.agreement_identification agi1

    INNER JOIN ilayer.agreement_feature agf1 

        ON agf1.agreement_id = agi1.agreement_id 

        AND agf1.is_active = TRUE 

    INNER JOIN ilayer.feature f1 

        ON f1.feature_id = agf1.feature_id 

        AND f1.feature_subtype_id = 35 -- Geographic Target Audience

    LEFT JOIN ilayer.agreement_date agd 

        ON agd.agreement_id = agi1.agreement_id 

        AND agd.agreement_date_type_id = 4 

        AND agd.is_active = TRUE -- Health Plan Residual Expiry Date

    LEFT JOIN (

        ilayer.agreement_feature agf2 

        INNER JOIN ilayer.feature f2 

            ON f2.feature_id = agf2.feature_id 

            AND f2.feature_subtype_id = 56 -- Outbound Client Logo Path

    ) ON agf2.agreement_id = agi1.agreement_id 

      AND agf2.is_active = TRUE

    LEFT JOIN (

        ilayer.agreement_feature agf3 

        INNER JOIN ilayer.feature f3

            ON f3.feature_id = agf3.feature_id 

            AND f3.feature_subtype_id = 22 -- Announcement Window

    ) ON agf3.agreement_id = agi1.agreement_id 

      AND agf3.is_active = TRUE

    LEFT JOIN ( 

	    ilayer.agreement_product agp 

	    INNER JOIN ilayer.product_identification pr

	    	ON pr.product_id = agp.product_id

	        AND pr.product_identification_type_id = 3 --Dispatch Code Id

	) ON agp.agreement_id = agi1.agreement_id

	  AND agp.is_active = TRUE 

    WHERE agi1.agreement_identification_type_id = 2 -- Payer Program External Id

      AND agi1.source_type_id IN (82, 83) -- B2B Program Service EU/US

)

SELECT agi1.agreement_id,

    b.target_audience,

    agi1.source_type_id,

    agi1.agreement_identification_number AS program_id,

    agi2.agreement_identification_number AS program_external_id,

    p.program_name,

    agi1.agreement_identification_started_at AS created_at,

    COALESCE(agf1.agreement_feature_indicator, FALSE) AS requires_opt_in,

    b.announcement_window,

    agf2.agreement_feature_text_value AS program_descriptor,

    agf3.agreement_feature_text_value AS pcp_strategy_id,

    agf4.agreement_feature_text_value AS patient_strategy_id,

    b.health_plan_residual_expiry_date,

    b.requires_outbound_logo,

    b.outbound_client_logo_path,

    b.dispatch_code_id

FROM ilayer.agreement_identification agi1

INNER JOIN ilayer.agreement_identification agi2 

    ON agi2.agreement_id = agi1.agreement_id 

    AND agi2.agreement_identification_type_id = 2 -- Payer Program External Id

INNER JOIN ilayer.program p 

    ON p.agreement_id = agi1.agreement_id 

    AND p.is_active = TRUE 

INNER JOIN b2b_program_service_data_points AS b 

    ON b.program_external_id = UPPER(agi2.agreement_identification_number)

    AND agi2.source_type_id = CASE 

        WHEN b.target_audience = 'US' THEN 5

        WHEN b.target_audience = 'EU' THEN 2

    END

INNER JOIN ilayer.agreement_feature agf1 ON agf1.agreement_id = agi1.agreement_id AND agf1.is_active = TRUE

INNER JOIN ilayer.feature f1 ON f1.feature_id = agf1.feature_id AND f1.feature_subtype_id = 17 --Requires Opt-In 

LEFT JOIN (

          ilayer.agreement_feature agf2 

          INNER JOIN ilayer.feature f2

          ON f2.feature_id = agf2.feature_id 

          AND f2.feature_subtype_id = 23 -- Program Descriptor

  ) ON agf2.agreement_id = agi1.agreement_id 

    AND agf2.is_active = TRUE

LEFT JOIN (

        ilayer.agreement_feature agf3 

        INNER JOIN ilayer.feature f3

            ON f3.feature_id = agf3.feature_id 

            AND f3.feature_subtype_id = 24 -- PCP Result Notification Strategy V2 - Only eFax

    ) ON agf3.agreement_id = agi1.agreement_id 

      AND agf3.is_active = TRUE

LEFT JOIN (

        ilayer.agreement_feature agf4 

        INNER JOIN ilayer.feature f4

            ON f4.feature_id = agf4.feature_id 

            AND f4.feature_subtype_id = 29 -- Patient Result Notification Strategy V2 - Only eFax

    ) ON agf4.agreement_id = agi1.agreement_id 

      AND agf4.is_active = TRUE    

WHERE agi1.agreement_identification_type_id = 1 --Payer Program Id 

  AND agi1.source_type_id IN (5, 2) -- Core US/EU

AND agi2.agreement_identification_number IN ('B18F1C43-4FBA-4074-B667-52C029B6648D', '8F9030BB-35D7-4145-AF77-37EF1247E38B', '3A7294E2-1164-43E8-AEBD-859CB84A711F', '9F0FD556-40B4-4EBF-A2ED-A3002C1AEEC2')
```

---

## References

- **Jira:** [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245)
- **Previous Audit:** `DE-9245_comprehensive_audit_for_data_engineering.md`
- **Original Query:** `DE-9245_program_config_cross_source.sql`
- **Reference Data:**
  - `knowledge-base/reference_data/feature_subtype.md`
  - `knowledge-base/reference_data/source_type.md`
  - `knowledge-base/reference_data/agreement_identification_type.md`
