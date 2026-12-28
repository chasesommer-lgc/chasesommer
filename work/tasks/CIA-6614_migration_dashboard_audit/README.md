# CIA-6614: Dependency & Impact Mapping - Dashboards

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Created | 2026-12-02 |
| Parent | [CIA-6604](https://letsgetchecked.atlassian.net/browse/CIA-6604) |
| Initiative | [CROS-484](https://letsgetchecked.atlassian.net/browse/CROS-484) |
| Jira | https://letsgetchecked.atlassian.net/browse/CIA-6614 |

## Summary

Comprehensive audit of migrating `dal.mv_commercial_bp_payer_program` (mcbpp) to `data_mart.commercial.commercial_bp_payer_program` (cbpp). This includes schema comparison, data parity checks, and downstream impact analysis of Looker views and dashboards.

## Key Findings

### Migration Readiness: 65% (NOT READY)

**Critical Blockers:**
1. `date_opted_in` is 100% NULL in target (vs 0.3% null in source) — breaks any dashboard filtering on opt-in date
2. `member_letter_underlivery_qty` has typo in name AND data mismatch — letter tracking metrics will be wrong
3. Three 100%-populated columns are completely missing:
   - `dispatch_or_ingestion_reseller_id` — critical for reseller reporting
   - `opt_in_code` — critical for opt-in tracking
   - `replaced` — critical for replacement tracking

**Schema Comparison:**
| Metric | Value |
|--------|-------|
| Source columns (mcbpp) | 191 |
| Target columns (cbpp) | 178 |
| Common columns | 170 (89%) |
| Missing in target | 21 |
| New in target | 8 |
| Type mismatches | 3 |
| Row count delta | +14,507 rows in target |

**Downstream Impact:**
- 27 Looker views reference mcbpp
- 11 dashboards will be affected
- 149 unique source columns are referenced
- 5 views are published as DB views (external dependencies)

### Recommendation

DO NOT MIGRATE until:
1. Data mart ETL populates `date_opted_in`
2. `member_letter_underlivery_qty` typo and data are fixed
3. Missing critical columns are added or confirmed not needed
4. Shadow query validation completed (CIA-6615)

## Related Tickets

| Key | Title | Relationship |
|-----|-------|--------------|
| [CIA-6604](https://letsgetchecked.atlassian.net/browse/CIA-6604) | Scope migration commercial_bp_payer_program | Parent Epic |
| [CIA-6615](https://letsgetchecked.atlassian.net/browse/CIA-6615) | Query & Data Validation | Sibling — shadow queries |
| [CIA-6616](https://letsgetchecked.atlassian.net/browse/CIA-6616) | Schema & Data Parity Audit | Sibling — detailed schema |
| [CROS-484](https://letsgetchecked.atlassian.net/browse/CROS-484) | M1 - Commercial DAL - Data Mart Migration | Initiative |
| [DSRBI-3310](https://letsgetchecked.atlassian.net/browse/DSRBI-3310) | Investigate Table Replacement in Diagnostic Results | Reference — similar audit pattern |

## Task Artifacts

All investigation artifacts for this ticket:

| File | Description |
|------|-------------|
| [CIA-6614_migration_audit.sql](./CIA-6614_migration_audit.sql) | Main SQL investigation file with queries and documentation |
| [CIA-6614_schema_audit.md](./CIA-6614_schema_audit.md) | Detailed schema comparison between mcbpp and cbpp |
| [CIA-6614_looker_audit.md](./CIA-6614_looker_audit.md) | Complete Looker codebase dependency analysis |
| [BUGS.md](./BUGS.md) | Bug documentation for DE (3 blockers documented) |

## Confluence Pages

- [CIA-6614: Migration Audit - commercial_bp_payer_program](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6579322912) (Page ID: 6579322912)
