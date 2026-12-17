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
| [CIA-6614](CIA-6614/) | Dependency & Impact Mapping - Dashboards | In Progress |
| [CIA-6604](CIA-6604/) | Scope migration commercial_bp_payer_program | To-Do |
| [DSRBI-3316](DSRBI-3316/) | Logic check of Looker Dashboard | To do |
| [DSRBI-3310](DSRBI-3310/) | Investigate Table Replacement in Diagnostic Results | In Progress |
| [DSRBI-3309](DSRBI-3309/) | Validate Query for B2B Programs and Core | In Progress |
| [DE-9512](DE-9512/) | Diagnostic Results Duplicate Cleanup | To do |
| [DE-9245](DE-9245/) | Cross-Source Program Join Investigation | Peer Review |
| [DSRBI-3090](DSRBI-3090/) | Investigate Duplicated Diagnostic Results | Blocked |
| [DSRBI-3286](DSRBI-3286/) | Results Summary dashboard (Fuze Rebrand) | QA |
| [DSRBI-3276](DSRBI-3276/) | Results demographics dashboard (Fuze Rebrand) | QA |
| [CIA-6553](CIA-6553/) | USPS Fraud - BatchItems with Mailer ID | Done |
| [DSRBI-3294](DSRBI-3294/) | Signify Client Data Request | Closed |
| [DSRBI-3268](DSRBI-3268/) | USPS Shipping Data vs Core | Closed |
| [DSRBI-3053](DSRBI-3053/) | Report showing new fields in Core | Blocked |
| [DSRBI-2029](DSRBI-2029/) | Add Reporting for Orders Returned to Sender | Blocked |

## All Tasks

See [INDEX.md](INDEX.md) for comprehensive list with cross-references.

---

*Note: Large data exports stay in `~/Downloads/`. Only small reference files go here.*
