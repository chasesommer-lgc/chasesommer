-- =============================================================================
-- DSRBI-3204: HPV/HPVX Return Turnaround Time (Refresh December 2026)
-- =============================================================================
-- Purpose: Refresh transit time data for HPV kits with USPS Ground Advantage
--          Return shipping, by zone
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3204
--
-- Author: Chase Sommer
-- Created: 2026-09-14 (original)
-- Refreshed: 2026-12-23 (HPV/HPVX only per Choleshwar's request)
--
-- Notes:
--   - HPVX (Onclarity HPV Test) has 35K shipments but NO data in USPS billing
--     feed — their tracking numbers don't appear in iLayer USPS events
--   - Only HPVT and HPVT2 have USPS Ground Advantage Return data
-- =============================================================================

-- one row per return kit
with final as (

    select
          'LGC-' || to_char(bi.barcoded_id, 'fm0000-0000-0000') as lgc_barcode
        , ei.event_identification_number as tracking_number
        , ecv_z.event_class_value_description as zone
        , tk.name as test_kit_name
        , tk.code as test_kit_code
        -- return TAT = first scan/pickup → delivery (in fractional days)
        , round(datediff(minute, coalesce(ed_scan.event_date_value, s.pickup_time), s.delivery_time) / 1440.0, 1) as return_tat_days
        , ecv_mc.event_class_value_description as mail_class
    from ilayer.event as e
    -- direction = inbound (256)
    inner join ilayer.event_class as ec_dir
        on e.event_id = ec_dir.event_id
        and ec_dir.event_class_schema_id = 27  -- direction
        and ec_dir.is_active = true
    -- mail class (ground advantage return)
    inner join ilayer.event_class as ec_mc
        on e.event_id = ec_mc.event_id
        and ec_mc.event_class_schema_id = 29  -- mail class
        and ec_mc.is_active = true
    inner join ilayer.event_class_value as ecv_mc
        on ec_mc.event_class_value_id = ecv_mc.event_class_value_id
    -- tracking number (PIC)
    inner join ilayer.event_identification as ei
        on e.event_id = ei.event_id
        and ei.event_identification_type_id = 54  -- PIC / tracking number
        and ei.is_active = true
    -- assessed zone (optional)
    left join ilayer.event_class as ec_z
        on e.event_id = ec_z.event_id
        and ec_z.event_class_schema_id = 40  -- assessed zone
        and ec_z.is_active = true
    left join ilayer.event_class_value as ecv_z
        on ec_z.event_class_value_id = ecv_z.event_class_value_id
    -- earliest scan date from USPS
    left join ilayer.event_date as ed_scan
        on e.event_id = ed_scan.event_id
        and ed_scan.event_date_type_id = 48  -- earliest scan
        and ed_scan.is_active = true
    -- core shipment for pickup/delivery times
    inner join sqlrds_us.core_dbo_shipment as s
        on ei.event_identification_number = s.tracking_number
        and s.direction = 1  -- return
        and s.dtc000 is null
    -- batch item for test kit linkage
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
        -- HPV kits only
        and (lower(tk.name) like '%hpv%' or lower(tk.code) like '%hpv%')
        and s.delivery_time is not null

)

-- aggregated with rollups
select
      coalesce(zone, 'All Zones') as "Zone"
    , coalesce(test_kit_code, 'All Kits') as "Test Kit Code"
    , coalesce(test_kit_name, 'All Kits') as "Test Kit Name"
    , round(avg(return_tat_days), 1) as "Avg Return TAT (Days)"
    , count(*) as "Volume"
from final
where return_tat_days >= 0
group by grouping sets (
      ()                                    -- overall total
    , (zone)                                -- by zone only
    , (zone, test_kit_code, test_kit_name)  -- by zone + test kit
)
order by
      case when zone is null then 0 else 1 end
    , zone
    , case when test_kit_code is null then 0 else 1 end
    , "Volume" desc
;
