-- =============================================================================
-- CIA-6614: Commercial BP Payer Program Migration Audit
-- =============================================================================
-- Purpose: Comprehensive audit of migrating DAL.mv_commercial_bp_payer_program
--          (mcbpp) to data_mart.commercial.commercial_bp_payer_program (cbpp)
--
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/CIA-6614
--   Epic: https://letsgetchecked.atlassian.net/browse/CIA-6604
--   Initiative: https://letsgetchecked.atlassian.net/browse/CROS-484
--
-- Author: Chase Sommer
-- Created: 2026-12-16
-- =============================================================================


-- #############################################################################
--                              ONE-PAGER SUMMARY
-- #############################################################################

-- =============================================================================
-- PROBLEM
-- =============================================================================
-- The DAL materialized view `dal.mv_commercial_bp_payer_program` (mcbpp) is the
-- primary data source for 27 Looker views and 11 dashboards. It needs to be
-- migrated to the Data Mart table `data_mart.commercial.commercial_bp_payer_program`
-- (cbpp) as part of the CROS-484 initiative to consolidate data sources.
--
-- Key questions:
--   1. What columns are missing, renamed, or have type changes?
--   2. What Looker assets will break if we migrate?
--   3. Is this ready for migration, or are there blockers?
-- =============================================================================


-- =============================================================================
-- INVESTIGATION SUMMARY
-- =============================================================================
-- Compared 191 columns (mcbpp) against 178 columns (cbpp):
--
-- | Metric                     | Value                           |
-- |----------------------------|---------------------------------|
-- | Source columns (mcbpp)     | 191                             |
-- | Target columns (cbpp)      | 178                             |
-- | Common columns             | 170 (89%)                       |
-- | Missing in target          | 21                              |
-- | New in target              | 8                               |
-- | Type mismatches            | 3                               |
-- | Row count (mcbpp)          | 18,850,504                      |
-- | Row count (cbpp)           | 18,865,011 (+14,507 extra)      |
--
-- CRITICAL BLOCKERS FOUND:
--   1. `date_opted_in` is 100% NULL in target (vs 0.3% null in source)
--   2. `member_letter_underlivery_qty` has typo AND data mismatch
--   3. 3 columns are 100% populated in source but completely missing in target:
--      - dispatch_or_ingestion_reseller_id
--      - opt_in_code
--      - replaced
-- =============================================================================


-- =============================================================================
-- VERDICT
-- =============================================================================
-- Migration readiness: 65% (NOT READY)
--
-- ❌ BLOCKER: `date_opted_in` completely NULL — breaks opt-in date filtering
-- ❌ BLOCKER: `member_letter_underlivery_qty` typo + wrong data
-- ❌ BLOCKER: 3 critical columns missing (100% populated in source)
-- ⚠️ WARNING: 21 total columns missing (some high-impact)
-- ⚠️ WARNING: 14,507 extra rows in target — investigate SCD or timing
--
-- Recommendation: DO NOT MIGRATE until data mart ETL fixes are deployed.
-- After fixes, re-run this audit and validate with shadow queries (CIA-6615).
-- =============================================================================


-- =============================================================================
-- IMPACT ANALYSIS: DOWNSTREAM CONSUMERS
-- =============================================================================
-- Migration will affect these Looker assets:
--
-- VIEWS USING mcbpp (27 total):
--   CRITICAL PRIORITY (Published DB Views - External Dependencies):
--     - ext_view_payer_program_dal.view.lkml (published as DB view)
--     - ext_view_hedis_v2.view.lkml (client HEDIS reporting)
--     - ext_view_member_activity.view.lkml
--     - ext_view_patient_engagement.view.lkml
--     - ext_view_optum_custom_engagement.view.lkml
--
--   HIGH PRIORITY (Core Business Views):
--     - results_b2b_programs.view.lkml (PRIMARY VIEW - 11+ dashboards)
--     - sla_audit.view.lkml (SLA compliance tracking)
--     - engagement_all_calls_with_historical.view.lkml
--
--   MEDIUM PRIORITY:
--     - dal_commercial_bp_payer_program.view.lkml
--     - agent_attribution.view.lkml / agent_attribution_kit_return.view.lkml
--     - engagement_all_calls.view.lkml / engagement_call_outcome_combined.view.lkml
--     - sla_target.view.lkml / sla_shipping.view.lkml / sla_call_metric.view.lkml
--     - pofo_order_flow.view.lkml
--     - member_details.view.lkml
--
-- DOWNSTREAM DASHBOARDS (11 total):
--     - b2b_result_letters.dashboard.lookml
--     - call_outcome_monitoring.dashboard.lookml
--     - clinical_results_by_program.dashboard.lookml
--     - autodialer_productivity_report.dashboard.lookml
--     - engagement_call_outcome_combined.dashboard.lookml
--     - engagement_testing.dashboard.lookml
--     - sla_audit.dashboard.lookml
--     - order_flow_insights.dashboard.lookml
--     - dq_looker_external_views.dashboard.lookml
--     - myGeneticScreening_insights.dashboard.lookml
--     - myGeneticScreening_insights_external.dashboard.lookml
--
-- UNIQUE SOURCE COLUMNS REFERENCED: 149 columns
-- =============================================================================


-- =============================================================================
-- COLUMN MAPPING QUICK REFERENCE
-- =============================================================================
-- Status Legend:
--   ✅ Ready      — Column exists in both tables with same name
--   🔄 Renamed    — Column exists but with different name
--   ❌ Missing    — Column exists in source but not in target
--   ➕ New        — Column exists only in target
--   ⚠️ Type       — Same name but different data type
--
-- | Source Column (mcbpp)              | Target Column (cbpp)             | Status        | Notes                                |
-- |------------------------------------|----------------------------------|---------------|--------------------------------------|
-- | date_opted_in                      | date_opted_in                    | ❌ Missing    | 100% NULL in target — CRITICAL       |
-- | opt_in_code                        | —                                | ❌ Missing    | 100% populated — CRITICAL            |
-- | dispatch_or_ingestion_reseller_id  | —                                | ❌ Missing    | 100% populated — CRITICAL            |
-- | replaced                           | —                                | ❌ Missing    | 100% populated — CRITICAL            |
-- | current_optin_status_timestamp     | —                                | ❌ Missing    | 92% populated — HIGH IMPACT          |
-- | dispatch_code                      | —                                | ❌ Missing    | 85% populated — HIGH IMPACT          |
-- | date_lab_accessionedtime_max       | date_lab_accessioned_max         | 🔄 Renamed    | Naming convention change             |
-- | date_lab_accessionedtime_min       | date_lab_accessioned_min         | 🔄 Renamed    | Naming convention change             |
-- | member_letter_undelivered_qty      | member_letter_underlivery_qty    | 🔄 Renamed    | TYPO in target + DATA MISMATCH       |
-- | member_letter_sent_qty             | member_letter_sent_qty           | ⚠️ Type       | bigint → integer (may truncate)      |
-- | order_status_core                  | order_status_core                | ⚠️ Type       | smallint → integer (safe)            |
-- | order_status_frontend              | order_status_frontend            | ⚠️ Type       | smallint → integer (safe)            |
-- | —                                  | dispatch_address_line3           | ➕ New        | Additional address field             |
-- | —                                  | dispatch_country                 | ➕ New        | Additional dispatch field            |
-- | —                                  | updated_at                       | ➕ New        | SCD tracking field                   |
-- | —                                  | valid_from                       | ➕ New        | SCD tracking field                   |
-- | —                                  | valid_to                         | ➕ New        | SCD tracking field                   |
--
-- Additional 15 missing columns (see detailed investigation below):
--   - date_test_result_observationtime_max/min (test result details)
--   - date_test_result_resultedtime_max/min (test result details)
--   - date_test_result_version_max/min (test result details)
--   - hdc_clinic_name, lgc_code_replacement, member_middle_name_src_customer
--   - pcp_letter_sent_qty, pcp_letter_undelivered_qty, pcp_updated_date
--   - replacement_reason
-- =============================================================================


-- #############################################################################
--                           DETAILED INVESTIGATION
-- #############################################################################
-- Below: actual queries used to generate the audit findings.
-- All queries have been run against Redshift production.
-- #############################################################################


-- =============================================================================
-- QUERY 1: Source Schema (mcbpp)
-- =============================================================================
-- Get all columns from DAL materialized view

select
      column_name
    , data_type
    , character_maximum_length
    , is_nullable
    , ordinal_position
from information_schema.columns
where 1=1
    and table_schema = 'dal'
    and table_name = 'mv_commercial_bp_payer_program'
order by ordinal_position
;


-- =============================================================================
-- QUERY 2: Target Schema (cbpp)
-- =============================================================================
-- Get all columns from Data Mart table (uses svv_all_columns for cross-db)

select
      column_name
    , data_type
    , character_maximum_length
    , is_nullable
    , ordinal_position
from svv_all_columns
where 1=1
    and database_name = 'data_mart'
    and schema_name = 'commercial'
    and table_name = 'commercial_bp_payer_program'
order by ordinal_position
;


-- =============================================================================
-- QUERY 3: Row Counts Comparison
-- =============================================================================
-- Compare total rows between source and target

select
      'dal.mv_commercial_bp_payer_program' as table_name
    , count(*) as row_count
from dal.mv_commercial_bp_payer_program

union all

select
      'data_mart.commercial.commercial_bp_payer_program' as table_name
    , count(*) as row_count
from data_mart.commercial.commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 4: Key Column Null Rates (mcbpp)
-- =============================================================================
-- Check null rates for critical columns in source

select
      'mcbpp' as table_alias
    , count(*) as total_rows
    , sum(case when registration_id is null then 1 else 0 end) as null_registration_id
    , sum(case when order_id is null then 1 else 0 end) as null_order_id
    , sum(case when payer_program_id is null then 1 else 0 end) as null_payer_program_id
    , sum(case when opt_in_item_id is null then 1 else 0 end) as null_opt_in_item_id
    , sum(case when date_opted_in is null then 1 else 0 end) as null_date_opted_in
    , min(date_opted_in) as min_date_opted_in
    , max(date_opted_in) as max_date_opted_in
from dal.mv_commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 5: Key Column Null Rates (cbpp)
-- =============================================================================
-- Check null rates for critical columns in target

select
      'cbpp' as table_alias
    , count(*) as total_rows
    , sum(case when registration_id is null then 1 else 0 end) as null_registration_id
    , sum(case when order_id is null then 1 else 0 end) as null_order_id
    , sum(case when payer_program_id is null then 1 else 0 end) as null_payer_program_id
    , sum(case when opt_in_item_id is null then 1 else 0 end) as null_opt_in_item_id
    , sum(case when date_opted_in is null then 1 else 0 end) as null_date_opted_in
    , min(date_opted_in) as min_date_opted_in
    , max(date_opted_in) as max_date_opted_in
from data_mart.commercial.commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 6: Distinct Counts Comparison
-- =============================================================================
-- Compare distinct values for key columns

select
      'mcbpp' as src
    , count(distinct registration_id) as dist_reg_id
    , count(distinct order_id) as dist_order_id
    , count(distinct payer_program_id) as dist_pp_id
    , count(distinct opt_in_item_id) as dist_optin_id
from dal.mv_commercial_bp_payer_program

union all

select
      'cbpp' as src
    , count(distinct registration_id) as dist_reg_id
    , count(distinct order_id) as dist_order_id
    , count(distinct payer_program_id) as dist_pp_id
    , count(distinct opt_in_item_id) as dist_optin_id
from data_mart.commercial.commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 7: Missing Column Non-Null Counts
-- =============================================================================
-- Check how populated the missing columns are in source

select
      'current_optin_status_timestamp' as col
    , sum(case when current_optin_status_timestamp is not null then 1 else 0 end) as non_null_count
from dal.mv_commercial_bp_payer_program

union all

select
      'dispatch_code' as col
    , sum(case when dispatch_code is not null then 1 else 0 end) as non_null_count
from dal.mv_commercial_bp_payer_program

union all

select
      'dispatch_or_ingestion_reseller_id' as col
    , sum(case when dispatch_or_ingestion_reseller_id is not null then 1 else 0 end) as non_null_count
from dal.mv_commercial_bp_payer_program

union all

select
      'opt_in_code' as col
    , sum(case when opt_in_code is not null then 1 else 0 end) as non_null_count
from dal.mv_commercial_bp_payer_program

union all

select
      'replaced' as col
    , sum(case when replaced is not null then 1 else 0 end) as non_null_count
from dal.mv_commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 8: Sample Data Comparison
-- =============================================================================
-- Compare sample records between source and target by opt_in_item_id

select
      m.opt_in_item_id
    , m.registration_id as mcbpp_reg_id
    , c.registration_id as cbpp_reg_id
    , m.order_id as mcbpp_order_id
    , c.order_id as cbpp_order_id
    , m.date_opted_in as mcbpp_date_opted_in
    , c.date_opted_in as cbpp_date_opted_in
from dal.mv_commercial_bp_payer_program as m
inner join data_mart.commercial.commercial_bp_payer_program as c
    on m.opt_in_item_id = c.opt_in_item_id
where 1=1
    and m.registration_id is not null
limit 10
;


-- =============================================================================
-- QUERY 9: Renamed Column Verification
-- =============================================================================
-- Verify that renamed columns have matching data ranges

select
      'mcbpp_accessionedtime_min' as col
    , min(date_lab_accessionedtime_min) as min_val
    , max(date_lab_accessionedtime_min) as max_val
    , count(distinct date_lab_accessionedtime_min) as distinct_count
from dal.mv_commercial_bp_payer_program

union all

select
      'cbpp_accessioned_min' as col
    , min(date_lab_accessioned_min) as min_val
    , max(date_lab_accessioned_min) as max_val
    , count(distinct date_lab_accessioned_min) as distinct_count
from data_mart.commercial.commercial_bp_payer_program
;


-- =============================================================================
-- QUERY 10: Data Mismatch Verification (typo column)
-- =============================================================================
-- Verify that the typo column has different data (not just a rename)

select
      m.opt_in_item_id
    , m.member_letter_undelivered_qty as mcbpp_undelivered
    , c.member_letter_underlivery_qty as cbpp_underlivery
from dal.mv_commercial_bp_payer_program as m
inner join data_mart.commercial.commercial_bp_payer_program as c
    on m.opt_in_item_id = c.opt_in_item_id
where 1=1
    and m.member_letter_undelivered_qty is not null
    and m.member_letter_undelivered_qty > 0
limit 10
;


-- =============================================================================
-- REQUIRED ACTIONS BEFORE MIGRATION
-- =============================================================================
-- 1. File bug ticket for `date_opted_in` being NULL in data mart
-- 2. File bug ticket for `member_letter_underlivery_qty` typo and data mismatch
-- 3. Confirm with stakeholders which of the 21 missing columns are needed:
--    - dispatch_or_ingestion_reseller_id (100% populated — likely needed)
--    - opt_in_code (100% populated — likely needed)
--    - replaced (100% populated — likely needed)
-- 4. After fixes deployed, re-run this audit to verify
-- 5. Complete shadow query validation (CIA-6615)
-- =============================================================================
