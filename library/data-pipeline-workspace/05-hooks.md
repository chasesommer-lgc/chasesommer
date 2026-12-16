# Hooks Setup

Hooks are automation triggers that run when specific events occur in Kiro. They enable patterns like "validate SQL on save" or "classify request complexity before processing."

---

## What Hooks Are

| Aspect | Description |
|--------|-------------|
| **Purpose** | Automate repetitive tasks |
| **Location** | `.kiro/hooks/*.json` |
| **Triggers** | File save, prompt submit, tool use, etc. |
| **Actions** | Run command or inject agent prompt |

---

## Hook File Structure

```json
{
  "version": "v1",
  "hooks": [
    {
      "name": "Human-readable name",
      "trigger": "TriggerEvent",
      "matcher": "optional-regex",
      "description": "What this hook does",
      "action": {
        "type": "agent|command",
        "prompt": "For agent type",
        "command": "For command type"
      }
    }
  ]
}
```

---

## Trigger Events

| Trigger | Fires When | Common Use |
|---------|-----------|------------|
| `UserPromptSubmit` | User sends a message | Classify request, add context |
| `PostFileSave` | File is saved | Lint, validate, format |
| `PostFileCreate` | New file created | Add boilerplate, check naming |
| `PreToolUse` | Before tool runs | Validate parameters, add checks |
| `PostToolUse` | After tool runs | Log actions, trigger follow-ups |
| `SessionStart` | New session begins | Load context, run setup |

---

## Action Types

### Agent Action

Injects a prompt into the conversation:

```json
{
  "action": {
    "type": "agent",
    "prompt": "Before proceeding, check if this matches a known pattern."
  }
}
```

### Command Action

Runs a shell command:

```json
{
  "action": {
    "type": "command",
    "command": "npm run lint"
  }
}
```

**Exit codes for commands:**
- `0` — Success, stdout forwarded
- `2` — Block the action (for PreToolUse, UserPromptSubmit)
- Other — Silent failure

---

## Essential Hooks for Data Work

### 1. Request Complexity Router

Classifies every request before processing:

```json
{
  "version": "v1",
  "hooks": [
    {
      "name": "Query Complexity Router",
      "trigger": "UserPromptSubmit",
      "description": "Classifies query requests by complexity before skill activation",
      "action": {
        "type": "agent",
        "prompt": "Before processing this request, quickly classify its complexity:\n\n**SIMPLE** (use template):\n- Request mentions a pattern that exists in queries/base/ or queries/examples/\n- All type IDs are known standard values\n- Grain is obvious (per order, per registration, etc.)\n\n**MEDIUM** (standard skill):\n- Needs multiple CTEs but patterns are clear\n- Requirements are unambiguous\n- No legacy conversion needed\n\n**COMPLEX** (full design loop):\n- Ambiguous requirements needing clarification\n- Legacy SQL conversion with unknown mappings\n- Multiple business domains\n- New pattern not in existing examples\n\nBased on classification:\n- SIMPLE: Note which existing query to adapt\n- MEDIUM: Proceed with standard skill execution\n- COMPLEX: Start with requirements clarification or exploration before writing\n\nState the classification in one line, then proceed."
      }
    }
  ]
}
```

### 2. SQL Validate on Save

Auto-validates SQL files when saved:

```json
{
  "version": "v1",
  "hooks": [
    {
      "name": "Validate SQL on Save",
      "trigger": "PostFileSave",
      "matcher": "\\.sql$",
      "description": "Automatically validates SQL queries when a .sql file is saved",
      "action": {
        "type": "agent",
        "prompt": "A SQL file was just saved. Run a quick validation pass:\n\n1. **Schema check**: Verify all column names exist\n2. **Type ID check**: Verify all type ID values are valid\n3. **Pattern check**: Look for LIKE (should be ILIKE), missing filters, etc.\n\nIf errors are found with deterministic fixes, apply them automatically.\n\nReport a summary:\n- ✅ No issues found, OR\n- 🔧 Auto-fixed N issues (list them), OR\n- ⚠️ Manual fixes needed (list them)\n\nKeep the report brief — one line per issue."
      }
    }
  ]
}
```

### 3. Session Start Context

Loads context at the start of each session:

```json
{
  "version": "v1",
  "hooks": [
    {
      "name": "Load Session Context",
      "trigger": "SessionStart",
      "description": "Loads recent work context at session start",
      "action": {
        "type": "agent",
        "prompt": "Session starting. Quickly check:\n1. Any uncommitted changes in the workspace?\n2. What was the last ticket worked on?\n\nBriefly note any context that might be relevant, then wait for user input."
      }
    }
  ]
}
```

### 4. Pre-Commit Check

Validates before committing (with matcher):

```json
{
  "version": "v1",
  "hooks": [
    {
      "name": "Pre-Commit SQL Check",
      "trigger": "PreToolUse",
      "matcher": "execute_bash",
      "description": "Validates SQL files before git commit",
      "action": {
        "type": "agent",
        "prompt": "If this is a git commit command, first verify:\n1. All SQL files in the commit pass validation\n2. Files have proper headers with ticket IDs\n3. No hardcoded credentials or test data\n\nIf issues found, report them. Otherwise proceed."
      }
    }
  ]
}
```

---

## Matcher Patterns

The `matcher` field uses regex to filter which events trigger the hook:

| Trigger | Matcher Tests Against | Example |
|---------|----------------------|---------|
| `PostFileSave` | File path | `"\\.sql$"` matches SQL files |
| `PostFileCreate` | File path | `"queries/"` matches files in queries/ |
| `PreToolUse` | Tool name | `"execute_bash"` matches bash tool |
| `PostToolUse` | Tool name | `"fs_write"` matches file writes |

**Regex Examples:**
- `"\\.sql$"` — Files ending in .sql
- `"queries/.*\\.sql$"` — SQL files in queries folder
- `"execute_bash|fs_write"` — Multiple tools

---

## Creating Hooks

**Option 1: Use Kiro's createHook tool**

Ask Kiro:
```
Create a hook that validates SQL files when I save them
```

**Option 2: Create manually**

1. Create file: `.kiro/hooks/my-hook.json`
2. Add JSON structure
3. Restart Kiro or reload hooks

**Option 3: Use Hook UI**

Command palette → "Open Kiro Hook UI"

---

## Debugging Hooks

**Check if hook fired:**
```
Did the SQL validation hook run on that save?
```

**List active hooks:**
```
What hooks are currently configured?
```

**Test a hook manually:**
```
Run the complexity router on this prompt: "Write a query for orders by month"
```

---

## Common Patterns

### Classification → Skill Selection

```
UserPromptSubmit hook classifies request
    ↓
Classification determines which skill to activate
    ↓
Skill runs with appropriate approach
```

### Save → Validate → Fix

```
PostFileSave hook triggers
    ↓
Validation runs
    ↓
Auto-fixes applied if deterministic
    ↓
Report shown to user
```

### Pre-Action Gate

```
PreToolUse hook evaluates
    ↓
If checks pass: proceed
If checks fail: block + report
```

---

## Tips

1. **Keep prompts concise** — Long prompts slow down every interaction
2. **Use matchers** — Don't trigger on every file, only relevant ones
3. **Agent > Command** — Agent actions are more flexible for analysis
4. **Test incrementally** — Add one hook at a time, verify it works
5. **Document purpose** — Use the description field

---

## Limitations

- Hooks can't access previous conversation context (they inject fresh)
- Command hooks have timeouts (default 60s)
- Too many hooks slow down interactions
- Matcher regex must be properly escaped in JSON
