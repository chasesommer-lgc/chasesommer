---
inclusion: auto
name: Investigation Documentation Structure
description: "Standard structure for investigation outputs including SQL files, Confluence pages, and ticket analysis. Use when creating documentation for data investigations, audits, or analysis work."
---

# Investigation Documentation Structure

## Linking Rule (MANDATORY)

**Every reference to a dashboard, view, table, Confluence page, or Jira ticket MUST be hyperlinked.**

**IMPORTANT: Never use local file paths (like `/Users/chase.sommer/...` or `ds-ilayer-queries/dbeaver/...`). Always use GitHub URLs so links work for anyone reading the documentation.**

When you mention:
- **Looker dashboards** → Link to BOTH:
  1. The live dashboard in Looker (e.g., `https://letsgetchecked.cloud.looker.com/dashboards/123`)
  2. The GitHub LookML file (e.g., `https://github.com/LetsGetChecked/ds-util-looker/blob/main/.../dashboard.dashboard.lookml`)
- **Looker views** → Link to the GitHub LookML file (e.g., `[diagnostic_results_biomarker](https://github.com/LetsGetChecked/ds-util-looker/blob/main/...)`)
- **Jira tickets** → Link to Atlassian (e.g., `[DSRBI-3310](https://letsgetchecked.atlassian.net/browse/DSRBI-3310)`)
- **Confluence pages** → Link to the page URL
- **SQL files in repos** → Link to GitHub file (e.g., `https://github.com/LetsGetChecked/ds-ilayer-queries/blob/main/dbeaver/file.sql`)
- **Tables (dal.*, ilayer.*)** → No link needed (database objects), but Looker views that expose them should be linked

In SQL files, use comments with URLs:
```sql
-- References:
--   - diagnostic_results_biomarker view:
--     https://github.com/LetsGetChecked/ds-util-looker/blob/main/redshift/views/03_derived_views/ilayer/diagnostic_results/diagnostic_results_biomarker.view.lkml
--   - Results Summary dashboard:
--     Looker: https://letsgetchecked.cloud.looker.com/dashboards/XXX
--     LookML: https://github.com/LetsGetChecked/ds-util-looker/blob/main/.../results_summary.dashboard.lookml
```

**Never mention a view, dashboard, or page by name without a link.**
**Never use local file paths — always use GitHub URLs.**

## Output Expectations

Every investigation produces two deliverables:
1. **SQL file** — Opened in DBeaver, saved to `dbeaver/` folder
2. **Personal Confluence page** — In Chase's personal space

## Standard Document Structure

All investigation documentation (Confluence pages, markdown reports) must follow this structure:

### 1. Basic Info (Header)
- **Ticket:** Link to primary Jira ticket
- **Confluence:** Link to this documentation page (self-reference after creation)
- **Repos:** Links to relevant repositories and specific files
- **Other Links:** Related Confluence pages, PRs, external resources

### 2. Context
Summary of key, relevant business context:
- Who requested this and why
- What business process or system is affected
- What the expected behavior is
- Keep it concise — layman-friendly summary

### 3. Problem Statement
Clearly define the problem in two parts:

**In Words:**
- One paragraph describing what's wrong or what needs investigation
- Impact — who is affected, how many records, what's the business impact

**In Code:**
- SQL query or code snippet that demonstrates the problem
- Expected vs actual results
- If possible, make it reproducible so the reader can run the query and see the issue

### 4. Investigation

**Code and Data:**
- Step-by-step queries used to investigate
- Results from each query (counts, samples)
- What each step revealed

**Layman Summary:**
- Plain English explanation of what the investigation found
- No jargon — write for someone who knows the business but not the data model

### 5. Proposed Solution(s)

For each solution option:
- **Layman Summary:** What this solution does in plain English
- **Code:** SQL, config changes, or code modifications
- **Data Impact:** What changes in the data
- **Pros/Cons:** Trade-offs of this approach
- **Recommendation:** Which solution is preferred and why

### 6. Related Links (Footer)
Comprehensive links section:
- Jira tickets (parent epic, blockers, related)
- Code and PRs
- Confluence pages
- Query files in repos

## Writing Style

**Layman-first approach:**
- Write for someone who knows the business but not our systems
- Explain technical concepts when you must use them
- Use bullet points over long paragraphs
- Link to relevant code/files rather than pasting everything inline

**Concise by default:**
- Get to the point quickly
- Use tables for data
- Use code blocks for queries
- Bold key findings

## SQL File Conventions

SQL files must include:

```sql
-- =============================================================================
-- TICKET-ID: Short Title
-- =============================================================================
-- Purpose: One-line description
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/TICKET-ID
--   Confluence: [Add URL after page creation]
--
-- Author: Chase Sommer
-- Created: YYYY-MM-DD
-- =============================================================================
```

## Example Structure

```markdown
# DSRBI-3310: Investigation Title

## Basic Info
| Item | Link |
|------|------|
| Ticket | [DSRBI-3310](url) |
| Confluence | [This page](url) |
| Repos | [ds-ilayer-queries](url) |
| SQL File | `dbeaver/DSRBI-3310_investigation.sql` |

## Context
[2-3 sentences on business context]

## Problem Statement

### In Words
[Description of the issue and impact]

### In Code
```sql
-- Query that demonstrates the problem
SELECT ...
```

Expected: X
Actual: Y

## Investigation

### Step 1: [What you checked]
```sql
-- Query
```
Result: [What it showed]

### Step 2: [Next thing you checked]
...

### Summary
[Plain English summary of findings]

## Proposed Solutions

### Option 1: [Name]
**Summary:** [Plain English]
**Code:**
```sql
-- Solution query
```
**Impact:** [What changes]
**Pros:** [Benefits]
**Cons:** [Drawbacks]

### Recommendation
[Which option and why]

## Related Links
- [Epic: DSRBI-XXXX](url)
- [Blocking ticket: DE-XXXX](url)
- [Related PR: #123](url)
```

## Ticket Exploration (Default Behavior)

Before starting any investigation:
1. Read the main ticket fully (description, comments, links)
2. Follow linked tickets to understand context
3. Build the full picture before writing

This is NOT optional — always explore connected tickets first.
