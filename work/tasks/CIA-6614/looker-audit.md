# CIA-6614: Looker Audit - mv_commercial_bp_payer_program References

**Ticket:** [CIA-6614](https://letsgetchecked.atlassian.net/browse/CIA-6614)  
**Migration:** `dal.mv_commercial_bp_payer_program` (mcbpp) → `data_mart.commercial.commercial_bp_payer_program` (cbpp)  
**Repo Audited:** ds-util-looker  
**Date:** 2026-12-16

---

## Summary Counts

| Metric | Count |
|--------|-------|
| **Total Files Referencing `mv_commercial_bp_payer_program`** | 27 |
| **Views with Derived Table SQL** | 27 |
| **Downstream Dashboards** | 11 |
| **Unique Source Columns Referenced** | 149 |

---

## Files Table

| File Path (relative to ds-util-looker/redshift/) | Type | Reference Type | Alias Used |
|--------------------------------------------------|------|----------------|------------|
| `views/03_derived_views/results_b2b_programs/results_b2b_programs.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/results_b2b_programs/dal_commercial_bp_payer_program.view.lkml` | view | FROM | `bpp` |
| `views/03_derived_views/results_b2b_programs/all_calls.view.lkml` | view | FROM + JOIN | `bpp` |
| `views/03_derived_views/results_b2b_programs/call_monitoring.view.lkml` | view | FROM + JOIN | `bpp` |
| `views/03_derived_views/results_b2b_programs/call_outcome_b2b_programs.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/results_b2b_programs/halo_call_outcome.view.lkml` | view | PDT include | (via dal_commercial_bp_payer_program) |
| `views/03_derived_views/agent_attribution/agent_attribution.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/agent_attribution/agent_attribution_kit_return.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/engagement_b2b_programs/engagement_all_calls.view.lkml` | view | FROM + JOIN | `bpp` |
| `views/03_derived_views/engagement_b2b_programs/engagement_all_calls_with_historical.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/engagement_b2b_programs/engagement_call_outcome_combined.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/engagement_b2b_programs/util.view.lkml` | view | FROM | `bpp` |
| `views/03_derived_views/GEHA/direct_call.view.lkml` | view | FROM + JOIN | `bpp` |
| `views/03_derived_views/pofo/pofo_order_flow.view.lkml` | view | LEFT JOIN | `payer_program_dal` |
| `views/03_derived_views/program_comparison/member_details.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/Scrub/engagement_scrub.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/03_derived_views/sla/sla_audit.view.lkml` | view | LEFT JOIN | `bpp` |
| `views/03_derived_views/sla/sla_call_metric.view.lkml` | view | LEFT JOIN | `bpp` |
| `views/03_derived_views/sla/sla_shipping.view.lkml` | view | LEFT JOIN | `bpp` |
| `views/03_derived_views/sla/sla_target.view.lkml` | view | FROM | `bpp` |
| `views/03_derived_views/sla/sla_sub_views/sla_partial_results.view.lkml` | view | INNER JOIN | `mcbpp` |
| `views/05_views_for_external_apps/ext_view_payer_program_dal.view.lkml` | view | FROM + JOINs | `bpp` |
| `views/05_views_for_external_apps/ext_view_hedis_v2.view.lkml` | view | FROM + JOIN | `mcbpp` |
| `views/05_views_for_external_apps/ext_view_member_activity.view.lkml` | view | FROM + JOINs | `mcbpp` |
| `views/05_views_for_external_apps/ext_view_optum_custom_engagement.view.lkml` | view | LEFT JOIN | `mcbmpp` |
| `views/05_views_for_external_apps/ext_view_patient_engagement.view.lkml` | view | FROM + JOINs | `mcbpp` |
| `views/05_views_for_external_apps/ext_view_sync_visits.view.lkml` | view | LEFT JOIN | `mcbpp` |

---

## Downstream Dashboards

| Dashboard Path | Views Used |
|----------------|------------|
| `dashboards/results_b2b_programs/b2b_result_letters.dashboard.lookml` | results_b2b_programs |
| `dashboards/results_b2b_programs/call_outcome_monitoring.dashboard.lookml` | results_b2b_programs |
| `dashboards/results_b2b_programs/clinical_results_by_program.dashboard.lookml` | results_b2b_programs |
| `dashboards/engagement_b2b_programs/autodialer_productivity_report.dashboard.lookml` | engagement_all_calls |
| `dashboards/engagement_b2b_programs/engagement_call_outcome_combined.dashboard.lookml` | engagement_call_outcome_combined |
| `dashboards/engagement_b2b_programs/engagement_testing.dashboard.lookml` | engagement_all_calls_with_historical |
| `dashboards/sla/sla_audit.dashboard.lookml` | sla_audit |
| `dashboards/pofo/order_flow_insights.dashboard.lookml` | pofo_order_flow |
| `dashboards/data_quality/dq_looker_external_views.dashboard.lookml` | ext_view_payer_program_dal |
| `dashboards/iLayer/genomics/myGeneticScreening_insights.dashboard.lookml` | (indirect) |
| `dashboards/iLayer/genomics/myGeneticScreening_insights_external.dashboard.lookml` | (indirect) |

---

## Migration Impact Assessment

### Critical Priority (Published DB Views - External Dependencies)
1. **ext_view_payer_program_dal** - Published as DB view, used by external reporting engine
2. **ext_view_hedis_v2** - Published as DB view, client hedis reporting
3. **ext_view_member_activity** - Published as DB view
4. **ext_view_patient_engagement** - Published as DB view
5. **ext_view_optum_custom_engagement** - Published as DB view

### High Priority (Core Business Views)
1. **results_b2b_programs** - Primary view for B2B results reporting, 11+ dashboards
2. **sla_audit** - SLA compliance tracking
3. **engagement_all_calls_with_historical** - Engagement tracking

### Medium Priority (Supporting Views)
1. **dal_commercial_bp_payer_program** - Date-filtered subset
2. **agent_attribution** / **agent_attribution_kit_return**
3. **engagement_all_calls** / **engagement_call_outcome_combined**
4. **sla_target** / **sla_shipping** / **sla_call_metric**
5. **pofo_order_flow**
6. **member_details**

### Low Priority
1. **util** - Simple helper view
2. **engagement_scrub**
3. **direct_call** (GEHA specific)
4. **sla_partial_results**
5. **ext_view_sync_visits**

---

## Common Join Conditions

```sql
-- Registration-based joins
bpp.registration_id = ftr.registration_id
bpp.registration_id = reg.registration_id

-- LGC Code joins (Salesforce)
bpp.lgc_code = tk.lgc_code__c
bpp.lgc_code = vca.lgc_code__c

-- Patient + Program joins
bpp.patient_id = sv.patient_id AND bpp.payer_program_id = sv.core_program_id
bpp.patient_id = pat_det.core_patient_id

-- External ID joins
lower(payer_program_dal.optin_external_id) = lower(pofo_order.opt_in_external_id)
```

---

## Common Filter Patterns

| Filter | Location |
|--------|----------|
| `bpp.optin_deleted_at is null` | ext_view_payer_program_dal, ext_view_hedis_v2 |
| `bpp.smoketest = FALSE` | member_details |
| `NOT ... like '%smoketest%'` | ext_view_payer_program_dal, pofo_order_flow |
| `bpp.date_registration_cancelled is null` | sla_audit, sla_shipping |
| `bpp.date_optin_cancelled is null` | sla_audit, sla_shipping |
| `bpp.current_registration_status not in (12)` | ext_view_hedis_v2 |
| `bpp.current_optin_status not in (1)` | ext_view_hedis_v2 |
| `bpp.date_test_result_min IS NOT NULL` | dal_commercial_bp_payer_program |

---

## Unique Source Columns Referenced (149 total)

### ID Columns
- `opt_in_item_id`, `original_opt_in_item_id`, `opt_in_item_external_id`, `opt_in_id`
- `order_id`, `registration_id`, `payer_program_id`, `patient_id`, `customer_id`, `region_sk`

### Program & Reseller
- `program_name`, `dispatch_reseller_id`, `ingestion_reseller_id`
- `dispatch_reseller_name`, `ingestion_reseller_name`, `dispatch_or_ingestion_reseller_id`

### Member Info - Optin Order Source
- `member_first_name_src_optin_order`, `member_last_name_src_optin_order`, `member_middle_name_src_optin_order`
- `sex_src_optin_order`, `dob_src_optin_order`
- `member_phone_number_src_optin_order`, `member_email_src_optin_order`
- `member_address_1_src_optin_order`, `member_address_2_src_optin_order`
- `member_city_src_optin_order`, `member_state_src_optin_order`, `member_zip_src_optin_order`
- `source_reseller_external_patient_id_src_optin_order`

### Order & Dispatch
- `date_opted_in`, `date_ordered`, `date_dispatch`, `date_ingest`
- `order_status_core`, `order_status_frontend`
- `lgc_code`, `alpha_code`, `opt_in_code`, `optin_external_id`
- `dispatch_code`, `dispatch_address_line1`, `dispatch_address_line2`
- `dispatch_city`, `dispatch_state`, `dispatch_postalcode`

### Test Kit Info
- `test_kit_code`, `test_kit_name`, `kit_expiry_date`

### Lab & Results Dates
- `date_lab_received_min`, `date_lab_received_max`
- `date_test_result_min`, `date_test_result_max`, `date_last_test`
- `date_result_reported_min`, `date_result_approved_by_physician_min/max`
- `date_result_released_min`, `date_result_released_max`

### Letter & Notification
- `pcp_letter_sent_min`, `pcp_letter_sent_max`, `pcp_letter_notification_status`
- `member_letter_sent_min`, `member_letter_sent_max`, `member_letter_notification_status`
- `member_letter_sent_qty`, `member_letter_undelivered_qty`
- `pcp_letter_sent_qty`, `pcp_letter_undelivered_qty`

### Status & Replacement
- `current_optin_status`, `current_registration_status`
- `current_optin_status_timestamp`, `current_registration_status_timestamp`
- `replaced`, `replacement_reason`, `date_optin_replaced`

*(Full list of 149 columns available in raw audit data)*

---

## Notes

1. **No schema references to `data_mart.commercial`** - All current references use `dal.mv_commercial_bp_payer_program`
2. **Multiple alias patterns used** - `bpp`, `mcbpp`, `mcbmpp`, `payer_program_dal`
3. **5 views published as DB views** - Require coordination with downstream consumers before migration
