-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 277.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  , FFVV.flex_value       AS value
  , FFVV.description      AS description
FROM fnd_flex_value_sets fvs
  , FND_FLEX_VALUES_VL   FFVV
WHERE fvs.flex_value_set_name = 'XX_RMA_TYPE1' -- your value set code
AND fvs.flex_value_set_id     = FFVV.flex_value_set_id