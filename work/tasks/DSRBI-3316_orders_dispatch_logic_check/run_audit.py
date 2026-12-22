#!/usr/bin/env python3
"""
DSRBI-3316: Run validation queries against Redshift
"""
import psycopg2
import os

# Connection string from MCP config
CONN_STRING = "postgresql://csommer:cpz9kac.ftr-BTJ7bge@orinoco.letsgetchecked-ds.com:5439/orinoco?sslmode=require"

def run_query(cursor, name, sql):
    """Run a query and print results"""
    print(f"\n{'='*80}")
    print(f"AUDIT: {name}")
    print('='*80)
    try:
        cursor.execute(sql)
        rows = cursor.fetchall()
        if rows:
            # Print column headers
            cols = [desc[0] for desc in cursor.description]
            print(" | ".join(cols))
            print("-" * 80)
            for row in rows:
                print(" | ".join(str(v) for v in row))
        else:
            print("(no rows)")
        return rows
    except Exception as e:
        print(f"ERROR: {e}")
        return None

def main():
    print("Connecting to Redshift...")
    conn = psycopg2.connect(CONN_STRING)
    cursor = conn.cursor()
    print("Connected!")

    # AUDIT 1: Check reserved_for_automated_dispatch values
    run_query(cursor, "1. reserved_for_automated_dispatch values (EU)", """
        select
              reserved_for_automated_dispatch
            , count(*) as order_count
        from sqlrds_eu.core_dbo_order
        where status <> 6
        group by 1
        order by 2 desc
    """)

    run_query(cursor, "1. reserved_for_automated_dispatch values (US)", """
        select
              reserved_for_automated_dispatch
            , count(*) as order_count
        from sqlrds_us.core_dbo_order
        where status <> 6
        group by 1
        order by 2 desc
    """)

    # AUDIT 2: Edge cases - NULL/empty string check
    run_query(cursor, "2. Edge cases in filter column (combined)", """
        select
              region
            , case 
                  when reserved_for_automated_dispatch is null then 'NULL'
                  when reserved_for_automated_dispatch = '' then 'EMPTY STRING'
                  when reserved_for_automated_dispatch = '0' then '0 (manual)'
                  when reserved_for_automated_dispatch = '1' then '1 (autobot)'
                  else 'OTHER: ' || reserved_for_automated_dispatch
              end as value_category
            , count(*) as cnt
        from (
            select 'EU' as region, reserved_for_automated_dispatch from sqlrds_eu.core_dbo_order where status <> 6
            union all
            select 'US' as region, reserved_for_automated_dispatch from sqlrds_us.core_dbo_order where status <> 6
        ) x
        group by 1, 2
        order by 1, 3 desc
    """)

    # AUDIT 3: Manual vs Autobot split (this year)
    run_query(cursor, "3. Manual vs Autobot orders (2026 YTD)", """
        select
              case 
                  when reserved_for_automated_dispatch = '0' then 'Manual (shown on dashboard)'
                  when reserved_for_automated_dispatch = '1' then 'Autobot (excluded)'
                  else 'Other/NULL'
              end as dispatch_type
            , count(*) as total_orders
            , count(case when actual_dispatch_time is null then 1 end) as pending_dispatch
        from (
            select reserved_for_automated_dispatch, actual_dispatch_time, preferred_dispatch_time
            from sqlrds_eu.core_dbo_order where status <> 6
            union all
            select reserved_for_automated_dispatch, actual_dispatch_time, preferred_dispatch_time
            from sqlrds_us.core_dbo_order where status <> 6
        ) x
        where preferred_dispatch_time >= '2026-01-01'
        group by 1
        order by 2 desc
    """)

    # AUDIT 4: Data freshness
    run_query(cursor, "4. Data freshness check", """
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
    """)

    # AUDIT 5: Order status distribution
    run_query(cursor, "5. Order status distribution (US)", """
        select
              status
            , count(*) as order_count
            , count(case when actual_dispatch_time is null then 1 end) as pending_dispatch
        from sqlrds_us.core_dbo_order
        group by 1
        order by 1
    """)

    # AUDIT 6: Sample delayed orders with calculation
    run_query(cursor, "6. Sample delayed orders (top 10 most overdue)", """
        select
              order_id
            , preferred_dispatch_time::date as preferred_date
            , current_date as today
            , datediff('day', preferred_dispatch_time::date, current_date) as days_delayed
            , reserved_for_automated_dispatch
            , status
        from sqlrds_us.core_dbo_order
        where status <> 6
            and reserved_for_automated_dispatch = '0'
            and actual_dispatch_time is null
            and preferred_dispatch_time >= '2026-01-01'
            and preferred_dispatch_time::date < current_date
        order by days_delayed desc
        limit 10
    """)

    # AUDIT 7: Replicate dashboard count
    run_query(cursor, "7. Dashboard replication - total kits to dispatch (US, 2026)", """
        select
              count(distinct oi.order_item_id) as kits_ordered
        from sqlrds_us.core_dbo_order as o
        inner join sqlrds_us.core_dbo_order_item as oi on oi.order_id = o.order_id
        inner join sqlrds_us.core_dbo_reseller as r on r.reseller_id = o.reseller_id
        where o.reserved_for_automated_dispatch = '0'
            and oi.order_item_id is not null
            and r.name != 'TECHOPS US WALKTHROUGH'
            and o.status <> 6
            and o.actual_dispatch_time is null
            and o.preferred_dispatch_time >= '2026-01-01'
    """)

    cursor.close()
    conn.close()
    print("\n" + "="*80)
    print("AUDIT COMPLETE")
    print("="*80)

if __name__ == "__main__":
    main()
