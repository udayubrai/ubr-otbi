-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : String to Date in EST time.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        CAST( FROM_TZ ( CAST (to_char(to_date('10/11/2011','MM/DD/YYYY'), 'YYYY-MM-DD') AS TIMESTAMP) , 'UTC' ) AT TIME ZONE ('PST') AS DATE) as new_date
from
        dual