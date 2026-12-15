# Dictionary Maintenance Rules

Agents must automatically maintain the [LGC Business Dictionary](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32/pages/6558285877) (Page ID: 6558285877).

**This is automatic behavior — Chase should never have to ask.**

## When to Add Terms

Add a new term when you encounter:

1. **Unknown acronyms** — Any acronym not in the dictionary (e.g., "POM", "DRF", "PSC")
2. **Domain-specific jargon** — Business terms that require context (e.g., "Autobot", "Manifest", "Activation")
3. **Technical terms** — System names, data concepts, table names (e.g., "event_subtype_id", "is_active pattern")
4. **Status codes or type IDs** — Commonly used magic numbers with business meaning
5. **Abbreviations** — Shortened forms used in code or conversation

**Triggers:**
- Reading code comments that explain a concept
- Investigating a ticket and learning new terminology
- User explains something in conversation
- Discovering what a field or table actually means

## When to Update Terms

Update an existing term when you find:

1. **More accurate definitions** — Code or docs reveal the actual behavior differs from dictionary
2. **Additional context** — New examples, edge cases, or related terms
3. **Deprecation** — Term is no longer used or has been renamed
4. **Corrections** — Dictionary entry is wrong based on observed behavior

**Triggers:**
- Code contradicts dictionary definition
- Investigation reveals nuance not captured
- System behavior differs from documented meaning

## How to Maintain

1. **Load the Confluence tool** if not already loaded
2. **Fetch current page** to get latest content
3. **Add/update term** in the appropriate category:
   - Business & Operations
   - Orders & Fulfillment  
   - Testing & Results
   - Systems & Technology
   - Data & Analytics
   - Status Codes
4. **Use consistent format**:
   ```
   **Term** — Definition in plain English. Context about where/how it's used.
   ```
5. **Update the page** with clear commit message

## Examples

### Adding a new term

While investigating DSRBI-3310, you discover "PSC" means "Patient Service Center" (a physical location where patients go for blood draws instead of at-home testing).

→ Add to Testing & Results: `**PSC** — Patient Service Center. Physical location for blood draws as an alternative to at-home kit testing.`

### Updating an existing term

Dictionary says "Activation" means "when user scans barcode". Investigation reveals it's actually when the user completes the full registration flow, not just the scan.

→ Update definition to reflect actual behavior.

### Discovering from code

You see this comment in SQL:
```sql
-- event_subtype_id = 2 is a Core Order (original order placement)
-- event_subtype_id = 7 is a Replacement Order
```

→ Add to Status Codes section if not already documented.

## Don't Add

- Obvious programming terms (SQL, API, JSON)
- Generic business terms (customer, product, date)
- One-off abbreviations used only in a single context
- Terms already well-documented elsewhere with links

## Workflow Integration

This integrates with the standard session workflow:

1. **During work**: Note unfamiliar terms as you encounter them
2. **After completing main task**: Update dictionary with new learnings
3. **Commit KB updates**: Include dictionary updates in session-end commit

The dictionary is a shared resource — keeping it current helps everyone at LGC.
