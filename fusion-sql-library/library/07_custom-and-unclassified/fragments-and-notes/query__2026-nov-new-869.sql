-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 869.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         vb.value
         ||' - '
         ||vb.description
FROM     fnd_vs_value_sets vs
       , fnd_vs_values_vl  vb
WHERE    1                 = 1
AND      vs.value_set_id   = vb.value_set_id
AND      vb.enabled_flag   = 'Y'
AND      vs.value_set_code = 'GL_COA_DEPT'
order by 1