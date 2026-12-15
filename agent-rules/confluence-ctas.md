# Confluence CTA Standards

Every Confluence page in Chase's space must include CTAs (calls-to-action) to make it easy for readers to reach out.

## Space

Chase's space key: `~712020eda9ad08503f424ca6a65d0a2d56bb32`

## Required CTAs

Every page needs:
1. **Top CTA** - Info box right after the title
2. **Bottom CTA** - Panel at the very end of the page
3. **Inline CTAs** - Near sections where readers might have corrections or questions

## CTA Links

Use these exact links:

| Channel | Link | Notes |
|---------|------|-------|
| Slack DM | `https://letsgetchecked.slack.com/team/U0B0PE71UJ2` | Member ID U0B0PE71UJ2. Do NOT use `app.slack.com/client` URLs |
| Email | `https://mail.google.com/mail/?view=cm&to=chase.sommer@fuzehealth.com` | Gmail compose with prefilled address |
| Jira Board | `https://letsgetchecked.atlassian.net/jira/software/c/projects/DSRBI/boards/90` | Do NOT use `CreateIssueDetails!init.jspa?pid=...` URLs (they don't work) |

**Note**: The board is currently DSRBI. This will change to CIA later (board 127, issue type "Adhoc Analysis"). Update all pages when that switch happens.

## Storage Format Blocks

### Top Block (after title)

```xml
<ac:structured-macro ac:name="info" ac:schema-version="1">
  <ac:rich-text-body>
    <p><strong>Questions about this page?</strong> 
    <a href="https://letsgetchecked.slack.com/team/U0B0PE71UJ2">DM Chase on Slack</a> · 
    <a href="https://letsgetchecked.atlassian.net/jira/software/c/projects/DSRBI/boards/90">Create a ticket</a></p>
  </ac:rich-text-body>
</ac:structured-macro>
```

### Bottom Block (end of page)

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

## Update Procedure

When adding CTAs to a page:

1. Get the page with `convert_to_markdown: false` to preserve storage format
2. Prepend the top block right after the title
3. Append the bottom block at the very end
4. Update with `content_format: storage`
5. Confirm the version number incremented
6. Check idempotently - never duplicate the CTA blocks if they already exist

## Tone

Keep the wording simple and direct:
- Use plain language
- Don't over-explain
- Don't be cute or clever
