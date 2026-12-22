# Repository Library

Guide to all repositories used in data work at LetsGetChecked.

## 🎯 Quick Reference

| Repo | Purpose | When to Use |
|------|---------|-------------|
| ds-ilayer-queries | iLayer SQL queries and patterns | Writing/storing SQL for iLayer |
| ds-util-looker | Internal Looker dashboards | LGC staff dashboards |
| ds-util-looker-external | Client Portal dashboards | Customer-facing dashboards |
| database-deployment | iLayer DDL definitions | Understanding table structures |
| de-redshift | DAL/Staging layer SQL | Transformation logic |
| Core | Core application source | Understanding business logic |

---

## ⚙️ Setup & Configuration

### MCP Setup Guide
**How to configure Kiro MCP servers**

- Location: `library/setup/mcp-setup-guide.md`
- Contains: Configuration templates, troubleshooting, Confluence V2 API workarounds
- Use when: Setting up a new workspace, debugging MCP issues

---

## 📊 Data & Analytics

### ds-ilayer-queries
**Primary query repository for iLayer work**

- Location: `/Users/chase.sommer/ds-ilayer-queries`
- Contains: SQL queries, examples, base patterns
- Key folders:
  - `queries/base/` - Reusable base queries
  - `queries/examples/` - Documented examples
  - `dbeaver/` - Ad-hoc query files
  - `knowledge-base/` - iLayer documentation

### ds-util-looker
**Internal Looker dashboards**

- Location: `/Users/chase.sommer/ds-util-looker`
- Contains: LookML for internal dashboards
- Use when: Building dashboards for LGC staff

### ds-util-looker-external
**Client Portal Looker dashboards**

- Location: `/Users/chase.sommer/ds-util-looker-external`
- Contains: LookML for customer-facing dashboards
- Key folders:
  - `redshift/dashboards/insights_center/` - Client Insights Center
  - `redshift/dashboards/demographics/` - Demographics dashboards

### ds-reporting-configurations
**Reporting Engine configurations**

- Location: `/Users/chase.sommer/ds-reporting-configurations`
- Contains: YAML configs for automated reports

---

## 🏗️ Infrastructure & DDL

### database-deployment (iLayer DDL)
**iLayer table definitions**

- Location: `/Users/chase.sommer/database-deployment`
- Contains: DDL for iLayer schema
- Use when: Need to understand table structure, columns, constraints

### de-redshift (DAL/Staging)
**Data Access Layer transformations**

- Location: `/Users/chase.sommer/de-redshift`
- Contains: SQL for DAL views and staging
- Use when: Understanding how data is transformed

### de-datamart (SQL Mesh)
**Data mart definitions**

- Location: `/Users/chase.sommer/de-datamart`
- Contains: SQL Mesh models
- Use when: Working with aggregated/mart-level data

### redshift-ddm-views (PII masked)
**PII-masked view definitions**

- Location: `/Users/chase.sommer/redshift-ddm-views`
- Contains: Views with dynamic data masking
- Use when: Need PII-safe access patterns

---

## 🔄 Data Pipeline (Halo)

### halo-api (Source)
**Halo API source code**

- Location: `/Users/chase.sommer/halo-api`
- Use when: Understanding Kafka message structures

### halo-inbounds-*
**Kafka inbound processors**

Each handles specific event types:
- `halo-inbounds-customer` - Customer events
- `halo-inbounds-activation` - Kit activations
- `halo-inbounds-coreorder` - Orders from Core
- `halo-inbounds-diagnostic-results` - Lab results
- `halo-inbounds-prescription` - Prescriptions
- `halo-inbounds-salesforce` - Salesforce sync
- `halo-inbounds-entityupdater` - Entity updates

Use when: Tracing how data flows from source to iLayer

---

## 🔧 Application Source

### Core
**Core application (legacy)**

- Location: `/Users/chase.sommer/Core`
- Contains: C# source for Core application
- Use when: Understanding legacy business logic, field mappings

### ProgramService (B2B Program)
**Program service source**

- Location: `/Users/chase.sommer/ProgramService`
- Contains: Program management service
- Use when: Understanding B2B program configuration

---

## 📝 Notes

- All paths are absolute on Chase's machine
- Repos are added to workspace via `data-pipeline.code-workspace`
- For iLayer queries, start with `ds-ilayer-queries` knowledge base
