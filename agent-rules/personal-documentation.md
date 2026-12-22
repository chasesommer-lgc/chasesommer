---
inclusion: auto
name: "Personal Documentation"
description: "Create or update personal Confluence documentation when investigations reveal undocumented knowledge about systems, processes, or data flows."
---

# Personal Documentation Rules

When working on investigations or discoveries that reveal important knowledge, document it publicly.

## Confluence Page Visibility

**All Chase's Confluence pages must be public** (viewable within LGC organization).

When creating or editing pages:
1. Check page restrictions aren't set to private
2. Use Chase's personal space: `~712020eda9ad08503f424ca6a65d0a2d56bb32`
3. Link to relevant Jira tickets, SQL files, and GitHub repos

## When to Create Documentation

Create a Confluence page when:
- An investigation reveals system behavior that wasn't documented
- A data flow or business logic is confusing and you figured it out
- A pattern will be useful to others (or future you)
- Stakeholder questions reveal knowledge gaps

## Documentation Structure

Standard investigation page:
```
# <TICKET-ID>: <Title>

## Quick Links
- Jira: <link>
- GitHub: <link>
- Related Pages: <links>

## Summary
<2-3 sentences explaining the finding>

## Key Insight
<The main takeaway in plain English>

## Technical Details
<SQL, data flows, screenshots as needed>

## Sources
<Where this knowledge came from>
```

## Cross-Reference Requirements

Every Confluence page should link to:
- The Jira ticket that prompted it
- Any SQL files in the ds-ilayer-queries repo
- Related Confluence pages
- The chasesommer repo ticket folder

And the chasesommer repo should link back:
- `work/confluence/README.md` - Add page to index
- `work/tickets/<ID>/README.md` - Link in ticket folder
- `library/business-logic/` - Extract reusable knowledge

## Purpose

Chase is building a public personal presence within LGC:
- Demonstrating expertise and contribution
- Making knowledge discoverable by colleagues
- Creating a "portfolio" of investigations and solutions

Good documentation = visible impact = job security.
