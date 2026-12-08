-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 595.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T288075.C352070426 as c1
    from
      (
        SELECT
          V423684576.ALTERNATE_BOM_DESIGNATOR AS C352070426
          , V423684576.EFFECTIVITY_CONTROL    AS C512408905
          , V423684576.BILL_SEQUENCE_ID       AS PKA_BillSequenceId0
        FROM
          EGP_STRUCTURES_B V423684576
        WHERE
          (
            (
              (
                V423684576.EFFECTIVITY_CONTROL = 1 ) )
          OR (
              (
                V423684576.EFFECTIVITY_CONTROL = 2 ) ) )) T288075)
select
  D1.c1   as c1
  , D1.c2 as c2
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
    from
      SAWITH0 D1
    order by
      c2 ) D1
where
  rownum <= 75001