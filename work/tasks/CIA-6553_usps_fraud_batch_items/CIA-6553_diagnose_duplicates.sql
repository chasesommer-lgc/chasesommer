-- CIA-6553: Diagnose where duplicates come from
-- Run each query separately to understand the multiplication factor at each join

-- STEP 1: How many shipments match the mailer ID filter?
-- Expected: This is the base count
with shipments_with_mailer_id as (
    select
        e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16
    where e_shipment.event_subtype_id = 3
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'
)
select 
    'Step 1: shipments_with_mailer_id' as step,
    count(*) as total_rows,
    count(distinct shipment_id) as distinct_shipments,
    count(distinct inbound_tracking_number) as distinct_tracking_nums,
    count(distinct shipment_component_id) as distinct_components
from shipments_with_mailer_id;

-- STEP 2: Do shipments have multiple shipment components (items)?
-- If total_rows > distinct_shipments, then YES - one shipment has multiple items
with shipments_with_mailer_id as (
    select
        e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16
    where e_shipment.event_subtype_id = 3
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'
)
select 
    shipment_id,
    count(*) as component_count
from shipments_with_mailer_id
group by shipment_id
having count(*) > 1
limit 10;

-- STEP 3: After joining to batch_items, what's the row count?
-- This shows if one shipment component links to multiple batch items
with shipments_with_mailer_id as (
    select
        e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16
    where e_shipment.event_subtype_id = 3
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'
)
, batch_items as (
    select
        swm.inbound_tracking_number
        , pbii.product_batch_item_identification_number as barcode
        , ec_batch.event_component_id as batch_component_id
    from shipments_with_mailer_id as swm
    inner join ilayer.event_component_related as ecr
        on ecr.event_component_related_id = swm.shipment_component_id
        and ecr.is_active = true
    inner join ilayer.event_component as ec_batch
        on ec_batch.event_component_id = ecr.event_component_id
        and ec_batch.event_component_type_id = 3
    inner join ilayer.event_component_product_batch_item as ecpbi
        on ecpbi.event_component_id = ec_batch.event_component_id
    inner join ilayer.product_batch_item as pb
        on pb.product_batch_item_id = ecpbi.product_batch_item_id
    inner join ilayer.product_batch_item_identification as pbii
        on pbii.product_batch_item_id = pb.product_batch_item_id
        and pbii.product_batch_item_identification_type_id = 2
)
select 
    'Step 3: batch_items' as step,
    count(*) as total_rows,
    count(distinct inbound_tracking_number) as distinct_tracking_nums,
    count(distinct barcode) as distinct_barcodes,
    count(distinct inbound_tracking_number || '|' || barcode) as distinct_pairs
from batch_items;

-- STEP 4: The key question - how many duplicates exist in batch_items?
-- If total_rows >> distinct_pairs, we have duplicates
with shipments_with_mailer_id as (
    select
        e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16
    where e_shipment.event_subtype_id = 3
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'
)
, batch_items as (
    select
        swm.inbound_tracking_number
        , pbii.product_batch_item_identification_number as barcode
    from shipments_with_mailer_id as swm
    inner join ilayer.event_component_related as ecr
        on ecr.event_component_related_id = swm.shipment_component_id
        and ecr.is_active = true
    inner join ilayer.event_component as ec_batch
        on ec_batch.event_component_id = ecr.event_component_id
        and ec_batch.event_component_type_id = 3
    inner join ilayer.event_component_product_batch_item as ecpbi
        on ecpbi.event_component_id = ec_batch.event_component_id
    inner join ilayer.product_batch_item as pb
        on pb.product_batch_item_id = ecpbi.product_batch_item_id
    inner join ilayer.product_batch_item_identification as pbii
        on pbii.product_batch_item_id = pb.product_batch_item_id
        and pbii.product_batch_item_identification_type_id = 2
)
select 
    inbound_tracking_number,
    barcode,
    count(*) as duplicate_count
from batch_items
group by inbound_tracking_number, barcode
having count(*) > 1
order by count(*) desc
limit 20;

-- STEP 5: Investigate WHY duplicates exist - is it multiple shipment components per shipment?
with shipments_with_mailer_id as (
    select
        e_shipment.event_id as shipment_id
        , ei.event_identification_number as inbound_tracking_number
        , ec_shipment.event_component_id as shipment_component_id
    from ilayer.event as e_shipment
    inner join ilayer.event_identification as ei
        on ei.event_id = e_shipment.event_id
        and ei.event_identification_type_id = 37
        and ei.is_active = true
    inner join ilayer.event_component as ec_shipment
        on ec_shipment.event_id = e_shipment.event_id
        and ec_shipment.event_component_type_id = 16
    where e_shipment.event_subtype_id = 3
        and substring(ei.event_identification_number, 6, 9) = '903511286'
        and e_shipment.event_started_at >= '2025-05-01'
        and e_shipment.event_started_at < '2026-11-19'
)
select 
    'Shipments with multiple components' as metric,
    count(distinct shipment_id) as count
from shipments_with_mailer_id
where shipment_id in (
    select shipment_id 
    from shipments_with_mailer_id 
    group by shipment_id 
    having count(*) > 1
);
