# VS Code Setup Guide

If you're using VS Code (without Kiro), you can still get some of this setup working with GitHub Copilot or other AI extensions. This guide covers the VS Code-specific configuration.

---

## VS Code vs Kiro

| Feature | VS Code + Copilot | Kiro |
|---------|-------------------|------|
| AI chat | ✅ Copilot Chat | ✅ Built-in |
| Skills | ⚠️ Instructions files | ✅ Full skills |
| Hooks | ❌ Not available | ✅ Full hooks |
| Steering | ⚠️ Instructions files | ✅ Steering files |
| MCP servers | ❌ Not available | ✅ Full support |
| Multi-root workspace | ✅ Same | ✅ Same |

**Bottom line:** VS Code can use the workspace setup, instructions files, and knowledge base. Skills, hooks, and MCP require Kiro.

---

## Workspace Setup (Same as Kiro)

Create a `.code-workspace` file:

```json
{
  "folders": [
    {
      "name": "My Queries",
      "path": "."
    },
    {
      "name": "DDL Definitions",
      "path": "../database-ddl"
    },
    {
      "path": "../other-repo"
    }
  ],
  "settings": {}
}
```

Open with: **File → Open Workspace from File**

---

## GitHub Copilot Instructions

VS Code + Copilot uses `.github/copilot-instructions.md` for persistent context. This is the equivalent of Kiro's steering files.

### Create Instructions File

`.github/copilot-instructions.md`:

```markdown
# Copilot Instructions for SQL Development

## SQL Style Rules

- Lowercase keywords: select, from, where, join
- Leading commas for column lists
- select keyword on its own line
- Use CTEs for complex queries
- Always include is_active = true filter

## Example Format

\`\`\`sql
select
      column_one
    , column_two
from my_table
where 1=1
    and is_active = true
;
\`\`\`

## Key Tables

- `ilayer.event` - Core fact table for orders, registrations, results
- `ilayer.party` - Customers and organizations
- `ilayer.event_product` - Line items on orders

## Type ID Reference

| event_subtype_id | Meaning |
|------------------|---------|
| 2 | Core Order |
| 3 | Diagnostic Result |
| 4 | Replacement Kit |

## Repository Structure

- `queries/base/` - Reusable base CTEs
- `queries/examples/` - Documented examples
- `dbeaver/` - Ad-hoc query files
- `knowledge-base/` - Schema documentation
```

### Limitations vs Kiro Steering

| Copilot Instructions | Kiro Steering |
|---------------------|---------------|
| One file only | Multiple files |
| Always loaded | Conditional loading |
| Plain text | File includes (#[[file:...]]) |
| No auto-activation | Description-based activation |

---

## Recommended VS Code Extensions

### Essential

| Extension | Purpose |
|-----------|---------|
| **GitHub Copilot** | AI completion and chat |
| **SQLTools** | Database connections |
| **Rainbow CSV** | CSV file viewing |

### SQLTools Setup

1. Install SQLTools extension
2. Install driver: SQLTools Redshift/Postgres Driver
3. Add connection:

```json
// In VS Code settings or SQLTools config
{
  "sqltools.connections": [
    {
      "name": "Redshift Prod",
      "driver": "PostgreSQL",
      "server": "cluster.region.redshift.amazonaws.com",
      "port": 5439,
      "database": "mydb",
      "username": "myuser",
      "password": "mypassword"
    }
  ]
}
```

This gives you query execution without MCP, but you'll need to run queries manually.

### Helpful

| Extension | Purpose |
|-----------|---------|
| **Prettier SQL** | SQL formatting |
| **Git Graph** | Visual git history |
| **Markdown Preview** | View KB files |

---

## Settings Recommendations

Add to your VS Code settings:

```json
{
  // SQL formatting
  "[sql]": {
    "editor.tabSize": 4,
    "editor.insertSpaces": true,
    "editor.formatOnSave": false
  },
  
  // File associations
  "files.associations": {
    "*.sql": "sql"
  },
  
  // Search exclusions
  "search.exclude": {
    "**/node_modules": true,
    "**/.git": true,
    "**/dist": true
  },
  
  // Copilot
  "github.copilot.enable": {
    "*": true,
    "sql": true,
    "markdown": true
  }
}
```

---

## Using the Knowledge Base in VS Code

The knowledge base works in VS Code too — just reference it manually:

1. **Open KB files** alongside your query
2. **Copy/paste** relevant sections into Copilot chat
3. **Ask Copilot** to read specific KB files:
   ```
   @workspace Read knowledge-base/reference_data/event_subtype.md and 
   then write a query for all Core Orders
   ```

---

## Snippets for SQL

Add custom snippets for your SQL patterns:

**File → Preferences → Configure User Snippets → sql.json**

```json
{
  "CTE Template": {
    "prefix": "cte",
    "body": [
      "with ${1:cte_name} as (",
      "",
      "    select",
      "          ${2:column}",
      "    from ${3:table}",
      "    where 1=1",
      "        and is_active = true",
      "",
      ")",
      "",
      "select *",
      "from ${1:cte_name}",
      ";"
    ]
  },
  "SQL Header": {
    "prefix": "sqlheader",
    "body": [
      "-- =============================================================================",
      "-- ${1:TICKET-ID}: ${2:Title}",
      "-- =============================================================================",
      "-- Purpose: ${3:description}",
      "--",
      "-- Author: ${4:Your Name}",
      "-- Created: ${CURRENT_YEAR}-${CURRENT_MONTH}-${CURRENT_DATE}",
      "-- ============================================================================="
    ]
  }
}
```

---

## Migrating to Kiro

When ready to upgrade to Kiro:

1. **Workspace file** — Works as-is
2. **Instructions** — Convert to steering files in `.kiro/steering/`
3. **Knowledge base** — Works as-is, can now use `#[[file:...]]` includes
4. **Snippets** — Can be replaced by skills
5. **SQLTools** — Can be replaced by MCP servers

The investment in workspace setup and knowledge base carries over completely.

---

## Quick Start Checklist

- [ ] Create `.code-workspace` file with all repos
- [ ] Install GitHub Copilot
- [ ] Create `.github/copilot-instructions.md`
- [ ] Set up SQLTools for database access
- [ ] Create `knowledge-base/` folder with schema docs
- [ ] Add SQL snippets

---

## Need More?

VS Code + Copilot is a good starting point, but Kiro offers:

- **Skills** — Detailed task-specific expertise
- **Hooks** — Automation (validate on save, etc.)
- **MCP** — Direct database and Confluence access
- **Steering** — Conditional, file-matched context

If you're doing heavy SQL development, the upgrade to Kiro is worth it.
