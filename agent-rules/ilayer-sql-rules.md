---
inclusion: always
name: iLayer SQL Rules
description: SQL authoring rules for iLayer queries - MUST be followed for all SQL files
---

# iLayer SQL Authoring Rules

**⚠️ MANDATORY: These rules MUST be applied to ALL SQL files in this repository. No exceptions.**

**🛑 STOP: Before writing ANY SQL, review this entire style guide. Style violations require rework.**

## SQL Formatting Style

**All SQL MUST follow this style — no exceptions, even for "quick" queries:**

### Keywords
- **Always lowercase**: `select`, `from`, `where`, `join`, `with`, `as`, `and`, `or`, `on`, `inner`, `left`, `right`, `outer`, `group by`, `order by`, `case`, `when`, `then`, `else`, `end`, `null`, `true`, `false`, `in`, `not`, `is`, `like`, `ilike`, `between`, `exists`, `union`, `distinct`, `coalesce`, `max`, `min`, `count`, `sum`, `avg`, `limit`

### Select Lists (CRITICAL — most common violation)
- **`select` keyword on its own line**, then columns below
- **Leading commas** for every column after the first
- **First column gets 6 spaces** (2 extra) so it aligns with comma-prefixed columns
- **One column per line** — never multiple columns on one line
- **Applies to ALL select statements** including inside CTEs

```sql
-- ✅ CORRECT
select
      column_one
    , column_two
    , column_three
from table

-- ❌ WRONG - columns on same line as select
select column_one, column_two
from table

-- ❌ WRONG - missing leading commas
select
    column_one,
    column_two
from table

-- ❌ WRONG - first column not aligned (missing 2 extra spaces)
select
    column_one
    , column_two
from table
```

### CTE Formatting
- **Blank line after CTE opening** — add a blank line between `cte_name as (` and the `select`
- **Blank line before CTE closing** — add a blank line before the closing `)`
- This creates visual separation for the contained SQL

```sql
-- ✅ CORRECT - blank lines inside CTE
with orders as (

    select
          column_one
        , column_two
    from table

)

-- ❌ WRONG - no breathing room
with orders as (
    select
          column_one
        , column_two
    from table
)
```

### Where Clause Formatting
- **Always start with `where 1=1`** — this allows easy commenting/uncommenting of conditions
- **Each condition on its own line** starting with `and`
- **Indent conditions** 4 spaces from `where`

```sql
-- ✅ CORRECT - 1=1 pattern
where 1=1
    and pp.is_active = true
    and pp.geo is not null
    and trim(pp.geo) != ''

-- ❌ WRONG - first condition on same line as where
where pp.is_active = true
    and pp.geo is not null
```

### Other Formatting
- **Indentation**: 4 spaces (not tabs)
- **CTEs**: use `with` blocks for complex queries
- **Aliases**: always use `as` keyword (`select id as order_id`, `from table as t`)
- **Boolean literals**: lowercase (`true`, `false`)
- **NULL**: lowercase (`null`)
- **Semicolon**: on its own line at the end

### Complete Example
```sql
with orders as (
    select
          e.event_id as order_id
        , e.host_event_number as order_number
        , e.event_started_at as order_date
    from ilayer.event as e
    where e.event_subtype_id = 2  -- Core Order
        and e.event_started_at >= '2026-01-01'
)

select
      o.order_id
    , o.order_number
    , o.order_date
from orders as o
where o.order_id is not null
order by o.order_date
;
```

## File Header (REQUIRED)

Every SQL file MUST start with a header comment block containing:

```sql
-- =============================================================================
-- <TICKET-ID>: <Short Title>
-- =============================================================================
-- Purpose: <One-line description of what this query does>
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/<TICKET-ID>
--   Confluence: <URL if documentation exists>
--   GitHub PR: <URL if applicable>
--
-- Author: <Name>
-- Created: <YYYY-MM-DD>
-- Last Modified: <YYYY-MM-DD>
-- =============================================================================
```

**Minimum required fields:**
- Ticket ID and title
- Purpose (one line)
- Jira link
- Author and created date

**Optional but recommended:**
- Confluence link (if investigation/documentation exists)
- GitHub PR link (if part of a code review)
- Last Modified date (if updated after initial creation)

### Example Header
```sql
-- =============================================================================
-- DE-9245: Program Validation List for Cross-Source Join
-- =============================================================================
-- Purpose: Validate that geo field correctly categorizes programs as US vs EU
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DE-9245
--   Confluence: https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6548717571
--
-- Author: Chase Sommer
-- Created: 2026-12-11
-- =============================================================================
```

## Comments Style

**All comments must be in plain English** — no jargon, no technical shorthand.

Write comments as if explaining to someone who:
- Knows SQL basics but not our data model
- Has never seen this query before
- Needs to understand WHY, not just WHAT

### Inline Field Comments
- **Add inline comments for non-obvious fields** — explain what the field means in plain English
- Place comment at end of line after `--`
- Skip comments for self-explanatory fields (like `program_name`, `created_at`)

```sql
-- ✅ CORRECT - inline comments for non-obvious fields
select
      pp.program_external_id  -- ID shared across all source systems
    , upper(trim(pp.geo)) as target_audience  -- US or EU region
    , pp.program_start_date
    , pp.requires_opt_in  -- Does customer need to opt in before receiving kit?

-- ❌ WRONG - no explanation for cryptic fields
select
      pp.program_external_id
    , upper(trim(pp.geo)) as target_audience
```

### Block Comments
```sql
-- ✅ CORRECT - plain English
-- Get programs that started in the last year or are still running
-- Filter to US region based on the geo field

-- ❌ WRONG - technical jargon
-- Filter on geo='US' per DSRBI-3131 requirement for target_audience derivation
-- Apply temporal filter on program_start_date >= DATEADD(year, -1, CURRENT_DATE)
```

## Documentation Cross-References

**SQL files and Confluence pages must reference each other.**

### In SQL files:
- Link to Confluence investigation page (if exists)
- Link to Jira ticket
- Link to GitHub PR (if code review)
- Link to related SQL files (if part of a set)

### In Confluence pages:
- Link to Jira ticket
- Link to GitHub repo/PR
- Include SQL code blocks with file paths
- Link to related Confluence pages
- Include data sample tables when relevant

## Self-Check Before Submitting SQL

Before presenting any SQL to the user, verify:
- [ ] File has complete header with ticket ID, purpose, Jira link, author, date
- [ ] Every `select` has the keyword on its own line
- [ ] Every column list uses leading commas
- [ ] First column has 6 spaces of indentation (2 extra for alignment)
- [ ] All keywords are lowercase
- [ ] All CTEs follow the same style (not just the final select)
- [ ] All comments are plain English (no jargon)

## Before Writing ANY iLayer SQL

1. Read and apply ALL rules from the instructions file below
2. Use type table JOINs instead of hardcoded IDs where possible
3. Add inline comments for ALL type IDs used
4. Follow the CTE structure pattern
5. Apply `is_active = true` on all applicable tables
6. Use LEFT JOIN for optional satellite tables

#[[file:../../.github/instructions/ilayer-sql.instructions.md]]
