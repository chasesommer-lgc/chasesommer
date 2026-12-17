# DE-8885: Program Services: iLayer Program Descriptor Missing Active EU Data

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | QA |
| Created | 2026-08-31 |
| Reporter | Chase Sommer |
| Assignee | Ricardo Monteiro (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-8885 |

## Summary

Bug: Program Descriptor data exists for Core EU (`source_type_id = 2`), but all records are marked inactive (`is_active = false`), even though the corresponding US feature for the same program correctly has `is_active = true`.

## Key Findings / Learnings

1. **Root cause identified by Gayah**: The `agreement_feature` history update `LEAD()` is partitioned by `agreement_id, source_type_id` only — different Feature subtypes for the same agreement/source are versioned together. This causes EU Program Descriptor records to get closed when other Feature records for the same agreement are processed.

2. **Specific example**: Agreement `7009530121186891` has the latest Program Descriptor record being closed when other Feature records for the same agreement/source are processed.

3. **Fix in progress**: Release `v10.9.17` noted in comments.

## Related SQL Files

None — this was a bug report.

## Confluence Pages

None specific to this ticket.

## Related Tickets

- DE-8392 (Original Program Services implementation)
- DE-8880 (Related duplicate feature fix)
