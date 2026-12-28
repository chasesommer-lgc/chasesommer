# DSRBI-3290, DSRBI-3291, DSRBI-3308: Fuze Health Rebrand for Client Portal Dashboards

## Summary

Implemented Fuze Health rebrand for Client Portal external Looker dashboards as part of Epic DSRBI-3275. All three tickets were completed in a single branch since they're related rebrand work.

## Tickets

| Ticket | Dashboard | Work Type |
|--------|-----------|-----------|
| [DSRBI-3290](https://letsgetchecked.atlassian.net/browse/DSRBI-3290) | Imaging Summary | Color rebrand |
| [DSRBI-3291](https://letsgetchecked.atlassian.net/browse/DSRBI-3291) | Imaging Results Summary | Color rebrand |
| [DSRBI-3308](https://letsgetchecked.atlassian.net/browse/DSRBI-3308) | Multiple dashboards | Tooltip text updates |

## Changes Made

### DSRBI-3290: Imaging Summary Dashboard

**Engagement Outreach Chart:**
- Orders: `#F0E8DC`
- Attempted: `#D3E2DD`
- Engaged (Connected Calls): `#90B6A9`
- Scheduled: `#216E54` (dark forest green)
- Completed: `#004D40`

**Orders by Current Status:**
- Requested: `#1F3E5A`
- Closed: `#8F9499`
- Currently scheduled: `#F56B1F` (secondary/orange)
- Scheduling In-Progress: `#FFC04A` (secondary/yellow)
- Completed: `#216E54`

**Age Stratification:**
- Scheduled: `#871F4F`

### DSRBI-3291: Imaging Results Summary Dashboard

**Results Requiring Follow-up / Follow-up Rate:**
- Background: `#FFF6DA`

**Screening Results Distribution:**
- Normal: `#216E54`
- Abnormal: `#FFC04A`

**Results by Clinical Classification:**
- Screenings Completed bar: `#216E54`
- % of Screenings bar: `#FFC04A`

**PCP Letters Sent by Channel:**
- All bars: `#216E54`

**Screening Results by Age Group:**
- Normal: `#216E54`
- Abnormal: `#FFC04A`

**Results Requiring Follow-up by Location (US Map):**
- Unselected states: `#C2C4C7` (Ash)
- Selected states: `#F56B1F` (secondary/orange)

### DSRBI-3308: Tooltip Text Updates

Replaced all "LetsGetChecked" and "LGC" references with "Fuze Health" in tooltips across:

| Dashboard | File | Tooltips Updated |
|-----------|------|------------------|
| Program Overview Opt-in | `insights__program_overview__optin.dashboard.lookml` | Kits Shipped, Kits Returned |
| Optum Biometrics Summary | `optum_bio_summary.dashboard.lookml`, `optum_bio_summary_DSR_2434.dashboard.lookml` | Registered Population, Registration Rate |
| At-Home Testing Overview | `at_home_testing_overview.dashboard.lookml` | Received at Lab |
| Summary Bulk | `summary_bulk.dashboard.lookml` | Kits shipped, Kits returned |
| Summary POFO | `summary_participant_order_portal.dashboard.lookml` | Registered Population, Returned |
| Summary Direct to Participant | `summary_directtoparticipant.dashboard.lookml` | Returned |
| Program Overview Pre-activated | `insights__program_overview_preactivated.dashboard.lookml` | Kits Shipped, Kits Returned |
| Program Overview Participant-activated | `insights__program_overview_participant_activated.dashboard.lookml` | Kits Shipped, Kits Returned |
| Imaging Summary | `imaging_summary.dashboard.lookml` | Participants Ingested |

## Files Modified

```
redshift/dashboards/diagnostic_screenings/imaging_summary.dashboard.lookml
redshift/dashboards/diagnostic_screenings/imaging_results_summary.dashboard.lookml
redshift/dashboards/insights_center/insights__program_overview__optin.dashboard.lookml
redshift/dashboards/insights_center/insights__program_overview_participant_activated.dashboard.lookml
redshift/dashboards/insights_center/insights__program_overview_preactivated.dashboard.lookml
redshift/dashboards/insights_center/summary_bulk.dashboard.lookml
redshift/dashboards/insights_center/summary_directtoparticipant.dashboard.lookml
redshift/dashboards/insights_center/summary_participant_order_portal.dashboard.lookml
redshift/dashboards/optum_biometrics/at_home_testing_overview.dashboard.lookml
redshift/dashboards/optum_biometrics/optum_bio_summary.dashboard.lookml
redshift/dashboards/optum_biometrics/optum_bio_summary_DSR_2434.dashboard.lookml
```

## Links

- **PR:** https://github.com/LetsGetChecked/ds-util-looker-external/pull/125
- **Branch:** `DSRBI-3290-3291-3308-fuze-rebrand`
- **Epic:** [DSRBI-3275](https://letsgetchecked.atlassian.net/browse/DSRBI-3275)

## Testing Instructions

1. Wait ~30 seconds after PR is pushed
2. Refresh Looker IDE
3. Switch to branch `DSRBI-3290-3291-3308-fuze-rebrand`
4. Verify color changes on:
   - Imaging Summary dashboard
   - Imaging Results Summary dashboard
5. Verify tooltip hover text on all affected dashboards shows "Fuze Health" instead of "LetsGetChecked" or "LGC"

## Fuze Health Color Palette Reference

| Color Name | Hex Code | Usage |
|------------|----------|-------|
| Primary-200 (Dark Forest Green) | `#216E54` | Primary accent, Normal results |
| Primary-300 | `#004D40` | Darker green accent |
| Secondary/Yellow | `#FFC04A` | Abnormal results, in-progress states |
| Secondary/Orange | `#F56B1F` | Currently scheduled, selected states |
| Neutral-400 (Ash) | `#C2C4C7` | Unselected/inactive |
| Gray | `#8F9499` | Closed/inactive |
| Light Yellow | `#FFF6DA` | Follow-up highlight background |
| Light Cream | `#F0E8DC` | Orders background |
| Light Sage | `#D3E2DD` | Attempted |
| Medium Sage | `#90B6A9` | Engaged |
| Plum | `#871F4F` | Age demographics |
| Navy | `#1F3E5A` | Requested |

## Author

Chase Sommer

## Date

2026-12-28
