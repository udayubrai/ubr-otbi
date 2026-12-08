-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1047.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       flv.tag
     , xle.legal_entity_id
FROM   xle_firstparty_information_v xle
     , fnd_lookup_values            flv
WHERE  1                =1
AND    flv.description  = xle.name
AND    flv.lookup_type  = 'XX_LE_LOGO_MAP'
AND    flv.enabled_flag = 'Y'
AND    SYSDATE BETWEEN NVL(flv.start_date_active,SYSDATE-1) AND NVL(flv.end_date_active,SYSDATE+1)

----------
SELECT
       flv.*
     -- , xle.legal_entity_id
-- FROM   xle_firstparty_information_v xle
     FROM fnd_lookup_values            flv
WHERE  1                =1
-- AND    flv.description  = xle.name
AND    flv.lookup_type  = 'XX_LE_LOGO_MAP'
AND    flv.enabled_flag = 'Y'
AND    SYSDATE BETWEEN NVL(flv.start_date_active,SYSDATE-1) AND NVL(flv.end_date_active,SYSDATE+1)