-- CIA-6553: USPS Fraud - Report of BatchItems with Inbound Tracking Numbers with specific USPS Mailer ID (MID)
-- Purpose: Exhaustive list of Inbound Tracking Numbers + Barcodes containing Mailer ID "903511286"
--          EXCLUDING registrations in Results Available status (tracking number already used)
-- 
-- Mailer ID "903511286" is always digits 6-14 of an Inbound Tracking Number
-- Example: 92022903511286XXXXXXXX (the Mailer ID is characters 6-14, using 1-based indexing)
--
-- Date range: May 1, 2025 to November 18, 2026 (shipment date)
--
-- KEY TYPE IDS:
-- event_subtype_id 3 = Core Shipment
-- event_subtype_id 4 = Core Registration
-- event_component_type_id 3 = Core Batch Item
-- event_component_type_id 4 = Core Registration Item
-- event_component_type_id 16 = Core Shipment Item
-- event_identification_type_id 37 = Core Shipment Inbound Tracking Number
-- product_batch_item_identification_type_id 2 = Barcoded Id
-- event_status_type_id 60, 130 = Results Available (US, EU)
-- event_status_type_id 63, 133 = Results Frozen - Approved By Physician (US, EU)

with shipments_with_mailer_id as (
    -- Shipments with the target Mailer ID in their inbound tracking number
    select
          e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37  -- Core Shipment Inbound Tracking Number
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16  -- Core Shipment Item
    where e_shipment.event_subtype_id = 3  -- Core Shipment
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'  -- Up to and including Nov 18, 2026
)

, batch_items as (
    -- Link shipment items back to batch items and get barcode
    select
          swm.inbound_tracking_number
        , pbii.product_batch_item_identification_number as barcode
        , ec_batch.event_component_id as batch_component_id
    from shipments_with_mailer_id as swm
    inner join ilayer.event_component_related as ecr
        on ecr.event_component_related_id = swm.shipment_component_id  -- shipment item is TARGET
        and ecr.is_active = true
    inner join ilayer.event_component as ec_batch
        on ec_batch.event_component_id = ecr.event_component_id  -- batch item is SOURCE
        and ec_batch.event_component_type_id = 3  -- Core Batch Item
    inner join ilayer.event_component_product_batch_item as ecpbi
        on ecpbi.event_component_id = ec_batch.event_component_id
    inner join ilayer.product_batch_item as pb
        on pb.product_batch_item_id = ecpbi.product_batch_item_id
    inner join ilayer.product_batch_item_identification as pbii
        on pbii.product_batch_item_id = pb.product_batch_item_id
        and pbii.product_batch_item_identification_type_id = 2  -- Barcoded Id
)

, pairs_to_exclude as (
    -- Find all tracking_number + barcode pairs that have ANY Results Available registration
    -- Must exclude at the PAIR level, not batch_component level, because the same pair
    -- can appear via multiple batch_component paths (one with registration, one without)
    select distinct
          bi.inbound_tracking_number
        , bi.barcode
    from batch_items as bi
    inner join ilayer.event_component_related as ecr
        on ecr.event_component_related_id = bi.batch_component_id
        and ecr.is_active = true
    inner join ilayer.event_component as ec_reg_item
        on ec_reg_item.event_component_id = ecr.event_component_id
        and ec_reg_item.event_component_type_id = 4  -- Core Registration Item
    inner join ilayer.event as e_reg
        on e_reg.event_id = ec_reg_item.event_id
        and e_reg.event_subtype_id = 4  -- Core Registration
    inner join ilayer.event_status as es
        on es.event_id = e_reg.event_id
        and es.is_active = true
        and es.event_status_type_id in (
            60, 130,  -- Results Available (US, EU)
            63, 133   -- Results Frozen - Approved By Physician (US, EU)
        )
)

select distinct
      bi.inbound_tracking_number as "Inbound Tracking Number"
    , bi.barcode as "Barcode"
from batch_items as bi
where not exists (
    select 1 
    from pairs_to_exclude as pte
    where pte.inbound_tracking_number = bi.inbound_tracking_number
      and pte.barcode = bi.barcode
)
;
