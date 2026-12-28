-- =============================================================================
-- DSRBI-3204: Return TAT - Final Delivery Queries (All Kits)
-- =============================================================================
-- Purpose: Return turnaround time for ALL kits with USPS Ground Advantage
--          Formats match stakeholder's existing reports
--          Last 365 days of data
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3204
--   Confluence: https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6576996369
--
-- Author: Chase Sommer
-- Created: 2026-12-23
-- =============================================================================


-- =============================================================================
-- QUERY 1: By Zone - ALL kits with zone data from USPS billing
-- =============================================================================

with raw_data as (

    select
          ecv_z.event_class_value_description as zone
        , tk.code as test_kit_code
        , tk.name as test_kit_name
        , round(datediff(minute, coalesce(ed_scan.event_date_value, s.pickup_time), s.delivery_time) / 1440.0, 2) as return_tat_days
    from ilayer.event as e
    inner join ilayer.event_class as ec_dir
        on e.event_id = ec_dir.event_id
        and ec_dir.event_class_schema_id = 27  -- direction
        and ec_dir.is_active = true
    inner join ilayer.event_class as ec_mc
        on e.event_id = ec_mc.event_id
        and ec_mc.event_class_schema_id = 29  -- mail class
        and ec_mc.is_active = true
    inner join ilayer.event_class_value as ecv_mc
        on ec_mc.event_class_value_id = ecv_mc.event_class_value_id
    inner join ilayer.event_identification as ei
        on e.event_id = ei.event_id
        and ei.event_identification_type_id = 54  -- PIC/tracking
        and ei.is_active = true
    left join ilayer.event_class as ec_z
        on e.event_id = ec_z.event_id
        and ec_z.event_class_schema_id = 40  -- assessed zone
        and ec_z.is_active = true
    left join ilayer.event_class_value as ecv_z
        on ec_z.event_class_value_id = ecv_z.event_class_value_id
    left join ilayer.event_date as ed_scan
        on e.event_id = ed_scan.event_id
        and ed_scan.event_date_type_id = 48  -- earliest scan
        and ed_scan.is_active = true
    inner join sqlrds_us.core_dbo_shipment as s
        on ei.event_identification_number = s.tracking_number
        and s.direction = 1  -- return
        and s.dtc000 is null
    inner join sqlrds_us.core_dbo_batch_item as bi
        on s.shipment_id = bi.shipment_id
        and bi.dtc000 is null
    inner join sqlrds_us.core_dbo_batch as b
        on bi.batch_id = b.batch_id
    inner join sqlrds_us.core_dbo_test_kit as tk
        on tk.test_kit_id = coalesce(bi.test_kit_id, b.test_kit_id)
    where 1=1
        and e.source_type_id = 64  -- USPS
        and e.event_subtype_id = 38  -- Shipment
        and ec_dir.event_class_value_id = 256  -- inbound
        and lower(ecv_mc.event_class_value_description) like '%ground advantage%return%'
        and coalesce(ed_scan.event_date_value, s.pickup_time) >= dateadd(day, -365, current_date)
        and s.delivery_time is not null
        and ecv_z.event_class_value_description is not null

)

select
      coalesce(zone, 'Grand Total') as "Zone"
    , round(sum(return_tat_days * 1.0) / count(*), 2) as "True Weighted Avg"
    , round(avg(return_tat_days), 2) as "Avg Return TAT Days"
    , count(*) as "Returned Volume"
from raw_data
where return_tat_days >= 0
    and return_tat_days <= 30
group by rollup(zone)
order by
      case when zone is null then 1 else 0 end
    , zone
;


-- =============================================================================
-- QUERY 2: By Test Kit with TAT Buckets (counts) - ALL kits
-- =============================================================================

with raw_data as (

    select
          tk.code as test_kit_code
        , tk.name as test_kit_name
        , round(datediff(minute, s.pickup_time, s.delivery_time) / 1440.0, 2) as return_tat_days
    from sqlrds_us.core_dbo_shipment as s
    inner join sqlrds_us.core_dbo_batch_item as bi
        on s.shipment_id = bi.shipment_id
        and bi.dtc000 is null
    inner join sqlrds_us.core_dbo_batch as b
        on bi.batch_id = b.batch_id
    inner join sqlrds_us.core_dbo_test_kit as tk
        on tk.test_kit_id = coalesce(bi.test_kit_id, b.test_kit_id)
    where 1=1
        and s.direction = 1  -- return
        and s.dtc000 is null
        and s.pickup_time >= dateadd(day, -365, current_date)
        and s.delivery_time is not null
        -- Ground Advantage tracking prefixes
        and (s.tracking_number like '9202090265%' or s.tracking_number like '9221990351%')

)

select
      test_kit_name as "Test Kit Name"
    , count(*) as "Total Volume"
    , sum(case when return_tat_days >= 7 and return_tat_days < 8 then 1 else 0 end) as "7-8 Days"
    , sum(case when return_tat_days >= 8 and return_tat_days < 9 then 1 else 0 end) as "8-9 Days"
    , sum(case when return_tat_days >= 9 and return_tat_days < 10 then 1 else 0 end) as "9-10 Days"
    , sum(case when return_tat_days >= 10 then 1 else 0 end) as "10+ Days"
    , sum(case when return_tat_days > 7 then 1 else 0 end) as "Total > 7 Days"
    , round(sum(return_tat_days) / count(*), 2) as "Weighted Avg TAT"
    , round(avg(return_tat_days), 2) as "Average Total TAT"
from raw_data
where return_tat_days >= 0
    and return_tat_days <= 30
group by test_kit_name
order by count(*) desc
;


-- =============================================================================
-- QUERY 3: By Test Kit with TAT Buckets (percentages) - ALL kits
-- =============================================================================

with raw_data as (

    select
          tk.code as test_kit_code
        , tk.name as test_kit_name
        , round(datediff(minute, s.pickup_time, s.delivery_time) / 1440.0, 2) as return_tat_days
    from sqlrds_us.core_dbo_shipment as s
    inner join sqlrds_us.core_dbo_batch_item as bi
        on s.shipment_id = bi.shipment_id
        and bi.dtc000 is null
    inner join sqlrds_us.core_dbo_batch as b
        on bi.batch_id = b.batch_id
    inner join sqlrds_us.core_dbo_test_kit as tk
        on tk.test_kit_id = coalesce(bi.test_kit_id, b.test_kit_id)
    where 1=1
        and s.direction = 1
        and s.dtc000 is null
        and s.pickup_time >= dateadd(day, -365, current_date)
        and s.delivery_time is not null
        and (s.tracking_number like '9202090265%' or s.tracking_number like '9221990351%')
        and round(datediff(minute, s.pickup_time, s.delivery_time) / 1440.0, 2) between 0 and 30

)

select
      test_kit_name as "Test Kit Name"
    , count(*) as "Total Volume"
    , round(100.0 * sum(case when return_tat_days >= 7 and return_tat_days < 8 then 1 else 0 end) / count(*), 2) as "7-8 Days (%)"
    , round(100.0 * sum(case when return_tat_days >= 8 and return_tat_days < 9 then 1 else 0 end) / count(*), 2) as "8-9 Days (%)"
    , round(100.0 * sum(case when return_tat_days >= 9 and return_tat_days < 10 then 1 else 0 end) / count(*), 2) as "9-10 Days (%)"
    , round(100.0 * sum(case when return_tat_days >= 10 then 1 else 0 end) / count(*), 2) as "10+ Days (%)"
    , round(100.0 * sum(case when return_tat_days > 7 then 1 else 0 end) / count(*), 2) as "Total > 7 Days (%)"
from raw_data
group by test_kit_name
order by count(*) desc
;
