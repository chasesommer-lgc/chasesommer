# Chase Sommer's Knowledge Base

Personal repository for documenting work, learnings, and agent collaboration patterns at LetsGetChecked.

> **🤖 Agents**: Read [AGENTS.md](AGENTS.md) first. This repo must be used and updated every session.

> **🌐 Public**: All Confluence pages linked from this repo are public within LGC. This repo itself is the source of truth for Chase's work and preferences.

---

## 📁 Structure

```
chasesommer/
├── agent-rules/          # How agents should work with me
├── library/              # Reference documentation
│   ├── repos/            # Guide to all repos we use
│   └── business-logic/   # High-level domain knowledge
├── work/                 # Active and completed work
│   ├── tickets/          # Organized by ticket ID
│   ├── exports/          # Data exports (CSVs, etc.)
│   └── confluence/       # Links to published pages
└── README.md             # You are here
```

---

## 🤖 Agent Rules

Guidelines for AI agents working with me:

| File | Purpose |
|------|---------|
| [sql-style.md](agent-rules/sql-style.md) | SQL formatting standards (lowercase keywords, leading commas, CTEs) |
| [conventions.md](agent-rules/conventions.md) | Git, Jira, file naming conventions |
| [workflows.md](agent-rules/workflows.md) | Common task workflows and patterns |

---

## 📚 Library

### Repos
[Full Repository Index](library/repos/INDEX.md) — Guide to all repositories used in data work.

Quick reference:

| Repo | Purpose |
|------|---------|
| ds-ilayer-queries | iLayer SQL queries and patterns |
| ds-util-looker | Internal Looker dashboards |
| ds-util-looker-external | Client Portal dashboards |
| database-deployment | iLayer DDL definitions |

### Data Pipeline Workspace
[Setup Guide](library/data-pipeline-workspace/README.md) — How to replicate Chase's Kiro setup for data work.

Includes guides for: MCP servers, multi-root workspaces, skills, steering, hooks, knowledge bases, and VS Code fallback setup. Plus copy-paste prompts to build everything.

### Business Logic
[Business Logic Index](library/business-logic/INDEX.md) — Domain knowledge captured from investigations.

Key topics:
- [USPS Billing](library/business-logic/orders/usps-billing.md) — Billing vs dispatch timing
- [Diagnostic Duplicates](library/business-logic/results/duplicates.md) — Why biomarkers have duplicate rows
- [Program Data Lineage](library/business-logic/programs/data-lineage.md) — Core vs B2B Program Service data flow
- [Geo Targeting](library/business-logic/programs/geo-targeting.md) — US vs EU program classification

---

## 📋 Work

### Tickets
[Ticket Index](work/tickets/INDEX.md) — Master list of all Jira tickets with status, links, and cross-references.

| Status | Count |
|--------|-------|
| Open / In Progress / Blocked | 8 |
| QA / Peer Review | 4 |
| Done / Closed | 16 |

Recent active tickets:
- [DSRBI-3310](work/tickets/DSRBI-3310/) — Table Replacement Investigation (In Progress)
- [DE-9245](work/tickets/DE-9245/) — Cross-Source Program Join (Peer Review)
- [DSRBI-3286](work/tickets/DSRBI-3286/) — Results Summary Rebrand (QA)

### Confluence
[Confluence Index](work/confluence/README.md) — Links to all authored Confluence pages.

### Exports
[Exports folder](work/exports/) — Data exports and CSVs (large files stay in `~/Downloads/`).

---

## 🎯 Purpose

1. **Agent Collaboration**: Provide consistent rules and context for AI agents working with me
2. **Knowledge Capture**: Document learnings from investigations so they're reusable
3. **Work Organization**: Single place to find all work products by ticket
4. **Team Sharing**: Make my work discoverable and usable by others

---

## 📝 Conventions

### Ticket Folders
Each ticket folder (`work/tickets/<TICKET-ID>/`) contains:
- `README.md` — Summary, links, findings
- SQL files used for the investigation
- Notes or additional documentation

### Business Logic Docs
Captured from real investigations. Each doc includes:
- The business question it answers
- Key learnings
- SQL patterns that work
- Links to source tickets

### SQL Files
- Ad-hoc queries: `dbeaver/<TICKET-ID>_<description>.sql`
- Stored in `ds-ilayer-queries` repo, not here

---

*This repo is designed to work with AI agents. The structure and documentation are optimized for both human navigation and agent context.*
