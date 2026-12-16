# Steering Files

Steering files provide always-on context and rules that Kiro follows across all interactions. Think of them as "background knowledge" that shapes every response.

---

## What Steering Files Are

| Aspect | Description |
|--------|-------------|
| **Purpose** | Persistent rules and context |
| **Location** | `.kiro/steering/*.md` |
| **Activation** | Always, auto, manual, or file-match |
| **Content** | Conventions, style guides, domain knowledge |

---

## Steering vs Skills

| Steering | Skills |
|----------|--------|
| Always-on context | Activated for specific tasks |
| Rules and conventions | Step-by-step procedures |
| "How to behave" | "How to do X" |
| Broad application | Narrow, task-specific |

---

## Inclusion Types

### Always (default)

Loaded every time, every conversation:

```markdown
# my-rules.md

My SQL must always use lowercase keywords.
```

### Auto

Loaded when user's request matches the description:

```markdown
---
inclusion: auto
name: Workflow Patterns
description: "Design patterns for multi-step tasks. Use when orchestrating complex work."
---

# Workflow Patterns
...
```

### Manual

Only loaded when user explicitly references:

```markdown
---
inclusion: manual
name: Advanced Optimization
---

# Advanced Query Optimization
...
```

User activates with: `#Advanced Optimization`

### File Match

Loaded when a matching file is opened/read:

```markdown
---
inclusion: fileMatch
fileMatchPattern: "*.sql"
---

# SQL Conventions

When working with SQL files, follow these rules...
```

---

## Essential Steering Files

### 1. SQL Style Guide

```markdown
# sql-rules.md

## Keywords
Always lowercase: `select`, `from`, `where`, `join`, etc.

## Formatting
- `select` on its own line
- Leading commas for columns
- 4-space indentation

## Example
\`\`\`sql
select
      column_one
    , column_two
from my_table
where 1=1
    and status = 'active'
;
\`\`\`
```

### 2. Git/Jira Conventions

```markdown
# conventions.md

## Branches
Format: `<TICKET-ID>-short-description`
Example: `DATA-123-order-report`

## Commits
Format: `type: description`
Types: feat, fix, chore, docs

## Jira Updates
- Never auto-post to Jira
- Always ask before updating tickets
- Use ADF format (not markdown)
```

### 3. Tool Boundaries

```markdown
---
inclusion: auto
name: Tool Boundaries
description: "Guidance on which skill to use for different tasks."
---

# Skill Selection

| Task | Skill |
|------|-------|
| Write new query | write-query-from-requirements |
| Check existing query | validate-query |
| Convert legacy SQL | convert-legacy |
| Understand schema | explore-schema |
| Document query | publish-to-confluence |
```

### 4. Workflow Patterns

```markdown
---
inclusion: auto
name: Workflow Patterns
description: "Patterns for multi-step tasks and complex work."
---

# Request Classification

Before starting, classify complexity:

| Level | Indicators | Approach |
|-------|------------|----------|
| Simple | Known pattern exists | Adapt template |
| Medium | Clear requirements | Standard skill |
| Complex | Ambiguous, multi-domain | Design first |

# Evaluator-Optimizer Loop

1. Generate initial output
2. Validate (static checks)
3. Test (run against system)
4. If errors: fix and repeat
5. If pass: deliver
```

### 5. Repository Context

```markdown
---
inclusion: auto
name: Repo Context
description: "Overview of repository structure and key files."
---

# Repository Structure

\`\`\`
my-repo/
├── queries/
│   ├── base/        # Reusable CTEs
│   └── examples/    # Documented examples
├── knowledge-base/
│   ├── data_models/ # Schema documentation
│   └── reference/   # Type IDs, enums
└── dbeaver/         # Ad-hoc query files
\`\`\`

# Key Files

| Need | Location |
|------|----------|
| Schema docs | knowledge-base/data_models/ |
| Type IDs | knowledge-base/reference/ |
| Example queries | queries/examples/ |
```

---

## Including External Content

Pull in other files:

```markdown
# In steering file

See the full schema definition:

#[[file:../../knowledge-base/schema.md]]
```

This embeds the file content when steering is loaded.

---

## Frontmatter Reference

```yaml
---
inclusion: auto          # always (default), auto, manual, fileMatch
name: Display Name       # For auto/manual activation
description: "..."       # For auto-matching
fileMatchPattern: "*.sql" # For fileMatch inclusion
---
```

---

## Organization Tips

### By Function

```
.kiro/steering/
├── conventions/
│   ├── sql-rules.md
│   ├── git-rules.md
│   └── jira-rules.md
├── workflows/
│   ├── patterns.md
│   └── boundaries.md
└── context/
    ├── repo-structure.md
    └── domain-knowledge.md
```

### By Inclusion Type

```
.kiro/steering/
├── always/           # Always loaded
│   ├── sql-rules.md
│   └── conventions.md
├── auto/             # Loaded when matched
│   ├── workflows.md
│   └── boundaries.md
└── manual/           # User-triggered
    └── advanced.md
```

---

## Debugging Steering

**Check what's loaded:**
```
What steering files are currently active?
```

**Force reload:**
```
Reload steering and tell me what's active
```

**Test auto-activation:**
```
I want to write a complex query with multiple steps
```
(Should trigger workflow patterns if description matches)

---

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Too much always-on content | Move to `auto` or `manual` |
| Vague descriptions | Be specific with trigger phrases |
| Conflicting rules | Add priority or scope rules |
| Missing file references | Use `#[[file:...]]` syntax correctly |
