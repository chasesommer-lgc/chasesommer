# Skills Setup

Skills are on-demand capabilities that Kiro activates when needed. They're the domain-specific "expertise" you teach Kiro.

---

## What Skills Are

- **Activated on request** — Either manually (`#skill-name`) or automatically when description matches
- **Contain detailed instructions** — The "how to do this task" knowledge
- **Scoped to a domain** — Each skill handles one type of task well
- **Chainable** — Skills can reference each other

---

## Skill File Structure

```
.kiro/skills/
└── my-skill-name/
    └── skill.md
```

The `skill.md` file has:

1. **Frontmatter** — Name and description (for auto-activation)
2. **Boundaries** — When to use vs not use
3. **Instructions** — How to perform the task
4. **Examples** — Sample inputs and outputs

---

## Basic Skill Template

```markdown
---
name: my-skill-name
description: "One-line description of what this skill does. Use when: [triggers]. Keywords: [searchable terms]."
---

# Skill Boundaries

**USE THIS SKILL when:**
- Trigger 1
- Trigger 2

**DON'T USE when:**
- Anti-trigger 1 → use `other-skill` instead

**HANDOFF:** After this skill, do X.

---

# Instructions

## Step 1: Understand the Request

[What to look for in the user's request]

## Step 2: Gather Context

[What information to collect]

## Step 3: Execute

[How to do the actual work]

## Step 4: Validate

[How to verify the output]

---

# Examples

## Example 1: [Scenario]

**Input:** [What user asks]

**Process:** [What skill does]

**Output:** [What gets produced]
```

---

## Data-Focused Skills (Examples)

### Write Query from Requirements

```markdown
---
name: write-query-from-requirements
description: "Write a SQL query from business requirements or plain-English description. Use when: given a business question; translating a report spec; building a new metric."
---

# Skill Boundaries

**USE THIS SKILL when:**
- Starting from a business question
- No existing SQL to modify
- Requirements are in plain English

**DON'T USE when:**
- Checking existing SQL → use `validate-query`
- Converting legacy SQL → use `convert-legacy-query`

**HANDOFF:** Always validate with `validate-query` after writing.

---

# Instructions

## Step 1: Clarify Requirements

Before writing any SQL, confirm:
- [ ] What is the grain? (per order, per customer, per day?)
- [ ] What is the date range?
- [ ] What filters apply?
- [ ] What columns are needed?

## Step 2: Gather Schema Info

Read these files:
- `knowledge-base/data_models/schema.md` — Table structures
- `knowledge-base/reference_data/` — Valid type IDs

## Step 3: Build Query

Follow the SQL style guide:
- Lowercase keywords
- Leading commas
- CTE structure for complex queries
- Comments explaining non-obvious logic

## Step 4: Validate

Run the `validate-query` skill to check for errors.

## Step 5: Test

Execute with `LIMIT 10` to verify output.
```

### Validate Query

```markdown
---
name: validate-query
description: "Validate a SQL query for correctness. Use when: checking a query; debugging errors; reviewing someone's SQL."
---

# Skill Boundaries

**USE THIS SKILL when:**
- Checking a written query
- Debugging SQL errors
- After `write-query` or `convert-legacy`

**DON'T USE when:**
- Writing new query → use `write-query-from-requirements`
- Exploring schema → use `explore-schema`

---

# Validation Checklist

## 1. Schema Validation
- [ ] All table names exist
- [ ] All column names exist
- [ ] Join keys are valid

## 2. Logic Validation
- [ ] Correct join types (INNER vs LEFT)
- [ ] GROUP BY includes all non-aggregated columns
- [ ] WHERE filters are correct

## 3. Style Validation
- [ ] Lowercase keywords
- [ ] Leading commas
- [ ] Proper indentation

## 4. Performance Check
- [ ] No Cartesian products
- [ ] Appropriate filters to limit data

---

# Auto-Fix Rules

| Error | Auto-Fix |
|-------|----------|
| Wrong column name | Replace with correct column |
| LIKE instead of ILIKE | Replace with ILIKE |
| Missing is_active filter | Add filter |
```

### Publish to Documentation

```markdown
---
name: publish-to-confluence
description: "Create or update Confluence page documenting a query. Use when: query is tested; ready to share with team."
---

# Skill Boundaries

**USE THIS SKILL when:**
- Query is tested and working
- User explicitly asks to document
- Ready to share with team

**DON'T USE when:**
- Query still in development
- Query has validation errors

---

# Instructions

## Page Structure

1. **Title:** `<TICKET-ID>: <Short Description>`

2. **Overview Section:**
   - What question this answers
   - When to use this query

3. **SQL Section:**
   - Full query in code block
   - File path in repo

4. **Column Legend:**
   - Table explaining each output column

5. **Notes:**
   - Row count
   - Date filters applied
   - Known limitations

## Publishing Steps

1. Create page via Confluence MCP
2. Set parent page (if applicable)
3. Add labels for discoverability
4. Link back to Jira ticket
```

---

## Skill Activation

### Manual Activation

User types `#skill-name` in chat:
```
#write-query-from-requirements Give me orders by month
```

### Auto-Activation

When description matches user's request, Kiro activates automatically.

The description field is key:
```yaml
description: "Write a SQL query from business requirements. Use when: given a business question; translating a report spec; a stakeholder asks 'can we get a report that shows...'"
```

**Keywords that trigger:** "write a query", "business question", "report that shows"

---

## Skill Chaining

Skills can reference each other:

```markdown
**HANDOFF:** After writing, always validate with `validate-query`.
```

Common chains:
- `write-query` → `validate-query` → `publish-to-confluence`
- `convert-legacy` → `validate-query`
- `explore-schema` → `write-query` → `validate-query`

---

## Including External Files

Reference other files in your skill:

```markdown
#[[file:../../knowledge-base/data_models/schema.md]]
```

This pulls in the file content when the skill is activated.

---

## Tips for Good Skills

1. **Clear boundaries** — Be explicit about when to use and NOT use
2. **Specific instructions** — Step-by-step, not vague guidance
3. **Concrete examples** — Show inputs and outputs
4. **Handoff rules** — What happens after this skill runs
5. **Error handling** — What to do when things go wrong
