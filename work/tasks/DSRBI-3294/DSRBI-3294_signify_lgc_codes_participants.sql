-- DSRBI-3294: Signify Client Data Request
-- Pull LGC codes from all 2026 Signify programs with corresponding ParticipantId
-- Author: Data Science Team
-- Date: 2026-11-16
--
-- KEY TYPE IDS:
--   event_subtype_id = 1: Core Opt-in
--   event_subtype_id = 4: Core Registration
--   event_related_reason_type_id = 2: Main Event
--   event_party_role_type_id = 17: Patient
--   event_component_type_id = 3: Core Batch Item
--   event_component_type_id = 4: Registration Item
--   party_identification_type_id = 1: Core Patient Id
--   party_identification_type_id = 41: Order Flow Participant Id
--   party_identification_type_id = 79: Order Flow Participant External Id
--   party_identification_type_id = 89: Order Flow Program Participant Id
--   product_batch_item_identification_type_id = 2: Barcoded Id
--   agreement_identification_type_id = 1: Payer Program Id
--   party_agreement_role_type_id = 4: Reseller

with signify_programs as (
    -- Get all 2026 Signify programs
    select distinct
        ai.agreement_identification_number as payer_program_id
        , prog.program_id
        , prog.program_name
        , prog.agreement_id
        , org.organization_name as reseller_name
    from ilayer.program as prog
    inner join ilayer.agreement_identification as ai 
        on ai.agreement_id = prog.agreement_id
        and ai.agreement_identification_type_id = 1  -- Payer Program Id
        and ai.is_active = true
    left join ilayer.party_agreement as pa 
        on pa.agreement_id = prog.agreement_id 
        and pa.party_agreement_role_type_id = 4  -- Reseller
        and pa.is_active = true
    left join ilayer.organization as org 
        on org.party_id = pa.party_id 
        and org.is_active = true
    where prog.is_active = true
        and (
            prog.program_name ilike '%SIGNIFY%'
            or org.organization_name ilike '%SIGNIFY%'
        )
        -- 2026 programs: program open in 2026 or still active during 2026
        and (
            extract(year from prog.program_open_date) = 2026
            or (prog.program_open_date <= '2026-12-31' 
                and (prog.program_close_date is null or prog.program_close_date >= '2026-01-01'))
        )
)

, optin_events as (
    -- Get opt-in events linked to Signify programs
    select 
        sp.payer_program_id
        , sp.program_name
        , sp.reseller_name
        , e_optin.event_id as optin_event_id
        , e_optin.host_event_number as optin_id
        , e_optin.event_started_at as optin_date
    from signify_programs as sp
    inner join ilayer.event_agreement as ea 
        on ea.agreement_id = sp.agreement_id 
        and ea.is_active = true
    inner join ilayer.event as e_optin 
        on e_optin.event_id = ea.event_id
        and e_optin.event_subtype_id = 1  -- Core Opt-in
    where e_optin.event_started_at >= '2026-01-01'  -- 2026 activity
)

, registration_events as (
    -- Get registration events linked to opt-ins via event_related
    select 
        oe.optin_event_id
        , oe.payer_program_id
        , oe.program_name
        , oe.reseller_name
        , oe.optin_date
        , e_reg.event_id as registration_event_id
    from optin_events as oe
    left join ilayer.event_related as er 
        on er.event_id = oe.optin_event_id
        and er.event_related_reason_type_id = 2  -- Main Event
        and er.is_active = true
    left join ilayer.event as e_reg 
        on e_reg.event_id = er.event_related_id
        and e_reg.event_subtype_id = 4  -- Core Registration
)

, batch_items as (
    -- Get batch items linked via registration item → batch item component relationship
    select 
        re.optin_event_id
        , re.payer_program_id
        , re.program_name
        , re.reseller_name
        , re.optin_date
        , re.registration_event_id
        , pbii.product_batch_item_identification_number as barcoded_id
    from registration_events as re
    left join ilayer.event_component as ec_reg_item 
        on ec_reg_item.event_id = re.registration_event_id
        and ec_reg_item.event_component_type_id = 4  -- Registration Item
    left join ilayer.event_component_related as ecr 
        on ecr.event_component_id = ec_reg_item.event_component_id
        and ecr.is_active = true
    left join ilayer.event_component as ec_batch_item 
        on ec_batch_item.event_component_id = ecr.event_component_related_id
        and ec_batch_item.event_component_type_id = 3  -- Core Batch Item
    left join ilayer.event_component_product_batch_item as ecpbi 
        on ecpbi.event_component_id = ec_batch_item.event_component_id
    left join ilayer.product_batch_item as pbi 
        on pbi.product_batch_item_id = ecpbi.product_batch_item_id
    left join ilayer.product_batch_item_identification as pbii 
        on pbii.product_batch_item_id = pbi.product_batch_item_id
        and pbii.product_batch_item_identification_type_id = 2  -- Barcoded Id
)

, patient_parties as (
    -- Get patient party_id from registration or opt-in event
    select 
        bi.optin_event_id
        , bi.payer_program_id
        , bi.program_name
        , bi.reseller_name
        , bi.optin_date
        , bi.barcoded_id
        , ep.party_id as patient_party_id
    from batch_items as bi
    inner join ilayer.event_party as ep 
        on ep.event_id = coalesce(bi.registration_event_id, bi.optin_event_id)
        and ep.event_party_role_type_id = 17  -- Patient
        and ep.is_active = true
)

, party_identifications as (
    -- Normalize party identifications into rows, then pivot
    select 
        pp.optin_event_id
        , pp.payer_program_id
        , pp.program_name
        , pp.reseller_name
        , pp.optin_date
        , pp.barcoded_id
        , pp.patient_party_id
        , max(case when pi.party_identification_type_id = 89  -- Order Flow Program Participant Id
            then pi.party_identification_number end) as order_flow_program_participant_id
        , max(case when pi.party_identification_type_id = 79  -- Order Flow Participant External Id
            then pi.party_identification_number end) as order_flow_participant_external_id
        , max(case when pi.party_identification_type_id = 41  -- Order Flow Participant Id
            then pi.party_identification_number end) as order_flow_participant_id
        , max(case when pi.party_identification_type_id = 1   -- Core Patient Id
            then pi.party_identification_number end) as core_patient_id
    from patient_parties as pp
    left join ilayer.party_identification as pi 
        on pi.party_id = pp.patient_party_id
        and pi.party_identification_type_id in (1, 41, 79, 89)
        and pi.is_active = true
    group by 
        pp.optin_event_id
        , pp.payer_program_id
        , pp.program_name
        , pp.reseller_name
        , pp.optin_date
        , pp.barcoded_id
        , pp.patient_party_id
)

select 
    -- LGC Code formatted: LGC-0000-0000-0000
    replace(concat('LGC-', to_char(barcoded_id, '0000-0000-0000')), ' ', '') as lgc_code
    
    -- ParticipantId: Use the most specific participant ID available
    , coalesce(
        order_flow_program_participant_id
        , order_flow_participant_external_id
        , order_flow_participant_id
        , core_patient_id
    ) as participant_id
    
    -- Additional context for the report
    , payer_program_id
    , program_name
    , reseller_name
    , date(optin_date) as optin_date

from party_identifications

where barcoded_id is not null  -- Only include records with LGC codes

order by 
    program_name
    , optin_date
    , lgc_code
;
