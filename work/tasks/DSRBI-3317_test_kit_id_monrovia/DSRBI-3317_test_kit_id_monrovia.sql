-- =============================================================================
-- DSRBI-3317: Test Kit ID Data Request - Monrovia Lab
-- =============================================================================
-- Purpose: Extract LGC Code, Alpha Code, and Test Kit ID for all kits received
--          at the Monrovia lab (InSource Diagnostics) in 2025 and 2026 YTD
-- 
-- Links:
--   Jira: https://letsgetchecked.atlassian.net/browse/DSRBI-3317
--
-- Author: Chase Sommer (QueryAId)
-- Created: 2026-12-18
-- =============================================================================
--
-- Data Dictionary:
--   LGC Code: Formatted barcode in LGC-XXXX-XXXX-XXXX format
--   Alpha Code: 6-character alphanumeric code on the kit
--   Test Kit ID: Numeric barcode identifier (barcoded_id)
--   Date Received At Lab: Timestamp when sample was received at Monrovia lab
--
-- Filters Applied:
--   - Lab: InSource Diagnostics (Monrovia, CA) - lab_id = 7
--   - Date Range: 2025-01-01 to 2026-12-18 (current date)
--   - Activity: "Samples received at Lab." event from registration activity log
--
-- Row Count: ~2.2 million kits
-- =============================================================================

select
      replace(concat('LGC-', to_char(bi.barcoded_id, 'FM0000-0000-0000')), ' ', '') as "LGC Code"
    , bi.alpha_code as "Alpha Code"
    , bi.barcoded_id as "Test Kit ID"
    , ral.dta000 as "Date Received At Lab"
from sqlrds_us.core_dbo_registration as r
inner join sqlrds_us.core_dbo_registration_activity_log as ral
    on r.registration_id = ral.registration_id
    and ral.activity = 'Samples received at Lab.'
inner join sqlrds_us.core_dbo_batch_item as bi
    on bi.batch_item_id = r.batch_item_id
where 1=1
    and r.lab_id = 7  -- InSource Diagnostics (Monrovia, CA)
    and ral.dta000 >= '2025-01-01'
    and ral.dta000 < '2027-01-01'
order by ral.dta000
;
