# MCP Setup Guide for Kiro

This guide documents how to set up MCP (Model Context Protocol) servers for Kiro, based on hard-won lessons from December 2026.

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

Since MCP doesn't work for Confluence writes, use direct API calls:

### Get Space ID (Required for Creating Pages)

```bash
curl -s -u "EMAIL:API_TOKEN" \
  "https://SITE.atlassian.net/wiki/api/v2/spaces?keys=SPACE_KEY"
```

The response includes `"id": "NUMERIC_ID"` — use this for page creation.

**Personal space keys** look like `~712020eda9ad08503f424ca6a65d0a2d56bb32`

### Create Page

```bash
curl -s -X POST \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://SITE.atlassian.net/wiki/api/v2/pages" \
  -d '{
    "spaceId": "NUMERIC_SPACE_ID",
    "status": "current",
    "title": "Page Title",
    "body": {
      "representation": "storage",
      "value": "<p>XHTML content</p>"
    }
  }'
```

### Update Page

```bash
curl -s -X PUT \
  -u "EMAIL:API_TOKEN" \
  -H "Content-Type: application/json" \
  "https://SITE.atlassian.net/wiki/api/v2/pages/PAGE_ID" \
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

### Delete Page

```bash
curl -s -X DELETE \
  -u "EMAIL:API_TOKEN" \
  "https://SITE.atlassian.net/wiki/api/v2/pages/PAGE_ID"
```

### V2 API Key Differences

| Aspect | V1 (deprecated) | V2 (current) |
|--------|-----------------|--------------|
| Endpoint | `/wiki/rest/api/content` | `/wiki/api/v2/pages` |
| Space identifier | `spaceKey` (string) | `spaceId` (numeric) |
| Body format | `body.storage.value` | `body.representation` + `body.value` |
| Auth | Same | Same (Basic with API token) |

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
