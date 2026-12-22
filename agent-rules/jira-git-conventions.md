# Jira & Git Conventions

## Ad-Hoc Query Requests

**Two locations for SQL files** (both required):
1. **Task folder** (git-tracked source of truth): `~/chasesommer/work/tasks/<TICKET-ID>_<short_description>/`
   - `README.md` — Summary, findings, learnings
   - `<TICKET-ID>_<short_description>.sql` — The query
2. **DBeaver folder** (for execution): `ds-ilayer-queries/dbeaver/<TICKET-ID>_<short_description>.sql`
   - Copy of the same SQL file for running in DBeaver

**Output CSV** goes in `~/Downloads/` folder with naming: `<TICKET-ID>_<short_description>.csv`

**Workflow for every ticket:**
1. Create task folder in chasesommer repo first
2. Write SQL in task folder
3. Copy SQL to dbeaver folder
4. Open in DBeaver: `open -a DBeaver "/path/to/dbeaver/file.sql"`
5. Run query and export to ~/Downloads/
6. Update task folder README with findings
7. Update `chasesommer/work/tasks/INDEX.md` with new task entry

**If Redshift MCP is not connected**: Stop and fix the connection first. Do not create workaround scripts or ask the user to run queries manually unless explicitly told to.

## Opening SQL Files in DBeaver

- To open a SQL file from the dbeaver folder in DBeaver, run:
  ```bash
  open -a DBeaver "/Users/chase.sommer/ds-ilayer-queries/dbeaver/<TICKET-ID>_file.sql"
  ```
- The `dbeaver/` folder is the execution location; the task folder in chasesommer is the git-tracked source of truth
- After making changes in DBeaver, copy updates back to the task folder if needed

## DBeaver Export Gotchas

**Default export location:** DBeaver exports to `~/` (home folder) by default, NOT `~/Downloads/`
- Look for files with auto-generated names like `_select_replace_concat_..._YYYYMMDDHHMM.csv`
- After export, rename and move to `~/Downloads/<TICKET-ID>_description.csv`

**Export method for large datasets:**
1. Select query text → Right-click → "Export From Query" (streams to file, no memory limit)
2. Do NOT use "Export Data" from results grid for large datasets (requires fetching all rows first)

**Connection issues:** If export produces empty file (headers only), check DBeaver connection status
- DBeaver logs at `~/Library/DBeaverData/workspace6/.metadata/.log`
- Look for "No active connection" or "Connection attempt timed out"

## Redshift Schema Discovery

- `information_schema.tables` may not show all schemas due to permissions
- To see ALL schemas (including ilayer), use:
  ```sql
  select nspname as schema_name from pg_namespace where nspname not like 'pg_%' order by 1;
  ```
- Key schemas on orinoco prod:
  - `ilayer` - raw iLayer data (source of truth from Kafka)
  - `dal` - Data Access Layer (processed/transformed views)
  - `sqlrds_us`, `sqlrds_eu` - Core database replicas

## Stakeholder Deliverables

When creating something "for a stakeholder":
- **Language:** Use plain English, avoid technical jargon
- **Column names:** Use Title Case with spaces (e.g., `"Inbound Tracking Number"` not `inbound_tracking_number`)
- **Data summary:** Always include:
  1. One-liner explaining what the data is
  2. Column legend with simple descriptions
  3. Key notes section covering: row count, date filters, exclusions applied, any significant errors/trends/missing data to be aware of

## Session Start

- At the beginning of each session, pull latest from origin and resolve any conflicts
- Run: `git pull origin main` (or current branch)
- If conflicts exist, resolve them before starting new work

## Code Review Rule

- **Always pull latest before looking at code in any repo**
- Before reading or analyzing code in a repo, run `git pull` in that repo first
- This ensures you're looking at current code, not stale versions

## Push Rules

- NEVER push to GitHub unless explicitly asked by the user
- Commits are local only by default
- Wait for user to request push, PR creation, or deployment

## Jira Projects

Site: letsgetchecked.atlassian.net

### DSRBI Project (Data Science)
- Project: DSRBI
- Epic: DSRBI-3131 (QueryAId iLayer Query Agent)
- Parent epic: DSRBI-2892 (iLayer data integration and queries)
- Team field: customfield_10500 = "86a00367-64ac-450b-8430-2c233e297343" (Data Science)
- Default issue type: Task
- Board: DSRBI board

### CIA Project (Commercial Insights & Analytics)
- Project: CIA
- Board: **Board 127** ("CIA Board") — this is the primary Kanban board
- **Issue type for board 127:** Must use "Adhoc Analysis" (id: 10565) — other types (Story, Task, Internal Task) do NOT appear on this board due to board filter
- **Description field:** Uses custom field `customfield_10949` (not standard description)
- **Epic linking:** Use `parent` field to link to epic (e.g., `{"parent": "CIA-6604"}`)
- **Starting status:** Issues create in "To-Do" but that's not visible on board — transition to "Gathering Requirements" (transition id: 71) which maps to "Selected for Development" column
- Other boards in CIA:
  - Board 128: "CIA Internal Tasks" (kanban)
  - Board 303: "Client Reports" (scrum)
  - Board 449: "CIA Scrum board" (scrum)

### Creating CIA Issues (Board 127)
1. Create with issue_type: "Adhoc Analysis"
2. Use `customfield_10949` for description text
3. Set `parent` to link to epic if needed
4. Transition using id "71" to move from To-Do → Gathering Requirements (visible on board)

**Note:** User is in transition between DSRBI and CIA boards. Eventually all work will use CIA.

## Ticket Lifecycle

- New work: create a Task under DSRBI-3131, transition to In Progress
- PR merged: transition ticket to Closed
- Use ADF content format for ALL Jira writes (descriptions, comments, everything)
- NEVER use markdown contentFormat with Jira — it renders \n literally
- Titles: under 10 words
- Descriptions: bullet points only, include PR number and branch name
- Jira comments: only report NEW commits not already reported in a previous comment. Avoid duplicates.

## Jira Update Rules

- **NEVER automatically post comments or updates to Jira**
- Always ASK the user before posting any Jira comment or status update
- When work is complete, offer: "Would you like me to post a summary to Jira?"
- Let the user decide when/if to update Jira
- The user may want to review, edit, or post manually

## Jira Comment Style

**CRITICAL: Jira MCP markdown conversion issues**
The Jira MCP converts markdown to ADF aggressively. These patterns WILL break:
- `_underscores_` → interpreted as italics (breaks URLs with underscores)
- `XXX-NNNN` patterns → auto-linked as Jira tickets (e.g., LGC-0000-0000-0000 becomes a broken link)
- Triple backticks → often mangled, code blocks don't render properly
- URL-encoded underscores (`%5F`) → renders as literal `%5F`, not clickable

**GitHub Links - CORRECT format:**
- Use markdown link syntax with PLAIN underscores (they work in links): 
  `[Task folder on GitHub](https://github.com/chasesommer-lgc/chasesommer/tree/main/work/tasks/DSRBI-1234_folder_name)`
- Do NOT URL-encode underscores — Jira renders `%5F` literally
- Do NOT put bare URLs with underscores outside of markdown link syntax

**Formatting that WORKS:**
- Simple bullet points with `-`
- Plain text (no special characters)
- Markdown links: `[text](url)` 
- Numbers and basic punctuation

**Formatting to AVOID:**
- Code blocks (triple backticks) — they don't render
- Bare URLs with underscores outside link syntax
- Patterns like `ABC-1234-5678` that look like Jira tickets
- Tables (hit or miss)

**Structure for data request completions:**
1. Brief summary (what the data is, row count, date range)
2. Column descriptions (one line each, plain text)
3. Key notes (filters applied, caveats)
4. GitHub link using markdown syntax: `[SQL and docs on GitHub](url)`
5. Instructions for CSV if too large to attach

## Branch Naming

- Format: `<TICKET-ID>-short-description` (e.g., `DSRBI-3286-results-summary-fuze-rebrand`)
- No `feature/` prefix — keep it simple
- Always include the Jira ticket ID so GitHub-Jira integration links them

## Looker LookML Development

### Which Repo?
- **Internal dashboards**: `ds-util-looker` — dashboards used by LGC staff
- **External/Client Portal dashboards**: `ds-util-looker-external` — dashboards embedded in Client Portal for clients
- Path: `/Users/chase.sommer/ds-util-looker-external`

### Workflow
1. Create branch locally and make LookML changes
2. Push branch to GitHub
3. **Wait ~30 seconds**, then refresh Looker IDE to see the branch
4. Switch to the branch in Looker to preview/test changes
5. Looker's git sync has lag — if branch doesn't appear, wait and refresh again

### Key Folders (ds-util-looker-external)
- `redshift/dashboards/insights_center/` — Client Portal Insights Center dashboards (Results Summary, etc.)
- `redshift/dashboards/demographics/` — Demographics dashboards
- `redshift/dashboards/physician_form/` — Physician Forms dashboards

### Color Changes Pattern
Colors are defined in LookML dashboard files using:
- `series_colors:` — for chart series (pie slices, bar colors)
- `conditional_formatting:` → `background_color:` — for tile backgrounds
- `colors:` — legacy array format for some chart types

Example from Fuze rebrand:
```yaml
series_colors:
  ABNORMAL: "#FFC04A"
  NORMAL: "#004D40"
  Female - member_details.count_unique_participants: "#871F4F"
  Male - member_details.count_unique_participants: "#FFC04A"
```

## Commit Messages

- Format: `type: short description`
- Types: feat, fix, chore, ci, docs

## PR Conventions

- Title: concise, under 70 chars
- Include ticket ID in title or description
- Push to feature branch, never main directly

## Documentation

- Update PROGRESS.md and README.md before committing if the work changes deployed state or project status
- Keep PROGRESS.md as the source of truth for what's deployed and what's pending

## Commit Rules

- Do NOT commit until changes have been tested and confirmed working
- Do NOT commit partial/untested work — test locally first, then commit
- Update README.md and PROGRESS.md in the same commit if the change affects docs
