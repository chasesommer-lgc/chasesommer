---
inclusion: auto
name: Tool Boundaries
description: Clear boundaries between skills to prevent confusion about which tool to use. Helps agents select the right skill for the task.
---

# Skill Boundaries and Selection Guide

This steering file defines clear boundaries between skills to help select the correct one.

## Skill Overview

| Skill | Primary Purpose | Input | Output |
|-------|----------------|-------|--------|
| `write-ilayer-query-from-requirements` | Translate business questions to SQL | Plain English requirements | Validated SQL query |
| `validate-ilayer-query` | Check existing SQL for correctness | SQL query | Pass/fail checklist + fixes |
| `convert-legacy-query-to-ilayer` | Migrate legacy SQL to iLayer | Legacy SQL (core_dbo, sqlrds) | iLayer SQL |
| `explore-ilayer-model` | Understand schema and relationships | Questions about data model | Explanations, diagrams, paths |
| `publish-query-to-confluence` | Document a query for the team | Tested query file | Confluence page |

---

## Decision Tree

```
START: What is the user asking for?
│
├─► "Write a query that..." / "I need to find..." / "Can we get a report..."
│   └─► write-ilayer-query-from-requirements
│
├─► "Check this query" / "Is this correct?" / "Why is this failing?"
│   └─► validate-ilayer-query
│
├─► "Convert this from core_dbo" / "Migrate this legacy query" / "Translate to iLayer"
│   └─► convert-legacy-query-to-ilayer
│
├─► "How do I join X to Y?" / "What tables have Z?" / "Explain the relationship..."
│   └─► explore-ilayer-model
│
├─► "Publish this to Confluence" / "Document this query" / "Create a page for..."
│   └─► publish-query-to-confluence
│
└─► "Fix this query" / "Update this query"
    └─► Read existing query, then:
        ├─► If errors found → validate-ilayer-query (fix mode)
        └─► If requirements changed → write-ilayer-query-from-requirements (modify mode)
```

---

## Boundary Rules

### write-ilayer-query-from-requirements

**USE when:**
- Starting from a business question or requirement
- No existing SQL to modify
- Requirements are in plain English
- Building a new analytical query

**DON'T use when:**
- You have existing SQL that needs checking → use `validate`
- You have legacy SQL to convert → use `convert`
- You just want to understand the schema → use `explore`

**Handoff:** After writing, always hand off to `validate-ilayer-query`.

---

### validate-ilayer-query

**USE when:**
- Checking a query before running it
- Debugging a SQL error
- Reviewing someone else's query
- After `write` or `convert` generates a query

**DON'T use when:**
- You need to understand how tables relate → use `explore` first
- You're writing a new query from scratch → use `write`
- The query is legacy SQL → use `convert` first, then validate

**Handoff:** If validation finds unfixable structural issues, hand back to `write` for redesign.

---

### convert-legacy-query-to-ilayer

**USE when:**
- Input is SQL using `core_dbo.*`, `sqlrds.*`, or other legacy schemas
- User says "convert", "migrate", "translate from legacy"
- Query references tables not in iLayer schema

**DON'T use when:**
- Query is already using `ilayer.*` schema → use `validate`
- Starting from plain English → use `write`
- Just exploring what legacy tables mean → use `explore`

**Handoff:** After converting, always hand off to `validate-ilayer-query`.

---

### explore-ilayer-model

**USE when:**
- User asks "how do I...?" about schema navigation
- Need to understand relationships before writing
- Looking up what tables contain specific data
- Investigating type IDs or reference data

**DON'T use when:**
- You have a complete query to check → use `validate`
- You have specific requirements to implement → use `write`
- You're ready to write SQL → use `write`

**Handoff:** After exploration answers the question, user may invoke `write` with the gained knowledge.

---

### publish-query-to-confluence

**USE when:**
- Query is tested and working
- User explicitly asks to document/publish
- Ready to share with the team

**DON'T use when:**
- Query is still in development → finish with `write` + `validate` first
- Query hasn't been tested → test first
- Query has validation errors → fix first

**Handoff:** This is always the final step. No handoff after publishing.

---

## Skill Chaining Patterns

### Pattern 1: New Query Development
```
write-ilayer-query-from-requirements
    │
    ▼
validate-ilayer-query ◄──┐
    │                    │
    ├── PASS ──► Done    │
    │                    │
    └── FAIL ──► Fix ────┘
```

### Pattern 2: Legacy Migration
```
convert-legacy-query-to-ilayer
    │
    ▼
validate-ilayer-query ◄──┐
    │                    │
    ├── PASS ──► Done    │
    │                    │
    └── FAIL ──► Fix ────┘
```

### Pattern 3: Complex Query with Exploration
```
explore-ilayer-model (understand schema)
    │
    ▼
write-ilayer-query-from-requirements
    │
    ▼
validate-ilayer-query ◄──┐
    │                    │
    ├── PASS ──► Done    │
    │                    │
    └── FAIL ──► Fix ────┘
```

### Pattern 4: Full Lifecycle with Documentation
```
write-ilayer-query-from-requirements
    │
    ▼
validate-ilayer-query ◄──┐
    │                    │
    ├── PASS             │
    │   │                │
    │   ▼                │
    │  Test with LIMIT   │
    │   │                │
    │   ├── PASS ──► publish-query-to-confluence
    │   │
    │   └── FAIL ──► Debug ──► validate (again)
    │
    └── FAIL ──► Fix ────┘
```

---

## Anti-Patterns to Avoid

1. **validate before write** — Don't validate an empty or partial query
2. **publish before validate** — Never document untested queries
3. **explore during write** — Gather context before starting to write, not during
4. **convert then write** — Don't rewrite a converted query from scratch; validate and fix
5. **skip validate** — Every query must be validated before delivery

---

## Parallel Execution Rules

These skill combinations can run in parallel:

| Can Parallelize | Why |
|-----------------|-----|
| explore + DDL lookup | Independent information gathering |
| reference data lookup (multiple types) | Independent lookups |

These must be sequential:

| Must Be Sequential | Why |
|--------------------|-----|
| write → validate | Validate needs completed query |
| convert → validate | Validate needs completed query |
| validate → publish | Only publish passing queries |
