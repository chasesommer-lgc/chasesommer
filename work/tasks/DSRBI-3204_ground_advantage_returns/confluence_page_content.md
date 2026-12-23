# DSRBI-3204: HPV/HPVX Return Turnaround Time Analysis

## Summary

Data refresh for HPV kit return shipping performance using USPS Ground Advantage. This investigation revealed a **data gap** for HPVX kits.

| Kit | TAT Available | Zone Available |
|-----|---------------|----------------|
| HPVT | ✅ | ✅ |
| HPVT2 | ✅ | ✅ |
| HPVX | ✅ | ❌ |

## Data Gap: HPVX Zone Data Missing

**Finding:** HPVX tracking numbers are NOT in the iLayer USPS billing feed.

**Details:**
- USPS billing data (with zone info) lives in iLayer (`source_type_id = 64`)
- The billing feed only contains tracking numbers with prefix `9202090265` (~1.38M records)
- HPVX uses a different Mailer ID with prefix `9221990351` — this prefix has zero records in the USPS billing feed
- Core has basic shipment data (tracking number, pickup time, delivery time) for all kits, but no zone information

**Impact:**
- HPVT and HPVT2: Full data with zone breakdown available
- HPVX: TAT metrics available, but cannot break down by zone

**Potential Root Cause:** The `9221990351` Mailer ID may be:
- A client-funded shipping account (billed separately)
- A newer contract not yet integrated into the billing feed
- A configuration gap in the USPS data integration

## Data Sources

| Source | Location | Contains |
|--------|----------|----------|
| Core Shipments | `sqlrds_us.core_dbo_shipment` | Tracking #, pickup/delivery times |
| iLayer USPS Billing | `ilayer.event` (source_type_id=64) | Zone, mail class, assessed charges |

## SQL Queries

Two versions created:

1. **With Zone** (`DSRBI-3204_hpv_refresh.sql`) - Joins iLayer USPS billing for zone data. Only returns HPVT/HPVT2.

2. **Core Only** (`DSRBI-3204_hpv_core_only.sql`) - Uses Core data only. Returns all three kits but no zone breakdown.

## Links

- **Jira:** [DSRBI-3204](https://letsgetchecked.atlassian.net/browse/DSRBI-3204)
- **GitHub:** [Task folder](https://github.com/chasesommer-lgc/chasesommer/tree/main/work/tasks/DSRBI-3204_ground_advantage_returns)

## Status

Waiting on stakeholder (Choleshwar Kommi) to confirm whether zone breakdown is required, or if overall TAT by kit is sufficient.

## Next Steps

1. Stakeholder confirms data requirements
2. Run appropriate query and export CSV
3. Deliver data via Google Sheets (per original delivery method)
4. If HPVX billing gap is unexpected, flag to Data Engineering for investigation
