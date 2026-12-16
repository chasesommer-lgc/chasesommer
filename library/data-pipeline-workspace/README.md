# Data Pipeline Workspace Setup Guide

A comprehensive Kiro setup for data analysts and engineers working with SQL, Redshift, Confluence, and Jira. This guide documents Chase's setup and provides prompts for others to replicate it.

> **Goal**: An AI-assisted data pipeline environment where Kiro can write, validate, and document SQL queries end-to-end — including executing against your database and publishing to Confluence.

> **📬 Questions or feedback?** Reach out to Chase Sommer — Slack: @chase.sommer or email: chase.sommer@fuzehealth.com. Happy to help you get set up or improve these guides!

---

## What This Setup Provides

| Capability | How |
|------------|-----|
| **Write SQL from plain English** | Skills that translate business questions to validated queries |
| **Execute queries directly** | Redshift MCP server for live database access |
| **Auto-validate on save** | Hooks that check SQL quality when you save |
| **Route by complexity** | Hook that classifies requests before processing |
| **Document to Confluence** | MCP server + skill for publishing query documentation |
| **Manage Jira tickets** | MCP server for creating/updating tickets |
| **Multi-repo context** | Workspace file that includes related repos |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         YOUR WORKSPACE                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │   Skills         │  │   Steering       │  │   Hooks          │  │
│  │   (.kiro/skills) │  │   (.kiro/steering│  │   (.kiro/hooks)  │  │
│  │                  │  │                  │  │                  │  │
│  │  • write-query   │  │  • SQL rules     │  │  • complexity    │  │
│  │  • validate      │  │  • workflows     │  │    router        │  │
│  │  • convert       │  │  • tool bounds   │  │  • validate on   │  │
│  │  • explore       │  │  • conventions   │  │    save          │  │
│  │  • publish       │  │                  │  │                  │  │
│  └────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘  │
│           │                     │                     │             │
│           └─────────────────────┼─────────────────────┘             │
│                                 │                                    │
│                                 ▼                                    │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                      MCP Servers                              │  │
│  │  ~/.kiro/settings/mcp.json                                    │  │
│  │                                                                │  │
│  │  • redshift (Postgres MCP → Redshift)                         │  │
│  │  • confluence (mcp-atlassian → Confluence + Jira)             │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

## Getting Started

**New here?** Start with the [Quick Start Guide](./QUICKSTART.md) — get everything working in 30 minutes.

**Want to understand it?** Read through the numbered guides below.

**Just want prompts?** Go to [Prompts Index](./prompts/INDEX.md) for copy-paste setup.

---

## Quick Links

| Guide | Purpose |
|-------|---------|
| [1. MCP Server Setup](./01-mcp-servers.md) | Connect Redshift, Confluence, and Jira |
| [2. Workspace Setup](./02-workspace.md) | Multi-root workspace configuration |
| [3. Skills Setup](./03-skills.md) | Create domain-specific skills |
| [4. Steering Files](./04-steering.md) | Add always-on context and rules |
| [5. Hooks Setup](./05-hooks.md) | Automate validation and routing |
| [6. Knowledge Base](./06-knowledge-base.md) | Build your own KB for Kiro |
| [7. VS Code Setup](./07-vscode-setup.md) | Setup for VS Code (without Kiro) |
| [Prompts Index](./prompts/INDEX.md) | Copy-paste prompts to build this setup |

---

## Prerequisites

- **Kiro IDE** installed
- **Database access** (Redshift, Postgres, etc.)
- **Atlassian account** (for Confluence/Jira integration)
- **Node.js** (for `npx` MCP servers) or **Python/uv** (for `uvx` servers)

---

## Setup Order

1. **MCP Servers first** — Get database and Atlassian connected
2. **Workspace file** — Add all relevant repos
3. **Knowledge base** — Document your schema and reference data
4. **Steering files** — Add rules and conventions
5. **Skills** — Create domain-specific skills
6. **Hooks** — Add automation last

---

## Chase's Actual Setup

### Repos in Workspace

| Repo | Purpose |
|------|---------|
| `chasesommer` | Personal knowledge base |
| `ds-ilayer-queries` | Primary query repo (skills/hooks live here) |
| `ds-util-looker` | Looker dashboards (internal) |
| `database-deployment` | DDL definitions |
| `Core` | Application source code |
| `halo-*` | Kafka processors (data lineage) |

### MCP Servers

| Server | Type | Purpose |
|--------|------|---------|
| `redshift` | Postgres MCP | Production database |
| `redshift-stg` | Postgres MCP | Staging database |
| `confluence` | mcp-atlassian | Confluence + Jira |

### Skills

| Skill | Purpose |
|-------|---------|
| `write-ilayer-query-from-requirements` | Business question → SQL |
| `validate-ilayer-query` | Check SQL for errors |
| `convert-legacy-query-to-ilayer` | Migrate legacy SQL |
| `explore-ilayer-model` | Schema exploration |
| `publish-query-to-confluence` | Document queries |

### Hooks

| Hook | Trigger | Action |
|------|---------|--------|
| `query-complexity-router` | UserPromptSubmit | Classify before processing |
| `sql-validate-on-save` | PostFileSave (*.sql) | Auto-validate SQL |

### Steering Files

| File | Inclusion | Purpose |
|------|-----------|---------|
| `ilayer-sql-rules.md` | Always | SQL formatting standards |
| `agentic-workflow-patterns.md` | Auto | Multi-step task patterns |
| `tool-boundaries.md` | Auto | Skill selection guide |
| `jira-git-conventions.md` | Always | Ticket/commit conventions |

---

## Getting Started

**Option 1: Use the prompts**

Go to [Prompts Index](./prompts/INDEX.md) and use the copy-paste prompts to have Kiro build each component.

**Option 2: Manual setup**

Follow the numbered guides (01-06) to understand each component and configure manually.

---

## Example Workflow

Here's what a typical interaction looks like with this setup:

```
You: Write a query to show order volumes by program for last month

Kiro: [Hook fires: "Classification: MEDIUM — standard skill execution"]
      [Activates write-ilayer-query-from-requirements skill]
      [Reads knowledge base for schema info]
      [Writes query following SQL rules from steering]
      [Runs validation skill]
      [Executes LIMIT 10 against Redshift MCP to verify]
      
      Here's your query: [presents SQL]
      Tested successfully, returned 47 rows.

You: Publish this to Confluence

Kiro: [Activates publish-query-to-confluence skill]
      [Creates page via Confluence MCP]
      
      Published: https://yourcompany.atlassian.net/wiki/spaces/.../pages/...
```

---

## Customization

This setup is for iLayer/Redshift at LetsGetChecked, but the pattern works for any data stack:

- **Snowflake**: Use `@modelcontextprotocol/server-snowflake` instead
- **BigQuery**: Use a BigQuery MCP server
- **Different schema**: Replace knowledge-base content with your DDL
- **Different conventions**: Update steering files with your rules

The skills, hooks, and steering patterns are transferable — just update the domain-specific content.

---

## Get Help / Contribute

This guide is a living document. If you:
- **Have questions** about setup
- **Found something confusing**
- **Have suggestions** to make it better
- **Built something cool** on top of this

**Reach out!**
- Slack: @chase.sommer
- Email: chase.sommer@fuzehealth.com

I want to make this easier for everyone. Your feedback helps.
