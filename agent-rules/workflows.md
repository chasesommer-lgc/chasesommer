# Common Workflows

Standard procedures for recurring tasks.

## New Ad-Hoc Data Request

1. Create Jira ticket (or receive one)
2. Create SQL file in `ds-ilayer-queries/dbeaver/`
3. Write and test query
4. Export results to `~/Downloads/`
5. Share with stakeholder
6. Ask user if they want Jira updated

## iLayer Query Development

1. Activate `write-ilayer-query-from-requirements` skill
2. Clarify requirements if ambiguous
3. Write query following style guide
4. Validate with `validate-ilayer-query` skill
5. Test in Redshift
6. Document findings

## Investigation

1. Understand the question
2. Explore relevant data
3. Document findings in Confluence
4. Link SQL files to Confluence page
5. Update Jira with summary

## Looker Dashboard Changes

1. Identify which repo:
   - Internal: `ds-util-looker`
   - External/Client Portal: `ds-util-looker-external`
2. Create branch locally
3. Make LookML changes
4. Push to GitHub
5. Wait 30s, refresh Looker IDE
6. Test in Looker
7. Create PR when ready

## Legacy to iLayer Conversion

1. Activate `convert-legacy-query-to-ilayer` skill
2. Analyze source query
3. Map fields to iLayer equivalents
4. Build CTE chain
5. Validate results match (or document differences)
