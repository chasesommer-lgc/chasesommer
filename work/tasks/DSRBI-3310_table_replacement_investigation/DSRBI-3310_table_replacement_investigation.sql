-- =============================================================================
-- DSRBI-3310: Investigate Table Replacement in Diagnostic Results
-- =============================================================================
-- Purpose: Determine if diagnostic_results_biomarker (iLayer Looker view) can
--          replace dal.fct_test_result
--
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3310
--   Related: https://letsgetchecked.atlassian.net/browse/DSRBI-3090
--   Confluence: https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6554812418
--
-- Author: Chase Sommer
-- Created: 2026-12-14
-- =============================================================================


-- #############################################################################
--                              ONE-PAGER SUMMARY
-- #############################################################################

-- =============================================================================
-- PROBLEM
-- =============================================================================
-- The diagnostic_results_biomarker Looker view currently uses dal.fct_test_result 
-- as its data source. We want to migrate to iLayer tables for consistency with 
-- other views, but need to verify all required columns are available.
--
-- References:
--   - diagnostic_results_biomarker view:
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/03_derived_views/ilayer/diagnostic_results/diagnostic_results_biomarker.view.lkml
--   - fct_test_result view:
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/02_refined_views/fct_test_result.layer.lkml
--
-- Key question: Is this a 95% ready swap, or a complete rewrite?
-- =============================================================================


-- =============================================================================
-- INVESTIGATION SUMMARY
-- =============================================================================
-- Compared all 19 columns in dal.fct_test_result against iLayer availability:
--
-- | Column                      | Status        | Notes                              |
-- |-----------------------------|---------------|------------------------------------|
-- | registration_id             | NEEDS JOIN    | event_related → event_identification |
-- | test_id                     | NEEDS JOIN    | product.product_host_number        |
-- | test_code                   | ✓ Ready       | already in view                    |
-- | test_name                   | ✓ Ready       | already in view                    |
-- | color                       | ✓ Ready       | already in view                    |
-- | value                       | ✓ Ready       | already in view                    |
-- | kind                        | ✓ Ready       | already in view                    |
-- | unit                        | NEEDS JOIN    | event_component_metric_unit_type   |
-- | range_condition             | ✓ Ready       | already in view                    |
-- | range_lower_bound           | ✓ Ready       | already in view                    |
-- | range_upper_bound           | ✓ Ready       | already in view                    |
-- | range_lower_bound_inclusive | ✓ Ready       | parse from range_condition         |
-- | range_upper_bound_inclusive | ✓ Ready       | parse from range_condition         |
-- | gene                        | NEEDS JOIN    | event_component_text type 11       |
-- | genotype                    | NEEDS JOIN    | event_component_text type 13       |
-- | phenotype                   | NEEDS JOIN    | event_component_text type 19       |
-- | phenotype_description       | NEEDS JOIN    | event_component_text type 20       |
-- | region_sk                   | NEEDS DERIVE  | from source_type_id (5=US, 2=EU)   |
-- | updated_at                  | ✓ Ready       | event.event_started_at             |
--
-- Summary: 11 ready, 8 need work (7 joins + 1 derivation)
--
-- RELATED ISSUES:
--   - DSRBI-3090: Duplicate rows due to multiple reference ranges per observation
-- =============================================================================


-- =============================================================================
-- VERDICT
-- =============================================================================
-- Migration effort: ~85-90% ready
--
-- ✓ All dal.fct_test_result columns CAN be replicated from iLayer
-- ✓ The data exists, just needs expanded joins in the view
-- ! Duplicate issue (DSRBI-3090) should be addressed during migration
--
-- Recommendation: Expand diagnostic_results_biomarker view with missing joins
-- =============================================================================


-- =============================================================================
-- IMPACT ANALYSIS: DOWNSTREAM CONSUMERS
-- =============================================================================
-- If we migrate diagnostic_results_biomarker away from dal.fct_test_result,
-- these files need review/updates:
--
-- VIEWS THAT DIRECTLY USE diagnostic_results_biomarker (4 files):
--   - diagnostic_results_kit_level.view.lkml (aggregates biomarker to kit level)
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/03_derived_views/ilayer/diagnostic_results/diagnostic_results_kit_level.view.lkml
--   - imaging_events.view.lkml (joins biomarker results to imaging)
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/03_derived_views/ilayer/imaging/imaging_events.view.lkml
--   - ext_view_imaging.view.lkml (external imaging app)
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/05_views_for_external_apps/ext_view_imaging.view.lkml
--   - ext_view_imaging_hedis.view.lkml (HEDIS imaging app)
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/05_views_for_external_apps/ext_view_imaging_hedis.view.lkml
--
-- EXPLORES THAT USE fct_test_result (10+ files):
--   - exact_sciences.explore.lkml
--   - exact_provider_ordering.explore.lkml
--   - optum_biometrics_2023.explore.lkml
--   - program_health.explore.lkml
--   - customer_consult.explore.lkml
--   - commercial_results.explore.lkml
--   - Clinical_outreach.explore.lkml
--   - sales.explore.lkml
--   - ilayer_midterm_modality.explore.lkml
--   - pofo_order_flow.explore.lkml
--
-- EXTENDED/DERIVED VIEWS (3 files):
--   - fct_test_result_measures.layer.lkml (adds measures)
--   - fct_test_result_no_dependencies.view.lkml (standalone version)
--   - fct_test_result_biomarker_level.view.lkml (joins with registration)
--
-- TOTAL: ~17 files may need review if column names change
-- =============================================================================


-- =============================================================================
-- COLUMN MAPPING (quick reference)
-- =============================================================================
-- | DAL Column                  | iLayer Source                                    | Type ID |
-- |-----------------------------|--------------------------------------------------|---------|
-- | registration_id             | event_related → event_identification             | type 4  |
-- | test_id                     | product.product_host_number (biomarker product)  | -       |
-- | test_code                   | product_description.product_description_code     | -       |
-- | test_name                   | product_description.product_description          | -       |
-- | color                       | event_component_metric                           | type 63 |
-- | value (qty)                 | event_component_metric                           | type 37 |
-- | value (str)                 | event_component_metric                           | type 62 |
-- | kind                        | derived from value presence                      | -       |
-- | unit                        | event_component_metric_unit_type                 | -       |
-- | range_condition             | event_component_text                             | type 6  |
-- | range_lower_bound           | event_component_metric                           | type 36 |
-- | range_upper_bound           | event_component_metric                           | type 35 |
-- | range_*_inclusive           | parsed from range_condition brackets             | -       |
-- | gene                        | event_component_text                             | type 11 |
-- | genotype                    | event_component_text                             | type 13 |
-- | phenotype                   | event_component_text                             | type 19 |
-- | phenotype_description       | event_component_text                             | type 20 |
-- | region_sk                   | derived from source_type_id                      | -       |
-- | updated_at                  | event.event_started_at                           | -       |


-- #############################################################################
--                           DETAILED INVESTIGATION
-- #############################################################################
-- Below: individual queries showing exactly how to get each column from iLayer.
-- Use these as reference when expanding the diagnostic_results_biomarker view.
-- #############################################################################


-- =============================================================================
-- BASE QUERY STRUCTURE (all columns build on this)
-- =============================================================================
-- from ilayer.event as e                                    -- diagnostic result event
-- join ilayer.event_subtype as es 
--     on e.event_subtype_id = es.event_subtype_id 
--     and es.event_subtype_description = 'Kafka Diagnostic Result'
-- join ilayer.event_component as ec 
--     on e.event_id = ec.event_id 
--     and ec.event_component_type_id = 14                   -- observation component
-- =============================================================================


-- -----------------------------------------------------------------------------
-- registration_id
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.registration_id
-- iLayer: event_related → registration event → event_identification type 4

select
      ec.event_component_host_number as observation_id
    , ei_reg.event_identification_number as registration_id
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
-- join to registration via event_related
join ilayer.event_related as er 
    on er.event_id = e.event_id 
    and er.event_related_reason_type_id = 1  -- Follow-up
    and er.is_active = true
join ilayer.event as e_reg 
    on e_reg.event_id = er.event_related_id 
    and e_reg.event_subtype_id = 4  -- Core Registration
join ilayer.event_identification as ei_reg 
    on ei_reg.event_id = e_reg.event_id 
    and ei_reg.event_identification_type_id = 4  -- Core Registration Id
limit 5
;


-- -----------------------------------------------------------------------------
-- test_id
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.test_id
-- iLayer: product.product_host_number (the biomarker product's internal ID)

select
      ec.event_component_host_number as observation_id
    , p.product_host_number as test_id
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
join ilayer.event_component_product as ecp 
    on ecp.event_component_id = ec.event_component_id 
    and ecp.is_active = true
join ilayer.product as p 
    on p.product_id = ecp.product_id
limit 5
;


-- -----------------------------------------------------------------------------
-- test_code (biomarker_code)
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.test_code
-- iLayer: product_description.product_description_code

select
      ec.event_component_host_number as observation_id
    , pd.product_description_code as test_code
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
join ilayer.event_component_product as ecp 
    on ecp.event_component_id = ec.event_component_id 
    and ecp.is_active = true
join ilayer.product_description as pd 
    on pd.product_id = ecp.product_id
limit 5
;


-- -----------------------------------------------------------------------------
-- test_name (biomarker_name)
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.test_name
-- iLayer: product_description.product_description

select
      ec.event_component_host_number as observation_id
    , pd.product_description as test_name
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
join ilayer.event_component_product as ecp 
    on ecp.event_component_id = ec.event_component_id 
    and ecp.is_active = true
join ilayer.product_description as pd 
    on pd.product_id = ecp.product_id
limit 5
;


-- -----------------------------------------------------------------------------
-- color
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.color
-- iLayer: event_component_metric type 63

select
      ec.event_component_host_number as observation_id
    , ecm.event_component_metric_text_value as color
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm 
    on ecm.event_component_id = ec.event_component_id 
    and ecm.event_component_metric_type_id = 63  -- Color
    and ecm.is_active = true
limit 5
;


-- -----------------------------------------------------------------------------
-- value
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.value
-- iLayer: event_component_metric type 37 (quantity) or type 62 (string)

select
      ec.event_component_host_number as observation_id
    , coalesce(
          ecm_qty.event_component_metric_quantity_value::text
        , ecm_str.event_component_metric_text_value
      ) as value
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm_qty 
    on ecm_qty.event_component_id = ec.event_component_id 
    and ecm_qty.event_component_metric_type_id = 37  -- Value Quantity
    and ecm_qty.is_active = true
left join ilayer.event_component_metric as ecm_str 
    on ecm_str.event_component_id = ec.event_component_id 
    and ecm_str.event_component_metric_type_id = 62  -- Value String
    and ecm_str.is_active = true
limit 5
;


-- -----------------------------------------------------------------------------
-- kind
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.kind ('quantitative' or 'qualitative')
-- iLayer: derived from which metric type has a value

select
      ec.event_component_host_number as observation_id
    , case 
          when ecm_qty.event_component_metric_quantity_value is not null then 'quantitative'
          else 'qualitative'
      end as kind
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm_qty 
    on ecm_qty.event_component_id = ec.event_component_id 
    and ecm_qty.event_component_metric_type_id = 37
    and ecm_qty.is_active = true
limit 5
;


-- -----------------------------------------------------------------------------
-- unit
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.unit
-- iLayer: event_component_metric_unit_type.event_component_metric_unit_type_description

select
      ec.event_component_host_number as observation_id
    , ecmut.event_component_metric_unit_type_description as unit
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm 
    on ecm.event_component_id = ec.event_component_id 
    and ecm.event_component_metric_type_id = 37  -- Value Quantity
    and ecm.is_active = true
left join ilayer.event_component_metric_unit_type as ecmut 
    on ecmut.event_component_metric_unit_type_id = ecm.event_component_metric_unit_type_id
limit 5
;


-- -----------------------------------------------------------------------------
-- range_condition
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.range_condition
-- iLayer: event_component_text type 6
-- NOTE: This join can cause duplicates if multiple ranges exist per observation!

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as range_condition
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 6  -- Reference Range
limit 5
;


-- -----------------------------------------------------------------------------
-- range_lower_bound
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.range_lower_bound
-- iLayer: event_component_metric type 36, OR parsed from range_condition text

select
      ec.event_component_host_number as observation_id
    , ecm.event_component_metric_quantity_value as range_lower_bound
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm 
    on ecm.event_component_id = ec.event_component_id 
    and ecm.event_component_metric_type_id = 36  -- Reference Range Low
    and ecm.is_active = true
limit 5
;


-- -----------------------------------------------------------------------------
-- range_upper_bound
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.range_upper_bound
-- iLayer: event_component_metric type 35, OR parsed from range_condition text

select
      ec.event_component_host_number as observation_id
    , ecm.event_component_metric_quantity_value as range_upper_bound
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_metric as ecm 
    on ecm.event_component_id = ec.event_component_id 
    and ecm.event_component_metric_type_id = 35  -- Reference Range High
    and ecm.is_active = true
limit 5
;


-- -----------------------------------------------------------------------------
-- range_lower_bound_inclusive / range_upper_bound_inclusive
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.range_lower_bound_inclusive, range_upper_bound_inclusive
-- iLayer: parsed from range_condition text brackets ([ = inclusive, ( = exclusive)

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as range_condition
    , case 
          when left(ect.event_component_text, 1) = '[' then true
          when left(ect.event_component_text, 1) = '(' then false
          else null
      end as range_lower_bound_inclusive
    , case 
          when right(ect.event_component_text, 1) = ']' then true
          when right(ect.event_component_text, 1) = ')' then false
          else null
      end as range_upper_bound_inclusive
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 6
limit 5
;


-- -----------------------------------------------------------------------------
-- gene
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.gene
-- iLayer: event_component_text type 11

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as gene
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 11  -- Gene
limit 5
;


-- -----------------------------------------------------------------------------
-- genotype
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.genotype
-- iLayer: event_component_text type 13

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as genotype
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 13  -- Genotype
limit 5
;


-- -----------------------------------------------------------------------------
-- phenotype
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.phenotype
-- iLayer: event_component_text type 19

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as phenotype
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 19  -- Phenotype
limit 5
;


-- -----------------------------------------------------------------------------
-- phenotype_description
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.phenotype_description
-- iLayer: event_component_text type 20

select
      ec.event_component_host_number as observation_id
    , ect.event_component_text as phenotype_description
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
left join ilayer.event_component_text as ect 
    on ect.event_component_id = ec.event_component_id 
    and ect.event_component_text_type_id = 20  -- Phenotype Description
limit 5
;


-- -----------------------------------------------------------------------------
-- region_sk
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.region_sk
-- iLayer: derived from source_type_id (5 = US, 2 = EU)

select
      ec.event_component_host_number as observation_id
    , case e.source_type_id
          when 5 then 1  -- US
          when 2 then 2  -- EU
          else null
      end as region_sk
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
limit 5
;


-- -----------------------------------------------------------------------------
-- updated_at
-- -----------------------------------------------------------------------------
-- DAL: dal.fct_test_result.updated_at
-- iLayer: event.event_started_at (result date)

select
      ec.event_component_host_number as observation_id
    , e.event_started_at as updated_at
from ilayer.event as e
join ilayer.event_subtype as es 
    on e.event_subtype_id = es.event_subtype_id 
    and es.event_subtype_description = 'Kafka Diagnostic Result'
join ilayer.event_component as ec 
    on e.event_id = ec.event_id 
    and ec.event_component_type_id = 14
limit 5
;
