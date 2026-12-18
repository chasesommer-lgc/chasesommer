-- =============================================================================
-- DE-9245: B2B Program Config Query - FULLY CORRECTED VERSION
-- =============================================================================
-- Purpose: Return program config fields joining B2B Program Service and Core
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DE-9245
--   Audit: chasesommer/work/tasks/DE-9245_cross_source_program_join/DE-9245_query_v2_deep_audit.md
--
-- Author: Chase Sommer (fix) / Melissa (original)
-- Created: 2026-12-17
-- Last Modified: 2026-12-18
-- =============================================================================
-- Changes from Melissa's Version 2:
--   1. Added GROUP BY to B2B CTE to prevent duplicates from dispatch_code joins
--   2. Added is_active = TRUE filter on B2B CTE's agi1 table  
--   3. Changed requires_outbound_logo to return BOOLEAN instead of string
--   4. Added GROUP BY to main query for program_descriptor, pcp_strategy, patient_strategy
--      (some programs have multiple values for these features)
--
-- V3 Changes (2026-12-18 - stakeholder feedback):
--   5. Join to sqlrds_us.core_dbo_dispatch_code to get alphanumeric dispatch_code
--      (was returning numeric ID like "955", now returns code like "BO29SLGLUNANR")
--
-- Validation: 10,524 rows = 10,524 unique programs (no duplicates)
-- =============================================================================

WITH b2b_program_service_data_points AS (

    select
          agi1.agreement_id
        , agf1.agreement_feature_text_value as target_audience
        , upper(agi1.agreement_identification_number) as program_external_id
        , agi1.agreement_identification_started_at as created_at
        , max(agd.agreement_date_value) as health_plan_residual_expiry_date
        , case 
            when max(agf2.agreement_feature_text_value) is not null then true 
            else false 
          end as requires_outbound_logo
        , max(agf2.agreement_feature_text_value) as outbound_client_logo_path
        , max(agf3.agreement_feature_quantity) as announcement_window
        , max(pr.product_identification_number) as dispatch_code_id
    from ilayer.agreement_identification as agi1
    inner join ilayer.agreement_feature as agf1 
        on agf1.agreement_id = agi1.agreement_id 
        and agf1.is_active = true 
    inner join ilayer.feature as f1 
        on f1.feature_id = agf1.feature_id 
        and f1.feature_subtype_id = 35  -- Geographic Target Audience
    left join ilayer.agreement_date as agd 
        on agd.agreement_id = agi1.agreement_id 
        and agd.agreement_date_type_id = 4  -- Health Plan Residual Expiry Date
        and agd.is_active = true
    left join (
        ilayer.agreement_feature as agf2 
        inner join ilayer.feature as f2 
            on f2.feature_id = agf2.feature_id 
            and f2.feature_subtype_id = 56  -- Outbound Client Logo Path
    ) on agf2.agreement_id = agi1.agreement_id 
      and agf2.is_active = true
    left join (
        ilayer.agreement_feature as agf3 
        inner join ilayer.feature as f3
            on f3.feature_id = agf3.feature_id 
            and f3.feature_subtype_id = 22  -- Announcement Window
    ) on agf3.agreement_id = agi1.agreement_id 
      and agf3.is_active = true
    left join ( 
        ilayer.agreement_product as agp 
        inner join ilayer.product_identification as pr
            on pr.product_id = agp.product_id
            and pr.product_identification_type_id = 3  -- Dispatch Code Id
    ) on agp.agreement_id = agi1.agreement_id
      and agp.is_active = true 
    where 1=1
        and agi1.agreement_identification_type_id = 2  -- Payer Program External Id
        and agi1.source_type_id in (82, 83)  -- B2B Program Service EU/US
        and agi1.is_active = true
    group by 
          agi1.agreement_id
        , agf1.agreement_feature_text_value
        , upper(agi1.agreement_identification_number)
        , agi1.agreement_identification_started_at

)

select
      agi1.agreement_id
    , b.target_audience
    , agi1.source_type_id
    , agi1.agreement_identification_number as program_id
    , agi2.agreement_identification_number as program_external_id
    , max(p.program_name) as program_name
    , agi1.agreement_identification_started_at as created_at
    , bool_or(coalesce(agf1.agreement_feature_indicator, false)) as requires_opt_in
    , max(b.announcement_window) as announcement_window
    , max(agf2.agreement_feature_text_value) as program_descriptor
    , max(agf3.agreement_feature_text_value) as pcp_strategy_id
    , max(agf4.agreement_feature_text_value) as patient_strategy_id
    , max(b.health_plan_residual_expiry_date) as health_plan_residual_expiry_date
    , bool_or(b.requires_outbound_logo) as requires_outbound_logo
    , max(b.outbound_client_logo_path) as outbound_client_logo_path
    , max(dc.code) as dispatch_code  -- Alphanumeric code like "BO29SLGLUNANR"
from ilayer.agreement_identification as agi1
inner join ilayer.agreement_identification as agi2 
    on agi2.agreement_id = agi1.agreement_id 
    and agi2.agreement_identification_type_id = 2  -- Payer Program External Id
inner join ilayer.program as p 
    on p.agreement_id = agi1.agreement_id 
    and p.is_active = true 
inner join b2b_program_service_data_points as b 
    on b.program_external_id = upper(agi2.agreement_identification_number)
    and agi2.source_type_id = case 
        when b.target_audience = 'US' then 5
        when b.target_audience = 'EU' then 2
    end
inner join ilayer.agreement_feature as agf1 
    on agf1.agreement_id = agi1.agreement_id 
    and agf1.is_active = true
inner join ilayer.feature as f1 
    on f1.feature_id = agf1.feature_id 
    and f1.feature_subtype_id = 17  -- Requires Opt-In 
left join (
    ilayer.agreement_feature as agf2 
    inner join ilayer.feature as f2
        on f2.feature_id = agf2.feature_id 
        and f2.feature_subtype_id = 23  -- Program Descriptor
) on agf2.agreement_id = agi1.agreement_id 
  and agf2.is_active = true
left join (
    ilayer.agreement_feature as agf3 
    inner join ilayer.feature as f3
        on f3.feature_id = agf3.feature_id 
        and f3.feature_subtype_id = 24  -- PCP Result Notification Strategy V2
) on agf3.agreement_id = agi1.agreement_id 
  and agf3.is_active = true
left join (
    ilayer.agreement_feature as agf4 
    inner join ilayer.feature as f4
        on f4.feature_id = agf4.feature_id 
        and f4.feature_subtype_id = 29  -- Patient Result Notification Strategy V2
) on agf4.agreement_id = agi1.agreement_id 
  and agf4.is_active = true
left join sqlrds_us.core_dbo_dispatch_code as dc  -- Join to get alphanumeric dispatch code
    on dc.dispatch_code_id = cast(b.dispatch_code_id as integer)
where 1=1
    and agi1.agreement_identification_type_id = 1  -- Payer Program Id 
    and agi1.source_type_id in (5, 2)  -- Core US/EU
group by
      agi1.agreement_id
    , b.target_audience
    , agi1.source_type_id
    , agi1.agreement_identification_number
    , agi2.agreement_identification_number
    , agi1.agreement_identification_started_at
order by program_id
;
