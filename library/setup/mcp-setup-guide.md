# MCP Setup Guide for Kiro

This guide documents how to set up MCP (Model Context Protocol) servers for Kiro, based on hard-won lessons from December 2026.

## 🚨 TL;DR for Agents Creating Confluence Pages

**MCP Confluence tools are BROKEN.** Use curl instead:

```bash
# Get credentials from ~/.kiro/settings/mcp.json first, then:
curl -s -X POST \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "5906333875",
    "status": "current",
    "title": "Page Title",
    "body": {
      "representation": "storage",
      "value": "<h2>Content</h2><p>In XHTML format</p>"
    }
  }' | python3 -m json.tool
```

**Key values for Chase's space:**
- Space ID: `5906333875` (REQUIRED - this is numeric, not the space key)
- Site: `letsgetchecked.atlassian.net`
- Content must be XHTML, not markdown

See "Confluence V2 API Reference" section below for full details.

---

## Overview

MCP servers connect Kiro to external services like databases, Jira, and Confluence. Configuration lives in `~/.kiro/settings/mcp.json`.

## Quick Start

1. Create/edit `~/.kiro/settings/mcp.json`
2. Paste the configuration (see templates below)
3. Replace placeholder values with your credentials
4. Restart Kiro (MCP servers connect on startup)

## Configuration File Location

```
~/.kiro/settings/mcp.json
```

This is a **user-level** config that applies across all workspaces.

## Working Configuration Template

```json
{
  "mcpServers": {
    "confluence": {
      "command": "npx",
      "args": ["-y", "confluence-mcp-server"],
      "env": {
        "CONF_MODE": "cloud",
        "CONF_BASE_URL": "https://YOUR-SITE.atlassian.net",
        "CONF_USERNAME": "your.email@domain.com",
        "CONF_TOKEN": "YOUR_API_TOKEN",
        "CONF_DEFAULT_SPACE": "YOUR_SPACE_KEY"
      },
      "disabled": false
    },
    "jira": {
      "command": "/opt/homebrew/bin/uvx",
      "args": ["mcp-atlassian"],
      "env": {
        "JIRA_URL": "https://YOUR-SITE.atlassian.net",
        "JIRA_USERNAME": "your.email@domain.com",
        "JIRA_API_TOKEN": "YOUR_API_TOKEN"
      },
      "disabled": false
    },
    "redshift": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://USERNAME:PASSWORD@HOST:PORT/DATABASE?sslmode=no-verify"
      ],
      "disabled": false
    }
  }
}
```

## Service-Specific Setup

### Atlassian API Token

**Used for both Jira and Confluence.**

1. Go to https://id.atlassian.com/manage-profile/security/api-tokens
2. Click "Create API token"
3. Give it a label (e.g., "Kiro MCP")
4. Copy the token immediately (you won't see it again)
5. Use the same token for both Jira and Confluence

### Jira MCP

**Package:** `mcp-atlassian` (via uvx)

**Status:** ✅ Working (December 2026)

**Environment variables:**
| Variable | Description | Example |
|----------|-------------|---------|
| `JIRA_URL` | Your Atlassian site URL | `https://company.atlassian.net` |
| `JIRA_USERNAME` | Your Atlassian email | `you@company.com` |
| `JIRA_API_TOKEN` | API token from step above | `ATATT3x...` |

**Available tools:** `jira_get_issue`, `jira_add_comment`, `jira_search`, `jira_create_issue`, `jira_update_issue`, etc.

**Command path note:** The example uses `/opt/homebrew/bin/uvx` (macOS with Homebrew). On other systems:
- Linux: Usually `/usr/local/bin/uvx` or just `uvx`
- Find yours with: `which uvx`

### Confluence MCP

**⚠️ IMPORTANT: All community Confluence MCP packages have broken write operations as of December 2026.**

**Root cause:** Atlassian removed V1 REST API (`/rest/api/content`) on December 2, 2024. All community packages still use V1 for page CRUD, returning HTTP 410 errors.

**Packages tested (all broken for writes):**
- `mcp-atlassian` - V1 API for token auth
- `atlassian-confluence-mcp-server` - Claims V2 but uses V1
- `confluence-mcp-server` - V1 API

**What works:**
- Search/read operations (sometimes)
- CQL queries

**What doesn't work:**
- Creating pages
- Updating pages
- Deleting pages

**Workaround: Direct V2 API calls**

See "Confluence V2 API Reference" section below.

### Redshift/PostgreSQL MCP

**Package:** `@modelcontextprotocol/server-postgres`

**Status:** ✅ Working

**Connection string format:**
```
postgresql://USERNAME:PASSWORD@HOST:PORT/DATABASE?sslmode=no-verify
```

**Special characters in password:** URL-encode them:
- `!` → `%21`
- `@` → `%40`
- `#` → `%23`
- `$` → `%24`

**Available tools:** `query` (runs SQL queries)

**Multiple databases:** Add multiple entries with different names:
```json
{
  "redshift": { ... prod connection ... },
  "redshift-stg": { ... staging connection ... }
}
```

## Confluence V2 API Reference

Since MCP doesn't work for Confluence writes, use direct API calls via curl.

### ⚠️ FOR AGENTS: Step-by-Step Instructions

**DO NOT use Confluence MCP tools for page creation.** They will fail with HTTP 410.

**Instead, use `execute_bash` with curl commands.**

---

### Step 1: Get Credentials from MCP Config

Read the user's MCP config to get credentials:

```bash
cat ~/.kiro/settings/mcp.json
```

Extract these values:
- `CONF_USERNAME` or `CONFLUENCE_USERNAME` → use as EMAIL
- `CONF_TOKEN` or `PAT` or `CONFLUENCE_API_TOKEN` → use as API_TOKEN
- Site is `letsgetchecked.atlassian.net` for LGC

---

### Step 2: Get Space ID (REQUIRED - You Cannot Skip This)

The V2 API requires a **numeric space ID**, not the space key string.

**Chase's personal space:**
- Space Key: `~712020eda9ad08503f424ca6a65d0a2d56bb32`
- Space ID: `5906333875` (use this in API calls)

If you need a different space, query it:

```bash
curl -s -u "EMAIL:API_TOKEN" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/spaces?keys=SPACE_KEY" \
  | python3 -m json.tool
```

Look for `"id": "NUMERIC_VALUE"` in the response.

---

### Step 3: Create Page

**Complete working example for Chase's space:**

```bash
curl -s -X POST \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "5906333875",
    "status": "current",
    "title": "YOUR PAGE TITLE HERE",
    "body": {
      "representation": "storage",
      "value": "<h2>Section</h2><p>Content in XHTML format</p>"
    }
  }'
```

**Critical notes:**
1. `spaceId` must be the NUMERIC ID (`5906333875`), NOT the space key
2. `body.value` must be valid XHTML (not markdown)
3. Escape single quotes in content with `'\''` (shell escape)
4. The response includes the new page URL in `_links.webui`

---

### Step 4: Handle the Response

A successful create returns JSON with:
```json
{
  "id": "NEW_PAGE_ID",
  "title": "Your Title",
  "_links": {
    "webui": "/spaces/SPACE/pages/ID/Title+Here",
    "base": "https://letsgetchecked.atlassian.net/wiki"
  }
}
```

Build the full URL: `https://letsgetchecked.atlassian.net/wiki` + `_links.webui`

---

### Complete Agent Workflow Example

Here's what an agent should do to create a Confluence page:

```bash
# 1. Read credentials (agent already has these from MCP config)
EMAIL="user@company.com"
TOKEN="ATATT3x..."

# 2. Create the page (using Chase's space ID)
curl -s -X POST \
  -u "$EMAIL:$TOKEN" \
  -H "Content-Type: application/json" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "5906333875",
    "status": "current", 
    "title": "TICKET-123: Investigation Results",
    "body": {
      "representation": "storage",
      "value": "<h2>Summary</h2><p>Investigation complete.</p><h2>Findings</h2><ul><li>Finding 1</li><li>Finding 2</li></ul>"
    }
  }' | python3 -m json.tool
```

---

### Converting Markdown to XHTML Storage Format

Confluence requires XHTML, not markdown. Common conversions:

| Markdown | XHTML Storage Format |
|----------|---------------------|
| `# Heading 1` | `<h1>Heading 1</h1>` |
| `## Heading 2` | `<h2>Heading 2</h2>` |
| `**bold**` | `<strong>bold</strong>` |
| `*italic*` | `<em>italic</em>` |
| `[text](url)` | `<a href="url">text</a>` |
| `- item` | `<ul><li>item</li></ul>` |
| `1. item` | `<ol><li>item</li></ol>` |
| `` `code` `` | `<code>code</code>` |
| `\n\n` (paragraph) | `</p><p>` |

**Tables:**
```html
<table>
  <tbody>
    <tr><th>Header 1</th><th>Header 2</th></tr>
    <tr><td>Cell 1</td><td>Cell 2</td></tr>
  </tbody>
</table>
```

---

### Update Page

```bash
curl -s -X PUT \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages/PAGE_ID" \
  -d '{
    "id": "PAGE_ID",
    "status": "current",
    "title": "Page Title",
    "body": {
      "representation": "storage",
      "value": "<p>Updated content</p>"
    },
    "version": {
      "number": CURRENT_VERSION_PLUS_ONE
    }
  }'
```

**Note:** You must increment the version number. Get current version first by reading the page.

---

### Delete Page

```bash
curl -s -X DELETE \
  -u "EMAIL:API_TOKEN" \
  "https://letsgetchecked.atlassian.net/wiki/api/v2/pages/PAGE_ID"
```

---

### V2 API Key Differences from V1

| Aspect | V1 (deprecated, broken) | V2 (current, working) |
|--------|-------------------------|----------------------|
| Endpoint | `/wiki/rest/api/content` | `/wiki/api/v2/pages` |
| Space identifier | `spaceKey` (string like `~712...`) | `spaceId` (numeric like `5906333875`) |
| Body format | `body.storage.value` | `body.representation` + `body.value` |
| Auth | Basic | Basic (same) |

---

### LGC-Specific Reference Values

| Item | Value |
|------|-------|
| Atlassian Site | `letsgetchecked.atlassian.net` |
| Chase's Space Key | `~712020eda9ad08503f424ca6a65d0a2d56bb32` |
| Chase's Space ID (use this!) | `5906333875` |
| API endpoint | `https://letsgetchecked.atlassian.net/wiki/api/v2/pages` |

## Troubleshooting

### Tools Not Loading

**Symptoms:** `tool_load` returns "not_found" for expected tools

**Solutions:**
1. Restart Kiro (MCP reconnects on startup)
2. Check MCP server status in Kiro sidebar
3. Look for red indicators on server entries
4. Check `~/.kiro/settings/mcp.json` for syntax errors

### Package Not Found (npm error)

**Symptoms:** `npm error 404 Not Found`

**Solutions:**
1. Verify package name: `npm show PACKAGE_NAME`
2. Check if package was renamed or unpublished
3. Many GitHub repos don't publish to npm — check README for install method

### HTTP 410 Gone Error

**Symptoms:** `GoneException: This deprecated endpoint has been removed`

**Cause:** Package uses deprecated Atlassian V1 API

**Solutions:**
1. Check for package updates: `npm show PACKAGE_NAME version`
2. Use direct API calls (see Confluence V2 API section)
3. File issue on package's GitHub repo

### Connection Refused / Timeout

**Symptoms:** MCP can't connect to database/service

**Solutions:**
1. Verify credentials are correct
2. Check if VPN is required
3. Test connection manually: `psql CONNECTION_STRING`
4. Check firewall rules

### uvx Command Not Found

**Symptoms:** `command not found: uvx`

**Solutions:**
1. Install uv: `pip install uv` or `brew install uv`
2. Find path: `which uvx`
3. Use full path in config: `/opt/homebrew/bin/uvx`

## Package Comparison

| Package | Service | Write Support | Notes |
|---------|---------|---------------|-------|
| `mcp-atlassian` | Jira | ✅ | Recommended for Jira |
| `mcp-atlassian` | Confluence | ❌ | V1 API, broken |
| `confluence-mcp-server` | Confluence | ❌ | V1 API, broken |
| `atlassian-confluence-mcp-server` | Confluence | ❌ | Claims V2, actually V1 |
| `@modelcontextprotocol/server-postgres` | PostgreSQL/Redshift | ✅ | Works well |

## Best Practices

1. **Always keep backups:** When creating Confluence pages, save content to a local file first
2. **Test after setup:** Run a simple query/search to verify connection
3. **Restart Kiro after config changes:** MCP servers only connect on startup
4. **Don't commit credentials:** Keep `mcp.json` out of repos (it's in `~/.kiro/`, not workspace)
5. **Use environment variables for sensitive data** when possible

## Version Information

- Guide last updated: December 2026
- Kiro version tested: 1.4.13
- Known working packages:
  - `mcp-atlassian` (Jira only)
  - `@modelcontextprotocol/server-postgres`
  - `confluence-mcp-server` (read only)

## Related Resources

- [Atlassian API Token Management](https://id.atlassian.com/manage-profile/security/api-tokens)
- [Confluence REST API V2 Docs](https://developer.atlassian.com/cloud/confluence/rest/v2/intro/)
- [Jira REST API Docs](https://developer.atlassian.com/cloud/jira/platform/rest/v3/intro/)
- [MCP Protocol Specification](https://modelcontextprotocol.io/)
