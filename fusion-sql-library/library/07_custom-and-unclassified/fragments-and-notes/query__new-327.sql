-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 327.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
vb.value
FROM
  FND_VS_VALUE_SETS vs
, FND_VS_VALUES_B   vb
, FND_VS_VALUES_TL  vt
WHERE
  1                     =1
  AND vs.value_set_code = 'MD Custom Code Type'
  AND vs.value_set_id   = vb.value_set_id
  AND vt.value_id       = vb.value_id
  AND vt.language       = USERENV('LANG')
order by
  vb.value