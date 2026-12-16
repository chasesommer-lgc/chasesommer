# MCP Server Setup

MCP (Model Context Protocol) servers give Kiro direct access to external systems like databases, Confluence, and Jira. This is what enables Kiro to actually execute queries and create documentation.

---

## Overview

| Server Type | Package | Use Case |
|-------------|---------|----------|
| PostgreSQL/Redshift | `@modelcontextprotocol/server-postgres` | Execute SQL queries |
| Atlassian | `mcp-atlassian` | Confluence pages + Jira tickets |
| GitHub | `@modelcontextprotocol/server-github` | Repo access, PRs, issues |
| Filesystem | `@modelcontextprotocol/server-filesystem` | File access outside workspace |

---

## Configuration Location

MCP servers are configured in JSON files:

| Level | Path | Scope |
|-------|------|-------|
| User (global) | `~/.kiro/settings/mcp.json` | All workspaces |
| Workspace | `<workspace>/.kiro/settings/mcp.json` | Single workspace |

**Recommendation**: Put database and Atlassian servers at user level (you use them everywhere). Put project-specific servers at workspace level.

---

## Database Server (PostgreSQL/Redshift)

### What It Does

- Executes SQL queries directly from Kiro
- Returns results as structured data
- Enables `EXPLAIN` checks and `LIMIT` testing

### Setup

**Prerequisites:**
- Node.js installed (`node --version` to check)
- Database credentials with appropriate permissions

**Configuration:**

```json
{
  "mcpServers": {
    "redshift": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://<USER>:<PASSWORD>@<HOST>:<PORT>/<DATABASE>?sslmode=no-verify"
      ],
      "disabled": false
    }
  }
}
```

**Connection String Format:**
```
postgresql://username:password@hostname:port/database?sslmode=no-verify
```

**Multiple Environments:**

```json
{
  "mcpServers": {
    "redshift-prod": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://user:pass@prod-host:5439/db?sslmode=no-verify"
      ]
    },
    "redshift-stg": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://user:pass@stg-host:5439/db?sslmode=no-verify"
      ]
    }
  }
}
```

### Common Issues

| Issue | Fix |
|-------|-----|
| "Connection refused" | Check hostname, port, and VPN/network access |
| "Authentication failed" | Verify username and password |
| "SSL error" | Add `?sslmode=no-verify` or `?sslmode=require` |
| "npx not found" | Install Node.js |

---

## Atlassian Server (Confluence + Jira)

### What It Does

- Create and update Confluence pages
- Create and update Jira tickets
- Search both systems
- Read page content and ticket details

### Setup

**Prerequisites:**
- Atlassian account
- API token (create at https://id.atlassian.com/manage-profile/security/api-tokens)
- Python `uv` or `uvx` installed

**Configuration:**

```json
{
  "mcpServers": {
    "confluence": {
      "command": "uvx",
      "args": ["mcp-atlassian"],
      "env": {
        "CONFLUENCE_URL": "https://yourcompany.atlassian.net/wiki",
        "CONFLUENCE_USERNAME": "your.email@company.com",
        "CONFLUENCE_API_TOKEN": "your-api-token-here",
        "JIRA_URL": "https://yourcompany.atlassian.net",
        "JIRA_USERNAME": "your.email@company.com",
        "JIRA_API_TOKEN": "your-api-token-here"
      },
      "disabled": false
    }
  }
}
```

**Note:** You can use the same API token for both Confluence and Jira if they're on the same Atlassian site.

### Installing uvx

If you don't have `uvx`:

```bash
# macOS with Homebrew
brew install uv

# Or with pip
pip install uv

# Verify
uvx --version
```

### Common Issues

| Issue | Fix |
|-------|-----|
| "uvx not found" | Install uv: `brew install uv` or `pip install uv` |
| "401 Unauthorized" | Check API token is valid and not expired |
| "Space not found" | Verify space key exists in Confluence |
| "No permission" | Check your account has access to the space/project |

---

## GitHub Server (Optional)

### What It Does

- Access GitHub repos, PRs, issues
- Alternative to `gh` CLI
- Useful if gh CLI not available

### Setup

```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-github"
      ],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_your_token_here"
      }
    }
  }
}
```

**Note:** For most use cases, the `gh` CLI works better than the MCP server. Only add this if you specifically need MCP-based GitHub access.

---

## Verifying Setup

After configuring, verify servers are connected:

1. **Check MCP Server view** in Kiro's sidebar
2. **Ask Kiro to test**: "Can you run a simple query against redshift?"
3. **Check for tools**: The deferred tools list should show `redshift::query` and `confluence::*` tools

### Quick Test Prompts

**Database:**
```
Run this query against redshift: SELECT 1 as test
```

**Confluence:**
```
Search Confluence for pages in my space
```

**Jira:**
```
Get the details of ticket DSRBI-3131
```

---

## Security Notes

1. **Never commit credentials** — Keep mcp.json in `.gitignore` if workspace-level
2. **Use least-privilege accounts** — Read-only DB access for most work
3. **Rotate tokens periodically** — Atlassian tokens can be revoked/regenerated
4. **VPN requirements** — Database servers often require VPN; ensure connected before testing

---

## Full Example Configuration

Here's a complete `~/.kiro/settings/mcp.json`:

```json
{
  "mcpServers": {
    "redshift": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://myuser:mypassword@cluster.region.redshift.amazonaws.com:5439/mydb?sslmode=no-verify"
      ],
      "disabled": false
    },
    "confluence": {
      "command": "uvx",
      "args": ["mcp-atlassian"],
      "env": {
        "CONFLUENCE_URL": "https://mycompany.atlassian.net/wiki",
        "CONFLUENCE_USERNAME": "me@company.com",
        "CONFLUENCE_API_TOKEN": "ATATT3xFfGF0...",
        "JIRA_URL": "https://mycompany.atlassian.net",
        "JIRA_USERNAME": "me@company.com",
        "JIRA_API_TOKEN": "ATATT3xFfGF0..."
      },
      "disabled": false
    }
  }
}
```
