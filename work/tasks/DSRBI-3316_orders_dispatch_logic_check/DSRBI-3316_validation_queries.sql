-- =============================================================================
-- DSRBI-3316: Orders to be Dispatch Dashboard - Validation Queries
-- =============================================================================
-- Purpose: Adversarial audit to validate dashboard logic against actual data
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3316
--   Dashboard: https://looker.letsgetchecked-ds.com/dashboards/647
--
-- Author: Chase Sommer
-- Created: 2026-12-22
-- =============================================================================


-- #############################################################################
-- AUDIT 1: Validate reserved_for_automated_dispatch filter values
-- #############################################################################
-- Question: Does filtering on '0' actually work? What values exist?

-- eu orders - check all values of reserved_for_automated_dispatch
select
      'EU' as region
    , reserved_for_automated_dispatch
    , count(*) as order_count
from sqlrds_eu.core_dbo_order
where status <> 6  -- same filter as dashboard (exclude cancelled)
group by 1, 2
order by 3 desc
;

-- us orders - check all values of reserved_for_automated_dispatch
select
      'US' as region
    , reserved_for_automated_dispatch
    , count(*) as order_count
from sqlrds_us.core_dbo_order
where status <> 6
group by 1, 2
order by 3 desc
;


-- #############################################################################
-- AUDIT 2: Validate the Date_Diff calculation
-- #############################################################################
-- Question: Does diff_days(preferred_dispatch_time, today) match expectations?

-- sample of orders with their delay calculation
select
      o.order_id
    , o.preferred_dispatch_time
    , current_date as today
    , datediff('day', o.preferred_dispatch_time::date, current_date) as calculated_delay_days
    , o.actual_dispatch_time
    , o.status
    , o.reserved_for_automated_dispatch
from sqlrds_us.core_dbo_order as o
where 1=1
    and o.status <> 6
    and o.reserved_for_automated_dispatch = '0'
    and o.actual_dispatch_time is null  -- not yet dispatched
    and o.preferred_dispatch_time >= '2026-01-01'  -- this year
    and o.preferred_dispatch_time <= current_date  -- overdue orders
order by calculated_delay_days desc
limit 20
;


-- #############################################################################
-- AUDIT 3: Count comparison - manual vs autobot orders
-- #############################################################################
-- Question: How many orders are manual vs automated dispatch?

-- combined view matching dashboard logic
select
      case 
          when reserved_for_automated_dispatch = '0' then 'Manual (shown on dashboard)'
          when reserved_for_automated_dispatch = '1' then 'Autobot (excluded from dashboard)'
          else 'Other value: ' || coalesce(reserved_for_automated_dispatch, 'NULL')
      end as dispatch_type
    , count(*) as order_count
    , count(case when actual_dispatch_time is null then 1 end) as pending_dispatch_count
from (
    select reserved_for_automated_dispatch, actual_dispatch_time, status, preferred_dispatch_time
    from sqlrds_eu.core_dbo_order
    where status <> 6
    union all
    select reserved_for_automated_dispatch, actual_dispatch_time, status, preferred_dispatch_time
    from sqlrds_us.core_dbo_order
    where status <> 6
) as combined
where preferred_dispatch_time >= '2026-01-01'  -- this year filter
group by 1
order by 2 desc
;


-- #############################################################################
-- AUDIT 4: Edge case - NULL or unexpected values in filter column
-- #############################################################################
-- Question: Are there NULLs or unexpected values that could slip through?

select
      'EU' as region
    , case 
          when reserved_for_automated_dispatch is null then 'NULL'
          when reserved_for_automated_dispatch = '' then 'EMPTY STRING'
          when reserved_for_automated_dispatch = '0' then '0 (manual)'
          when reserved_for_automated_dispatch = '1' then '1 (autobot)'
          else 'OTHER: ' || reserved_for_automated_dispatch
      end as value_category
    , count(*) as cnt
from sqlrds_eu.core_dbo_order
where status <> 6
group by 1, 2

union all

select
      'US' as region
    , case 
          when reserved_for_automated_dispatch is null then 'NULL'
          when reserved_for_automated_dispatch = '' then 'EMPTY STRING'
          when reserved_for_automated_dispatch = '0' then '0 (manual)'
          when reserved_for_automated_dispatch = '1' then '1 (autobot)'
          else 'OTHER: ' || reserved_for_automated_dispatch
      end as value_category
    , count(*) as cnt
from sqlrds_us.core_dbo_order
where status <> 6
group by 1, 2
order by 1, 3 desc
;


-- #############################################################################
-- AUDIT 5: Data freshness check
-- #############################################################################
-- Question: How fresh is the data? When was the last order created/dispatched?

select
      'EU' as region
    , max(dta000) as last_order_created
    , max(actual_dispatch_time) as last_dispatch
    , count(*) as total_orders
from sqlrds_eu.core_dbo_order
where status <> 6

union all

select
      'US' as region
    , max(dta000) as last_order_created
    , max(actual_dispatch_time) as last_dispatch
    , count(*) as total_orders
from sqlrds_us.core_dbo_order
where status <> 6
;


-- #############################################################################
-- AUDIT 6: Replicate exact dashboard query
-- #############################################################################
-- Question: Can we replicate the dashboard's exact output?

-- this mimics the "Orders to be dispatched All Plants" tile
select
      r.name as reseller_name
    , tk.name as test_kit_name
    , count(distinct oi.order_item_id) as kits_ordered
    , tk.code as test_kit_code
    , pp.name as payer_program_name
    , o.preferred_dispatch_time::date as preferred_dispatch_date
    , current_date as todays_date
    , datediff('day', o.preferred_dispatch_time::date, current_date) as delayed_for_days
from sqlrds_us.core_dbo_order as o
inner join sqlrds_us.core_dbo_order_item as oi
    on oi.order_id = o.order_id
inner join sqlrds_us.core_dbo_reseller as r
    on r.reseller_id = o.reseller_id
inner join sqlrds_us.core_dbo_test_kit as tk
    on tk.test_kit_id = oi.test_kit_id
left join sqlrds_us.core_dbo_payer_program as pp
    on pp.payer_program_id = oi.payer_program_id
where 1=1
    and o.reserved_for_automated_dispatch = '0'
    and oi.order_item_id is not null
    and r.name != 'TECHOPS US WALKTHROUGH'
    and o.status <> 6
    and o.actual_dispatch_time is null
    and o.preferred_dispatch_time >= '2026-01-01'
    and o.preferred_dispatch_time < '2027-01-01'
group by 1, 2, 4, 5, 6, 7, 8
order by 3 desc
limit 50
;


-- #############################################################################
-- AUDIT 7: Verify status = 6 exclusion
-- #############################################################################
-- Question: What does status 6 mean and are there orders stuck in weird states?

select
      o.status
    , count(*) as order_count
    , count(case when o.actual_dispatch_time is null then 1 end) as pending_dispatch
from sqlrds_us.core_dbo_order as o
group by 1
order by 1
;


-- #############################################################################
-- SUMMARY QUERY: Key metrics for README
-- #############################################################################

select
      'Total orders (non-cancelled, this year)' as metric
    , count(*) as value
from (
    select order_id, preferred_dispatch_time
    from sqlrds_eu.core_dbo_order where status <> 6
    union all
    select order_id, preferred_dispatch_time
    from sqlrds_us.core_dbo_order where status <> 6
) as x
where preferred_dispatch_time >= '2026-01-01'

union all

select
      'Manual dispatch (reserved=0)' as metric
    , count(*) as value
from (
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_eu.core_dbo_order where status <> 6
    union all
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_us.core_dbo_order where status <> 6
) as x
where reserved_for_automated_dispatch = '0'
    and preferred_dispatch_time >= '2026-01-01'

union all

select
      'Autobot dispatch (reserved=1)' as metric
    , count(*) as value
from (
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_eu.core_dbo_order where status <> 6
    union all
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_us.core_dbo_order where status <> 6
) as x
where reserved_for_automated_dispatch = '1'
    and preferred_dispatch_time >= '2026-01-01'

union all

select
      'NULL/Other dispatch flag' as metric
    , count(*) as value
from (
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_eu.core_dbo_order where status <> 6
    union all
    select order_id, reserved_for_automated_dispatch, preferred_dispatch_time
    from sqlrds_us.core_dbo_order where status <> 6
) as x
where (reserved_for_automated_dispatch is null 
       or reserved_for_automated_dispatch not in ('0', '1'))
    and preferred_dispatch_time >= '2026-01-01'
;
