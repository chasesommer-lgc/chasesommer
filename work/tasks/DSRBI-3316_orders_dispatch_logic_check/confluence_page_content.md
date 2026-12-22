# DSRBI-3316: Orders to be Dispatch Dashboard Logic Audit

> **Note:** This content is ready to paste into Confluence. The MCP `confluence_create_page` tool is failing due to Atlassian API deprecation.

---

| Field | Value |
|-------|-------|
| **Jira** | [DSRBI-3316](https://letsgetchecked.atlassian.net/browse/DSRBI-3316) |
| **Dashboard** | [Orders to be dispatch - Core (ID 647)](https://looker.letsgetchecked-ds.com/dashboards/647) |
| **Reporter** | Grzegorz Dubiela |
| **Analyst** | Chase Sommer |
| **Date** | December 22, 2026 |
| **GitHub** | [Task folder](https://github.com/chasesommer-lgc/chasesommer/tree/main/work/tasks/DSRBI-3316_orders_dispatch_logic_check) |

---

## Request

Greg asked to verify:
1. How the Date_Diff column (shown as "Delayed for days") is calculated
2. Whether orders exported to Autobot (automated dispatch process) are included in the dashboard

---

## Findings

### 1. Date_Diff Calculation

**Formula:** `Delayed for (days) = TODAY - Preferred Dispatch Date`

**Interpretation:**
- Positive number = Order is X days overdue
- Zero = Order is due today
- Negative number = Order isn't due yet (X days until it should ship)

**Validation:** Confirmed by querying production data. Most delayed orders are 162 days overdue (from July 2026).

---

### 2. Autobot Orders

**Answer: Autobot orders are EXCLUDED from the dashboard.**

The dashboard filters on `reserved_for_automated_dispatch = 0`, removing all Autobot orders.

**Why this makes sense:** The dashboard is a to-do list for the dispatch team. They only need to see orders they must dispatch manually.

**Validation (2026 YTD):**

| Dispatch Type | Total Orders | Pending Dispatch |
|---------------|--------------|------------------|
| Manual (shown) | 2,628,976 | 677 |
| Autobot (excluded) | 732,284 | 0 |

Autobot handles about 22% of US orders. EU does not use Autobot.

---

## Dashboard Filters

| Filter | Value | Purpose |
|--------|-------|---------|
| reserved_for_automated_dispatch | 0 | Exclude Autobot |
| status | not 6 | Exclude cancelled |
| actual_dispatch_time | NULL | Only undispatched |
| preferred_dispatch_time | this year | Current year |

---

## Outcome

Questions answered and validated against production data. Awaiting feedback from Greg on whether any dashboard changes are needed.
