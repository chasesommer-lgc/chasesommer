# CIA-6614: Known Bugs / Blockers

**Last Verified:** 2026-12-23  
**Status:** All 3 blockers still present — NOT READY FOR MIGRATION

---

## Bug 1: `date_opted_in` is 100% NULL in Data Mart

**Severity:** Critical  
**Affects:** Any dashboard filtering by opt-in date

**Problem:**
- Source (`dal.mv_commercial_bp_payer_program`): 99.71% null, **54,211 non-null values** with dates from 2019-11-01 to 2026-12-23
- Target (`data_mart.commercial.commercial_bp_payer_program`): **100% null**

**Impact:**
- Dashboards filtering on opt-in date will return no results
- Opt-in date reporting completely broken

**Expected Fix:**
Data mart ETL needs to populate `date_opted_in` from the source field.

---

## Bug 2: `member_letter_underlivery_qty` Typo + Data Mismatch

**Severity:** High  
**Affects:** Letter tracking metrics

**Problem:**
- Source column: `member_letter_undelivered_qty` (correct spelling)
- Target column: `member_letter_underlivery_qty` (typo: "underlivery")
- **Data is also wrong**: Target has all 0s where source has actual values

**Sample Mismatch:**
| opt_in_item_id | mcbpp (source) | cbpp (target) |
|----------------|----------------|---------------|
| 969100 | 1 | 0 |
| 5048843 | 1 | 0 |
| 3760631 | 1 | 0 |

**Impact:**
- Letter undelivered counts will be wrong (always 0)
- Member letter tracking metrics broken

**Expected Fix:**
1. Rename column to `member_letter_undelivered_qty`
2. Fix ETL to populate actual values from source

---

## Bug 3: Three Critical Columns Missing from Data Mart

**Severity:** Critical  
**Affects:** Reseller reporting, opt-in tracking, replacement tracking

**Missing Columns (100% populated in source):**

| Column | Rows in Source | Business Use |
|--------|----------------|--------------|
| `dispatch_or_ingestion_reseller_id` | 18,866,292 (100%) | Reseller identification for reporting |
| `opt_in_code` | 18,866,292 (100%) | Opt-in tracking |
| `replaced` | 18,866,292 (100%) | Replacement order tracking |

**Impact:**
- Any view/dashboard using these columns will break or return nulls
- Reseller-based filtering impossible
- Replacement tracking broken

**Expected Fix:**
Add these columns to data mart schema and ETL.

---

## Row Count Discrepancy

**Not a blocker, but worth investigating.**

| Table | Row Count | Delta |
|-------|-----------|-------|
| mcbpp (source) | 18,866,292 | — |
| cbpp (target) | 18,883,299 | +17,007 |

Target has ~17k more rows. Could be:
- SCD (slowly changing dimension) creating multiple versions
- Timing differences in ETL refresh
- Different inclusion criteria

---

## Ticket References (when ready to file)

| Bug | Suggested Title | Suggested Project |
|-----|-----------------|-------------------|
| Bug 1 | Data Mart: date_opted_in is NULL in commercial_bp_payer_program | DE |
| Bug 2 | Data Mart: member_letter_underlivery_qty typo and data mismatch | DE |
| Bug 3 | Data Mart: Missing critical columns in commercial_bp_payer_program | DE |

All bugs should reference:
- Parent: CIA-6604
- Initiative: CROS-484
- Audit: CIA-6614
