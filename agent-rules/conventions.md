# Working Conventions

Rules for how agents should work with Chase.

## Sharing & Links

**Only share links to `chasesommer` repo** unless explicitly told otherwise.
- GitHub links: `https://github.com/chasesommer-lgc/chasesommer/...`
- All task artifacts (SQL, docs, CSVs) live in `chasesommer/work/tasks/<TICKET-ID>/`
- Never link to other repos (ds-ilayer-queries, etc.) in Jira/Confluence/external comms
- Other repos are for local work only, not for sharing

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

### Comment Style

**Always link relevant resources** when posting Jira comments:
- GitHub file/PR links for code
- Confluence page links for documentation
- Related Jira tickets if applicable

**Tone guidelines:**
- Collaborative, not finger-pointing
- "Found an edge case" not "Fixed the bug in X's query"
- Frame as team progress, not individual fixes
- Be concise but include context

**Example format:**
```
Reviewed the query and ran it against PROD. Found [issue description].

[What was done to address it]

**Resources:**
- [Description](GitHub link)
- [Description](Confluence link)

[Next steps / action items]
```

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

## Documentation Triggers

### Must Create/Update Confluence When:
- **Deep audit completed** — Query review that finds bugs, issues, or improvements
- **Investigation reveals new knowledge** — Something that wasn't obvious and required digging
- **Stakeholder-facing deliverable** — Anything shared outside the team
- **Reusable pattern discovered** — SQL techniques, business logic, system behavior

### ⚠️ AUTONOMOUS ACTION REQUIRED

**After completing any audit, investigation, or query fix:**

1. **Check for existing Confluence page** using ticket ID:
   ```
   confluence_search: query="<TICKET-ID>"
   ```

2. **If page exists → UPDATE IT** with new findings section at top (most recent first):
   ```
   confluence_get_page → read current content
   confluence_update_page → add "## 🆕 [Topic] (Date)" section
   ```

3. **If no page exists → CREATE ONE** using Personal Documentation template

4. **Always do this automatically** — don't wait for user to ask

### Confluence Update Checklist:
- [ ] Search for existing page by ticket ID
- [ ] Get current page content
- [ ] Add new section with date header (e.g., "## 🆕 Query V2 Audit (December 17, 2026)")
- [ ] Include: summary, findings, fix/solution, links to files
- [ ] Update version comment explaining what was added
- [ ] Update `work/confluence/README.md` if page metadata changed

### Skip Confluence For:
- Routine queries with no novel findings
- Minor fixes that don't reveal new information
- Work already well-documented elsewhere
