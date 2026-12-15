# SQL Style Guide

Standard formatting rules for all SQL written in collaboration with Chase.

## Keywords

**Always lowercase**: `select`, `from`, `where`, `join`, `with`, `as`, `and`, `or`, `on`, `inner`, `left`, `group by`, `order by`, `case`, `when`, `then`, `else`, `end`, `null`, `true`, `false`, `in`, `not`, `is`, `like`, `ilike`, `between`, `exists`, `union`, `distinct`, `coalesce`, `limit`

## Select Lists

- `select` keyword on its own line
- Leading commas for all columns after the first
- First column gets 6 spaces (aligns with comma-prefixed columns)
- One column per line

```sql
-- ✅ CORRECT
select
      column_one
    , column_two
    , column_three
from table_name

-- ❌ WRONG
select column_one, column_two
from table_name
```

## CTE Formatting

- Blank line after CTE opening `(`
- Blank line before CTE closing `)`

```sql
with orders as (

    select
          order_id
        , order_date
    from ilayer.event

)

select *
from orders
;
```

## Where Clauses

- Always start with `where 1=1`
- Each condition on its own line starting with `and`

```sql
where 1=1
    and pp.is_active = true
    and pp.geo is not null
```

## File Headers

Every SQL file needs:

```sql
-- =============================================================================
-- <TICKET-ID>: <Short Title>
-- =============================================================================
-- Purpose: <One-line description>
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/<TICKET-ID>
--
-- Author: Chase Sommer
-- Created: <YYYY-MM-DD>
-- =============================================================================
```

## Comments

- Plain English, no jargon
- Explain WHY, not just WHAT
- Inline comments for non-obvious fields

```sql
select
      pp.program_external_id  -- ID shared across all source systems
    , upper(trim(pp.geo)) as target_audience  -- US or EU region
```

## Other Rules

- 4-space indentation (not tabs)
- Always use `as` for aliases
- Semicolon on its own line at the end
- Use CTEs for complex queries
