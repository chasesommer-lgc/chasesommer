# Task Index

Master index of all Jira tasks documented in this repository.

---

## Open / In Progress / Blocked

| Key | Type | Status | Created | Summary | Folder | Cross-References |
|-----|------|--------|---------|---------|--------|------------------|
| [DSRBI-3290/3291/3308](https://letsgetchecked.atlassian.net/browse/DSRBI-3290) | Task | PR Created | 2026-12-28 | Fuze Health Rebrand - Imaging & Tooltips | [DSRBI-3290-3291-3308_fuze_rebrand_client_portal/](./DSRBI-3290-3291-3308_fuze_rebrand_client_portal/) | PR: [#125](https://github.com/LetsGetChecked/ds-util-looker-external/pull/125), Epic: DSRBI-3275 |
| [OM-22633](https://letsgetchecked.atlassian.net/browse/OM-22633) | Incident | Resolved | 2026-12-17 | Looker Onsite Appointments Missing for Optum | [OM-22633_looker_appointments_missing/](./OM-22633_looker_appointments_missing/) | Root cause: PDT timing - patient records created after 9am refresh, ticket filed at 2:28pm before 7pm refresh |
| [DSRBI-3317](https://letsgetchecked.atlassian.net/browse/DSRBI-3317) | Task | In Progress | 2026-12-16 | Test Kit ID Data Request - Monrovia Lab | [DSRBI-3317_test_kit_id_monrovia/](./DSRBI-3317_test_kit_id_monrovia/) | SQL: `DSRBI-3317_test_kit_id_monrovia.sql` |
| [CIA-6660](https://letsgetchecked.atlassian.net/browse/CIA-6660) | Spike | In Progress | 2026-12-18 | MV to Data Mart Migration Spike (mcbpp→cbpp) | [CIA-6660/](./CIA-6660/) | Parent: CIA-6604, Related: CIA-6614 |
| [CIA-6614](https://letsgetchecked.atlassian.net/browse/CIA-6614) | Task | In Progress | 2026-12-02 | Dependency & Impact Mapping - Dashboards | [CIA-6614_migration_dashboard_audit/](./CIA-6614_migration_dashboard_audit/) | Parent: CIA-6604, Initiative: CROS-484 |
| [CIA-6604](https://letsgetchecked.atlassian.net/browse/CIA-6604) | Epic | To-Do | 2026-12-02 | Scope migration commercial_bp_payer_program - Internal Dashboards | [CIA-6604_commercial_bp_payer_migration/](./CIA-6604_commercial_bp_payer_migration/) | Child: CIA-6614, CIA-6615, CIA-6616, CIA-6660 |
| [DSRBI-3316](https://letsgetchecked.atlassian.net/browse/DSRBI-3316) | Task | In Progress | 2026-12-11 | Logic check of Looker Dashboard | [DSRBI-3316_orders_dispatch_logic_check/](./DSRBI-3316_orders_dispatch_logic_check/) | Dashboard: Orders to be Dispatch (ID 647) |
| [DE-9512](https://letsgetchecked.atlassian.net/browse/DE-9512) | Bug | In Progress | 2026-12-09 | Diagnostic Results Duplicate Cleanup & Outlier | [DE-9512_diagnostic_results_duplicates/](./DE-9512_diagnostic_results_duplicates/) | Related: DE-9108, DE-9546, DSRBI-3090 |
| [DSRBI-3310](https://letsgetchecked.atlassian.net/browse/DSRBI-3310) | Task | In Progress | 2026-12-04 | Investigate Table Replacement in Diagnostic Results | [DSRBI-3310_table_replacement_investigation/](./DSRBI-3310_table_replacement_investigation/) | Confluence: [Table Replacement](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6554812418), SQL: `DSRBI-3310_table_replacement_investigation.sql` |
| [DSRBI-3309](https://letsgetchecked.atlassian.net/browse/DSRBI-3309) | Task | In Progress | 2026-12-03 | Validate Query for B2B Programs and Core | [DSRBI-3309_b2b_programs_validation/](./DSRBI-3309_b2b_programs_validation/) | Related: DE-9245 |
| [DSRBI-3090](https://letsgetchecked.atlassian.net/browse/DSRBI-3090) | Task | Blocked | 2026-06-09 | Investigate Duplicated Diagnostic Results | [DSRBI-3090_diagnostic_results_duplicates/](./DSRBI-3090_diagnostic_results_duplicates/) | Confluence: [Duplicates Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6538002443), SQL: `DSRBI-3090_diagnostic_results_qa.sql`, Library: [results/duplicates.md](../../library/business-logic/results/duplicates.md) |
| [DSRBI-3053](https://letsgetchecked.atlassian.net/browse/DSRBI-3053) | Task | Blocked | 2026-05-18 | Need a report that shows new fields in Core | [DSRBI-3053_new_core_fields_report/](./DSRBI-3053_new_core_fields_report/) | Related: DE-8392, DE-9245, DE-8815 |
| [DSRBI-2029](https://letsgetchecked.atlassian.net/browse/DSRBI-2029) | Task | Blocked | 2025-10-29 | Add Reporting for Orders Returned to Sender | [DSRBI-2029_orders_returned_to_sender/](./DSRBI-2029_orders_returned_to_sender/) | Confluence: [RTS Documentation](https://letsgetchecked.atlassian.net/wiki/spaces/2FT/pages/4858085377) |

---

## QA / Peer Review

| Key | Type | Status | Created | Summary | Folder | Cross-References |
|-----|------|--------|---------|---------|--------|------------------|
| [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245) | Story | Peer Review | 2026-10-30 | Cross-Source Program Join Investigation | [DE-9245_cross_source_program_join/](./DE-9245_cross_source_program_join/) | Confluence: [Cross-Source Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571), [Data Lineage](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548520995), [QA Analysis](https://letsgetchecked.atlassian.net/wiki/spaces/ds/pages/6529384539), SQL: `DE-9245_*.sql`, Library: [programs/data-lineage.md](../../library/business-logic/programs/data-lineage.md), [programs/geo-targeting.md](../../library/business-logic/programs/geo-targeting.md) |
| [DE-8885](https://letsgetchecked.atlassian.net/browse/DE-8885) | Task | QA | 2026-08-31 | Program Services: iLayer Program Descriptor Missing Active EU Data | [DE-8885_missing_eu_data/](./DE-8885_missing_eu_data/) | Related: DE-8392, DE-8880 |
| [DSRBI-3286](https://letsgetchecked.atlassian.net/browse/DSRBI-3286) | Task | QA | 2026-11-10 | [Client Portal] Results Summary dashboard (Fuze Rebrand) | [DSRBI-3286_fuze_results_summary_rebrand/](./DSRBI-3286_fuze_results_summary_rebrand/) | Related: DSRBI-3275, DSRBI-3276 |
| [DSRBI-3276](https://letsgetchecked.atlassian.net/browse/DSRBI-3276) | Task | QA | 2026-11-06 | [Client Portal] Results demographics dashboard (Fuze Rebrand) | [DSRBI-3276_fuze_demographics_rebrand/](./DSRBI-3276_fuze_demographics_rebrand/) | Related: DSRBI-3275, DSRBI-3286 |

---

## Done / Closed

| Key | Type | Status | Created | Summary | Folder | Cross-References |
|-----|------|--------|---------|---------|--------|------------------|
| [CIA-6553](https://letsgetchecked.atlassian.net/browse/CIA-6553) | Task | Done | 2026-11-18 | USPS Fraud - Report of BatchItems with Inbound Tracking Numbers | [CIA-6553_usps_fraud_batch_items/](./CIA-6553_usps_fraud_batch_items/) | SQL: `CIA-6553_usps_fraud_batch_items.sql`, `CIA-6553_diagnose_duplicates.sql` |
| [DSRBI-3294](https://letsgetchecked.atlassian.net/browse/DSRBI-3294) | Task | Closed | 2026-11-12 | Signify Client Data Request | [DSRBI-3294_signify_client_data/](./DSRBI-3294_signify_client_data/) | SQL: `DSRBI-3294_signify_lgc_codes_participants.sql` |
| [DSRBI-3293](https://letsgetchecked.atlassian.net/browse/DSRBI-3293) | Task | Closed | 2026-11-12 | Review of Engagement Strategy | [DSRBI-3293_engagement_strategy_review/](./DSRBI-3293_engagement_strategy_review/) | Confluence: [Kit Return Rate Investigation](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6505824257), Library: [orders/kit-return-rate.md](../../library/business-logic/orders/kit-return-rate.md) |
| [DSRBI-3268](https://letsgetchecked.atlassian.net/browse/DSRBI-3268) | Task | Closed | 2026-10-17 | USPS Shipping Data vs Core | [DSRBI-3268_usps_billing_vs_core/](./DSRBI-3268_usps_billing_vs_core/) | Confluence: [USPS Billing Reference](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6457360409), Library: [orders/usps-billing.md](../../library/business-logic/orders/usps-billing.md), Sub-tasks: DSRBI-3278, DSRBI-3279, DSRBI-3280 |
| [DSRBI-3222](https://letsgetchecked.atlassian.net/browse/DSRBI-3222) | Task | Done | 2026-09-10 | Investigate why Program Name field displays non-program name value | [DSRBI-3222_program_name_field_bug/](./DSRBI-3222_program_name_field_bug/) | — |
| [DSRBI-3204](https://letsgetchecked.atlassian.net/browse/DSRBI-3204) | Task | Done | 2026-09-02 | Return Turnaround Time for Ground Advantage Tests | [DSRBI-3204_ground_advantage_returns/](./DSRBI-3204_ground_advantage_returns/) | Related: DSRBI-3202 |
| [DSRBI-3202](https://letsgetchecked.atlassian.net/browse/DSRBI-3202) | Task | Done | 2026-09-01 | Transit Time Data Request | [DSRBI-3202_transit_time_data/](./DSRBI-3202_transit_time_data/) | Related: DSRBI-3204 |
| [DSRBI-3160](https://letsgetchecked.atlassian.net/browse/DSRBI-3160) | Task | Closed | 2026-07-22 | Bulk shipments to be added to dispatch reports | [DSRBI-3160_bulk_shipments_dispatch/](./DSRBI-3160_bulk_shipments_dispatch/) | — |
| [DSRBI-3100](https://letsgetchecked.atlassian.net/browse/DSRBI-3100) | Task | Closed | 2026-06-19 | Looker - Workforce management TATs not showing | [DSRBI-3100_workforce_tats_fix/](./DSRBI-3100_workforce_tats_fix/) | — |
| [DSRBI-3091](https://letsgetchecked.atlassian.net/browse/DSRBI-3091) | Task | Done | 2026-06-09 | Add Temp Campaign into Looker db logic | [DSRBI-3091_temp_campaign_looker/](./DSRBI-3091_temp_campaign_looker/) | Related: OM-20826, DSRBI-3087 |
| [DSRBI-3087](https://letsgetchecked.atlassian.net/browse/DSRBI-3087) | Task | Done | 2026-06-08 | Looker - Monrovia Barcode Summary Call Logs | [DSRBI-3087_monrovia_barcode_call_logs/](./DSRBI-3087_monrovia_barcode_call_logs/) | Related: DSRBI-3091, OM-20983 |
| [DE-8880](https://letsgetchecked.atlassian.net/browse/DE-8880) | Task | Done | 2026-08-27 | Duplicate active features for Program Services (iLayer) | [DE-8880_duplicate_active_features/](./DE-8880_duplicate_active_features/) | Related: DE-8392 |
| [DE-8815](https://letsgetchecked.atlassian.net/browse/DE-8815) | Task | Done | 2026-08-12 | Follow Up: Program Services Data in iLayer | [DE-8815_program_services_followup/](./DE-8815_program_services_followup/) | Related: DE-8392 |
| [DE-8392](https://letsgetchecked.atlassian.net/browse/DE-8392) | Task | Done | 2026-05-27 | Need Program Services Data in iLayer | [DE-8392_program_services_ilayer/](./DE-8392_program_services_ilayer/) | Confluence: [Program Services in iLayer](https://letsgetchecked.atlassian.net/wiki/spaces/DWH/pages/6018007045/ProgramServicesDatainiLayer), Related: DSRBI-3053, DE-8815, DE-8880, DE-8885 |
| [DB-13739](https://letsgetchecked.atlassian.net/browse/DB-13739) | DB Request | Done | 2026-05-06 | AWS Redshift: Request for Prod & Staging | [DB-13739_redshift_access_request/](./DB-13739_redshift_access_request/) | — |
| [DSRBI-2798](https://letsgetchecked.atlassian.net/browse/DSRBI-2798) | Bug | Closed | 2025-09-05 | Molina KDB1 Bulk Program Looker Mapping | [DSRBI-2798_molina_looker_mapping/](./DSRBI-2798_molina_looker_mapping/) | — |

---

## Tasks Without Folders

The following tasks are referenced or were trivial but do not have dedicated folders:

| Key | Summary | Notes |
|-----|---------|-------|
| [DSRBI-3264](https://letsgetchecked.atlassian.net/browse/DSRBI-3264) | Unknown | No folder — verify Jira for details |
| [CIA-6615](https://letsgetchecked.atlassian.net/browse/CIA-6615) | Query & Data Validation | Child of CIA-6604 |
| [CIA-6616](https://letsgetchecked.atlassian.net/browse/CIA-6616) | Schema & Data Parity Audit | Child of CIA-6604 |
| [DSRBI-3278](https://letsgetchecked.atlassian.net/browse/DSRBI-3278) | Validate USPS bill with Core/iLayer | Sub-task of DSRBI-3268 |
| [DSRBI-3279](https://letsgetchecked.atlassian.net/browse/DSRBI-3279) | Build process to prevent/catch overbilling | Sub-task of DSRBI-3268 |
| [DSRBI-3280](https://letsgetchecked.atlassian.net/browse/DSRBI-3280) | Validate Core <> iLayer dispatch dates | Sub-task of DSRBI-3268 |
| [DSRBI-3275](https://letsgetchecked.atlassian.net/browse/DSRBI-3275) | Fuze Health Rebrand Parent Epic | Parent of DSRBI-3286, DSRBI-3276 |
| [DSRBI-3025](https://letsgetchecked.atlassian.net/browse/DSRBI-3025) | Support Commercial 2026 | Parent epic for some tasks |

---

## By Theme

### iLayer & Data Engineering
- [DE-9245_cross_source_program_join/](./DE-9245_cross_source_program_join/) — Cross-Source Program Join (key investigation)
- [DE-8392_program_services_ilayer/](./DE-8392_program_services_ilayer/) — Program Services Data in iLayer (original request)
- [DE-8815_program_services_followup/](./DE-8815_program_services_followup/) — Patient Notification Strategy (follow-up)
- [DE-8880_duplicate_active_features/](./DE-8880_duplicate_active_features/) — Duplicate Active Features (bug fix)
- [DE-8885_missing_eu_data/](./DE-8885_missing_eu_data/) — Missing EU Data (bug fix)
- [DSRBI-3090_diagnostic_results_duplicates/](./DSRBI-3090_diagnostic_results_duplicates/) — Diagnostic Results Duplicates (blocked)
- [DE-9512_diagnostic_results_duplicates/](./DE-9512_diagnostic_results_duplicates/) — Duplicate Cleanup Request (4 root causes identified)

### Looker Dashboards
- [DSRBI-3290-3291-3308_fuze_rebrand_client_portal/](./DSRBI-3290-3291-3308_fuze_rebrand_client_portal/) — Fuze Rebrand: Imaging dashboards + tooltips (PR #125)
- [OM-22633_looker_appointments_missing/](./OM-22633_looker_appointments_missing/) — Onsite Appointments Missing (PDT refresh issue)
- [DSRBI-3310_table_replacement_investigation/](./DSRBI-3310_table_replacement_investigation/) — Table Replacement Investigation
- [DSRBI-3286_fuze_results_summary_rebrand/](./DSRBI-3286_fuze_results_summary_rebrand/) — Results Summary Rebrand (Fuze)
- [DSRBI-3276_fuze_demographics_rebrand/](./DSRBI-3276_fuze_demographics_rebrand/) — Results Demographics Rebrand (Fuze)
- [DSRBI-3316_orders_dispatch_logic_check/](./DSRBI-3316_orders_dispatch_logic_check/) — Orders to Dispatch Logic Check
- [DSRBI-3087_monrovia_barcode_call_logs/](./DSRBI-3087_monrovia_barcode_call_logs/) — Monrovia Barcode Call Logs
- [DSRBI-3091_temp_campaign_looker/](./DSRBI-3091_temp_campaign_looker/) — Temp Campaign Addition
- [DSRBI-3100_workforce_tats_fix/](./DSRBI-3100_workforce_tats_fix/) — Workforce TATs Fix
- [DSRBI-2798_molina_looker_mapping/](./DSRBI-2798_molina_looker_mapping/) — Molina Mapping Fix

### USPS & Shipping
- [DSRBI-3268_usps_billing_vs_core/](./DSRBI-3268_usps_billing_vs_core/) — USPS Billing vs Core (overbilling)
- [CIA-6553_usps_fraud_batch_items/](./CIA-6553_usps_fraud_batch_items/) — USPS Fraud Batch Items
- [DSRBI-3202_transit_time_data/](./DSRBI-3202_transit_time_data/) — Transit Time Data
- [DSRBI-3204_ground_advantage_returns/](./DSRBI-3204_ground_advantage_returns/) — Return Turnaround Time

### Ad-Hoc Data Requests
- [DSRBI-3294_signify_client_data/](./DSRBI-3294_signify_client_data/) — Signify Client LGC Codes
- [DSRBI-3202_transit_time_data/](./DSRBI-3202_transit_time_data/) — USPS Transit Time
- [DSRBI-3204_ground_advantage_returns/](./DSRBI-3204_ground_advantage_returns/) — Ground Advantage Returns

### CIA Board Migration
- [CIA-6604_commercial_bp_payer_migration/](./CIA-6604_commercial_bp_payer_migration/) — Scope commercial_bp_payer_program (Epic)
- [CIA-6614_migration_dashboard_audit/](./CIA-6614_migration_dashboard_audit/) — Dependency & Impact Mapping (mcbpp→cbpp audit)

### Administrative
- [DB-13739_redshift_access_request/](./DB-13739_redshift_access_request/) — Redshift Access Request

---

*Last updated: 2026-12-22*
