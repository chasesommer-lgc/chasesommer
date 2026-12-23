# DSRBI-3204: Return Turnaround Time for Ground Advantage Tests

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Complete |
| Priority | High (P2) |
| Created | 2026-09-02 |
| Reporter | Choleshwar Kommi |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3204 |

## Summary

Return turnaround time analysis for HPV kits with USPS Ground Advantage shipping (last 365 days).

- **HPVT & HPVT2:** Zone data available from USPS billing feed
- **HPVX:** State data available (zone not in USPS billing feed)

---

## Results by Test Kit

| Test Kit | Avg TAT (Days) | Median TAT | Min | Max | Volume |
|----------|----------------|------------|-----|-----|--------|
| All Kits | 3.0 | 2.7 | 0.1 | 27.1 | 8,853 |
| HPVT | 4.6 | 4.1 | 0.3 | 15.2 | 143 |
| HPVT2 | 2.5 | 2.1 | 0.1 | 24.8 | 7,732 |
| HPVX | 6.5 | 6.1 | 0.4 | 27.1 | 978 |

---

## HPVT by Zone

| Zone | Avg TAT (Days) | Median TAT | Volume |
|------|----------------|------------|--------|
| All Zones | 4.4 | 4.2 | 111 |
| 01 | 2.0 | 1.9 | 7 |
| 02 | 1.8 | 1.6 | 3 |
| 03 | 2.0 | 2.3 | 5 |
| 04 | 3.5 | 3.2 | 3 |
| 05 | 5.1 | 4.1 | 15 |
| 06 | 4.2 | 4.2 | 15 |
| 07 | 5.3 | 5.3 | 25 |
| 08 | 4.8 | 4.3 | 38 |

---

## HPVT2 by Zone

| Zone | Avg TAT (Days) | Median TAT | Volume |
|------|----------------|------------|--------|
| All Zones | 2.4 | 2.2 | 4,738 |
| 01 | 1.7 | 1.8 | 1,865 |
| 02 | 2.0 | 2.2 | 10 |
| 03 | 3.3 | 3.2 | 589 |
| 04 | 2.8 | 2.3 | 2,262 |
| 05 | 5.6 | 5.6 | 4 |
| 07 | 6.2 | 5.1 | 3 |
| 08 | 4.3 | 4.0 | 4 |

---

## HPVX by State

**Note:** HPVX tracking numbers (prefix 9221990351) are not in the USPS billing feed, so zone data is unavailable. State data comes from customer address.

| State | Avg TAT (Days) | Median TAT | Volume |
|-------|----------------|------------|--------|
| All States | 6.5 | 6.1 | 978 |
| Alaska | 13.6 | 15.4 | 14 |
| Washington | 5.5 | 5.2 | 555 |
| New York | 7.7 | 6.3 | 393 |
| New Jersey | 7.1 | 7.3 | 3 |
| Texas | 6.5 | 7.1 | 3 |
| Connecticut | 1.8 | 1.8 | 2 |
| Other states | varies | varies | 8 |

**Hawaii:** 0 shipments in last 365 days

---

## Key Finding

**Alaska HPVX has significantly longer TAT** (13.6 days avg vs 6.5 overall) — worth investigating if this is expected for the distance or if there are process issues.

---

## Data Gap: HPVX Zone Data

HPVX uses Mailer ID prefix `9221990351` which is not in the iLayer USPS billing feed. This may be:
- A client-funded shipping account
- A newer contract not yet integrated
- A configuration gap worth flagging to Data Engineering

**Workaround:** Used customer state from Core registration data instead of zone.

---

## SQL Files

| File | Purpose |
|------|---------|
| `DSRBI-3204_hpv_refresh.sql` | HPVT/HPVT2 with zone data (iLayer + Core) |
| `DSRBI-3204_hpv_core_only.sql` | All kits with TAT only, no zone (Core only) |

---

## Deliverables

CSVs exported to `~/Downloads/`:
1. `DSRBI-3204_1_summary_by_kit.csv`
2. `DSRBI-3204_2_HPVT_by_zone.csv`
3. `DSRBI-3204_3_HPVT2_by_zone.csv`
4. `DSRBI-3204_4_HPVX_by_state.csv`
5. `DSRBI-3204_5_all_zone_kits_combined.csv`

---

## Confluence Pages

- [DSRBI-3204: HPV/HPVX Return Turnaround Time Analysis](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6576996369)

## Related Tickets

- DSRBI-3202 (Related transit time request)
