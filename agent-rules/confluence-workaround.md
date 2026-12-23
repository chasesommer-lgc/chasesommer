---
inclusion: always
---

# Confluence Page Creation

**The MCP tools are broken. Use curl with the V2 API instead.**

## Quick Reference

**Chase's Space ID:** `5906333875` (use this, not the space key)

## Create a Page

```bash
curl -s -X POST \
  -u "chase.sommer@fuzehealth.com:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "5906333875",
    "status": "current",
    "title": "TICKET-ID: Page Title",
    "body": {
      "representation": "storage",
      "value": "<h2>Section</h2><p>Content in XHTML</p>"
    }
  }' | python3 -m json.tool
```

Get the API token from `~/.kiro/settings/mcp.json` → `confluence.env.CONF_TOKEN`

## Content Format

Body must be XHTML, not markdown:
- `<h2>Heading</h2>`
- `<p>Paragraph</p>`
- `<strong>bold</strong>`
- `<ul><li>bullet</li></ul>`
- `<a href="url">link text</a>`
- `<table><tbody><tr><th>Header</th></tr><tr><td>Cell</td></tr></tbody></table>`

## After Creating

1. The response includes `_links.webui` — build full URL: `https://letsgetchecked.atlassian.net/wiki` + that path
2. Update the task README with the Confluence link
3. Commit and push

## Full Details

See `library/setup/mcp-setup-guide.md` for complete V2 API reference including updates and deletes.
