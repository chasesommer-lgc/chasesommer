# CIA-6614: Schema Audit - mcbpp to cbpp Migration

**Report Generated:** 2026-12-16  
**Author:** Chase Sommer (via QueryAId)  
**Jira:** https://letsgetchecked.atlassian.net/browse/CIA-6614

---

## Executive Summary

| Metric | Value |
|--------|-------|
| Source columns (mcbpp) | 191 |
| Target columns (cbpp) | 178 |
| Common columns | 170 (89.0%) |
| Missing in target | 21 |
| New in target | 8 |
| Type mismatches | 3 |
| **Overall Readiness** | **89.0%** |

### Critical Blockers Found
1. **`date_opted_in` is completely NULL** in target table (100% null rate vs 0.3% null in source)
2. **`member_letter_underlivery_qty`** (target) doesn't match `member_letter_undelivered_qty` (source) - data mismatch confirmed
3. **21 columns missing** in target, several with significant data (see details below)
4. **Row count discrepancy**: 18,850,504 (mcbpp) vs 18,865,011 (cbpp) — ~14,500 extra rows in target

---

## Linked Tickets

| Key | Title | Status | Relevance |
|-----|-------|--------|-----------|
| **CIA-6614** | Dependency & Impact Mapping - Dashboards | In Progress | Current ticket - identify all dashboards/views using mcbpp |
| **CIA-6604** | Scope migration commercial_bp_payer_program - Internal Dashboards | Gathering Requirements | Parent Epic - overall migration scoping |
| **CIA-6615** | Query & Data Validation - Internal Dashboards | Gathering Requirements | Sibling - run shadow queries to validate data parity |
| **CIA-6616** | Schema & Data Parity Audit - Dashboards | Gathering Requirements | Sibling - detailed schema comparison (this audit) |
| **CROS-484** | M1 - Commercial DAL - Data Mart Migration - Internal Dashboards | In Progress | Initiative - migrate internal dashboards to data mart |
| **DSRBI-3310** | Investigate Table Replacement in Diagnostic Results | QA/Acceptance Testing | Reference ticket - similar migration audit pattern used |

---

## Column Comparison Table

### Status Legend
- ✅ **Ready** - Column exists in both tables with same name
- 🔄 **Renamed** - Column exists but with different name (mapping identified)
- ❌ **Missing** - Column exists in source but not in target
- ➕ **New** - Column exists only in target
- ⚠️ **Type Mismatch** - Same name but different data type

### Type Mismatches (3 columns)

| Source Column | Target Column | Status | Type Source | Type Target | Notes |
|---------------|---------------|--------|-------------|-------------|-------|
| member_letter_sent_qty | member_letter_sent_qty | ⚠️ Type Mismatch | bigint | integer | May truncate large values |
| order_status_core | order_status_core | ⚠️ Type Mismatch | smallint | integer | Safe - wider type in target |
| order_status_frontend | order_status_frontend | ⚠️ Type Mismatch | smallint | integer | Safe - wider type in target |

### Missing Columns (21 columns ❌)

| Source Column | Target Column | Status | Type Source | Non-Null Count | Notes |
|---------------|---------------|--------|-------------|----------------|-------|
| current_optin_status_timestamp | - | ❌ Missing | timestamp | 17,367,862 | **HIGH IMPACT** - 92% populated |
| date_lab_accessionedtime_max | date_lab_accessioned_max | 🔄 Renamed | timestamp | - | Naming convention change |
| date_lab_accessionedtime_min | date_lab_accessioned_min | 🔄 Renamed | timestamp | - | Naming convention change |
| date_test_result_observationtime_max | - | ❌ Missing | timestamp | 2,901,493 | Test result detail |
| date_test_result_observationtime_min | - | ❌ Missing | timestamp | 2,901,493 | Test result detail |
| date_test_result_resultedtime_max | - | ❌ Missing | timestamp | 2,938,649 | Test result detail |
| date_test_result_resultedtime_min | - | ❌ Missing | timestamp | 2,938,649 | Test result detail |
| date_test_result_version_max | - | ❌ Missing | timestamp | 2,954,983 | Test result detail |
| date_test_result_version_min | - | ❌ Missing | timestamp | 2,954,983 | Test result detail |
| dispatch_code | - | ❌ Missing | varchar | 15,984,348 | **HIGH IMPACT** - 85% populated |
| dispatch_or_ingestion_reseller_id | - | ❌ Missing | integer | 18,850,504 | **CRITICAL** - 100% populated |
| hdc_clinic_name | - | ❌ Missing | varchar | 144,822 | Low usage |
| lgc_code_replacement | - | ❌ Missing | varchar | 119,921 | Replacement tracking |
| member_letter_undelivered_qty | member_letter_underlivery_qty | 🔄 Renamed (typo) | bigint | 30,619 | **TYPO + DATA MISMATCH** |
| member_middle_name_src_customer | - | ❌ Missing | varchar | Unknown | May be unused |
| opt_in_code | - | ❌ Missing | integer | 18,850,504 | **CRITICAL** - 100% populated |
| pcp_letter_sent_qty | - | ❌ Missing | bigint | 2,100,447 | Letter tracking |
| pcp_letter_undelivered_qty | - | ❌ Missing | bigint | 37,716 | Letter tracking |
| pcp_updated_date | - | ❌ Missing | timestamp | 5,313,432 | PCP tracking |
| replaced | - | ❌ Missing | varchar | 18,850,504 | **CRITICAL** - 100% populated |
| replacement_reason | - | ❌ Missing | varchar | 132,632 | Replacement tracking |

### New Columns in Target (8 columns ➕)

| Target Column | Status | Type Target | Notes |
|---------------|--------|-------------|-------|
| date_lab_accessioned_max | ➕ New (renamed) | timestamp | Renamed from date_lab_accessionedtime_max |
| date_lab_accessioned_min | ➕ New (renamed) | timestamp | Renamed from date_lab_accessionedtime_min |
| dispatch_address_line3 | ➕ New | varchar | Additional address field |
| dispatch_country | ➕ New | varchar | Additional dispatch field |
| member_letter_underlivery_qty | ➕ New (renamed/typo) | integer | Typo of undelivered - DATA MISMATCH |
| updated_at | ➕ New | timestamp | SCD tracking field |
| valid_from | ➕ New | timestamp | SCD tracking field |
| valid_to | ➕ New | timestamp | SCD tracking field |

---

## Row Counts and Data Checks

### Row Counts

| Table | Row Count | Delta |
|-------|-----------|-------|
| dal.mv_commercial_bp_payer_program (mcbpp) | 18,850,504 | - |
| data_mart.commercial.commercial_bp_payer_program (cbpp) | 18,865,011 | +14,507 |

### Key Column Null Rates

| Column | mcbpp Null % | cbpp Null % | Match? |
|--------|--------------|-------------|--------|
| registration_id | 20.4% | 20.4% | ✅ Close |
| order_id | 25.9% | 25.9% | ✅ Close |
| payer_program_id | 7.7% | 7.7% | ✅ Close |
| opt_in_item_id | 7.7% | 0% | ⚠️ Different |
| date_opted_in | 99.7% | **100%** | ❌ **CRITICAL** |

### Date Range Comparison

| Field | mcbpp Min | mcbpp Max | cbpp Min | cbpp Max | Match? |
|-------|-----------|-----------|----------|----------|--------|
| date_opted_in | 2019-11-01 | 2026-12-16 | NULL | NULL | ❌ **CRITICAL** |
| date_lab_accessioned_min | 2018-04-19 | 2026-12-16 | 2018-04-19 | 2026-12-16 | ✅ Match |

---

## Critical Blockers (Must Fix Before Migration)

1. **`date_opted_in` is 100% NULL in target**
   - Source has 54,192 non-null values
   - Target has 0 non-null values
   - **Impact:** Any dashboard filtering/reporting on opt-in date will break
   - **Action:** Data mart ETL needs to populate this field

2. **`member_letter_underlivery_qty` data mismatch**
   - Typo in column name (should be "undelivered" not "underlivery")
   - Values don't match even for same opt_in_item_id
   - **Impact:** Letter tracking metrics will be incorrect
   - **Action:** Fix data mart ETL and correct column name

3. **3 columns 100% populated but missing:**
   - `dispatch_or_ingestion_reseller_id` — critical for reseller reporting
   - `opt_in_code` — critical for opt-in tracking
   - `replaced` — critical for replacement tracking
   - **Action:** Add these columns to data mart or confirm they're not needed

---

## Recommendations

### Immediate Actions
1. File a bug ticket for `date_opted_in` being NULL in data mart
2. File a bug ticket for `member_letter_underlivery_qty` typo and data mismatch
3. Confirm with stakeholders which of the 21 missing columns are actually needed

### Migration Strategy
- **NOT READY** for migration until blockers are resolved
- Estimated effort after fixes: Medium (column renames + Looker updates)
- Recommend phased approach: fix data mart → update Looker views → validate → deploy
