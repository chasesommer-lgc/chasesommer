-- =============================================================================
-- DSRBI-3204: HPV/HPVX Return Turnaround Time (Core Only - No Zone)
-- =============================================================================
-- Purpose: Get return TAT for ALL HPV kits including HPVX using Core data only
--          (Zone data not available for HPVX — their tracking numbers aren't
--          in the iLayer USPS billing feed)
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3204
--
-- Author: Chase Sommer
-- Created: 2026-12-23
--
-- Notes:
--   - This query uses Core data only, so it works for ALL HPV kits
--   - HPVX tracking numbers (prefix 9221990351) are NOT in iLayer USPS billing
--   - Zone breakdown NOT available in this version
-- =============================================================================

with final as (

    select
          'LGC-' || to_char(bi.barcoded_id, 'fm0000-0000-0000') as lgc_barcode
        , s.tracking_number
        , tk.name as test_kit_name
        , tk.code as test_kit_code
        -- return TAT = pickup → delivery (in fractional days)
        , round(datediff(minute, s.pickup_time, s.delivery_time) / 1440.0, 1) as return_tat_days
    from sqlrds_us.core_dbo_shipment as s
    inner join sqlrds_us.core_dbo_batch_item as bi
        on s.shipment_id = bi.shipment_id
        and bi.dtc000 is null
    inner join sqlrds_us.core_dbo_batch as b
        on bi.batch_id = b.batch_id
    inner join sqlrds_us.core_dbo_test_kit as tk
        on tk.test_kit_id = coalesce(bi.test_kit_id, b.test_kit_id)
    where 1=1
        and s.direction = 1  -- return shipment
        and s.dtc000 is null
        and s.pickup_time >= dateadd(day, -365, current_date)
        and s.delivery_time is not null
        -- HPV kits only
        and (lower(tk.name) like '%hpv%' or lower(tk.code) like '%hpv%')
        -- Ground Advantage tracking numbers (both prefixes)
        and (
            s.tracking_number like '9202090265%'  -- standard GA returns
            or s.tracking_number like '9221990351%'  -- HPVX GA returns
        )

)

-- aggregated by test kit
select
      coalesce(test_kit_code, 'All Kits') as "Test Kit Code"
    , coalesce(test_kit_name, 'All Kits') as "Test Kit Name"
    , round(avg(return_tat_days), 1) as "Avg Return TAT (Days)"
    , round(percentile_cont(0.5) within group (order by return_tat_days), 1) as "Median Return TAT (Days)"
    , round(min(return_tat_days), 1) as "Min TAT"
    , round(max(return_tat_days), 1) as "Max TAT"
    , count(*) as "Volume"
from final
where return_tat_days >= 0
    and return_tat_days <= 30  -- filter outliers
group by grouping sets (
      ()                                    -- overall total
    , (test_kit_code, test_kit_name)        -- by test kit
)
order by
      case when test_kit_code is null then 0 else 1 end
    , "Volume" desc
;
