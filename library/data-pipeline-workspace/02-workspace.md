# Multi-Root Workspace Setup

A VS Code/Kiro multi-root workspace lets you work across multiple related repositories with shared context.

---

## Why Multi-Root?

| Benefit | How |
|---------|-----|
| **Full codebase context** | Kiro sees all repos, can trace data lineage |
| **Cross-repo search** | Find patterns across DDL, app code, and queries |
| **Shared settings** | One workspace file, consistent experience |
| **Named folders** | Custom labels for clarity |

---

## Creating a Workspace File

1. Open VS Code/Kiro
2. **File → Add Folder to Workspace** for each repo
3. **File → Save Workspace As** → `data-pipeline.code-workspace`

Or create manually:

```json
{
  "folders": [
    {
      "name": "My Queries",
      "path": "/path/to/my-queries-repo"
    },
    {
      "name": "DDL Definitions",
      "path": "/path/to/ddl-repo"
    },
    {
      "path": "/path/to/other-repo"
    }
  ],
  "settings": {}
}
```

---

## Recommended Structure for Data Work

### Core Repos (Always Include)

| Repo Type | Purpose | Example Name |
|-----------|---------|--------------|
| **Query repo** | Your SQL queries, skills, steering | `ds-queries` |
| **DDL repo** | Table definitions | `database-deployment` |
| **Personal KB** | Your notes, conventions | `personal-kb` |

### Supporting Repos (Add as Needed)

| Repo Type | Purpose | When to Add |
|-----------|---------|-------------|
| Application source | Understand business logic | When tracing field meanings |
| ETL/Transform code | See how data is processed | When debugging transformations |
| Dashboard code | Looker/Tableau definitions | When building visualizations |
| Data pipeline code | Kafka/Airflow configs | When tracing data flow |

---

## Example Workspace File

```json
{
  "folders": [
    {
      "name": "Personal KB",
      "path": "../my-knowledge-base"
    },
    {
      "name": "Queries (Primary)",
      "path": "."
    },
    {
      "name": "DDL Definitions",
      "path": "../database-ddl"
    },
    {
      "name": "Core App",
      "path": "../core-application"
    },
    {
      "path": "../looker-dashboards"
    },
    {
      "path": "../etl-jobs"
    }
  ],
  "settings": {
    "files.exclude": {
      "**/.git": true,
      "**/node_modules": true
    }
  }
}
```

---

## Naming Conventions

Use the `name` property to give folders clear labels:

```json
{
  "name": "DDL Definitions",
  "path": "../database-deployment"
}
```

vs unnamed (shows folder name):

```json
{
  "path": "../database-deployment"
}
```

**Recommendation**: Name your 3-5 most important repos; leave the rest unnamed.

---

## Path Formats

| Format | Example | When to Use |
|--------|---------|-------------|
| Relative | `"../other-repo"` | Repos in same parent directory |
| Absolute | `"/Users/me/repos/other"` | Repos in different locations |
| Home-relative | `"~/repos/other"` | Portable across machines (use with caution) |

**Recommendation**: Use relative paths when repos are siblings. This makes the workspace portable.

---

## Workspace-Level Settings

Add settings that apply only to this workspace:

```json
{
  "folders": [...],
  "settings": {
    "editor.tabSize": 4,
    "files.associations": {
      "*.sql": "sql"
    },
    "search.exclude": {
      "**/node_modules": true,
      "**/dist": true
    }
  }
}
```

---

## Kiro-Specific Considerations

### .kiro Folder Location

Put `.kiro/` (skills, steering, hooks) in your **primary query repo**, not in every repo:

```
my-queries-repo/
├── .kiro/
│   ├── skills/
│   ├── steering/
│   └── hooks/
├── queries/
└── knowledge-base/
```

### AGENTS.md

Create an `AGENTS.md` in repos that agents will work with heavily. This gives Kiro an overview of:
- What the repo contains
- How to navigate it
- Key files to know about

### Cross-Repo References

In steering files, you can reference files from other workspace folders:

```markdown
#[[file:../../database-ddl/schemas/ilayer.sql]]
```

---

## Opening the Workspace

```bash
# From terminal
code data-pipeline.code-workspace

# Or in Kiro
kiro data-pipeline.code-workspace
```

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Folder shows as "unavailable" | Check path is correct, folder exists |
| Settings not applying | Verify JSON syntax, restart Kiro |
| Search not finding files | Check `search.exclude` settings |
| Kiro can't see a repo | Verify folder is in workspace (not just open in separate window) |
