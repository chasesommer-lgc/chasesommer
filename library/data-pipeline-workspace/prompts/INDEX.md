# Setup Prompts Index

Copy-paste these prompts into Kiro to build your data pipeline workspace. Each prompt is self-contained and will guide Kiro to create the appropriate configuration.

> **Questions or feedback?** Reach out to Chase Sommer on Slack or email chase.sommer@fuzehealth.com. Happy to help you get set up or improve these guides!

---

## Setup Order

1. [MCP Servers](#1-mcp-server-setup) — Database and Atlassian connections
2. [Workspace File](#2-workspace-file) — Multi-root workspace
3. [Knowledge Base](#3-knowledge-base) — Schema documentation
4. [Steering Files](#4-steering-files) — Rules and conventions
5. [Skills](#5-skills) — Domain-specific capabilities
6. [Hooks](#6-hooks) — Automation triggers

---

## 1. MCP Server Setup

### Database Connection (Redshift/Postgres)

```
Help me set up an MCP server for my Redshift database.

My connection details:
- Host: [YOUR_HOST]
- Port: [YOUR_PORT, usually 5439 for Redshift]
- Database: [YOUR_DATABASE]
- Username: [YOUR_USERNAME]
- Password: [YOUR_PASSWORD]

Create the configuration in my user-level MCP settings (~/.kiro/settings/mcp.json).
Name the server "redshift" (or "postgres" if that's what I'm using).
```

### Atlassian (Confluence + Jira)

```
Help me set up the Atlassian MCP server for Confluence and Jira.

My details:
- Atlassian URL: https://[YOUR_COMPANY].atlassian.net
- Email: [YOUR_EMAIL]
- API Token: [YOUR_API_TOKEN]

(Get your API token from: https://id.atlassian.com/manage-profile/security/api-tokens)

Add this to my user-level MCP settings (~/.kiro/settings/mcp.json).
```

---

## 2. Workspace File

```
Create a VS Code/Kiro workspace file for my data work.

I want to include these repos (adjust paths to match yours):
- My main query repo (primary): [PATH]
- DDL/schema definitions: [PATH]  
- Application source code: [PATH]
- Personal knowledge base: [PATH]

Name the workspace file "data-pipeline.code-workspace" and put it in my main query repo.
Give the most important repos custom names for clarity.
```

---

## 3. Knowledge Base

### Initial Structure

```
Help me set up a knowledge base structure for documenting my database schema.

Create this folder structure in my repo:
- knowledge-base/
  - KB_INDEX.md (master index)
  - data_models/ (table documentation)
  - reference_data/ (type IDs, enums)
  - mappings/ (field mappings)
  - patterns/ (reusable SQL patterns)

Include template files showing what each document should contain.
```

### Document a Table

```
Help me document a database table for my knowledge base.

Table: [TABLE_NAME]
Schema: [SCHEMA_NAME]

Please:
1. Query the table structure via the database MCP
2. Create a markdown file in knowledge-base/data_models/
3. Include: purpose, key columns, relationships, common filters
4. Add any gotchas or tips you notice
```

### Document Type IDs

```
Help me document the type/enum values for [TABLE_NAME].

Please:
1. Query all distinct values from the table
2. Create a reference file in knowledge-base/reference_data/
3. Format as a lookup table with ID, name, and usage notes
4. Include SQL examples showing how to use each type
```

---

## 4. Steering Files

### SQL Style Guide

```
Create a steering file with my SQL style rules.

My preferences:
- Lowercase keywords (select, from, where)
- Leading commas for column lists
- select keyword on its own line, columns below with 6-space indent for first column
- CTEs for complex queries
- Always filter on is_active = true
- Use ILIKE not LIKE for string matching
- 4-space indentation
- Semicolon on its own line

Create this as an always-on steering file in .kiro/steering/sql-rules.md
```

### Git/Jira Conventions

```
Create a steering file for my Git and Jira conventions.

My preferences:
- Branch format: <TICKET-ID>-short-description (e.g., DATA-123-order-report)
- Commit format: type: description (types: feat, fix, chore, docs)
- Never push unless I explicitly ask
- Never auto-update Jira - always ask first
- Ad-hoc queries go in: dbeaver/<TICKET-ID>_<description>.sql
- Output CSVs go in: ~/Downloads/<TICKET-ID>_<description>.csv

Create this as an always-on steering file in .kiro/steering/conventions.md
```

### Tool Boundaries

```
Create a steering file that helps you choose the right skill for different tasks.

I have these skills (or will create them):
- write-query-from-requirements: For new queries from business questions
- validate-query: For checking existing SQL
- explore-schema: For understanding table relationships
- publish-to-confluence: For documenting tested queries

Create a decision tree showing when to use each one.
Make this an auto-activated steering file that triggers when routing seems needed.
Put it in .kiro/steering/tool-boundaries.md
```

---

## 5. Skills

### Write Query Skill

```
Create a skill for writing SQL queries from business requirements.

The skill should:
1. Clarify the grain (per order, per customer, etc.)
2. Gather schema info from my knowledge base
3. Write the query following my SQL style rules
4. Always hand off to validation after writing

Include:
- Clear boundaries (when to use vs not use)
- Step-by-step instructions
- Reference to my knowledge base files
- Handoff rule to validation

Create in .kiro/skills/write-query-from-requirements/skill.md
```

### Validate Query Skill

```
Create a skill for validating SQL queries.

The skill should check:
1. All table and column names exist (reference my schema docs)
2. All type IDs are valid (reference my reference data)
3. Required filters present (is_active, etc.)
4. SQL style follows my conventions

Include auto-fix rules for deterministic errors:
- Wrong column name → suggest correct one
- LIKE → ILIKE
- Missing is_active filter → add it

Create in .kiro/skills/validate-query/skill.md
```

### Publish to Confluence Skill

```
Create a skill for documenting queries in Confluence.

The skill should:
1. Only run after a query is tested and validated
2. Create a page with: title, overview, SQL code, column legend, notes
3. Link to the Jira ticket
4. Use the Confluence MCP to create the page

Include my Confluence space key: [YOUR_SPACE_KEY]
Include my standard page template structure.

Create in .kiro/skills/publish-to-confluence/skill.md
```

---

## 6. Hooks

### Complexity Router

```
Create a hook that classifies every request by complexity before processing.

The classification should be:
- SIMPLE: Known pattern exists, can adapt a template
- MEDIUM: Clear requirements, standard skill execution
- COMPLEX: Ambiguous, needs clarification or design first

This should fire on every UserPromptSubmit and add a one-line classification before proceeding.

Create in .kiro/hooks/complexity-router.json
```

### SQL Validate on Save

```
Create a hook that validates SQL files when I save them.

It should:
1. Fire on PostFileSave for *.sql files
2. Run a quick validation pass
3. Auto-fix deterministic errors
4. Report a brief summary (✅ clean, 🔧 auto-fixed, or ⚠️ needs attention)

Create in .kiro/hooks/sql-validate-on-save.json
```

---

## Customization Prompts

### Add a New Table to KB

```
I need to add documentation for the [TABLE_NAME] table.

Please:
1. Query its structure from the database
2. Create a knowledge base file following my existing format
3. Add it to my KB index
4. Note any relationships to tables I've already documented
```

### Create a Base Query Pattern

```
I have a query pattern I use frequently. Help me turn it into a reusable base query.

[PASTE YOUR QUERY HERE]

Please:
1. Generalize it (remove specific filters, make them parameters)
2. Add comments explaining each section
3. Save to queries/base/ with a descriptive name
4. Update any relevant documentation
```

### Refine a Skill

```
My [SKILL_NAME] skill isn't working well for [SPECIFIC CASE].

The issue is: [DESCRIBE PROBLEM]

Please update the skill to handle this case better. Keep the existing functionality for other cases.
```

---

## Need Help?

These prompts work best when you've already set up the prerequisites:
- Kiro installed
- Database credentials ready
- Atlassian API token generated

**Having trouble?** Reach out to Chase Sommer:
- Slack: @chase.sommer
- Email: chase.sommer@fuzehealth.com

Happy to help debug setup issues or improve these prompts based on your feedback!
