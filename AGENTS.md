# Agent Instructions

**This repo is a living knowledge base. Use it. Update it. Every session.**

## TL;DR

1. **Start of session**: Pull latest, check for relevant context
2. **During work**: Reference existing knowledge, document as you go
3. **End of session**: Update ticket docs, extract learnings, commit

## This Repo is Always Relevant

No matter what task you're working on, this repo likely has useful context:
- Past investigations that inform current work
- Business logic that affects query design
- Conventions that should be followed
- Related tickets with learnings

**Before writing code or making decisions, check here first.**

## Required Actions Every Session

### Session Start
```bash
cd /Users/chase.sommer/chasesommer && git pull origin main
```

Then check:
- `library/business-logic/` - Relevant domain knowledge?
- `work/tickets/` - Related past work?
- `library/repos/INDEX.md` - Which repos to use?

### During Work
- Reference existing patterns from this repo
- Document findings in ticket folders
- Extract reusable knowledge to library

### Session End
If substantive work was done:

1. **Update ticket folder** (`work/tickets/<TICKET-ID>/README.md`)
2. **Extract learnings** to `library/business-logic/` if applicable
3. **Update indexes** if new tickets/pages created
4. **Commit AND push** (auto-push is enabled for this repo only):
   ```bash
   cd /Users/chase.sommer/chasesommer
   git add -A
   git commit -m "chore: update KB - <brief description>"
   git push origin main
   ```

> **Note**: This repo auto-pushes. Other repos still require explicit permission to push.

## Auto-Improvement Mandate

You are expected to **improve this repo** as you work:

| When You Notice... | Action |
|-------------------|--------|
| A gap in knowledge | Add documentation |
| Outdated information | Update it |
| Missing cross-references | Add links |
| Repeated pattern | Document it |
| Duplicate content | Consolidate |
| Unclear docs | Improve clarity |
| **Unknown term or acronym** | **Add to [LGC Business Dictionary](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6558285877)** |
| **Definition differs from code** | **Update dictionary entry** |

**Ask yourself**: "What would have helped me at the start of this session?"

## Key Directories

| Path | Purpose | Update When |
|------|---------|-------------|
| `work/tasks/<ID>/` | **Per-task artifacts** (SQL, audit docs, findings) | Any task work |
| `work/tickets/<ID>/` | Ticket summaries (links to tasks) | New tickets |
| `work/tickets/INDEX.md` | Master ticket list | New tickets |
| `work/confluence/README.md` | Confluence links | New pages |
| `library/business-logic/` | Domain knowledge | New learnings |
| `library/repos/INDEX.md` | Repo guide | Repo changes |
| `agent-rules/` | Working conventions | Process changes |
| `agent-rules/confluence-ctas.md` | Confluence CTA standards | New Confluence pages |
| `agent-rules/dictionary-maintenance.md` | LGC Business Dictionary upkeep | New terms discovered |

## Task vs Ticket Organization

**`work/tasks/<TICKET-ID>/`** — All artifacts for a task:
- `README.md` — Summary and links
- `audit.sql` — SQL investigation file
- `schema-audit.md`, `looker-audit.md` — Detailed findings
- Any other deliverables

**`work/tickets/<TICKET-ID>/`** — Lightweight index (deprecated, migrate to tasks)

This keeps everything for a task **together in one folder** that gets pushed to GitHub.

## Confluence Integration

All Chase's Confluence pages should be:
- **Public** (viewable within LGC organization)
- **Linked** to this repo bidirectionally
- **Indexed** in `work/confluence/README.md`

Chase's Confluence space: `~712020eda9ad08503f424ca6a65d0a2d56bb32`

## What Makes a Good KB Update

✅ **Good updates**:
- Specific findings from an investigation
- SQL patterns that work (or don't)
- Business logic explanations
- Cross-references between related tickets
- Clarifications of confusing concepts

❌ **Don't add**:
- Temporary notes that won't help future sessions
- Duplicates of existing documentation
- Raw data exports (use `~/Downloads/` for those)

## Priority Order

When rules conflict:
1. **chasesommer repo** (this repo) - Chase's preferences
2. **Workspace steering** - Project-specific rules
3. **General conventions** - Default behaviors

This repo is the source of truth for how Chase works.
