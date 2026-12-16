# Building Your Knowledge Base

A knowledge base gives Kiro domain-specific context about your data, schema, and conventions. This is what transforms a generic AI into a domain expert.

---

## Why Build a Knowledge Base?

| Without KB | With KB |
|------------|---------|
| "What's the customer table?" | Knows exactly: `ilayer.party` with these columns |
| Guesses at type IDs | Looks up: "Order type 2 = Core Order" |
| Generic SQL patterns | Uses your company's conventions |
| Re-explains every session | Persistent, always-available context |

---

## Knowledge Base Structure

```
knowledge-base/
├── KB_INDEX.md           # Master index
├── data_models/
│   ├── schema.md         # Table definitions
│   └── relationships.md  # How tables connect
├── reference_data/
│   ├── order_types.md    # Type ID lookups
│   ├── status_codes.md   # Status enumerations
│   └── regions.md        # Geographic codes
├── mappings/
│   ├── legacy_to_new.md  # Field mappings
│   └── etl_transforms.md # How data flows
└── patterns/
    ├── common_joins.md   # Reusable join patterns
    └── gotchas.md        # Things that trip people up
```

---

## Essential Documents

### 1. Schema Documentation

Document each table with:
- Purpose (what it represents)
- Key columns with descriptions
- Primary/foreign keys
- Common filters

```markdown
# ilayer.event

**Purpose:** Core fact table for all business events (orders, registrations, results)

## Key Columns

| Column | Type | Description |
|--------|------|-------------|
| event_id | BIGINT | Primary key |
| event_type_id | INT | FK to event_type |
| event_subtype_id | INT | FK to event_subtype (more specific categorization) |
| host_event_number | VARCHAR | Business identifier (order number, etc.) |
| event_started_at | TIMESTAMP | When event began |
| is_active | BOOLEAN | Soft delete flag (always filter on this!) |

## Common Filters

- Always include: `WHERE is_active = true`
- For orders only: `WHERE event_subtype_id = 2`

## Relationships

- `event_type_id` → `ilayer.event_type.event_type_id`
- `event_id` → `ilayer.event_party.event_id` (links to customers)
```

### 2. Reference Data / Type IDs

Create lookup tables for every enumeration:

```markdown
# Event Subtype Reference

| event_subtype_id | Name | Description |
|------------------|------|-------------|
| 1 | Kit Registration | Customer registered a kit |
| 2 | Core Order | Order from Core system |
| 3 | Diagnostic Result | Lab result received |
| 4 | Replacement Kit | Replacement kit shipped |

## Usage

```sql
-- Get Core Orders only
WHERE e.event_subtype_id = 2

-- Get all order types
WHERE e.event_subtype_id IN (2, 4)  -- Core + Replacement
```

## Notes

- Always join to `event_subtype` table for type name
- Don't hardcode IDs without a comment explaining what they mean
```

### 3. Common Patterns / Gotchas

Document things that trip people up:

```markdown
# Common Gotchas

## 1. Always Filter on is_active

Every table with `is_active` must filter it:

```sql
-- ✅ CORRECT
WHERE e.is_active = true

-- ❌ WRONG (includes soft-deleted records)
-- (no filter)
```

## 2. ILIKE not LIKE

Redshift string comparisons are case-sensitive:

```sql
-- ✅ CORRECT
WHERE name ILIKE '%smith%'

-- ❌ WRONG (misses 'Smith', 'SMITH')
WHERE name LIKE '%smith%'
```

## 3. No Correlated Subqueries

Redshift doesn't support them. Use CTEs + LEFT JOIN instead:

```sql
-- ❌ WRONG
SELECT *
FROM orders o
WHERE EXISTS (SELECT 1 FROM items i WHERE i.order_id = o.id)

-- ✅ CORRECT
WITH order_items AS (
    SELECT DISTINCT order_id
    FROM items
)
SELECT o.*
FROM orders o
INNER JOIN order_items oi ON o.id = oi.order_id
```
```

### 4. Mappings (Legacy → New)

If you have legacy systems:

```markdown
# Legacy Core → iLayer Mapping

## Table Mapping

| Core Table | iLayer Table | Notes |
|------------|--------------|-------|
| dbo.Orders | ilayer.event | event_subtype_id = 2 |
| dbo.Customers | ilayer.party | party_type_id = 1 |
| dbo.OrderItems | ilayer.event_product | |

## Field Mapping

| Core Field | iLayer Field | Transform |
|------------|--------------|-----------|
| OrderNumber | host_event_number | Direct |
| CustomerID | party_id | Lookup via party.host_party_id |
| OrderDate | event_started_at | Direct |
| Status | event_status.event_status_type_id | See status mapping below |
```

---

## Index File

Create a master index:

```markdown
# Knowledge Base Index

## Quick Links

| Need | Document |
|------|----------|
| Table structures | [Schema](data_models/schema.md) |
| Type ID lookup | [Reference Data](reference_data/) |
| Legacy conversion | [Mappings](mappings/) |
| Common patterns | [Patterns](patterns/) |

## Recently Updated

| Document | Last Updated | What Changed |
|----------|--------------|--------------|
| event_subtype.md | 2024-01-15 | Added new type for Bulk Orders |
| gotchas.md | 2024-01-10 | Added ILIKE reminder |

## Contributing

When you discover something new:
1. Add to appropriate document
2. Update this index
3. Add "Recently Updated" entry
```

---

## Integrating KB with Skills

Reference KB files in your skills:

```markdown
# In skill.md

## Step 2: Gather Schema Info

Read these files:
#[[file:../../knowledge-base/data_models/schema.md]]
#[[file:../../knowledge-base/reference_data/event_subtype.md]]
```

This pulls the content into the skill when activated.

---

## Keeping KB Current

### When to Update

| Event | Action |
|-------|--------|
| New table added | Document in schema.md |
| New type ID | Add to reference data |
| Found a gotcha | Add to gotchas.md |
| Legacy conversion learned | Add mapping |
| Query pattern reused 3+ times | Add to patterns |

### Who Updates

- **You** — When you learn something
- **Kiro** — Ask it to document findings after investigations
- **Team** — Share the repo, accept PRs

---

## Tips

1. **Start small** — Document the 5 most-used tables first
2. **Add on discovery** — When you look something up, document it
3. **Use examples** — Show SQL, not just descriptions
4. **Link everything** — Cross-reference related docs
5. **Version control** — KB should be in git
