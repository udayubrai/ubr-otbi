-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 133.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Replace(replace(REGEXP_REPLACE(HTML_LONG_DESCRIPTION, '<[^>]*>',CHR(13)),CHR(10),''),CHR(13),' ') Descp
FROM egp_system_items_vl
where item_number='PRC100007'


SELECT 
replace(REGEXP_REPLACE(HTML_LONG_DESCRIPTION, '<[^>]*>',CHR(13) ),CHR(10),'')
FROM 
  egp_system_items_vl where item_number='PRC100007'
  
  
  SELECT 
DBMS_LOB.SUBSTR(
    REGEXP_REPLACE(replace(REGEXP_REPLACE(HTML_LONG_DESCRIPTION, '<[^>]*>',CHR(13) ),CHR(10),''), '(' || CHR(13) || '?' || CHR(10) || '){2,}', CHR(10)), 
    4000, 1
) AS cleaned_text
FROM 
  egp_system_items_vl where item_number='PRC100007'
  
  
  DBMS_LOB.SUBSTR(
    REGEXP_REPLACE(replace(REGEXP_REPLACE(HTML_LONG_DESCRIPTION, '<[^>]*>',CHR(13) ),CHR(10),''), '(' || CHR(13) || '?' || CHR(10) || '){2,}', CHR(10)), 
    4000, 1
)
  
  
  
  SELECT
    REGEXP_REPLACE(replace(REGEXP_REPLACE(HTML_LONG_DESCRIPTION, '<[^>]*>',CHR(13) ),CHR(10),''), '^\\s*$', NULL, 1, 0, 'n') AS cleaned_text
FROM egp_system_items_vl
where item_number='PRC100007'