# Confluence Pages

Links to published documentation.

## My Confluence Space

[Chase Sommer's Space](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32)

### 🏠 Personal Page (Sales Funnel)

**[Chase Sommer - Overview](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/5906334154)** (Page ID: 5906334154)

Internal "sales page" designed to maximize discoverability and provide value:
- **CTAs**: Slack DM, Jira ticket creation (auto-assigned), email
- **Services**: iLayer queries, Looker dashboards, data investigations
- **Tools**: GitHub repos with clone commands, SQL style guide, AI agent skills
- **Live data**: Jira macro showing current tickets
- **SEO**: 15+ labels, keyword-stuffed sections for internal search

**Labels applied**: ilayer, sql, redshift, looker, lookml, dashboard, analytics, kafka, halo, data-science, data-pipeline, data-request, client-portal, ai-workflows, investigation

**Deep links used**:
- Slack desktop: `slack://user?team=T0245J0AZ&id=U0B0PE71UJ2` (note: Confluence may strip custom protocols)
- Gmail compose: `https://mail.google.com/mail/?view=cm&to=chase.sommer@fuzehealth.com`
- Jira create: Pre-filled with project, type, assignee, summary prefix

### 📖 LGC Business Dictionary

**[LGC Business Dictionary](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6558285877)** (Page ID: 6558285877)

Company-wide terminology reference covering all domains:
- **Business & Operations**: B2B, D2C, Program, LOB, Client, Member, Patient, Geo
- **Orders & Fulfillment**: Order, Kit, Dispatch, Manifest, Autobot, Scurri
- **Testing & Results**: Registration, Activation, OptIn, Diagnostic Result, Biomarker, Panel, PSC, DRF
- **Systems & Technology**: Core, Halo, iLayer, DAL, Kafka, Redshift, Looker, Braze, Salesforce, POM, IDP
- **Data & Analytics**: Event, Party, Grain, CTE, Type Table, is_active
- **Status Codes**: Order statuses, Event subtypes

**CTAs**: 
- "Suggest an edit" button creates pre-filled Jira ticket
- Slack DM link for quick questions

**Labels applied**: glossary, dictionary, terminology, definitions, acronyms, b2b, ilayer, data-science, onboarding, reference

## Page Index

### Investigations

| Title | Date | URL | Related Ticket | Description | Ticket Folder |
|-------|------|-----|----------------|-------------|---------------|
| DSRBI-3310: Table Replacement Investigation - Can iLayer Replace DAL? | 2026-12-14 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6554812418) | DSRBI-3310 | Investigates migrating Looker view from dal.fct_test_result to iLayer tables | [DSRBI-3310](../tickets/DSRBI-3310/) |
| DE-9245: Cross-Source Program Join Investigation | 2026-12-11 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571) | DE-9245 | Documents the cross-source join pattern for B2B Program config using program_external_id | [DE-9245](../tickets/DE-9245/) |
| Diagnostic Results Duplicates - Investigation Findings | 2026-12-08 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6538002443) | DSRBI-3090 | Root cause analysis of duplicate biomarker rows from multiple reference ranges | [DSRBI-3090](../tickets/DSRBI-3090/) |
| Kit Return Rate Problem - Investigation & Stakeholder Questions | 2026-11-30 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6505824257) | DSRBI-3293 | Stakeholder questions about engagement strategy and return rate analysis | [DSRBI-3293](../tickets/DSRBI-3293/) |

### Documentation

| Title | Date | URL | Related Ticket | Description | Ticket Folder |
|-------|------|-----|----------------|-------------|---------------|
| Program Data Lineage: Core vs B2B Program Service | 2026-12-11 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548520995) | DE-9245 | How program data flows through backend systems; why Core replicas mirror and where to get US/EU | [DE-9245](../tickets/DE-9245/) |
| USPS Billing vs Core Dispatch - Reference Guide | 2026-11-10 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6457360409) | DSRBI-3268 | How USPS billing works (manifested labels vs actual dispatch); reconciliation guide | [DSRBI-3268](../tickets/DSRBI-3268/) |

### Query QA & Analysis

| Title | Date | URL | Related Ticket | Description | Ticket Folder |
|-------|------|-----|----------------|-------------|---------------|
| DE-9245 QA Analysis: B2B Program iLayer Fields | 2026-12-04 | [Link](https://letsgetchecked.atlassian.net/wiki/spaces/ds/pages/6529384539) | DE-9245 | QA verification of B2B Program config field coverage (US vs EU gaps) | [DE-9245](../tickets/DE-9245/) |

---

## Publishing Workflow

When publishing to Confluence:
1. Use `publish-query-to-confluence` skill for query docs
2. Link back to this repo in the Confluence page
3. Add entry to appropriate table above
4. Update related ticket folder with Confluence link
5. **Add standard CTAs** - Every page must have top and bottom CTAs per [agent-rules/confluence-ctas.md](../../agent-rules/confluence-ctas.md)
