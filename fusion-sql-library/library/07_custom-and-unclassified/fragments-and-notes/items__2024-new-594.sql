-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 594.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      distinct T288405.C438315991 as c2
    from
      (
        SELECT
          V196696337.EFFECTIVITY_CONTROL   AS C438315991
          , V196696337.INVENTORY_ITEM_ID   AS PKA_InventoryItemId0
          , V196696337.ORGANIZATION_ID1596 AS PKA_OrganizationId0
        FROM
          (
            SELECT
              ItemBasePEO.EFFECTIVITY_CONTROL
              , ItemBasePEO.INVENTORY_ITEM_ID
              , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) V196696337) T288405)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      T288406.C389230568   as c1
      , T288406.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING               
          , V72673585.LOOKUP_CODE         
          , V72673585.LANGUAGE            
          , V72673585.LOOKUP_TYPE         
          , V72673585.VIEW_APPLICATION_ID 
          , V72673585.SET_ID              
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'EGP_BOM_EFFEC_CTRL' ) )
          AND (
              (
                V72673585.VIEW_APPLICATION_ID = 0 ) )
          AND (
              (
                V72673585.SET_ID = 0 ) )
          AND (
              (
                V72673585.LANGUAGE = 'US' ) ) )) T288406)
  , SAWITH2 AS
  (
    select
      /*+ inline */
      D2.c1   as c1
      , D1.c2 as c2
    from
      SAWITH0 D1
    left outer join
      SAWITH1 D2
    On
      D1.c2 = D2.c2)
  , SAWITH3 AS
  (
    select
      /*+ inline */
      distinct nvl(D901.c1 , D901.c2) as c1
      , D901.c2                       as c2
    from
      SAWITH2 D901)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH3 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001