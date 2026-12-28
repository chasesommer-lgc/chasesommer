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

**chasesommer repo (this repo)**: Auto-push enabled — **commit and push autonomously** after substantive work. Don't ask, just do it.
```bash
cd /Users/chase.sommer/chasesommer
git add -A && git commit -m "chore: update KB - <desc>" && git push origin main
```

**When to commit chasesommer:**
- After creating/updating task folder files (README, SQL, docs)
- After updating agent-rules or library files
- After any substantive investigation work
- Don't wait for "session end" — commit as you go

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

### User Mentions (Jira & Confluence)

**When addressing someone in a Jira comment or Confluence page, tag them** using the account ID format:

```
[~accountId:712020:ef4efe28-d302-4af1-8ab5-ec0adb655310]
```

The account ID comes from API responses (assignee, reporter, author fields). This ensures the person gets notified.

**Common account IDs:**
| Name | Account ID |
|------|------------|
| Chase Sommer | `712020:eda9ad08-503f-424c-a6a6-5d0a2d56bb32` |
| Choleshwar Kommi | `712020:7d456660-9280-4061-b074-a66a6a58969c` |
| George Ciobanu | `712020:ef4efe28-d302-4af1-8ab5-ec0adb655310` |
| Jonita Olivia Fernandes | `5fb7c6ef78f0180076fa548c` |
| Protim Ganguly | `5fad536dc8247300708295dd` |

**Example:**
```
Hi [~accountId:712020:ef4efe28-d302-4af1-8ab5-ec0adb655310],

Here are the sample IDs you requested...
```

**Note:** This format works for both Jira comments and Confluence pages/comments.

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

### File Writing for CSVs

**Use `fs_write` tool, NOT bash commands** when creating CSV files for the user.

Bash commands like `cat > file.csv << 'EOF'` run in a sandbox and don't reach the user's actual filesystem. The `fs_write` tool writes directly to the real filesystem.

```
# ❌ WRONG - doesn't reach user's Downloads
cat > ~/Downloads/file.csv << 'EOF'
data,here
EOF

# ✅ CORRECT - use fs_write tool
fs_write path="/Users/chase.sommer/Downloads/file.csv" text="data,here"
```

## Stakeholder Deliverables

When creating something "for a stakeholder":
- Use plain English, avoid jargon
- Column names in Title Case with spaces
- Include: one-liner summary, column legend, key notes (row count, filters, exclusions)

### Stop Before Delivering If There's a Problem

**Never auto-create a deliverable (CSV, Jira comment, Confluence page) when the data has issues.**

If validation reveals:
- Missing data for a requested dimension (e.g., "HPVX has 0 rows")
- Unexpected nulls or gaps
- Results that don't match the request

**STOP and ask the user:**
1. Report what's wrong
2. Ask how to proceed (investigate further? deliver partial data with caveats? escalate?)

Don't proceed to export/post assuming it's fine. A data gap is a finding, not a deliverable.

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

## Standard Task Workflow

**Every ticket follows this workflow:**

1. **Create task folder** in `chasesommer/work/tasks/<TICKET-ID>_<short_description>/`
   - `README.md` — Summary, findings, learnings
   - `*.sql` — SQL files used in investigation
   - `confluence_page_content.md` — Copy of Confluence page content (source of truth in repo)

2. **Run validation queries** via Redshift MCP (not manually, not via Python scripts)

3. **Document findings** in README.md with actual query results

4. **Create Confluence page** in Chase's space with findings
   - **FIRST: Activate "Confluence CTA Standards" skill** — this loads required CTA templates
   - **Confluence MCP is currently broken** (V1 API deprecated) — use curl with V2 API instead
   - **Required elements:**
     - Top CTA info box (per CTA standards)
     - Executive summary with key metrics table
     - Detailed findings matching the analysis structure
     - Code blocks for SQL/patterns
     - Bottom CTA panel (per CTA standards)
   - Save full page content to `confluence_page_content.md` in task folder (source of truth)

5. **Post to Jira** with summary and links to GitHub/Confluence

6. **Update INDEX.md** with new task entry

7. **Commit and push** to chasesommer repo

### Confluence Content in Repo

Always save Confluence page content as `confluence_page_content.md` in the task folder:
- Acts as version-controlled backup
- Source of truth if Confluence page is edited/deleted
- Useful when MCP is broken (see troubleshooting below)

---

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

3. **If no page exists → CREATE ONE**:
   - **FIRST:** Activate "Confluence CTA Standards" skill via `disclose_context`
   - Use Personal Documentation template structure
   - Include top CTA info box and bottom CTA panel (per CTA standards)
   - Include executive summary, detailed findings, and links

4. **Always do this automatically** — don't wait for user to ask

### Confluence Update Checklist:
- [ ] **Activate "Confluence CTA Standards" skill** before writing any page content
- [ ] Search for existing page by ticket ID
- [ ] Get current page content
- [ ] Add new section with date header (e.g., "## 🆕 Query V2 Audit (December 17, 2026)")
- [ ] Include: summary, findings, fix/solution, links to files
- [ ] Include top CTA info box (Questions? DM Chase / Create ticket)
- [ ] Include bottom CTA panel (Found this useful? Have corrections?)
- [ ] Update version comment explaining what was added
- [ ] Update `work/confluence/README.md` if page metadata changed
- [ ] Save copy to `confluence_page_content.md` in task folder

### Skip Confluence For:
- Routine queries with no novel findings
- Minor fixes that don't reveal new information
- Work already well-documented elsewhere


## Investigation & Audit Standards

### Code Review Is Not Enough

**Never claim an investigation is complete based solely on reading code.**

For any ticket involving logic verification, data audits, or "how does X work" questions:

1. **Read the code** to understand the intended logic
2. **Write validation queries** against the actual data sources to confirm:
   - The logic works as documented
   - Edge cases are handled correctly
   - Data volumes and distributions match expectations
3. **Run the queries yourself** — do NOT ask the user to run them
   - Use Redshift MCP if connected
   - If MCP is not available, stop and fix the connection first (per jira-git-conventions)
4. **Analyze the results** and document findings with actual numbers
5. **Run adversarial checks** to find potential issues:
   - What if the filter has unexpected values?
   - Are there nulls where they shouldn't be?
   - Do the counts make sense?

### Query Execution Responsibility

**The agent runs queries, not the user.**

- If Redshift MCP is connected → run queries directly
- If MCP tools not loading → ask user to restart Kiro (MCP reconnects on restart)
- Never say "run this and let me know" — that's the agent's job
- Never use Python scripts or psql as workarounds — use the MCP
- Present findings WITH actual query results, not just the SQL

### Adversarial Audit Checklist

When auditing Looker dashboards or queries:

| Check | What to Validate |
|-------|------------------|
| **Filter effectiveness** | Query with/without each filter — does it actually filter? |
| **Data freshness** | When was the underlying data last updated? |
| **Edge cases** | Nulls, empty strings, unexpected values in filter columns |
| **Counts sanity** | Do row counts match expectations? Compare to related sources |
| **Logic correctness** | Replicate the calculation in SQL, compare to dashboard output |
| **Hidden assumptions** | What implicit filters exist in joins or derived tables? |

### Output Requirements

Investigation README.md files must include:

1. **Findings from code review** — what the code says
2. **Validation queries run** — actual SQL executed against prod
3. **Query results summary** — what the data shows
4. **Discrepancies found** — where code != reality
5. **Confidence level** — how sure are we the analysis is complete?

### Example Validation Approach

For "how is Date_Diff calculated?":
```sql
-- Don't just read the LookML, run the actual calculation
select
      preferred_dispatch_time
    , current_date as today
    , datediff('day', preferred_dispatch_time, current_date) as calculated_delay
    , count(*) as row_count
from source_table
where [same filters as dashboard]
group by 1, 2, 3
order by calculated_delay desc
limit 20
;
```

For "does filter X exclude Y?":
```sql
-- Check what values actually exist
select
      filter_column
    , count(*) as row_count
from source_table
group by 1
order by 2 desc
;

-- Then verify the filter works
select count(*) from source_table where filter_column = '0';  -- included
select count(*) from source_table where filter_column != '0'; -- excluded
```


---

## MCP Troubleshooting

### Redshift MCP

**If `redshift::query` tool not loading:**
- Ask user to restart Kiro (MCP reconnects on restart)
- Do NOT use Python scripts or psql as workarounds

### Confluence MCP

**Current Status (December 2026):** All community Confluence MCP packages use deprecated V1 API endpoints.

**Root Cause:** Atlassian removed V1 REST API (`/rest/api/content`) on December 2, 2024. All community MCP packages (mcp-atlassian, atlassian-confluence-mcp-server, confluence-mcp-server) still call V1 endpoints for Cloud page CRUD operations, returning HTTP 410 "GoneException".

**Working Solution: Direct V2 API via curl**

Since no MCP works, use the Confluence V2 API directly:

```bash
# 1. Get space ID (needed for page creation)
curl -s -u "EMAIL:API_TOKEN" \
  "https://SITE.atlassian.net/wiki/api/v2/spaces?keys=SPACE_KEY" | python3 -m json.tool

# 2. Create page (use numeric spaceId from step 1)
curl -s -X POST \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://SITE.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "NUMERIC_SPACE_ID",
    "status": "current",
    "title": "Page Title",
    "body": {
      "representation": "storage",
      "value": "<p>XHTML content here</p>"
    }
  }'

# 3. Update page (need pageId and current version)
curl -s -X PUT \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://SITE.atlassian.net/wiki/api/v2/pages/PAGE_ID" \
  -d '{
    "id": "PAGE_ID",
    "status": "current",
    "title": "Page Title",
    "body": {
      "representation": "storage",
      "value": "<p>Updated XHTML content</p>"
    },
    "version": {
      "number": CURRENT_VERSION_PLUS_ONE
    }
  }'

# 4. Delete page
curl -s -X DELETE \
  -u "EMAIL:API_TOKEN" \
  "https://SITE.atlassian.net/wiki/api/v2/pages/PAGE_ID"
```

**Key V2 API differences from V1:**
- Endpoint: `/wiki/api/v2/pages` (not `/wiki/rest/api/content`)
- Space: Use numeric `spaceId` (not string `spaceKey`)
- Body: Nested under `body.representation` and `body.value`

**MCP still useful for:**
- `confluence_search_pages` — search/CQL still works
- `confluence_get_page` — reading pages may work
- Reading operations generally more reliable than writes

**Always keep backup:** Save content to `confluence_page_content.md` in task folder.

### Jira MCP

**Recommended package:** `mcp-atlassian` (via uvx)
- Jira API was not deprecated like Confluence V1
- `jira_get_issue`, `jira_add_comment`, `jira_search` all work

If Jira tools break with 410 errors, Atlassian may have deprecated more endpoints — check their changelog.

### MCP General Troubleshooting

1. **Tools not loading:** Restart Kiro (MCP reconnects on startup)
2. **Connection errors:** Check `~/.kiro/settings/mcp.json` for typos
3. **Package not found:** Verify package name on npm (`npm show PACKAGE_NAME`)
4. **Deprecation errors (410):** Package uses old API — check for updates or use direct API calls

See `library/setup/mcp-setup-guide.md` for full setup instructions.
