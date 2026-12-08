-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_TREE_NODE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 512.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  tree.parent_pk1_value parent
  , tree.pk1_start_value child
FROM
  fnd_tree_node tree
WHERE
  tree.tree_structure_code = 'GL_ACCT_FLEX'
AND tree.tree_code         = 'Account Hierarchy' -- from the query 1
AND tree.tree_version_id   = '0FAC48D7EB5197FFE0637896AC0A63AD'
and parent_pk1_value='A11000'
/*   (
    select
      tree_version_id
    from
      fnd_tree_version_vl
    where
      tree_code           = 'Account Hierarchy' -- from the query 1
    and tree_version_name = 'Current') */
START WITH tree.parent_tree_node_id IS NULL
CONNECT BY prior tree_node_id = parent_tree_node_id