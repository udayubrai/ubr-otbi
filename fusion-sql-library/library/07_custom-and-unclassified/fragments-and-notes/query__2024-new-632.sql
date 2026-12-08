-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_TYPED_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 632.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289401.C384636021   as c1
      , T289401.C286623511 as c2
    from
      (
        SELECT
          DSDEP0_1.DESCRIPTION             AS C384636021
          , V216360891.DEP0_PK1_VALUE      AS C286623511
          , V216360891.ENTERPRISE_ID       AS PKA_EnterpriseId0
          , V216360891.TREE_STRUCTURE_CODE AS PKA_TreeStructureCode0
          , V216360891.TREE_CODE           AS PKA_TreeCode0
          , V216360891.TREE_VERSION_ID     AS PKA_TreeVersionId0
          , V216360891.CF_TREE_NODE_ID     AS PKA_CfTreeNodeId0
          , DSDEP0_1.VALUE_ID              AS PKA_Dep0ValueId0
        FROM
          GL_SEG_VAL_HIER_CF V216360891
          , FND_VS_TYPED_VALUES_VL DSDEP0_1
        WHERE
          V216360891.DEP0_PK1_VALUE   = DSDEP0_1.VALUE(         +)
        AND V216360891.DEP0_PK2_VALUE = DSDEP0_1.VALUE_SET_CODE(+)
        AND (
            (
              (
                V216360891.DEP0_PK1_VALUE = 'A01' ) ) )) T289401)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH0 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001