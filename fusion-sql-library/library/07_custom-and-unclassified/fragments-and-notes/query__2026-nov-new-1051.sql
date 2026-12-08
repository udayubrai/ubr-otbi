-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1051.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       lookup_code
     , meaning     lookup_value
     , description lookup_desc
FROM   fnd_lookup_values_vl
WHERE  1=1
---lookup_type  = 'CUST_AR_CC_COMMUNICATIONS'
AND    enabled_flag = 'Y'
AND    SYSDATE BETWEEN NVL(start_date_active,SYSDATE-1) AND NVL(end_date_active,SYSDATE+1)
and upper(meaning) like '%AGENTSE%'