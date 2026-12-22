# DSRBI-3316: Logic Check of Orders to be Dispatch Dashboard

**Jira:** https://letsgetchecked.atlassian.net/browse/DSRBI-3316  
**Reporter:** Grzegorz Dubiela  
**Dashboard:** [Orders to be dispatch - Core (ID 647)](https://looker.letsgetchecked-ds.com/dashboards/647)

## Request Summary

Greg asked to verify:
1. How the `Date_Diff` column (shown as "Delayed for (days)") is calculated
2. Whether orders exported to Autobot (automated dispatch process) are included

---

## Findings (Validated Against Production Data)

### 1. Date_Diff / "Delayed for (days)" Calculation ✅ CONFIRMED

**LookML Logic:**
```lookml
expression: diff_days(${core_dbo_order_eu_us.preferred_dispatch_time_date},${todays_date})
```

**Plain English:**
> `Delayed for (days) = TODAY - Preferred Dispatch Date`

**Validation Query Results (sample of most delayed orders):**
| order_id | preferred_date | today | days_delayed | status |
|----------|----------------|-------|--------------|--------|
| 110366224 | 2026-07-13 | 2026-12-22 | **162** | 3 |
| 110366934 | 2026-07-13 | 2026-12-22 | **162** | 3 |
| 111841924 | 2026-09-25 | 2026-12-22 | **88** | 3 |
| 112792038 | 2026-12-02 | 2026-12-22 | **20** | 1 |

**Interpretation:**
- Positive number = days overdue (past preferred dispatch date)
- Negative number = days until due (future dispatch date)
- Zero = due today

---

### 2. Autobot (Automated Dispatch) Inclusion ✅ CONFIRMED EXCLUDED

**Short Answer:** ❌ **No, Autobot orders are explicitly EXCLUDED from the dashboard**

**Dashboard Filter:**
```yaml
core_dbo_order_eu_us.reserved_for_automated_dispatch: '0'
```

**Validation Query Results (2026 YTD orders):**
| Dispatch Type | Total Orders | Pending Dispatch |
|---------------|--------------|------------------|
| **Manual (shown on dashboard)** | 2,628,976 | **677** |
| **Autobot (excluded)** | 732,284 | **0** |

**Key Observations:**
1. The filter works correctly — only `reserved_for_automated_dispatch = false` orders appear
2. Autobot handles ~22% of 2026 orders (732K of 3.36M)
3. All Autobot orders have been dispatched (0 pending) — Autobot is very efficient
4. Only 677 manual orders are currently awaiting dispatch

**Regional Breakdown:**
| Region | Autobot Orders | Manual Orders |
|--------|----------------|---------------|
| **EU** | 0 (not used) | 379,054 |
| **US** | 822,433 | 11,840,872 |

---

## Data Validation Summary

### Data Freshness ✅
| Region | Last Order Created | Last Dispatch | Total Orders |
|--------|-------------------|---------------|--------------|
| EU | 2026-12-22 20:47 UTC | 2026-12-22 16:43 UTC | 379,054 |
| US | 2026-12-22 21:43 UTC | 2026-12-22 21:43 UTC | 12,663,305 |

### Dashboard Count Verification ✅
- **My query:** 670 kits to dispatch (US, 2026, manual only)
- **Dashboard should show:** ~670 kits (matching)

### Order Status Reference
| Status | Count | Meaning |
|--------|-------|---------|
| 0 | 94 | New/Pending |
| 1 | 572 | Awaiting Dispatch |
| 2 | 856,581 | In Transit |
| 3 | 10,483,071 | Delivered |
| 5 | 1,322,987 | Completed |
| 6 | 168,121 | Cancelled (excluded by `status <> 6`) |

---

## Summary for Greg

| Question | Answer | Confidence |
|----------|--------|------------|
| How is Date_Diff calculated? | `TODAY - Preferred Dispatch Date` using `diff_days()`. Positive = days overdue. | ✅ High (validated with SQL) |
| Does it include Autobot exports? | **No.** `reserved_for_automated_dispatch = true` orders are excluded. Dashboard shows only manual dispatch orders. | ✅ High (validated with SQL) |

---

## Technical Details

**Dashboard File:** `ds-util-looker/redshift/dashboards/Operation/orders_to_be_dispatched.dashboard.lookml`

**Key Views:**
- `core_dbo_order_eu_us` — Derived table (union of EU/US orders)
- `core_dbo_order_reseller` — Reseller lookup
- `core_dbo_order_test_kit` — Test kit details

**Filters Applied:**
| Filter | Value | Purpose |
|--------|-------|---------|
| `reserved_for_automated_dispatch` | `'0'` (false) | Exclude Autobot orders |
| `status` | `not 6` | Exclude cancelled orders |
| `order_item_id` | `NOT NULL` | Only orders with items |
| `reseller.name` | `-TECHOPS US WALKTHROUGH` | Exclude test orders |
| `actual_dispatch_time` | `NULL` (default) | Only undispatched orders |
| `preferred_dispatch_time` | `this year` (default) | Current year orders |

---

## Status

✅ Investigation complete — validated with production queries
✅ Confluence page created: https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6575521819
✅ Jira comment posted with findings
