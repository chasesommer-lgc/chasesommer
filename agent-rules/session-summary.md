---
inclusion: manual
---

# Session Summary Instructions

When the user says "session summary" (or similar), do the following:

## 1. Get Timestamp

Run this command to get the session start time for the filename:
```
python3 -c "import json,os,base64;from datetime import datetime;w='/Users/mguerriero/Documents/GitHub/ds-ilayer-queries';e=base64.urlsafe_b64encode(w.encode()).decode().rstrip('=')+('__');f=os.path.expanduser(f'~/Library/Application Support/Kiro/User/globalStorage/kiro.kiroagent/workspace-sessions/{e}/sessions.json');ss=json.load(open(f));ss.sort(key=lambda s:int(s['dateCreated']),reverse=True);print(datetime.fromtimestamp(int(ss[0]['dateCreated'])/1000).strftime('%Y-%m-%d_%H-%M'))"
```
If that fails, fall back to `date "+%Y-%m-%d_%H-%M"`.

## 2. Write Chat Logs

Write a markdown file in `.kiro/chat-logs/` for EACH workspace that was meaningfully involved (files changed, code discussed, decisions made about that repo).

- ds-ilayer-queries: `/Users/mguerriero/Documents/GitHub/ds-ilayer-queries/.kiro/chat-logs/`
- ds-health-risk-prediction: `/Users/mguerriero/Documents/GitHub/ds-health-risk-prediction/.kiro/chat-logs/`
- kiro-engram: `/Users/mguerriero/Documents/GitHub/kiro-engram/.kiro/chat-logs/`

**File naming**: `YYYY-MM-DD_HH-MM_topic-slug.md`

**Required format** (omit sections that don't apply — never leave empty sections):

```markdown
# Descriptive Title of Session Topic

**Date**: YYYY-MM-DD HH:MM
**Branch**: `feature/DSRBI-XXXX-description` (if applicable)
**Ticket**: DSRBI-XXXX (if applicable)
**PR**: #NN (if applicable)

## Summary

3-5 bullet points: what was accomplished, at a glance.

## What Was Done

Grouped by area (Infrastructure, UI, Data, etc.) with sub-bullets.
Include specific technical details that would help recall context later.

## Key Decisions

- **Decision**: rationale (keep these concise but include the WHY)

## Blockers / Open Questions

Anything unresolved, parked, or needing follow-up.

## Files Changed

- `path/to/file.ext` — what changed
```

**Rules**:
- Topic slug: 3-5 words, lowercase, hyphens (e.g., `deploy-queryaid-ec2`)
- Never include a `## Conversation` section
- Group related changes under sub-headings when multiple areas touched
- Include code blocks for commands/configs worth remembering
- Be specific about versions, URLs, IDs
- A status check or 'git status' alone does not count as meaningful involvement

## 3. Store Memory

If the session involved decisions, code changes, architectural choices, or important context, store a brief summary using `remember_episode`. Skip if trivial.

## 4. Store Learnings

If something failed and a non-obvious fix was found, or a mistake was made that future sessions should know about, store it using `store_learning`.

## 5. Dedup & Maintenance

Before storing any new memory/learning, search for similar existing entries:
- Use `recall_memories` or `recall_learnings` with the core topic as the query
- If an existing entry has score > 0.7 and covers the same fact:
  - **Contradicts** new info → use `forget_memory` on the old one, store the new one
  - **Duplicate** (same info) → skip storing, the old one is sufficient
  - **Complementary** (different facets) → store both, leave the old one
- If no matches > 0.7 → store freely

Also check if any previously stored learnings from this session are now redundant (e.g., intermediate learnings superseded by a final conclusion).
