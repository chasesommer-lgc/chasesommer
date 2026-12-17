-- =============================================================================
-- DE-9245: Program Validation List for Cross-Source Join
-- =============================================================================
-- Purpose: Check if the geo field correctly labels programs as US or EU
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DE-9245
--   Confluence: https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571
--
-- Author: Chase Sommer
-- Created: 2026-12-07
-- =============================================================================
-- 
-- Background:
--   We're building a new query to pull program settings from iLayer.
--   The geo field tells us if a program is for US or EU customers.
--   This list is for stakeholders to verify the geo field is accurate.
--
-- What this query does:
--   1. Pulls programs from both US and EU source tables
--   2. Filters to active programs from the past year
--   3. Returns 10 US and 10 EU programs for manual review
--
-- =============================================================================

-- Get US programs from the US source table
with us_programs as (

    select distinct
          pp.program_external_id  -- ID shared across all source systems
        , upper(pp.name) as program_name
        , pp.program_id
        , upper(trim(pp.geo)) as target_audience  -- US or EU region
        , pp.program_start_date
        , pp.program_end_date
    from sqlrds_us.core_dbo_payer_program as pp
    where 1=1
        and pp.is_active = true
        and pp.geo is not null
        and trim(pp.geo) != ''
        -- Only include programs that are recent or still running
        and (
            pp.program_start_date >= dateadd(year, -1, current_date)
            or pp.program_end_date is null
            or pp.program_end_date >= dateadd(year, -1, current_date)
        )

)

-- Get EU programs from the EU source table
, eu_programs as (

    select distinct
          pp.program_external_id  -- ID shared across all source systems
        , upper(pp.name) as program_name
        , pp.program_id
        , upper(trim(pp.geo)) as target_audience  -- US or EU region
        , pp.program_start_date
        , pp.program_end_date
    from sqlrds_eu.core_dbo_payer_program as pp
    where 1=1
        and pp.is_active = true
        and pp.geo is not null
        and trim(pp.geo) != ''
        and (
            pp.program_start_date >= dateadd(year, -1, current_date)
            or pp.program_end_date is null
            or pp.program_end_date >= dateadd(year, -1, current_date)
        )

)

-- Combine US and EU programs into one list
, all_programs as (

    select * from us_programs
    union
    select * from eu_programs

)

-- Pick 10 US programs, newest first
, us_sample as (

    select
          program_name
        , program_id
        , target_audience
        , program_start_date
    from all_programs
    where 1=1
        and target_audience = 'US'
    order by program_start_date desc
    limit 10

)

-- Pick 10 EU programs, newest first
, eu_sample as (

    select
          program_name
        , program_id
        , target_audience
        , program_start_date
    from all_programs
    where 1=1
        and target_audience = 'EU'
    order by program_start_date desc
    limit 10

)

-- Final output: 10 US + 10 EU programs for stakeholder review
select
      program_name as "Program Name"
    , program_id as "Program ID"
    , target_audience as "Target Audience"
    , program_start_date as "Program Start Date"
from us_sample

union all

select
      program_name as "Program Name"
    , program_id as "Program ID"
    , target_audience as "Target Audience"
    , program_start_date as "Program Start Date"
from eu_sample
order by "Target Audience" desc, "Program Start Date" desc
;
