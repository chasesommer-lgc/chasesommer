---
inclusion: always
---

# Confluence MCP Workaround

**Status:** The Confluence MCP page tools are BROKEN until further notice.

## What's broken

- `confluence_get_page` — fails with "deprecated endpoint removed"
- `confluence_create_page` — fails with "deprecated endpoint removed"  
- `confluence_update_page` — fails with "deprecated endpoint removed"

**Root cause:** Atlassian deprecated their V1 REST API. The `mcp-atlassian` package only uses V2 for OAuth; with API tokens it falls back to V1 which no longer exists.

## What still works

- `confluence_search` — CQL search still works, use it to find existing pages

## Required workflow (until MCP is fixed)

For ANY task requiring Confluence documentation:

1. **Search first**: Use `confluence_search` to check if a page already exists
2. **Save content to file**: Write full page content to `confluence_page_content.md` in the task folder:
   ```
   chasesommer/work/tasks/<TICKET-ID>_<description>/confluence_page_content.md
   ```
3. **Tell the user**: "Content saved to `confluence_page_content.md`. Please create/update the Confluence page manually."
   - If updating existing page, include the page URL from search results
   - If creating new page, specify: Chase's space, suggested title

## Do NOT

- Skip Confluence documentation because the MCP is broken
- Try alternate approaches (the file workaround IS the solution)
- Ask the user to run queries or do extra work — just save the content

## The file IS the deliverable

`confluence_page_content.md` in the task folder is the source of truth. The user copies it to Confluence manually. This is the standard workflow until the MCP is fixed.
