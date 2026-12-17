# Work Tasks

Organized by Jira ticket ID.

## Structure

Each task folder contains:
```
DSRBI-XXXX/
├── README.md           # Summary, links, findings
├── *.sql               # SQL files used
├── *.md                # Additional documentation (audits, analysis)
├── *.csv               # Data exports (if small)
└── notes.md            # Investigation notes
```

## Naming Convention

- Folder: `<TICKET-ID>` (e.g., `DSRBI-3286`)
- SQL files: `<TICKET-ID>_<description>.sql`
- Exports: `<TICKET-ID>_<description>.csv`

## Recent Tasks

| Ticket | Description | Status |
|--------|-------------|--------|
| [CIA-6614](CIA-6614_migration_dashboard_audit/) | Dependency & Impact Mapping - Dashboards | In Progress |
| [CIA-6604](CIA-6604_commercial_bp_payer_migration/) | Scope migration commercial_bp_payer_program | To-Do |
| [DSRBI-3316](DSRBI-3316_looker_logic_check/) | Logic check of Looker Dashboard | To do |
| [DSRBI-3310](DSRBI-3310_table_replacement_investigation/) | Investigate Table Replacement in Diagnostic Results | In Progress |
| [DSRBI-3309](DSRBI-3309_b2b_programs_validation/) | Validate Query for B2B Programs and Core | In Progress |
| [DE-9512](DE-9512_diagnostic_results_cleanup/) | Diagnostic Results Duplicate Cleanup | To do |
| [DE-9245](DE-9245_cross_source_program_join/) | Cross-Source Program Join Investigation | Peer Review |
| [DSRBI-3090](DSRBI-3090_diagnostic_results_duplicates/) | Investigate Duplicated Diagnostic Results | Blocked |
| [DSRBI-3286](DSRBI-3286_fuze_results_summary_rebrand/) | Results Summary dashboard (Fuze Rebrand) | QA |
| [DSRBI-3276](DSRBI-3276_fuze_demographics_rebrand/) | Results demographics dashboard (Fuze Rebrand) | QA |
| [CIA-6553](CIA-6553_usps_fraud_batch_items/) | USPS Fraud - BatchItems with Mailer ID | Done |
| [DSRBI-3294](DSRBI-3294_signify_client_data/) | Signify Client Data Request | Closed |
| [DSRBI-3268](DSRBI-3268_usps_billing_vs_core/) | USPS Shipping Data vs Core | Closed |
| [DSRBI-3053](DSRBI-3053_new_core_fields_report/) | Report showing new fields in Core | Blocked |
| [DSRBI-2029](DSRBI-2029_orders_returned_to_sender/) | Add Reporting for Orders Returned to Sender | Blocked |

## All Tasks

See [INDEX.md](INDEX.md) for comprehensive list with cross-references.

---

*Note: Large data exports stay in `~/Downloads/`. Only small reference files go here.*
