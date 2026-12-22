# OM-22633: Looker Onsite Appointments Not Populating

## Summary

**Problem:** OPA shows 19 appointments scheduled for onsite event `82e114d4-8212-4c8e-846c-ffffd0dae187` for program `OptumBioKAHOUSETRUSTOBIOMOnSite26`, but Looker shows only 1.

**Root Cause:** PDT timing issue. The 19 appointments and their associated patient records were created throughout Dec 17, but mostly AFTER the 9am PDT refresh. The ticket was filed at 2:28pm, before the 7pm refresh. At that point, only 1 patient record existed in the patient_details PDT, so only 1 appointment could pass the required `is_patient_soft_deleted = FALSE` filter.

**Current State (Dec 21):** Issue is resolved. All 25 appointments now appear correctly after subsequent PDT refreshes.

## Timeline Analysis

### Ticket Timeline
- **Ticket Filed:** Dec 17, 2026 at 2:28 PM EST
- **PDT Refresh Schedule:** 9am and 7pm daily
- **At ticket time:** Only 9am refresh had run

### Patient Creation Timeline
| Created At (UTC) | Patient Count | In 9am PDT? |
|------------------|---------------|-------------|
| Nov 13 (pre-existing) | 1 | ✅ Yes |
| Dec 17 08:23 | 1 | ✅ Maybe (close to refresh) |
| Dec 17 20:22 | 4 | ❌ No (after 7pm refresh) |
| Dec 17 23:23 | 13 | ❌ No (after 7pm refresh) |

### Why Only 1 Showed in Looker
The Looker `onsite_appointment` PDT has an **INNER JOIN** to `patient_details` with filter:
```sql
AND pat_det.is_patient_soft_deleted = FALSE
```

This requires a valid patient record to exist in the `patient_details` PDT. At 2:28pm on Dec 17:
- 19 appointments existed in iLayer
- Only 1 patient (113571454, created Nov 13) was in the patient_details PDT
- 18 patients were created Dec 17 but after the 9am refresh
- Result: Only 1 appointment could join successfully

## Record Counts

### At Time of Ticket (Dec 17, 2:28pm)
| Source | Count | Notes |
|--------|-------|-------|
| OPA (reported) | 19 | Correct - real-time data |
| iLayer | 19 | Correct - Kafka events arrived |
| Looker PDT | 1 | Missing 18 due to patient PDT lag |

### Current State (Dec 21)
| Source | Count | Notes |
|--------|-------|-------|
| iLayer | 25 | 6 more added since ticket |
| Looker PDT | 25 unique (182 rows due to joins) | All showing correctly |

## Key Terminology

The "Event ID" in the ticket (`82e114d4-8212-4c8e-846c-ffffd0dae187`) is an **Appointment Type ID** in iLayer - the scheduled event slot that multiple people book into. It's NOT an individual appointment ID.

- **Appointment Type** = The event slot (stored in `ilayer.site`)
- **Individual Appointments** = Patient bookings against that slot (stored in `ilayer.event` with `event_subtype_id = 11`)

## Recommended Fix

### Short-term
No action needed - issue self-resolved with PDT refresh.

### Long-term Considerations
1. **Increase PDT refresh frequency** for time-sensitive onsite reporting
   - Current: 2x daily (9am, 7pm)
   - Consider: Every 4 hours or more frequent
   
2. **Add "Data as of" timestamp** to Looker dashboards so users understand data currency

3. **Document the data latency** in user-facing documentation

## Technical Details

### Looker View Location
- File: `ds-util-looker-external/redshift/views/03_derived_views/ilayer/onsite_appointment.view.lkml`
- Datagroup: `daily_refresh_at_9am_and_7pm`

### Critical Join Pattern
```sql
-- This INNER JOIN requires patient to exist in patient_details PDT
left join ${patient_details.SQL_TABLE_NAME} pat_det 
  on pat_det.core_patient_id = pi_p.party_identification_number 
  and pi_p.source_type_id = pat_det.patient_source_type_id
...
WHERE pat_det.is_patient_soft_deleted = FALSE  -- Filters out NULL = no patient match
```

### Program Identifiers
- Program Name: `OptumBioKAHOUSETRUSTOBIOMOnSite26`
- Appointment Type ID (site): `82e114d4-8212-4c8e-846c-ffffd0dae187`
- iLayer Site ID: `17082914645822445552`

## Links
- [Jira Ticket](https://letsgetchecked.atlassian.net/browse/OM-22633)
- [Looker Onsite Appointments View](../../../ds-util-looker-external/redshift/views/03_derived_views/ilayer/onsite_appointment.view.lkml)
