# DSRBI-3286: [Client Portal] Results Summary dashboard (Fuze Health Rebrand)

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | QA / Acceptance Testing |
| Created | 2026-11-10 |
| Parent | DSRBI-3275 |
| Reporter | Cathal Ryan |
| Jira | https://letsgetchecked.atlassian.net/browse/DSRBI-3286 |

## Summary

Update the Results Summary external Looker dashboard for the Fuze Health rebrand. All Client Portal clients migrate to Fuze Health branding on 2027-01-04.

**Color Changes Required:**
- Abnormal Results tile: `#FFF6DA` background
- Results Breakdown by Status:
  - Abnormal: `#FFC04A` (Secondary/yellow)
  - Incomplete: `#8F9499`
  - Normal: `#004D40`
  - Test Not Performed: `#F56B1F`
- US State distribution: Various grays and `#1F3E5A`
- Age and Sex at Birth:
  - Male: `#FFC04A`
  - Female: `#871F4F`

## Key Findings / Learnings

1. **Scope clarification needed**: Asked if this covers both "Insights - Results Summary" and "Insights - Results Summary w/ Letters" dashboards.

2. **LookML color syntax**: Changes made via `series_colors:` in dashboard LookML files.

3. **Figma designs**: Reference at [Client Portal - Working file rebrand Fuze Health Services](https://www.figma.com/design/UjCHwCJw4uCTTmUt9aVgY9/Client-Portal---Working-file-rebrand-Fuze-Health-Services)

## Related SQL Files

None — this is a LookML/dashboard styling change.

## Confluence Pages

None specific to this ticket.

## Related Tickets

- DSRBI-3275 (Parent epic)
- DSRBI-3276 (Results Demographics dashboard rebrand)
