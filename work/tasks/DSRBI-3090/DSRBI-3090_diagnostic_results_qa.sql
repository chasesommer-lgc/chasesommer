-- =============================================================================
-- DSRBI-3090: Duplicated Diagnostic Results - QA Verification
-- =============================================================================
-- RUN ON: orinoco prod
--
-- JIRA: https://letsgetchecked.atlassian.net/browse/DSRBI-3090
-- BLOCKING: DE-8418 (closed Dec 2 2026)
-- PR: https://github.com/LetsGetChecked/DiagnosticResultService/pull/433
--
-- FIX DATE: February 3, 2026 (PR #433 merged)
--
-- SCOPE: Original ticket flagged 4 biomarkers, but issue affects 16 biomarkers
--        with 404 total duplicate rows. Same root cause for all.
-- =============================================================================


-- =============================================================================
-- ALL DUPLICATES: Find all biomarkers with duplicate observations
-- =============================================================================
-- Root cause: event_component_text_type_id = 6 join fans out rows when
-- labs send multiple reference ranges per observation.

with ilayer_results as (
    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
        , pd.product_description as biomarker_name
    from ilayer.event as dr
    join ilayer.event_subtype as es 
        on dr.event_subtype_id = es.event_subtype_id 
        and es.event_subtype_description = 'Kafka Diagnostic Result'
    join ilayer.event_component as ec 
        on dr.event_id = ec.event_id 
        and ec.event_component_type_id = 14
    inner join ilayer.event_component_product as ecp 
        on ecp.event_component_id = ec.event_component_id 
        and ecp.is_active is true
    inner join ilayer.product_description as pd 
        on pd.product_id = ecp.product_id
    left join ilayer.event_component_text as ect_range 
        on ect_range.event_component_id = ec.event_component_id 
        and ect_range.event_component_text_type_id = 6  -- this join causes duplicates
)

select 
      biomarker_code
    , biomarker_name
    , count(*) as total_rows
    , count(distinct observation_id) as unique_observations
    , count(*) - count(distinct observation_id) as duplicate_count
from ilayer_results
group by biomarker_code, biomarker_name
having count(*) - count(distinct observation_id) > 0
order by duplicate_count desc
;

-- RESULTS (queried 2026-12-09):
-- 
-- | biomarker_code | biomarker_name                      | total   | unique  | duplicates |
-- |----------------|-------------------------------------|---------|---------|------------|
-- | 0095           | LUTEINISING HORMONE (LH)            | 16,639  | 16,593  | 46         |
-- | 0050           | HIGH-DENSITY LIPOPROTEIN            | 869,157 | 869,113 | 44         |
-- | 0042           | CHOLESTEROL                         | 869,150 | 869,106 | 44         |
-- | 0064           | OESTRADIOL                          | 61,590  | 61,547  | 43         |
-- | 0087           | GLUCOSE                             | 494,160 | 494,118 | 42         |
-- | 0058           | TRIGLYCERIDES                       | 832,751 | 832,709 | 42         |
-- | 0237           | TOTAL CHOLESTEROL / HDL RATIO       | 262,777 | 262,736 | 41         |
-- | 0062           | FOLLICLE-STIMULATING HORMONE (FSH)  | 16,639  | 16,598  | 41         |
-- | 0052           | LOW-DENSITY LIPOPROTEIN             | 832,706 | 832,677 | 29         |
-- | 0111           | GLYCATED HEMOGLOBIN % (HBA1C)       | 921,658 | 921,650 | 8          |
-- | 0097           | PROGESTERONE                        | 2,265   | 2,259   | 6          |
-- | 0098           | SEX HORMONE BIND GLOB               | 61,230  | 61,224  | 6          |
-- | 0099           | FREE ANDROGEN INDEX                 | 61,278  | 61,274  | 4          |
-- | 0027           | CORTISOL                            | 41,234  | 41,230  | 4          |
-- | 0235           | LIPOPROTEIN (A)                     | 234,624 | 234,622 | 2          |
-- | 0049           | HIGH-DENSITY LIPOPROTEIN % OF TOTAL | 377,992 | 377,990 | 2          |
--
-- TOTAL: 16 biomarkers with duplicates, 404 duplicate rows


-- =============================================================================
-- POST-FIX CHECK: Any duplicates created AFTER the fix (>= Feb 3 2026)?
-- =============================================================================
-- Use this to monitor if the fix is still holding or if edge cases are appearing.

with ilayer_results as (
    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
        , pd.product_description as biomarker_name
        , ect_range.event_component_text as range_condition
        , dr.event_started_at as result_date
    from ilayer.event as dr
    join ilayer.event_subtype as es 
        on dr.event_subtype_id = es.event_subtype_id 
        and es.event_subtype_description = 'Kafka Diagnostic Result'
    join ilayer.event_component as ec 
        on dr.event_id = ec.event_id 
        and ec.event_component_type_id = 14
    inner join ilayer.event_component_product as ecp 
        on ecp.event_component_id = ec.event_component_id 
        and ecp.is_active is true
    inner join ilayer.product_description as pd 
        on pd.product_id = ecp.product_id
    left join ilayer.event_component_text as ect_range 
        on ect_range.event_component_id = ec.event_component_id 
        and ect_range.event_component_text_type_id = 6
    where dr.event_started_at >= '2026-02-03'  -- AFTER fix (PR merged Feb 3 2026)
)

select 
      ir.observation_id
    , ir.biomarker_code
    , ir.biomarker_name
    , ir.range_condition
    , ir.result_date
from ilayer_results as ir
where observation_id in (
    select observation_id 
    from ilayer_results 
    group by observation_id 
    having count(*) > 1
)
order by ir.result_date, ir.observation_id, ir.range_condition
;

-- POST-FIX RESULTS (queried 2026-12-09):
-- 31 unique observations with duplicates AFTER the fix was deployed.
-- The fix is NOT fully effective - duplicates continue to be created.
--
-- Affected biomarkers post-fix: GLUCOSE, HDL, CHOLESTEROL, LDL, TRIGLYCERIDES,
-- TOTAL CHOLESTEROL/HDL RATIO, CORTISOL, FREE ANDROGEN INDEX, OESTRADIOL
--
-- Dates range from March 2026 to December 2026.


-- =============================================================================
-- VERDICT
-- =============================================================================
-- BEFORE fix (< Feb 3 2026): 404 duplicates across 16 biomarkers (historical)
-- AFTER fix (>= Feb 3 2026): 31 duplicates - fix is NOT fully effective
--
-- The fix did NOT solve the problem. Duplicates continue to be created.
--
-- Fix date source: https://github.com/LetsGetChecked/DiagnosticResultService/pull/433
-- =============================================================================


-- =============================================================================
-- FOR DE CLEANUP: All duplicate observations with details
-- =============================================================================

with ilayer_results as (
    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
        , pd.product_description as biomarker_name
        , ect_range.event_component_text as range_condition
        , dr.event_started_at as result_date
    from ilayer.event as dr
    join ilayer.event_subtype as es 
        on dr.event_subtype_id = es.event_subtype_id 
        and es.event_subtype_description = 'Kafka Diagnostic Result'
    join ilayer.event_component as ec 
        on dr.event_id = ec.event_id 
        and ec.event_component_type_id = 14
    inner join ilayer.event_component_product as ecp 
        on ecp.event_component_id = ec.event_component_id 
        and ecp.is_active is true
    inner join ilayer.product_description as pd 
        on pd.product_id = ecp.product_id
    left join ilayer.event_component_text as ect_range 
        on ect_range.event_component_id = ec.event_component_id 
        and ect_range.event_component_text_type_id = 6
)

, duplicate_obs as (
    select observation_id, biomarker_code
    from ilayer_results
    group by observation_id, biomarker_code
    having count(*) > 1
)

select 
      ir.observation_id
    , ir.biomarker_code
    , ir.biomarker_name
    , ir.range_condition
    , ir.result_date::date as result_date
from ilayer_results as ir
inner join duplicate_obs as d
    on d.observation_id = ir.observation_id
    and d.biomarker_code = ir.biomarker_code
order by ir.result_date, ir.observation_id, ir.range_condition
;

-- Total: ~150 unique observations with duplicates (~400 duplicate rows)
-- Includes 31 post-fix duplicates (after Feb 3, 2026) - fix is NOT working.


-- =============================================================================
-- NOTE: dal.fct_test_result (alternative clean table)
-- =============================================================================
-- The DAL layer applies deduplication logic. dal.fct_test_result has 0 duplicates.
-- Use this if you need clean diagnostic results without the range_condition join issue.
--
-- Query to verify:
--   select test_code, count(*) as obs, count(distinct registration_id) as unique_obs
--   from dal.fct_test_result
--   group by test_code
--   having count(*) != count(distinct registration_id)
-- =============================================================================
