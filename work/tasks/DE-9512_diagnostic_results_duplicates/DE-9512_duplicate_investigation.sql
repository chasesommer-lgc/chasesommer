-- =============================================================================
-- DE-9512: Diagnostic Results Duplicate Investigation
-- =============================================================================
-- Purpose: Find duplicate diagnostic results by observation_id + biomarker_code
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DE-9512
--   Related: https://letsgetchecked.atlassian.net/browse/DE-9108
--
-- Author: Chase Sommer
-- Created: 2026-12-22
-- =============================================================================

-- =============================================================================
-- QUERY 1: Find all duplicates with fix period classification
-- =============================================================================

with ilayer_results as (

    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
        , pd.product_description as biomarker_name
        , ect_range.event_component_text as range_condition
        , dr.event_started_at as result_date
        , ec.event_component_id
    from ilayer.event as dr
    join ilayer.event_subtype as es 
        on dr.event_subtype_id = es.event_subtype_id 
        and es.event_subtype_description = 'Kafka Diagnostic Result'
    join ilayer.event_component as ec 
        on dr.event_id = ec.event_id 
        and ec.event_component_type_id = 14  -- Diagnostic result component
    inner join ilayer.event_component_product as ecp 
        on ecp.event_component_id = ec.event_component_id 
        and ecp.is_active is true
    inner join ilayer.product_description as pd 
        on pd.product_id = ecp.product_id
    left join ilayer.event_component_text as ect_range 
        on ect_range.event_component_id = ec.event_component_id 
        and ect_range.event_component_text_type_id = 6  -- Range condition

)

, duplicate_obs as (

    select 
          observation_id
        , biomarker_code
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
    , case 
        when ir.result_date < '2026-02-03' then 'pre-fix' 
        else 'post-fix' 
      end as fix_period
from ilayer_results as ir
inner join duplicate_obs as d
    on d.observation_id = ir.observation_id
    and d.biomarker_code = ir.biomarker_code
order by ir.result_date desc, ir.observation_id, ir.range_condition
;


-- =============================================================================
-- QUERY 2: Summary counts by fix period
-- =============================================================================

with ilayer_results as (

    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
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

    select 
          observation_id
        , biomarker_code
        , min(result_date) as first_result_date
        , count(*) as dup_count
    from ilayer_results
    group by observation_id, biomarker_code
    having count(*) > 1

)

select 
      case 
        when first_result_date < '2026-02-03' then 'pre-fix (before Feb 3)' 
        else 'post-fix (Feb 3+)' 
      end as period
    , count(distinct observation_id) as unique_observation_ids_with_dups
    , sum(dup_count) as total_duplicate_rows
from duplicate_obs
group by 1
order by 1
;


-- =============================================================================
-- QUERY 3: Categorize duplicates by pattern (post-fix only)
-- =============================================================================

with ilayer_results as (

    select
          ec.event_component_host_number as observation_id
        , pd.product_description_code as biomarker_code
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
    where dr.event_started_at >= '2026-02-03'  -- Post-fix only

)

, duplicate_obs as (

    select observation_id, biomarker_code
    from ilayer_results
    group by observation_id, biomarker_code
    having count(*) > 1

)

, dup_flags as (

    select 
          ir.observation_id
        , ir.biomarker_code
        , max(case when ir.range_condition like '%Female%' then 1 else 0 end) as has_female
        , max(case when ir.range_condition like '%Male%' then 1 else 0 end) as has_male
        , max(case when ir.range_condition = 'Non available' then 1 else 0 end) as has_non_available
        , count(distinct ir.range_condition) as distinct_conditions
        , count(*) as total_rows
    from ilayer_results as ir
    inner join duplicate_obs as d
        on d.observation_id = ir.observation_id
        and d.biomarker_code = ir.biomarker_code
    group by 1, 2

)

select 
      case 
        when has_female = 1 and has_male = 1 then 'Gender switch (Male/Female)'
        when has_non_available = 1 and distinct_conditions > 1 then 'Real range + Non available'
        when distinct_conditions = 1 and total_rows > 1 then 'Same condition repeated'
        else 'Other'
      end as duplicate_pattern
    , count(distinct observation_id) as observation_count
from dup_flags
group by 1
order by 2 desc
;


-- =============================================================================
-- QUERY 4: Check source of duplicates - event_component_text
-- =============================================================================
-- Use this to verify if duplicates are in the source table itself

select 
      event_component_id
    , event_component_text_type_id
    , event_component_text
    , count(*) as row_count
from ilayer.event_component_text
where event_component_id = '11604534148302497985'  -- Replace with ID to investigate
    and event_component_text_type_id = 6
group by 1, 2, 3
;


-- =============================================================================
-- QUERY 5: Check source of duplicates - event_component_product
-- =============================================================================
-- Use this to check if multiple product_ids map to same biomarker

select 
      ecp.event_component_id
    , ecp.product_id
    , pd.product_description_code
    , pd.product_description
    , ecp.is_active
    , count(*) as row_count
from ilayer.event_component_product as ecp
join ilayer.product_description as pd 
    on pd.product_id = ecp.product_id
where ecp.event_component_id = '15827267100870062368'  -- Replace with ID to investigate
    and ecp.is_active = true
group by 1, 2, 3, 4, 5
;
