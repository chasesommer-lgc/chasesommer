# DSRBI-3204: Return Turnaround Time for Ground Advantage Tests

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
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

1. **Data delivered**: v1 data shared via Google Sheets on 2026-09-14.

2. **Related to DSRBI-3202**: Similar request from Michael Rummel — both address USPS Ground Advantage performance.

## Related SQL Files

None tracked in repo — data delivered via Google Sheets.

## Confluence Pages

None.

## Related Tickets

- DSRBI-3202 (Related transit time request)
