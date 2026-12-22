---
inclusion: auto
name: "GitHub Access"
description: "Rules for accessing GitHub repos, PRs, issues, and code using the gh CLI."
---

# GitHub Access

## Use `gh` CLI, Not `web_fetch`

**Always use the `gh` CLI** to access GitHub resources. Do NOT use `web_fetch` on GitHub URLs — it fails on private repos because it can't authenticate.

The `gh` CLI is authenticated and has access to all LetsGetChecked repos.

## Common Commands

### Pull Requests

```bash
# View PR details (merge date, author, status)
gh pr view <PR_NUMBER> --repo LetsGetChecked/<REPO> --json mergedAt,mergedBy,title,url,state

# List PRs
gh pr list --repo LetsGetChecked/<REPO> --state all --limit 10

# View PR diff
gh pr diff <PR_NUMBER> --repo LetsGetChecked/<REPO>

# View PR comments/reviews
gh pr view <PR_NUMBER> --repo LetsGetChecked/<REPO> --json reviews,comments
```

### Issues

```bash
# View issue details
gh issue view <ISSUE_NUMBER> --repo LetsGetChecked/<REPO>

# List issues
gh issue list --repo LetsGetChecked/<REPO> --state all --limit 10
```

### Code & Files

```bash
# View file contents
gh api repos/LetsGetChecked/<REPO>/contents/<PATH> --jq '.content' | base64 -d

# Search code
gh search code "search term" --repo LetsGetChecked/<REPO>

# Clone a repo (if needed locally)
gh repo clone LetsGetChecked/<REPO>
```

### Releases & Tags

```bash
# List releases
gh release list --repo LetsGetChecked/<REPO>

# View specific release
gh release view <TAG> --repo LetsGetChecked/<REPO>
```

## JSON Output

Add `--json <fields>` to get structured output. Common fields:
- PRs: `mergedAt`, `mergedBy`, `title`, `url`, `state`, `author`, `createdAt`, `body`
- Issues: `title`, `body`, `state`, `createdAt`, `author`, `labels`

## Example: Investigating a PR

```bash
# Get PR merge date and author
gh pr view 433 --repo LetsGetChecked/DiagnosticResultService --json mergedAt,mergedBy,title,url

# Output:
# {
#   "mergedAt": "2026-02-03T11:56:43Z",
#   "mergedBy": { "login": "irakar" },
#   "title": "[ARCHI-18] - add reference range to notes",
#   "url": "https://github.com/LetsGetChecked/DiagnosticResultService/pull/433"
# }
```

## Why Not web_fetch?

`web_fetch` uses HTTP without authentication. GitHub private repos return 404 for unauthenticated requests. The `gh` CLI uses your stored GitHub credentials and has full access.
