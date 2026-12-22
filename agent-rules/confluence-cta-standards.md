---
inclusion: auto
name: "Confluence CTA Standards"
description: "Standards for CTAs (calls-to-action) on Chase's Confluence pages. Apply when creating or updating any Confluence documentation."
---

# Confluence CTA Standards

Every Confluence page in Chase's space must have clear CTAs to drive engagement and make it easy for readers to reach out.

## Required CTA Placements

### 1. Top of Page (Hero CTA)
Every page needs a prominent CTA block at the very top:

```xml
<ac:structured-macro ac:name="info" ac:schema-version="1">
  <ac:rich-text-body>
    <p><strong>Questions about this page?</strong> 
    <a href="https://letsgetchecked.slack.com/team/U0B0PE71UJ2">DM Chase on Slack</a> · 
    <a href="https://letsgetchecked.atlassian.net/jira/software/c/projects/DSRBI/boards/90">Create a ticket</a></p>
  </ac:rich-text-body>
</ac:structured-macro>
```

### 2. Bottom of Page (Closing CTA)
Every page needs a closing CTA section:

```xml
<hr/>
<ac:structured-macro ac:name="panel" ac:schema-version="1">
  <ac:parameter ac:name="bgColor">#f4f5f7</ac:parameter>
  <ac:parameter ac:name="borderStyle">none</ac:parameter>
  <ac:rich-text-body>
    <p style="text-align: center;"><strong>Found this useful? Have corrections?</strong></p>
    <p style="text-align: center;">
      <a href="https://letsgetchecked.slack.com/team/U0B0PE71UJ2">💬 DM Chase on Slack</a> · 
      <a href="https://mail.google.com/mail/?view=cm&amp;to=chase.sommer@fuzehealth.com">✉️ Email</a> · 
      <a href="https://letsgetchecked.atlassian.net/jira/software/c/projects/DSRBI/boards/90">📝 Create a ticket</a>
    </p>
  </ac:rich-text-body>
</ac:structured-macro>
```

### 3. In-Document CTAs (Contextual)
For longer documents, add contextual CTAs after major sections:
- "Think this is wrong? [Suggest an edit](#)"
- "Need help implementing this? [DM Chase](#)"

## Standard Links

Always use these exact URLs:

| CTA | URL |
|-----|-----|
| Slack DM | `https://letsgetchecked.slack.com/team/U0B0PE71UJ2` |
| Jira Board | `https://letsgetchecked.atlassian.net/jira/software/c/projects/DSRBI/boards/90` |
| Gmail Compose | `https://mail.google.com/mail/?view=cm&to=chase.sommer@fuzehealth.com` |
| Personal Repo | `https://github.com/chasesommer-lgc/chasesommer` |

## Page Types and CTA Intensity

| Page Type | Top CTA | Bottom CTA | In-Doc CTAs |
|-----------|---------|------------|-------------|
| Personal/Landing | Full hero with buttons | Full 3-column | Throughout |
| Investigation | Info box | Panel | After findings |
| Reference/Guide | Info box | Panel | After each section |
| Dictionary/Glossary | Info box with "suggest edit" | Panel | After each category |

## Why CTAs Matter

1. **Visibility**: Makes Chase discoverable and approachable
2. **Feedback Loop**: Encourages corrections and improvements
3. **Engagement**: Tracks who's using the documentation
4. **Job Security**: Demonstrates value and expertise

## Anti-Patterns

❌ Don't use `slack://` protocol (Confluence strips it)
❌ Don't use `CreateIssueDetails` URLs (broken in Cloud)
❌ Don't use project IDs, use project keys
❌ Don't link to ds-ilayer-queries as "my repo" (that's the team repo; chasesommer is personal)
