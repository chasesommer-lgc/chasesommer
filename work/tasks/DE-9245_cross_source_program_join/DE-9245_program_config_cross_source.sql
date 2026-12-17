-- ============================================================================
-- DE-9245: Program Configuration Query (Cross-Source Pattern)
-- ============================================================================
-- Purpose: Return program config fields for all programs, joining features
--          from ANY source (not restricted to target_audience's source)
-- 
-- Key insight: Programs have different agreement_ids per source, but share
--              the same program_external_id. This query:
--              1. Gets target_audience from B2B source (authoritative for region)
--              2. Collects ALL agreement_ids for each program_external_id
--              3. Aggregates features from ANY source using MAX/BOOL_OR
--
-- Fields (Melissa's ready list):
--   - target_audience (from B2B, feature 35)
--   - program_id (from Core)
--   - program_external_id
--   - program_name
--   - created_at
--   - requires_opt_in (feature 17)
--   - announcement_window (feature 22)
--   - pcp_strategy_id (feature 24)
--   - patient_strategy_id (feature 29)
--   - health_plan_residual_expiry_date (date type 4)
--   - requires_outbound_logo (derived from feature 56)
--   - outbound_client_logo_path (feature 56)
--
-- Environment: STAGING
-- Date: 2026-12-03
-- ============================================================================

with b2b_programs as (
    -- Get program identity and region from B2B source (source of truth for geo)
    select distinct
          upper(agi.agreement_identification_number) as program_external_id
        , agf_geo.agreement_feature_text_value as target_audience
        , agi.agreement_identification_started_at as created_at
    from ilayer.agreement_identification as agi
    inner join ilayer.agreement_feature as agf_geo
        on agf_geo.agreement_id = agi.agreement_id
        and agf_geo.is_active = true
    inner join ilayer.feature as f_geo
        on f_geo.feature_id = agf_geo.feature_id
        and f_geo.feature_subtype_id = 35  -- Geographic Target Audience
    where agi.agreement_identification_type_id = 2  -- Payer Program External Id
        and agi.source_type_id in (82, 83)  -- B2B Program US/EU
)

, all_program_agreements as (
    -- Get ALL agreement_ids for each program (across all sources)
    -- This allows us to pull features from any source that has them
    select 
          upper(agreement_identification_number) as program_external_id
        , agreement_id
        , agreement_identification_number as program_id
        , source_type_id
    from ilayer.agreement_identification
    where agreement_identification_type_id = 2  -- Payer Program External Id
)

select 
      b.target_audience
    , max(case when apa.source_type_id in (5, 2) then apa.program_id end) as program_id
    , b.program_external_id
    , max(p.program_name) as program_name
    , b.created_at
    , bool_or(agf_opt.agreement_feature_indicator) as requires_opt_in
    , max(agf_aw.agreement_feature_quantity) as announcement_window
    , max(agf_pcp.agreement_feature_text_value) as pcp_strategy_id
    , max(agf_pat.agreement_feature_text_value) as patient_strategy_id
    , max(agd.agreement_date_value) as health_plan_residual_expiry_date
    , case when max(agf_logo.agreement_feature_text_value) is not null then true else false end as requires_outbound_logo
    , max(agf_logo.agreement_feature_text_value) as outbound_client_logo_path
from b2b_programs as b
inner join all_program_agreements as apa
    on apa.program_external_id = b.program_external_id
left join ilayer.program as p
    on p.agreement_id = apa.agreement_id
    and p.is_active = true
-- requires_opt_in (feature 17)
left join ilayer.agreement_feature as agf_opt
    on agf_opt.agreement_id = apa.agreement_id
    and agf_opt.is_active = true
left join ilayer.feature as f_opt
    on f_opt.feature_id = agf_opt.feature_id
    and f_opt.feature_subtype_id = 17
-- announcement_window (feature 22)
left join ilayer.agreement_feature as agf_aw
    on agf_aw.agreement_id = apa.agreement_id
    and agf_aw.is_active = true
left join ilayer.feature as f_aw
    on f_aw.feature_id = agf_aw.feature_id
    and f_aw.feature_subtype_id = 22
-- pcp_strategy_id (feature 24)
left join ilayer.agreement_feature as agf_pcp
    on agf_pcp.agreement_id = apa.agreement_id
    and agf_pcp.is_active = true
left join ilayer.feature as f_pcp
    on f_pcp.feature_id = agf_pcp.feature_id
    and f_pcp.feature_subtype_id = 24
-- patient_strategy_id (feature 29)
left join ilayer.agreement_feature as agf_pat
    on agf_pat.agreement_id = apa.agreement_id
    and agf_pat.is_active = true
left join ilayer.feature as f_pat
    on f_pat.feature_id = agf_pat.feature_id
    and f_pat.feature_subtype_id = 29
-- outbound_client_logo_path (feature 56)
left join ilayer.agreement_feature as agf_logo
    on agf_logo.agreement_id = apa.agreement_id
    and agf_logo.is_active = true
left join ilayer.feature as f_logo
    on f_logo.feature_id = agf_logo.feature_id
    and f_logo.feature_subtype_id = 56
-- health_plan_residual_expiry_date (date type 4)
left join ilayer.agreement_date as agd
    on agd.agreement_id = apa.agreement_id
    and agd.agreement_date_type_id = 4
    and agd.is_active = true
group by 
      b.target_audience
    , b.program_external_id
    , b.created_at
order by b.target_audience, b.program_external_id
;


-- ============================================================================
-- TEST: Run for specific programs
-- ============================================================================
-- Add this WHERE clause before GROUP BY to test specific programs:
-- where b.program_external_id in (
--       'B18F1C43-4FBA-4074-B667-52C029B6648D'  -- United Health (US per geo)
--     , '8F9030BB-35D7-4145-AF77-37EF1247E38B'  -- QA Automation (US per geo)
--     , '3A7294E2-1164-43E8-AEBD-859CB84A711F'  -- TestProgramNoDefault (EU per geo)
-- )
