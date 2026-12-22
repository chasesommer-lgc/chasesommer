# DSRBI-3316: Logic Check of Orders to be Dispatch Dashboard

**Jira:** https://letsgetchecked.atlassian.net/browse/DSRBI-3316  
**Reporter:** Grzegorz Dubiela  
**Dashboard:** [Orders to be dispatch - Core (ID 647)](https://looker.letsgetchecked-ds.com/dashboards/647)

## Request Summary

Greg asked to verify:
1. How the `Date_Diff` column (shown as "Delayed for (days)") is calculated
2. Whether orders exported to Autobot (automated dispatch process) are included

---

## Findings

### 1. Date_Diff / "Delayed for (days)" Calculation

**Location:** `orders_to_be_dispatched.dashboard.lookml` (tiles "Orders to be dispatched All Plants" and "...by order_id")

**Logic:**
```lookml
- category: table_calculation
  expression: diff_days(${core_dbo_order_eu_us.preferred_dispatch_time_date},${todays_date})
  label: Delayed for (days)
```

**Plain English:**
> `Delayed for (days) = TODAY - Preferred Dispatch Date`

- Uses Looker's `diff_days()` function
- Compares `preferred_dispatch_time` (when the order was supposed to ship) to today's date
- **Positive number** = order is X days past its preferred dispatch date (delayed)
- **Negative number** = order is X days before its preferred dispatch date (not yet due)
- **Zero** = order was due today

**Data Source:** `core_dbo_order_eu_us` derived table (union of `sqlrds_eu.core_dbo_order` and `sqlrds_us.core_dbo_order`)

---

### 2. Autobot (Automated Dispatch) Inclusion

**Short Answer:** ❌ **No, Autobot orders are explicitly EXCLUDED**

**Filter Applied:**
```yaml
filters:
  core_dbo_order_eu_us.reserved_for_automated_dispatch: '0'
```

This filter removes all orders where `reserved_for_automated_dispatch = 1` (or any truthy value).

**What this means:**
- The dashboard shows only **manual dispatch orders** (orders to be dispatched by humans)
- Orders reserved for Autobot/automated dispatch are intentionally hidden
- This makes sense for an "Orders to be Dispatched" operational dashboard — it shows what the dispatch team needs to work on, not what Autobot will handle

**Other Filters Applied:**
| Filter | Value | Purpose |
|--------|-------|---------|
| `reserved_for_automated_dispatch` | `'0'` | Exclude Autobot orders |
| `status` | `not 6` | Exclude cancelled orders (status 6) |
| `order_item_id` | `NOT NULL` | Only orders with items |
| `reseller.name` | `-TECHOPS US WALKTHROUGH` | Exclude test walkthrough orders |
| `actual_dispatch_time_date` | `NULL` (default filter) | Only undispatched orders |
| `preferred_dispatch_time_date` | `this year` (default) | Current year orders |

---

## Summary for Greg

| Question | Answer |
|----------|--------|
| How is Date_Diff calculated? | `TODAY - Preferred Dispatch Date` using `diff_days()`. Positive = days overdue, negative = days until due. |
| Does it include Autobot exports? | **No.** Orders with `reserved_for_automated_dispatch = 1` are excluded. The dashboard only shows manual dispatch orders. |

---

## Technical Details

**Dashboard File:** `/Users/chase.sommer/ds-util-looker/redshift/dashboards/Operation/orders_to_be_dispatched.dashboard.lookml`

**Key Views:**
- `core_dbo_order_eu_us` — Derived table combining EU and US order data
- `core_dbo_order_reseller` — Reseller lookup
- `core_dbo_order_test_kit` — Test kit details
- `core_dbo_payer_program` — Payer program info

**Explore:** `order_patient_batch_registration`

---

## Status

✅ Investigation complete — ready to respond to Greg
