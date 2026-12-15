# Business Logic Library

High-level domain knowledge captured from investigations and sessions.

## 📚 Purpose

This library documents:
- Business concepts and how they map to data
- Learnings from real investigations
- Patterns that work (and don't)
- Links to deeper documentation

## 🗂️ Topics

### Orders & Fulfillment
- [USPS Billing](./orders/usps-billing.md) - How USPS billing works vs Core dispatch timing
- [Kit Return Rate](./orders/kit-return-rate.md) - Engagement strategy impact on return rates

### Results & Diagnostics
- [Duplicates](./results/duplicates.md) - Why biomarkers have duplicate rows (reference range issue)
- [Table Replacement](./results/table-replacement.md) - DAL to iLayer migration analysis

### Programs & B2B
- [Data Lineage](./programs/data-lineage.md) - How program data flows through Core and B2B Program Service
- [Geo Targeting](./programs/geo-targeting.md) - US vs EU program classification

### Customers
- [Customer Identity](./customers/identity.md) - Participant vs Member vs Account
- [Registration Flow](./customers/registration.md) - How customers onboard

---

## 📝 How to Add New Learnings

When an investigation reveals something worth documenting:

1. Create a markdown file in the appropriate topic folder
2. Include:
   - **Question**: What business question does this answer?
   - **Key Insight**: The answer in plain English
   - **Data Evidence**: SQL or query that proves it
   - **Sources**: Links to Jira tickets, Confluence pages, SQL files, and ticket folders
3. Update this README with a link

### Template

```markdown
# [Topic Title]

## Question
What business question does this answer?

## Key Insight
The answer in plain English.

## Data Evidence
```sql
-- Query that demonstrates this
select ...
```

## Sources

### Jira Tickets
- [TICKET-ID](https://letsgetchecked.atlassian.net/browse/TICKET-ID) - Description

### Confluence
- [Page Title](url)

### SQL Files
- `/path/to/file.sql` - Description

### Ticket Folders
- [TICKET-ID](../../work/tickets/TICKET-ID/)

## Related
- [Other relevant doc](link)
```

---

## 🔗 External Resources

- [iLayer Knowledge Base](../../ds-ilayer-queries/knowledge-base/) - Technical iLayer docs
- [Confluence Space](https://letsgetchecked.atlassian.net/wiki/spaces/~712020eda9ad08503f424ca6a65d0a2d56bb32) - Chase's Confluence pages
- [Confluence Page Index](../../work/confluence/README.md) - Full list of authored pages

---

*This library grows from real work. Each entry comes from an actual investigation or question.*
