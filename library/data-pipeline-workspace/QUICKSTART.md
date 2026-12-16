# Quick Start: Replicate This Setup in 30 Minutes

Skip the docs and just get it working. Copy-paste these prompts in order.

> **📬 Stuck?** Slack @chase.sommer or email chase.sommer@fuzehealth.com

---

## Prerequisites

- [ ] Kiro installed
- [ ] Database credentials (host, port, user, password)
- [ ] Atlassian API token ([get one here](https://id.atlassian.com/manage-profile/security/api-tokens))

---

## Step 1: Database Connection (2 min)

Paste this into Kiro, fill in your details:

```
Set up my Redshift MCP server.

Connection details:
- Host: cluster.region.redshift.amazonaws.com
- Port: 5439
- Database: mydb
- Username: myuser
- Password: mypassword

Add to ~/.kiro/settings/mcp.json
```

**Test it works:**
```
Run this query: SELECT 1 as test
```

---

## Step 2: Confluence/Jira Connection (2 min)

```
Set up my Atlassian MCP server.

Details:
- Site: https://mycompany.atlassian.net
- Email: me@company.com  
- API Token: ATATT3xFfGF0...

Add to ~/.kiro/settings/mcp.json
```

**Test it works:**
```
Search Confluence for recent pages
```

---

## Step 3: Workspace File (3 min)

```
Create a workspace file called data-pipeline.code-workspace.

Include these repos (adjust paths):
- Primary query repo: /Users/me/queries
- DDL definitions: /Users/me/database-ddl
- My notes: /Users/me/my-knowledge-base

Put the file in my query repo.
```

---

## Step 4: Knowledge Base Skeleton (5 min)

```
Create a knowledge base structure in my repo.

Folders needed:
- knowledge-base/
  - data_models/
  - reference_data/
  - patterns/

Create KB_INDEX.md and template files showing what goes in each folder.
```

---

## Step 5: Document Your Top 3 Tables (10 min)

Do this for each important table:

```
Document the [TABLE_NAME] table from my database.

1. Query its structure
2. Create knowledge-base/data_models/[table_name].md
3. Include: columns, types, keys, common filters
4. Note relationships to other tables
```

---

## Step 6: SQL Style Steering (3 min)

```
Create a SQL style steering file.

My rules:
- Lowercase keywords
- Leading commas
- select on its own line
- 4-space indent
- Use ILIKE not LIKE
- Always filter is_active = true

Save to .kiro/steering/sql-rules.md
```

---

## Step 7: Conventions Steering (2 min)

```
Create a conventions steering file.

My rules:
- Branch format: TICKET-123-description
- Commit format: type: description
- Never push without asking
- Never update Jira without asking
- SQL files: dbeaver/TICKET_description.sql

Save to .kiro/steering/conventions.md
```

---

## Step 8: Write Query Skill (3 min)

```
Create a skill for writing SQL queries from requirements.

It should:
1. Clarify the grain and filters
2. Read my knowledge base for schema
3. Follow my SQL style rules
4. Always validate after writing

Save to .kiro/skills/write-query/skill.md
```

---

## Step 9: Validate Query Skill (3 min)

```
Create a skill for validating SQL queries.

It should check:
1. Tables and columns exist
2. Type IDs are valid
3. Style follows my rules
4. Auto-fix deterministic errors

Save to .kiro/skills/validate-query/skill.md
```

---

## Step 10: Complexity Router Hook (2 min)

```
Create a hook that classifies requests before processing.

Classifications:
- SIMPLE: Can use existing pattern
- MEDIUM: Standard skill work
- COMPLEX: Needs design first

Fire on UserPromptSubmit.
Save to .kiro/hooks/complexity-router.json
```

---

## Done! Test It

```
Write a query that shows order counts by month for the last year
```

Kiro should:
1. ✅ Classify as SIMPLE or MEDIUM
2. ✅ Read your knowledge base
3. ✅ Write SQL following your style
4. ✅ Validate the query
5. ✅ Run a test against your database

---

## Optional: More Automation

**Validate SQL on save:**
```
Create a PostFileSave hook for *.sql files that runs validation automatically.
```

**Publish to Confluence skill:**
```
Create a skill for documenting queries in Confluence. It should create pages with the query, column legend, and notes.
```

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| "Cannot connect to database" | Check VPN, verify credentials |
| "MCP server not found" | Restart Kiro, check mcp.json syntax |
| "Skill not activating" | Check description keywords match your request |
| "Hook not firing" | Verify trigger name spelling (PascalCase) |

---

## Need the Full Details?

See the [complete guide](./README.md) for:
- Architecture explanation
- Advanced steering patterns
- Skill chaining
- Hook debugging
- VS Code fallback setup

---

**Questions?** → Slack @chase.sommer or chase.sommer@fuzehealth.com
