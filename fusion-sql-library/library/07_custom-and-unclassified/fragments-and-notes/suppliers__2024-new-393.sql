-- ============================================================
-- REPORT  : Suppliers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 393.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T418766.C460076416 as c1
    from
      (
        SELECT
          V368774317.PARTY_SITE_NAME AS C460076416
          , V368774317.PARTY_SITE_ID AS PKA_PartySiteId0
        FROM
          POZ_SUPPLIER_ADDRESS_V V368774317) T418766)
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