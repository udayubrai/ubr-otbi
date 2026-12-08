-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_FLEX_VALUES_VL, FND_TREE_NODE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 511.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  'FXE_I_823' key
  ,ftn.tree_code || REPLACE(SYS_CONNECT_BY_PATH(ftn.pk1_start_value || CHR(0) || ffvv.description ,'|') ,CHR(0) ,'|') tree_code
  , ffvv.value_category
FROM
  fnd_tree_node ftn
  ,fnd_flex_values_vl ffvv
WHERE
  1                     = 1
AND ftn.pk1_start_value = ffvv.flex_value
AND ftn.tree_code       = 'Account Hierarchy'
-- AND ffvv.value_category = 'COST CENTER'
AND CONNECT_BY_ISLEAF   = 1
CONNECT BY PRIOR ftn.pk1_start_value = 'A12200'
START WITH depth                     = 1