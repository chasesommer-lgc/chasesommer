---
inclusion: auto
---

# Database Execution Rules

## Redshift Query Execution

**Always use `psql` via bash** to run queries against iLayer. Do NOT use the MCP `redshift-explorer` tool.

The MCP tool (`@modelcontextprotocol/server-postgres`) cannot handle Redshift external/federated tables — it fails with:
> "Failed to incorporate external table into local catalog. Error=transaction is read-only"

All `ilayer.*` tables are external views and will fail through MCP.

### How to run queries

Use credentials from the `.env` file in the workspace root:

```bash
PGPASSWORD='<DB_PASS>' psql -h <DB_HOST> -p <DB_PORT> -U <DB_USER> -d <DB_NAME> -c "<SQL>"
```

### CSV export

```bash
PGPASSWORD='<DB_PASS>' psql -h <DB_HOST> -p <DB_PORT> -U <DB_USER> -d <DB_NAME> --csv -c "<SQL>" > output.csv
```

Or run from a file:

```bash
PGPASSWORD='<DB_PASS>' psql -h <DB_HOST> -p <DB_PORT> -U <DB_USER> -d <DB_NAME> --csv -f query.sql > output.csv
```

### Output file location

CSV output files go in the `analysis/` directory, NOT alongside the SQL query files. Keep `queries/` for SQL only.

### Timeout considerations

- Large queries on external tables can take 2-5 minutes
- Set `timeout` to 300000 (5 min) for full exports
- Use `LIMIT` during development/testing
- If a query times out, consider whether the join pattern needs optimization (fewer LEFT JOINs on external tables, pre-filtering via subqueries)

## Schema Discovery

**Don't rely on `information_schema.tables`** — it doesn't show all schemas due to permissions.

Use `pg_namespace` to find all available schemas:
```sql
select nspname as schema_name 
from pg_namespace 
where nspname not like 'pg_%' 
order by 1;
```

This reveals schemas like `ilayer` that exist on prod but don't appear in information_schema.

## Prod vs Staging

- **Prod MCP tool:** `redshift::query`
- **Staging MCP tool:** `redshift-stg::query`

Data volumes differ significantly between environments. Always confirm which cluster you're querying when results look unexpected.

## DBeaver Integration

### Opening SQL files in DBeaver

**Always use `open -a DBeaver`** to open SQL files:

```bash
open -a DBeaver "/path/to/query.sql"
```

⚠️ **Do NOT use plain `open` command** — it won't open in DBeaver, just the default text editor.

**Do NOT copy files to DBeaver's Scripts folder** (`~/Library/DBeaverData/workspace6/General/Scripts/`). This breaks DBeaver's metadata tracking and the file won't be properly associated with a connection.

When creating SQL files and the user asks to "open in DBeaver", always use `open -a DBeaver`.

### DBeaver file locations

| Location | Purpose |
|----------|---------|
| `dbeaver/` in repo | SQL files for ad-hoc queries and QA scripts |
| `~/Library/DBeaverData/workspace6/General/Scripts/` | DBeaver's internal scripts folder (don't use directly) |
| `~/Library/DBeaverData/workspace6/General/.dbeaver/` | DBeaver metadata (project-metadata.json) |

### Running queries

After opening a file in DBeaver:
1. Select the appropriate connection (orinoco-prod, orinoco-stg, etc.)
2. Run with Ctrl+Enter (single statement) or Ctrl+Shift+Enter (all statements)

## Known Data Issues

### Diagnostic Results Duplicates (DSRBI-3090)

Biomarker codes 0062, 0065, 0095, 0099 have duplicate rows when joining `event_component_text` with `type_id = 6` (range_condition). Labs send multiple reference ranges per observation.

**Workarounds:**
- Use `dal.fct_test_result` instead of raw ilayer (it deduplicates)
- Add `DISTINCT` or `ROW_NUMBER()` deduplication if querying ilayer directly

See: `knowledge-base/reference_data/diagnostic_results_duplicates.md`


