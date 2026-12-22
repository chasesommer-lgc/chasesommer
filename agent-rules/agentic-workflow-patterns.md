---
inclusion: auto
name: Agentic Workflow Patterns
description: Agent design patterns for query development including routing, evaluator-optimizer loops, and parallel execution. Use when orchestrating multi-step query tasks or deciding how to approach a complex query request.
---

# Agentic Workflow Patterns for iLayer Queries

This steering file implements Anthropic's agentic best practices for SQL query development.

## Core Principles

1. **Start simple, add complexity only when it improves outcomes**
2. **Workflows** = predefined code paths (predictable, consistent)
3. **Agents** = model-driven decision-making (flexible, adaptive)
4. **Tools for agents ≠ APIs for developers** — agents have limited context, need consolidated operations

---

## Query Complexity Router

Before starting any query task, classify the request to select the optimal approach:

### Complexity Levels

| Level | Indicators | Approach |
|-------|-----------|----------|
| **Simple** | Single table, known pattern exists in `queries/base/`, clear requirements | Use template + parameter substitution. No iteration needed. |
| **Medium** | Multi-CTE, standard joins, requirements clear but pattern needs assembly | Standard skill execution with validation pass |
| **Complex** | New pattern, ambiguous requirements, multiple business domains, unknown type mappings | Full design → implement → validate → iterate loop |

### Classification Checklist

Ask these questions to classify:

1. **Does a base query already exist?** Check `queries/base/` and `queries/examples/`
   - Yes → Simple (adapt existing)
   - No → Medium or Complex

2. **Are all type IDs known?** Check `knowledge-base/reference_data/`
   - Yes → Simple or Medium
   - No (need to discover) → Complex

3. **Is the grain clear?** (per order / per kit / per patient / per program)
   - Yes → Simple or Medium
   - No (ambiguous) → Complex (clarify first)

4. **Does it involve legacy conversion?**
   - Yes → Complex (mapping verification required)
   - No → Simple or Medium

5. **Multiple business domains?** (orders + calls + results + shipments)
   - Yes → Complex (orchestration needed)
   - No → Simple or Medium

---

## Evaluator-Optimizer Loop

For Medium and Complex queries, use this iterative pattern:

```
┌──────────────────┐
│  1. Generate     │ ← Write initial query following skill instructions
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  2. Validate     │ ← Run static checks (DDL, reference data, patterns)
│     (Static)     │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  3. Test         │ ← Run against database (EXPLAIN or LIMIT 10)
│     (Dynamic)    │
└────────┬─────────┘
         │
    ┌────┴────┐
    │ Errors? │
    └────┬────┘
    Yes  │  No
    ▼    ▼
┌───────┐ ┌──────────────────┐
│ Fix   │ │  4. Deliver      │
│ Loop  │ └──────────────────┘
└───┬───┘
    │
    └──────► Back to Step 2
```

### Loop Constraints

- **Maximum 3 iterations** — if not converging, step back and redesign
- **Track what was tried** — don't repeat the same fix twice
- **Escalate if stuck** — ask user for clarification rather than guessing

---

## Parallel Knowledge Retrieval

When writing a query, retrieve these in parallel (not sequentially):

| Retrieval Task | Source | Why |
|----------------|--------|-----|
| DDL schema | `knowledge-base/data_models/ilayer.md` | Column names, types |
| Reference data | `knowledge-base/reference_data/<type>.md` | Valid type IDs |
| ETL mappings | `knowledge-base/mappings/ilayer_mappings.md` | Source → target field maps |
| Similar examples | `queries/examples/` | Reusable patterns |
| Base building blocks | `queries/base/` | Composable CTEs |

**Anti-pattern:** Sequential discovery — looking up one type ID, writing SQL, hitting an error, looking up another type ID, etc.

**Correct pattern:** Catalog ALL needed type IDs upfront before writing any SQL.

---

## Tool Selection Rules

### When to Use Each Skill

| Skill | Use When | Don't Use When |
|-------|----------|----------------|
| `write-ilayer-query-from-requirements` | Business question needs SQL answer | You have existing SQL to modify |
| `validate-ilayer-query` | Checking a written query for correctness | During exploratory schema browsing |
| `convert-legacy-query-to-ilayer` | Have legacy SQL that needs translation | Writing new query from scratch |
| `explore-ilayer-model` | Understanding schema relationships | You already know the schema |
| `publish-query-to-confluence` | Query is tested and ready to document | Query is still in development |

### Skill Chaining Rules

1. **Write → Validate** is mandatory. Never deliver a query without validation.
2. **Convert → Validate** is mandatory. Legacy conversions often have mapping errors.
3. **Explore** can run in parallel with Write (to gather context).
4. **Publish** is always the final step, after validation passes.

---

## Error Handling Patterns

### Self-Correcting Validation

When validation finds an error, apply the fix automatically if it's deterministic:

| Error Type | Auto-Fix? | Action |
|------------|-----------|--------|
| Wrong column name | ✅ Yes | Replace with correct column from DDL |
| Missing `is_active` filter | ✅ Yes | Add `AND table.is_active = TRUE` |
| `LIKE` instead of `ILIKE` | ✅ Yes | Replace with `ILIKE` |
| Missing type table join | ✅ Yes | Add join to `*_type` table |
| Invalid type ID value | ❌ No | Look up correct value, ask if ambiguous |
| Wrong join direction | ❌ No | Analyze intent, may need redesign |
| Correlated subquery | ❌ No | Restructure to CTE + LEFT JOIN |

### Error Contextualization

Don't just report errors — provide actionable fixes:

```
❌ BAD:  "event_status.event_date does not exist"
✅ GOOD: "event_status.event_date does not exist → use event_status.event_status_started_at"

❌ BAD:  "GROUP BY is incomplete"
✅ GOOD: "GROUP BY in results_cte is missing: program_name, alpha_code (add these or aggregate them)"

❌ BAD:  "Type ID 5 is invalid"
✅ GOOD: "event_subtype_id = 5 is invalid for 'Core Order'. Correct ID is 2. See knowledge-base/reference_data/event_subtype.md"
```

---

## Workflow Escalation

### When to Escalate to User

1. **Ambiguous requirements** — "orders" could mean Core Order, Bulk Shipping Order, or both
2. **Missing reference data** — Type value not in knowledge-base, need database lookup
3. **Conflicting patterns** — Two example queries do it differently, unclear which is correct
4. **Legacy mapping uncertainty** — Dimension value can't be verified

### Escalation Format

```
⚠️ CLARIFICATION NEEDED

I found [specific issue]. The options are:
1. [Option A] — [tradeoff]
2. [Option B] — [tradeoff]

Current assumption: [what I'll do if you don't respond]

Which approach do you prefer?
```

---

## Quality Gates

### Before Delivering Any Query

- [ ] Static validation passed (column names, type IDs, patterns)
- [ ] Dynamic validation passed (EXPLAIN or LIMIT 10 test)
- [ ] No iterations remaining (loop exited cleanly)
- [ ] Row granularity documented in header comment
- [ ] Key type IDs listed in header comment
- [ ] All ILIKE patterns verified against actual stored values

### Before Publishing to Confluence

- [ ] Query tested with real data
- [ ] Output format matches user expectation
- [ ] Performance acceptable (no Cartesian products)
- [ ] README updated with file description
