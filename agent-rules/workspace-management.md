---
inclusion: auto
name: Workspace Management
description: Rules for adding repositories to the multi-root VS Code workspace. Use when the user asks to add a repo, clone something into the workspace, or wants code available locally.
---

# Workspace Management

## Adding Repos to the Workspace

When the user asks to "add a repo to the workspace", "have this code in my workspace", or similar:

1. **Clone the repo** to `~/` (the user's home directory, alongside other repos):
   ```bash
   cd /Users/chase.sommer && gh repo clone <org>/<repo>
   ```

2. **Add to the workspace file** at `/Users/chase.sommer/ds-ilayer-queries/data-pipeline.code-workspace`:
   - Add a new entry to the `folders` array
   - Use a descriptive `name` field when helpful (e.g., `"ProgramService (B2B Program)"`)
   - Path should be relative: `"../RepoName"`

3. **Notify the user** to reload VS Code to pick up the change

## Example

Adding ProgramService:
```json
{
  "name": "ProgramService (B2B Program)",
  "path": "../ProgramService"
}
```

## GitHub Search

To find repos before cloning:
```bash
gh search repos "<search term>" --owner letsgetchecked --json name,description,url
```
