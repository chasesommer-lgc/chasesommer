# Direct Source Access Request

## Context

For 7 months (DSRBI-3053 → DE-8392 → DE-9245), we've been trying to get accurate program configuration data for stakeholder reporting. The iLayer pipeline has been consistently wrong, and we need direct source access to:
1. Get accurate data now
2. Validate what iLayer *should* contain

## Fields and Their True Sources

| Field | Source System | Storage | Redshift Access |
|-------|---------------|---------|-----------------|
| Requires Opt-In | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_payer_program.requires_opt_in` |
| Program Name | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_payer_program.name` |
| Program ID | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_payer_program.program_id` |
| Program External ID | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_payer_program.program_external_id` |
| Program Descriptor | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_program_descriptors.descriptor_text` |
| Dispatch Code (lookup) | Core DB | SQL Server | ✅ `sqlrds_us.core_dbo_dispatch_code.code` |
| **Target Audience** | B2B Program Service | DynamoDB | ❌ iLayer only |
| **Announcement Window** | B2B Program Service | DynamoDB | ❌ iLayer only |
| **Health Plan Residual Expiry** | B2B Program Service | DynamoDB | ❌ iLayer only |
| **Outbound Client Logo Path** | B2B Program Service | DynamoDB | ❌ iLayer only |
| **PCP Strategy V2 (eFax)** | Result Letter Notification | MongoDB | ❌ iLayer only |
| **Patient Strategy V2 (eFax)** | Result Letter Notification | MongoDB | ❌ iLayer only |

## What I Need

### 1. DynamoDB Access (B2B Program Service)

**Table:** `programs_program`  
**Regions:** `us-east-1` and `eu-west-1`  
**Access type:** Read-only (Scan/Query)

**Fields needed:**
```
program_id (partition key)
shipping_configuration.announcement_window
shipping_configuration.outbound_client_logo_path
details.health_plan_residual_expiry_date
details.target_audience
```

**IAM permissions required:**
```json
{
  "Effect": "Allow",
  "Action": [
    "dynamodb:Scan",
    "dynamodb:Query",
    "dynamodb:GetItem"
  ],
  "Resource": [
    "arn:aws:dynamodb:us-east-1:*:table/programs_program",
    "arn:aws:dynamodb:eu-west-1:*:table/programs_program"
  ]
}
```

**Example CLI query:**
```bash
aws dynamodb scan \
    --table-name programs_program \
    --projection-expression "program_id, shipping_configuration.announcement_window, shipping_configuration.outbound_client_logo_path, details.health_plan_residual_expiry_date" \
    --region us-east-1 \
    --output json
```

---

### 2. MongoDB Access (Result Letter Notification Service)

**Collection:** `domain_configuration`  
**Database:** Result Letter Notification Service (need exact DB name)

**Fields needed:**
```
program_id (or program_external_id - need to confirm join key)
pcp_strategy_id
patient_strategy_id  (if exists - need to confirm field name)
```

**Example query:**
```javascript
db.domain_configuration.find(
  {},
  { program_id: 1, pcp_strategy_id: 1 }
)
```

---

### 3. Alternative: ProgramService API Access

If direct DB access isn't possible, the ProgramService has a REST API.

**Endpoint:** `GET /api/v1/programs`  
**Pagination:** `?limit=100&paginationToken=<token>`

**Returns all program data including:**
- shipping_configuration (announcement_window, outbound_client_logo_path)
- details (health_plan_residual_expiry_date, target_audience)

**What I'd need:**
- Base URL for production ProgramService
- Auth token or service account credentials
- Network access (VPN/allowlist if internal)

---

## Why This Matters

The current iLayer pipeline has these known issues:
- Dispatch code returns numeric ID instead of alphanumeric code
- PCP/Patient strategies show NULL for 95% of programs (unclear if data gap or query bug)
- Multiple query iterations have found bugs (duplicates, missing joins, wrong IDs)

With direct source access, I can:
1. Export source data and compare to iLayer to find exactly where the pipeline breaks
2. Provide accurate data to stakeholders immediately while DE fixes the pipeline
3. Create validation queries that can be automated going forward

---

## Related Tickets

- [DSRBI-3053](https://letsgetchecked.atlassian.net/browse/DSRBI-3053) - Original stakeholder request (May 2026)
- [DE-8392](https://letsgetchecked.atlassian.net/browse/DE-8392) - Initial DE request for iLayer data
- [DE-8469](https://letsgetchecked.atlassian.net/browse/DE-8469) - Epic: iLayer Program Service Enhancement (100 subtasks)
- [DE-9245](https://letsgetchecked.atlassian.net/browse/DE-9245) - Current query development (still in QA)

## Contact

Chase Sommer  
Slack: @chase.sommer  
Email: chase.sommer@fuzehealth.com
