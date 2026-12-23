# DSRBI-3204: Return Turnaround Time for Ground Advantage Tests

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Priority | High (P2) |
| Created | 2026-09-02 |
| Reporter | Choleshwar Kommi |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3204 |

## Summary

Analyze return shipping performance for medical tests using USPS Ground Advantage return service. Evaluate average return turnaround time against standard USPS benchmarks.

**Data Requirements:**
- Timeframe: Last 365 days (rolling)
- Return Shipping Method: USPS Ground Advantage
- Direction: Return (Customer to Lab/Facility)
- All test types using this service
- All shipping zones

**Metrics:**
- Average Return Turnaround Time (days): First carrier scan → delivery at facility, by zone
- Total Volume: Count of returns per zone and test type

## Key Findings / Learnings

### Original Delivery (September 2026)
- v1 data shared via Google Sheets on 2026-09-14

### December 2026 Refresh (HPV/HPVX Only)

**Request:** Choleshwar asked for a refresh of HPV and HPVX kits specifically.

**Data Gap Discovered:**

| Kit | TAT Available | Zone Available | Why |
|-----|---------------|----------------|-----|
| HPVT | ✅ | ✅ | Tracking prefix `9202090265` is in USPS billing feed |
| HPVT2 | ✅ | ✅ | Same prefix |
| HPVX | ✅ | ❌ | Tracking prefix `9221990351` NOT in USPS billing feed |

**Root Cause:**
- USPS billing data (with zone info) only exists in iLayer (`source_type_id = 64`)
- The billing feed only contains tracking numbers with prefix `9202090265` (~1.38M records)
- HPVX uses a different Mailer ID (MID) with prefix `9221990351` — not in the feed
- Core has shipment data (pickup/delivery times) for all kits, but no zone info

**Options:**
1. Deliver HPVT + HPVT2 with zone breakdown; HPVX with TAT only (no zone)
2. Deliver all three kits with TAT only (no zone breakdown)

**Status:** Waiting on Choleshwar to confirm if zone breakdown is required.

**Potential Follow-up:** The `9221990351` MID not being in USPS billing may be a data integration gap worth flagging to Data Engineering.

## SQL Files

| File | Purpose |
|------|---------|
| `DSRBI-3204_hpv_refresh.sql` | HPV kits with zone data (iLayer + Core join) |
| `DSRBI-3204_hpv_core_only.sql` | All HPV kits, TAT only, no zone (Core only) |

## Confluence Pages

- [DSRBI-3204: HPV/HPVX Return Turnaround Time Analysis](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6576996369/DSRBI-3204+HPV+HPVX+Return+Turnaround+Time+Analysis)

## Related Tickets

- DSRBI-3202 (Related transit time request)
