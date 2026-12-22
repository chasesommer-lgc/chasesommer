---
inclusion: auto
name: Ticket Lineage Exploration
description: "Autonomously explore connected Jira tickets to build complete understanding of a problem before analysis. Use when investigating data issues, auditing existing work, or understanding why something was built a certain way."
---

# Ticket Lineage Exploration

When investigating a data issue or auditing existing work, autonomously explore the full lineage of connected Jira tickets until you have a complete understanding of the problem from first principles.

## When to Apply

- User asks to "audit", "investigate", or "understand" something
- User points to a Jira ticket and wants comprehensive analysis
- You encounter an issue that doesn't make sense without historical context
- You're reviewing work someone else started

## Exploration Strategy

### Step 1: Get the Starting Ticket

```
jira_get_issue(issue_key, fields="*all", include="comments")
```

Look for:
- **Description** — What was originally requested?
- **Reporter** — Who asked for this and why?
- **issuelinks** — Parent epic, blocks/blocked by, relates to
- **Comments** — Context, decisions made, problems encountered

### Step 2: Follow the Lineage

For each linked ticket, understand its role:

| Link Type | Meaning | Action |
|-----------|---------|--------|
| **Epic/Parent** | The larger initiative | Read to understand business context |
| **is blocked by** | Prerequisite work | Read to understand dependencies |
| **blocks** | Downstream work waiting | Note what depends on current ticket |
| **relates to** | Related context | Read if summary suggests relevance |
| **action item from** | Follow-up task | Read to see what was decided |

### Step 3: Identify Key Context

As you explore, extract:

1. **Original Business Need** — Why was this work requested? Who benefits?
2. **Technical Decisions** — What approach was chosen and why?
3. **Data Sources** — What systems/tables/Kafka topics are involved?
4. **Known Issues** — What bugs or gaps have been identified?
5. **Historical Context** — What was tried before? What failed?

### Step 4: Build the Narrative

Construct a mental model:

```
[Original Request] → [Technical Implementation] → [Current State]
        ↓                     ↓                        ↓
   Who needed it?      How was it built?      What works/doesn't?
   What problem?       What sources?          What's pending?
   When?               What decisions?        Who's responsible?
```

## Example: DSRBI-3053 Lineage

```
DSRBI-3053 (Original Request)
├── Reporter: Angie (Commercial Ops)
├── Need: Audit report for new programs
├── Context: "New programs are set up in Core_EUW"
│
├── DE-8392 (Technical Implementation) ← blocked by
│   ├── Added Program Services data to iLayer
│   ├── Sources: B2B Program Kafka, Core DB, Result Letter Service
│   └── Status: DONE
│
├── DE-8885 (Bug Found During Implementation) ← blocked by
│   ├── EU Program Descriptor data marked inactive incorrectly
│   ├── Root cause: Versioning logic in ETL
│   └── Status: IN QA
│
├── DE-9245 (Query Development) ← relates to
│   ├── Building the cross-source join query
│   ├── Uses target_audience from B2B for region
│   └── Status: PEER REVIEW
│
└── DSRBI-3309 (Validation) ← blocked by
    ├── Current task: validate the query
    └── Status: IN PROGRESS
```

## Key Confluence Pages to Find

Comments often link to Confluence specs. Look for:

- Implementation specs (what was built)
- Mapping documents (source → target field mappings)
- QA analysis pages (validation results)

## Common Patterns

### 1. The "Missing Data" Pattern

```
Request → Implementation → Bug (data missing) → Fix → Re-validate
```

**Lesson:** Always check if there are blocking bugs before concluding data is broken.

### 2. The "Multiple Sources" Pattern

```
Field X comes from:
  - Source A (Kafka topic)
  - Source B (Core DB)
  - Source C (Another service)
```

**Lesson:** Understand which source is authoritative for each field.

### 3. The "Regional Split" Pattern

```
US data: source_type_id = 5 (Core US), 82 (B2B US)
EU data: source_type_id = 2 (Core EU), 83 (B2B EU)
```

**Lesson:** Regional data may have different coverage based on where programs are configured.

## Anti-Patterns to Avoid

### 1. Surface-Level Analysis

❌ Read one ticket, draw conclusions
✅ Follow the lineage until you understand the full context

### 2. Assuming Data is Broken

❌ Query shows unexpected results → "The data is wrong"
✅ Query shows unexpected results → "Why might this be expected given the context?"

### 3. Ignoring Historical Decisions

❌ "This should be done differently"
✅ "Let me understand why it was done this way first"

## Output Format

After exploration, summarize:

```markdown
## Ticket Lineage Summary

### Original Request
- **Ticket:** [KEY]
- **Reporter:** [Name] ([Role])
- **Need:** [What they wanted]
- **Context:** [Why they needed it]

### Technical Implementation
- **Ticket:** [KEY]
- **Approach:** [How it was built]
- **Data Sources:** [Where data comes from]
- **Key Decisions:** [Important choices made]

### Current State
- **What Works:** [Confirmed functionality]
- **What's Pending:** [Open items]
- **Known Issues:** [Bugs, gaps]

### My Understanding
[1-2 paragraph summary of the full picture]
```

## Tools Available

```python
# Get ticket with comments
jira_get_issue(issue_key="DE-9245", fields="*all", include="comments")

# Search for related tickets
jira_search(jql="issue in linkedIssues(DE-9245) ORDER BY created DESC", limit=20)

# Search Confluence for specs
confluence_search(query="DE-9245 implementation spec", limit=10)

# Get Confluence page
confluence_get_page(page_id="123456")
```

## When to Stop Exploring

Stop when you can answer:

1. **Who** originally requested this and **why**?
2. **What** technical approach was chosen?
3. **Where** does the data come from?
4. **What** bugs or issues have been found?
5. **What** is the current state of the work?

If you can't answer all five, keep exploring.
