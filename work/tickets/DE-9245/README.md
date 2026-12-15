# DE-9245: Cross-Source Program Join Investigation

## Ticket Info
| Field | Value |
|-------|-------|
| Type | Story |
| Status | Peer Review |
| Priority | High (P2) |
| Created | 2026-10-30 |
| Reporter | Melissa Rodrigues |
| Assignee | Melissa Rodrigues (DE) |
| Jira | https://letsgetchecked.atlassian.net/browse/DE-9245 |

## Summary

Prepare a query that returns required program configuration data points by joining B2B Program Service and Core data in iLayer. This is a cross-source join problem because programs have different `agreement_id` values per source but share the same `program_external_id`.

**Required Fields:**
- target_audience (US/EU region from B2B, feature 35)
- program_id (from Core)
- program_external_id
- program_name
- created_at
- requires_opt_in (feature 17)
- announcement_window (feature 22)
- pcp_strategy_id (feature 24)
- patient_strategy_id (feature 29)
- health_plan_residual_expiry_date (date type 4)
- requires_outbound_logo (derived from feature 56)
- outbound_client_logo_path (feature 56)

## Key Findings / Learnings

1. **Cross-source join pattern**: Programs have different `agreement_id` per source (Core US, Core EU, B2B US, B2B EU), but share `program_external_id`. To get all features for a program, you must collect ALL agreement_ids for a program_external_id and aggregate features across sources.

2. **Target audience is authoritative from B2B**: The `target_audience` field (feature_subtype_id = 35) from B2B Program Service correctly identifies program regions. The Core replicas being mirrors is a Redshift replication artifact.

3. **Corrected analysis**: Initially thought Core EU/US replicas having identical data meant geo was broken. Actually, iLayer's B2B Program data is authoritative for region classification (8,804 US programs, 39 EU programs in STG).

4. **QA collaboration with Melissa**: Did QA pass on her query, messaged questions in Slack.

## Related SQL Files

- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_program_config_cross_source.sql` — Main cross-source program config query
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_program_validation_list.sql` — Validation list for stakeholder review
- `/Users/chase.sommer/ds-ilayer-queries/dbeaver/DE-9245_geo_field_audit_for_data_engineering.sql` — Geo field audit with corrected analysis

## Confluence Pages

- [DE-9245: Cross-Source Program Join Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571)
- [Program Data Lineage: Core vs B2B Program Service](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548520995)
- [DE-9245 QA Analysis: B2B Program iLayer Fields](https://letsgetchecked.atlassian.net/wiki/spaces/ds/pages/6529384539)

## Related Tickets

- DSRBI-3053 (Parent ticket — Need a report that shows new fields in Core)
- DSRBI-3309 (BI validation ticket for this work)
