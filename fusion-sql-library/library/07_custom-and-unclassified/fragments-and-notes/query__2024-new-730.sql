-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_TREE_NODE, FND_TREE_VERSION, FND_VS_TYPED_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 730.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      ftn.pk1_start_value acc_value
      , ftn.parent_pk1_value parent_acc_value
      , fvtv.description parent_acc_desc
    FROM
      fnd_tree_version ftv
      , fnd_tree_node ftn
      , fnd_vs_typed_values_vl fvtv
    WHERE
      ftv.tree_version_id       = ftn.tree_version_id
    AND ftv.tree_structure_code = 'GL_ACCT_FLEX'
    AND ftn.tree_structure_code = 'GL_ACCT_FLEX'
    AND (
        SYSDATE BETWEEN ftv.effective_start_date AND Nvl(ftv.effective_end_date, SYSDATE + 1) )
    AND ftn.tree_code        = 'Account PL Hierarchy'
    AND ftn.tree_code        = ftv.tree_code
    AND ftn.enterprise_id    = ftv.enterprise_id
    AND fvtv.value_set_code  = 'SFC_ACCOUNT'
    AND ftn.parent_pk1_value = fvtv.value
    AND ftn.child_count      = 0