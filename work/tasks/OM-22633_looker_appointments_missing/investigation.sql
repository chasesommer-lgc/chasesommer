-- =============================================================================
-- OM-22633: Looker Onsite Appointments Missing for OptumBioKAHOUSETRUSTOBIOMOnSite26
-- =============================================================================
-- Purpose: Investigate why Looker shows only 1 appointment when OPA shows 19 for 
--          event 82e114d4-8212-4c8e-846c-ffffd0dae187
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/OM-22633
--
-- Author: Chase Sommer
-- Created: 2027-01-23
-- =============================================================================


-- =============================================================================
-- QUERY 1: Find the program
-- =============================================================================
-- Looking up the program by name to get IDs for further investigation

select
      pp.program_id
    , pp.name
    , pp.program_external_id
    , pp.is_active
from sqlrds_us.core_dbo_payer_program as pp
where 1=1
    and pp.name ilike '%OptumBioKAHOUSETRUSTOBIOMOnSite26%'
;
-- Result: program_id = 12371, program_external_id = A2AE4FE7-BF27-49EB-828A-117882FABCC5


-- =============================================================================
-- QUERY 2: Find the program modality (onsite screening)
-- =============================================================================
-- Get the program modality which links to appointments

select
      pm.program_modality_id
    , pm.program_modality_external_id
    , pm.program_id
    , pm.modality_type
from sqlrds_us.core_dbo_program_modality as pm
where 1=1
    and pm.program_id = 'A2AE4FE7-BF27-49EB-828A-117882FABCC5'
;
-- Result: program_modality_external_id = 99D47583-EDCF-44E1-A7DE-22B363FFD974, modality_type = OnSiteScreening


-- =============================================================================
-- QUERY 3: Count appointments in Core database
-- =============================================================================
-- How many appointments exist in the Core source system for this program modality?

select count(*) as appointment_count
from sqlrds_us.core_dbo_appointment as a
where 1=1
    and a.program_modality_external_id = '99D47583-EDCF-44E1-A7DE-22B363FFD974'
;
-- Result: 26 appointments in Core


-- =============================================================================
-- QUERY 4: Find the appointment type (site) in iLayer
-- =============================================================================
-- The "event ID" from the ticket is actually an appointment TYPE ID, not a single appointment
-- It's stored in ilayer.site_identification

select
      si.site_id
    , si.site_identification_number  -- This is the ID from the ticket
    , si.site_identification_type_id
    , sit.site_identification_type_description
from ilayer.site_identification as si
left join ilayer.site_identification_type as sit on si.site_identification_type_id = sit.site_identification_type_id
where 1=1
    and lower(si.site_identification_number) = '82e114d4-8212-4c8e-846c-ffffd0dae187'
;
-- Result: site_id = 17082914645822445552, type = "OnSite Appointment Type Id"
-- NOTE: This is NOT an event/appointment ID - it's an APPOINTMENT TYPE (the scheduled event slot)


-- =============================================================================
-- QUERY 5: Get appointment type details
-- =============================================================================
-- Verify the appointment type (site) information

select
      s.site_id
    , s.host_site_number
    , ss.site_subtype_description
    , sd.site_name
from ilayer.site as s
inner join ilayer.site_subtype as ss on s.site_subtype_id = ss.site_subtype_id
left join ilayer.site_description as sd on s.site_id = sd.site_id and sd.is_active = true
where 1=1
    and s.site_id = '17082914645822445552'
;
-- Result: site_name = "Nicole Stavrou", site_subtype = "OnSite Appointment Type"


-- =============================================================================
-- QUERY 6: Count onsite appointments in iLayer for this appointment type
-- =============================================================================
-- How many individual appointments are linked to this appointment type?

select count(distinct e_on.host_event_number) as appointment_count
from ilayer.site as site
inner join ilayer.site_subtype as site_sub_t on site.site_subtype_id = site_sub_t.site_subtype_id
                            and site_sub_t.site_subtype_description = 'OnSite Appointment Type'
inner join ilayer.site_status as ssts on ssts.site_id = site.site_id and ssts.is_active = true
inner join ilayer.event_site as es on es.site_id = site.site_id
inner join ilayer.event as e_on on es.event_id = e_on.event_id
                            and e_on.event_subtype_id = 11  -- Kafka OnSite Appointment
where 1=1
    and site.site_id = '17082914645822445552'
;
-- Result: 25 appointments exist in iLayer


-- =============================================================================
-- QUERY 7: List individual appointments with details
-- =============================================================================
-- Get details of each appointment for this appointment type

select
      e_on.event_id
    , e_on.host_event_number as appointment_id
    , e_on.event_subtype_id
    , es2.event_subtype_description
    , est.event_status_type_description as latest_status
    , e_on.event_started_at
    , e_on.created_at
from ilayer.event_site as es
inner join ilayer.event as e_on on es.event_id = e_on.event_id
left join ilayer.event_subtype as es2 on e_on.event_subtype_id = es2.event_subtype_id
left join ilayer.event_status as estat on estat.event_id = e_on.event_id and estat.is_active = true
left join ilayer.event_status_type as est on estat.event_status_type_id = est.event_status_type_id
where 1=1
    and es.site_id = '17082914645822445552'
    and e_on.event_subtype_id = 11  -- Kafka OnSite Appointment
order by e_on.created_at desc
;
-- Result: 25 rows, all with status "OnSite Appointment Scheduled By Patient"


-- =============================================================================
-- QUERY 8: Verify program linkage through modality participation
-- =============================================================================
-- Check that appointments are properly linked to the program through modality participation

with modality_participation_status as (

    select
          e_pm.event_id as program_modality_participation_id
        , es_sts.is_active
        , es_ty.event_status_type_description as modality_status_desc
    from ilayer.event as e_pm
    inner join ilayer.event_subtype as es_pm on es_pm.event_subtype_id = e_pm.event_subtype_id
                                and es_pm.event_subtype_description = 'Kafka Program Modality Participation'
    inner join ilayer.event_status as es_sts on es_sts.event_id = e_pm.event_id
    inner join ilayer.event_status_type as es_ty on es_sts.event_status_type_id = es_ty.event_status_type_id

)

, program_configuration as (

    select
          ag.agreement_id as pg_mod_ag_id
        , p.program_name as core_program_name
        , ag2.host_agreement_number as core_program_id
    from ilayer.agreement as ag
    inner join ilayer.agreement_related_status as ars on ars.agreement_id = ag.agreement_id
                                and ars.is_active = true
                                and ars.agreement_related_status_type_id = 1
                                and ars.agreement_related_reason_type_id = 4
    inner join ilayer.agreement as ag2 on ag2.agreement_id = ars.agreement_related_id
                                and ag2.agreement_subtype_id = 1
    inner join ilayer.program as p on p.agreement_id = ag2.agreement_id and p.is_active = true
    inner join ilayer.program_modality as pm on pm.agreement_id = ag.agreement_id
    where 1=1
        and ag.agreement_subtype_id = 3
        and ag.source_type_id = 22

)

-- Full simulation of Looker onsite_appointment view logic
select distinct
      e_on.host_event_number as onsite_appointment_id
    , ssts.is_active as site_status_is_active
    , pc.core_program_name as program_name
    , mps.is_active as modality_status_is_active
from ilayer.site as site
inner join ilayer.site_subtype as site_sub_t on site.site_subtype_id = site_sub_t.site_subtype_id
                            and site_sub_t.site_subtype_description = 'OnSite Appointment Type'
inner join ilayer.site_description as sd on sd.site_id = site.site_id and sd.is_active = true
inner join ilayer.site_date as sdt on sdt.site_id = sd.site_id and sdt.site_date_type_id = 2 and sdt.is_active = true
inner join ilayer.site_date as sdt2 on sdt2.site_id = sd.site_id and sdt2.site_date_type_id = 3 and sdt2.is_active = true
inner join ilayer.site_metric as sm on sm.site_id = sd.site_id and sm.site_metric_type_id = 1 and sm.is_active = true
inner join ilayer.site_status as ssts on ssts.site_id = site.site_id and ssts.source_type_id = site.source_type_id
inner join ilayer.site_locator as s_loc on site.site_id = s_loc.site_id and s_loc.is_active = true
inner join ilayer.street_address as sa on s_loc.locator_id = sa.locator_id
inner join ilayer.state as state on sa.state_id = state.state_id
inner join ilayer.site_time_zone as stz on stz.site_id = site.site_id and stz.is_active = true
inner join ilayer.time_zone as tz on tz.time_zone_id = stz.time_zone_id
inner join ilayer.event_site as es on es.site_id = site.site_id
inner join ilayer.event as e_on on es.event_id = e_on.event_id and e_on.event_subtype_id = 11
left join (
    ilayer.event_related as er1
    inner join modality_participation_status as mps on mps.program_modality_participation_id = er1.event_id
                                and mps.is_active = true
    inner join ilayer.event_agreement as ea on ea.event_id = mps.program_modality_participation_id
    inner join program_configuration as pc on pc.pg_mod_ag_id = ea.agreement_id
) on er1.event_related_id = e_on.event_id
where 1=1
    and site.site_id = '17082914645822445552'
    and ssts.is_active = true
order by onsite_appointment_id
;
-- Result: 25 appointments all correctly linked to program "OptumBioKAHOUSETRUSTOBIOMOnSite26"


-- =============================================================================
-- QUERY 9: Check patient data exists for filtering
-- =============================================================================
-- The Looker view filters on pat_det.is_patient_soft_deleted = FALSE
-- Verify all patients exist and are not soft-deleted

with appointment_patients as (

    select distinct
          pi_p.party_identification_number as core_patient_id
        , pi_p.source_type_id as patient_source_type_id
    from ilayer.event as e_on
    inner join ilayer.event_site as es on es.event_id = e_on.event_id
    left join ilayer.event_party as ep on ep.event_id = e_on.event_id
                                and ep.event_party_role_type_id = 17  -- Patient
    left join ilayer.party_identification as pi_p on pi_p.party_id = ep.party_id
                                and pi_p.party_identification_type_id = 1  -- Core Patient Id
    where 1=1
        and es.site_id = '17082914645822445552'
        and e_on.event_subtype_id = 11

)

-- Replicate patient_details derived table pattern
, patient_details_check as (

    select
          pi_p.party_identification_number as core_patient_id
        , pi_p.source_type_id as patient_source_type_id
        , case when pst.party_status_type_id = 2 then true else false end as is_patient_soft_deleted
    from ilayer.party as p
    inner join ilayer.party_identification as pi_p on pi_p.party_id = p.party_id
                                and pi_p.party_identification_type_id = 1
    inner join ilayer.party_status as pst on pst.party_id = p.party_id and pst.is_active = true
    inner join ilayer.party_subtype as ps on p.party_subtype_id = ps.party_subtype_id
                                and ps.party_subtype_description = 'Person'
    inner join ilayer.party_locator as pl on p.party_id = pl.party_id and pl.is_active = true
    inner join ilayer.locator_use_type as lut on lut.locator_use_type_id = pl.locator_use_type_id
                                and lut.locator_use_type_description = 'Patient Address'
    inner join ilayer.street_address as sa on pl.locator_id = sa.locator_id
                                and p.source_type_id = sa.source_type_id
    inner join ilayer.person as pat_det on pat_det.party_id = pi_p.party_id
                                and pat_det.is_active = true
                                and pi_p.source_type_id = pat_det.source_type_id
    where 1=1
        and pat_det.is_smoketest = false

)

select
      count(*) as total_patients
    , count(case when pdc.is_patient_soft_deleted = false then 1 end) as not_deleted_patients
    , count(case when pdc.core_patient_id is null then 1 end) as missing_from_patient_details
from appointment_patients as ap
left join patient_details_check as pdc
    on pdc.core_patient_id = ap.core_patient_id
    and pdc.patient_source_type_id = ap.patient_source_type_id
;
-- Result: 25 total, 25 not deleted, 0 missing - ALL PATIENTS ARE VALID
