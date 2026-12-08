-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 713.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select distinct
      T288405.C532986276 as c3
    , T288405.C396143565 as c4
    , T288405.C520267475 as c5
    , T288405.C393481493 as c6
    from
      (
        SELECT
          V196696337.ITEM_NUMBER                AS C532986276
        , V196696337.SERIAL_NUMBER_CONTROL_CODE AS C396143565
        , V196696337.SERIAL_STATUS_ENABLED      AS C520267475
        , V196696337.INVENTORY_ITEM_ID          AS C393481493
        , V196696337.ORGANIZATION_ID1596        AS PKA_OrganizationId0
        FROM
          (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            , ItemBasePEO.SERIAL_NUMBER_CONTROL_CODE
            , ItemBasePEO.SERIAL_STATUS_ENABLED
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                )
              )
          )
          V196696337
        WHERE
          (
            (
              (
                V196696337.SERIAL_NUMBER_CONTROL_CODE = 5
              )
            )
          )
      )
      T288405
  )
, SAWITH1 AS
  (
    select
      T288406.C389230568 as c1
    , T288406.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'EGP_SERIAL_NUMBER_CONTROL_TYPE'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T288406
  )
, SAWITH2 AS
  (
    select
      T288407.C389230568 as c1
    , T288407.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'EGP_CATALOG_YES_NO'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T288407
  )
, SAWITH3 AS
  (
    select
      D2.c1 as c1
    , D1.c4 as c2
    , D3.c1 as c3
    , D1.c5 as c4
    , D1.c3 as c5
    , D1.c6 as c6
    from
      ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c4 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c5 = D3.c2
  )
, SAWITH4 AS
  (
    select distinct
      nvl(D901.c1 , D901.c2) as c1
    , nvl(D901.c3 , D901.c4) as c2
    , D901.c5                as c3
    , D901.c2                as c4
    , D901.c4                as c5
    , D901.c6                as c6
    from
      SAWITH3 D901
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
, D1.c7 as c7
from
  (
    select
      0     as c1
    , D1.c1 as c2
    , D1.c2 as c3
    , D1.c3 as c4
    , D1.c4 as c5
    , D1.c5 as c6
    , D1.c6 as c7
    from
      SAWITH4 D1
    order by
      c4
    , c7
    , c2
    , c5
    , c3
    , c6
  )
  D1
where
  rownum <= 75001