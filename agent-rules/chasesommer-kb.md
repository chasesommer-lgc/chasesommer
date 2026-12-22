---
inclusion: auto
name: "Personal Knowledge Base"
description: "Rules for using and maintaining Chase's personal knowledge base repo (chasesommer). Activated for ALL tasks to ensure the KB stays current and useful."
---

# Personal Knowledge Base (chasesommer)

Chase's personal repo at `/Users/chase.sommer/chasesommer` is the central knowledge base for all work. It must be **read, used, and updated every session**.

## Repository Purpose

This repo contains:
- **Agent rules**: SQL style, conventions, workflows
- **Library**: Business logic learnings, repo guides
- **Work**: Ticket folders, Confluence links, exports
- **Skills**: Looker and other domain-specific guidance

## Session Start Requirements

At the beginning of EVERY session:

1. **Pull latest**: `git pull origin main` in `/Users/chase.sommer/chasesommer`
2. **Check relevant context**: Before starting any task, check if relevant knowledge exists:
   - `library/business-logic/` - Domain knowledge that might apply
   - `work/tickets/` - Related past work
   - `library/repos/INDEX.md` - Which repos to use

## During Work

### Read Before Writing
Before writing any SQL or making decisions:
- Check `library/business-logic/` for relevant learnings
- Check `work/tickets/` for related past investigations
- Reference existing patterns rather than reinventing

### Document As You Go
For any significant work:
- Create/update ticket folder in `work/tickets/<TICKET-ID>/`
- Link SQL files, Confluence pages, findings
- Extract reusable learnings to `library/business-logic/`

## Session End Requirements

Before ending any session that involved substantive work:

### 1. Update Ticket Documentation
If a Jira ticket was involved:
```
work/tickets/<TICKET-ID>/README.md
```
- Add findings, SQL file paths, Confluence links
- Update status if changed

### 2. Extract Business Logic
If the session revealed reusable knowledge:
```
library/business-logic/<topic>/<learning>.md
```
Ask: "Did we learn something that would help future sessions?"

### 3. Update Indexes
If new tickets or pages were created:
- `work/tickets/INDEX.md` - Add new tickets
- `work/confluence/README.md` - Add new pages

### 4. Commit AND Push
Unlike other repos, chasesommer auto-pushes:
```bash
cd /Users/chase.sommer/chasesommer
git add -A
git commit -m "chore: update KB from session - <brief description>"
git push origin main
```

> **This is the ONLY repo with auto-push enabled.** All other repos require explicit permission.

## LGC Business Dictionary Maintenance

**This is automatic — Chase should never have to ask.**

The [LGC Business Dictionary](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6558285877) (Page ID: 6558285877) must be kept current.

### Add New Terms When You Encounter
- Unknown acronyms (POM, DRF, PSC)
- Domain-specific jargon (Autobot, Manifest, Activation)
- Technical terms (event_subtype_id, is_active pattern)
- Status codes or type IDs with business meaning

### Update Existing Terms When
- Code contradicts the dictionary definition
- Investigation reveals nuance not captured
- System behavior differs from documented meaning

### How to Update
1. Load Confluence tools
2. Fetch current page content
3. Add/update in the appropriate category (Business & Operations, Orders & Fulfillment, Testing & Results, Systems & Technology, Data & Analytics, Status Codes)
4. Use format: `**Term** — Definition in plain English. Context about where/how it's used.`

See full rules: `/Users/chase.sommer/chasesommer/agent-rules/dictionary-maintenance.md`

## Auto-Improvement Rules

### Identify Gaps
When you encounter:
- A question that should have been in the KB but wasn't → Add it
- Outdated information → Update it
- Missing cross-references → Add links
- A pattern used repeatedly → Document it
- **An unknown term or acronym → Add to LGC Business Dictionary**
- **A definition that differs from observed behavior → Update dictionary**

### Prune and Refine
- Remove duplicate or stale information
- Consolidate scattered knowledge into coherent documents
- Improve clarity of existing docs when re-reading them

### Suggest Improvements
If you notice the KB structure could be better, suggest it:
- "I noticed X pattern keeps coming up - should we add a doc for it?"
- "The Y section seems outdated - want me to refresh it?"

## Confluence Rules

### All Pages Must Be Public
Chase's Confluence pages should be publicly viewable within the organization:
- Space: `~712020eda9ad08503f424ca6a65d0a2d56bb32`
- When creating pages, ensure they're not restricted
- Link pages to the chasesommer repo for discoverability

### Cross-Reference Everything
- Confluence pages should link to: Jira tickets, SQL files in GitHub, related pages
- The chasesommer repo should link back to Confluence pages
- Create a bidirectional web of documentation

## File Paths Quick Reference

```
/Users/chase.sommer/chasesommer/
├── agent-rules/           # How to work with Chase
│   ├── sql-style.md
│   ├── conventions.md
│   └── workflows.md
├── library/
│   ├── repos/INDEX.md     # Guide to all repos
│   └── business-logic/    # Domain knowledge
│       ├── INDEX.md
│       ├── orders/
│       ├── results/
│       ├── programs/
│       └── customers/
└── work/
    ├── tickets/           # Per-ticket documentation
    │   ├── INDEX.md
    │   └── <TICKET-ID>/
    ├── confluence/README.md
    └── exports/README.md
```

## Integration with Other Steering

This steering works alongside:
- `ilayer-sql-rules` - SQL formatting (derived from `agent-rules/sql-style.md`)
- `jira-git-conventions` - Ticket and commit conventions

The chasesommer repo is the **source of truth** for Chase's preferences. If there's a conflict, chasesommer wins.
