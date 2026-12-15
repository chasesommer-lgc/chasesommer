# Working Conventions

Rules for how agents should work with Chase.

## Git

### Branches
- Format: `<TICKET-ID>-short-description`
- Example: `DSRBI-3286-results-summary-fuze-rebrand`
- No `feature/` prefix

### Commits
- Format: `type: short description`
- Types: `feat`, `fix`, `chore`, `ci`, `docs`
- Don't commit until changes are tested

### Push Rules

**chasesommer repo (this repo)**: Auto-push enabled
```bash
cd /Users/chase.sommer/chasesommer
git add -A && git commit -m "chore: update KB - <desc>" && git push origin main
```

**All other repos**: Never push unless explicitly asked. Commits are local only by default.

## Jira

### Projects
- **DSRBI**: Data Science work (transitioning away)
- **CIA**: Commercial Insights & Analytics (primary)

### Updates
- **Never auto-post to Jira**
- Always ask before posting comments or updates
- Use ADF format for all Jira writes (not markdown)

### Ticket Lifecycle
- Create Task under appropriate epic
- Transition to In Progress when starting
- Transition to Closed when PR merged

## Ad-Hoc Queries

Standard locations:
- SQL file: `ds-ilayer-queries/dbeaver/<TICKET-ID>_<description>.sql`
- Output CSV: `~/Downloads/<TICKET-ID>_<description>.csv`

## Stakeholder Deliverables

When creating something "for a stakeholder":
- Use plain English, avoid jargon
- Column names in Title Case with spaces
- Include: one-liner summary, column legend, key notes (row count, filters, exclusions)

## Session Start

Always pull latest before starting work:
```bash
git pull origin main
```

## Looker Development

1. Create branch locally
2. Push to GitHub
3. Wait ~30 seconds, refresh Looker IDE
4. Switch to branch in Looker to preview
