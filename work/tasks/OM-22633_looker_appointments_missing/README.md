# OM-22633: Looker Onsite Appointments Not Populating

## Summary

**Problem:** OPA shows 19 appointments scheduled for onsite event `82e114d4-8212-4c8e-846c-ffffd0dae187` for program `OptumBioKAHOUSETRUSTOBIOMOnSite26`, but Looker shows only 1.

**Root Cause:** The Looker Persistent Derived Table (PDT) for `onsite_appointment` has not refreshed since the appointments were created. The PDT uses `datagroup_trigger: daily_refresh_at_9am_and_7pm` which refreshes only twice daily.

**Evidence:**
- Core database: 26 appointments
- iLayer: 25 appointments (all correctly linked to program)
- All patients exist and are not soft-deleted
- Direct SQL against iLayer returns all 25 appointments with correct program linkage
- The discrepancy is purely a PDT refresh timing issue

## Key Findings

### Terminology Clarification
The "Event ID" in the ticket (`82e114d4-8212-4c8e-846c-ffffd0dae187`) is NOT an individual appointment. It's an **Appointment Type ID** in iLayer - think of it as the scheduled event slot that multiple people can book into. The 19+ individual appointments are booked against this single appointment type.

### Data Flow
```
Core Database (source of truth)
    └── core_dbo_appointment (26 appointments)
    └── core_dbo_program_modality (OnSiteScreening)
            │
            ▼
iLayer (Kafka integration layer)
    └── ilayer.site (Appointment Type = "event")
    └── ilayer.event (25 Kafka OnSite Appointments)
    └── ilayer.event_related → program modality participation
            │
            ▼
Looker PDT (ds-util-looker-external)
    └── onsite_appointment derived table
        └── Refreshes at 9am and 7pm daily
        └── STALE DATA - hasn't picked up new appointments
```

### Record Counts
| Location | Count | Notes |
|----------|-------|-------|
| Core database (sqlrds_us.core_dbo_appointment) | 26 | Source of truth |
| iLayer (ilayer.event with event_subtype_id=11) | 25 | 1 may be in-flight |
| Looker PDT | 1 | **STALE** |
| OPA (per ticket) | 19 | May be filtering by status |

### Why Not 19?
The ticket mentions 19 appointments in OPA, but we see 25-26 in the database. Possible reasons:
1. OPA may filter by appointment status (e.g., only "scheduled" vs "cancelled")
2. The count increased between when the ticket was filed and this investigation
3. OPA may show upcoming appointments only

## Recommended Fix

### Immediate Action
1. **Manually refresh the Looker PDT** in Looker:
   - Go to Admin → Datagroups
   - Find `daily_refresh_at_9am_and_7pm` 
   - Click "Trigger to rebuild"
   - OR wait for the next scheduled refresh (9am or 7pm)

### Long-term Considerations
1. **Increase PDT refresh frequency** if business requires more real-time data
   - Current: 2x daily (9am, 7pm)
   - Consider: Hourly refresh for time-sensitive reporting
   
2. **Add "Last Refreshed" indicator** to the dashboard so users know data currency

## Technical Details

### Looker View Location
- File: `ds-util-looker-external/redshift/views/03_derived_views/ilayer/onsite_appointment.view.lkml`
- Explore: `client_portal_onsite_appointments`
- Datagroup: `daily_refresh_at_9am_and_7pm`

### Key iLayer Tables
- `ilayer.site` - Appointment Types (the "event" in OPA)
- `ilayer.event` (event_subtype_id=11) - Individual appointments
- `ilayer.event_site` - Links appointments to appointment types
- `ilayer.event_related` - Links appointments to program modality participation
- `ilayer.event_agreement` - Links modality participation to program

### Program Identifiers
- Program Name: `OptumBioKAHOUSETRUSTOBIOMOnSite26`
- Core Program ID: `12371`
- Program External ID: `A2AE4FE7-BF27-49EB-828A-117882FABCC5`
- Program Modality External ID: `99D47583-EDCF-44E1-A7DE-22B363FFD974`
- Appointment Type ID (site): `82e114d4-8212-4c8e-846c-ffffd0dae187`
- iLayer Site ID: `17082914645822445552`

## Links
- [Jira Ticket](https://letsgetchecked.atlassian.net/browse/OM-22633)
- [Looker Onsite Appointments View](../../../ds-util-looker-external/redshift/views/03_derived_views/ilayer/onsite_appointment.view.lkml)
