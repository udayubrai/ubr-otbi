-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SET_VALID_CATS, EGP_CATEGORY_SETS_B, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 867.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5381995.C315257986   as c2
      , T5381995.C529413808 as c3
      , T5381995.C206352934 as c4
      , T5381995.C516602444 as c5
    from
      (
        SELECT
          V495893556.CATALOG_CODE          AS C315257986
          , V495893556.CATEGORY_SET_NAME   AS C529413808
          , V284288336.CATEGORY_NAME       AS C206352934
          , V413629137.ITEM_NUMBER         AS C516602444
          , V496121952.CATEGORY_ID         AS C435750297
          , V413629137.INVENTORY_ITEM_ID   AS C34490151
          , V496121952.CATEGORY_SET_ID     AS PKA_CategorySetId0
          , V284288336.CATEGORY_ID1        AS PKA_CategoryTranslationPEOCat0
          , V284288336.LANGUAGE            AS PKA_CategoryTranslationPEOLan0
          , V495893556.CATEGORY_SET_ID     AS PKA_CategorySetId1
          , V495893556.CATEGORY_SET_ID1    AS PKA_CatalogTranslationPEOCate0
          , V495893556.LANGUAGE            AS PKA_CatalogTranslationPEOLang0
          , V413629137.ORGANIZATION_ID1596 AS PKA_OrganizationId0
        FROM
          (
            SELECT
              ValidCategoryPEO.CATEGORY_ID
              , ValidCategoryPEO.CATEGORY_SET_ID
              , ItemCategoryPEO.INVENTORY_ITEM_ID
              , ItemCategoryPEO.ORGANIZATION_ID
              , CatalogBasePEO.CATEGORY_SET_ID AS CATEGORY_SET_ID2
              , CategoryBasePEO.CATEGORY_ID    AS CATEGORY_ID2
            FROM
              EGP_FLATTENED_VALID_CATS_VL ValidCategoryPEO
              , EGP_ITEM_CATEGORIES ItemCategoryPEO
              , EGP_CATEGORY_SETS_B CatalogBasePEO
              , EGP_CATEGORIES_B CategoryBasePEO
            WHERE
              (
                (
                  NVL(ValidCategoryPEO.REFERENCE_CATEGORY_SET_ID, ValidCategoryPEO.CATEGORY_SET_ID)) = ItemCategoryPEO.CATEGORY_SET_ID(+)
              AND ValidCategoryPEO.CATEGORY_ID                                                       = ItemCategoryPEO.CATEGORY_ID(    +)
              AND ValidCategoryPEO.CATEGORY_SET_ID                                                   = CatalogBasePEO.CATEGORY_SET_ID
              AND ValidCategoryPEO.CATEGORY_ID                                                       = CategoryBasePEO.CATEGORY_ID)
            AND (
                (
                  (
                    (
                      (
                        CatalogBasePEO.PUBLIC_CATALOG IS NULL
                      OR CatalogBasePEO.PUBLIC_CATALOG = 'Y'))))
              AND (
                  (
                    (
                      (
                        CategoryBasePEO.CATEGORY_ID IS NULL
                      OR CategoryBasePEO.CATEGORY_ID IN
                        (
                          SELECT
                            validPublicCats.CATEGORY_ID
                          FROM
                            EGP_CATEGORY_SET_VALID_CATS validPublicCats
                          WHERE
                            validPublicCats.CATEGORY_SET_ID IN
                            (
                              SELECT
                                publicCats.CATEGORY_SET_ID
                              FROM
                                EGP_CATEGORY_SETS_B publicCats
                              WHERE
                                Nvl(publicCats.PUBLIC_CATALOG,'Y') = 'Y')))))) )) V496121952
          , (
            SELECT
              CategoryBasePEO.CATEGORY_ID
              , CategoryTranslationPEO.CATEGORY_ID AS CATEGORY_ID1
              , CategoryTranslationPEO.CATEGORY_NAME
              , CategoryTranslationPEO.LANGUAGE
            FROM
              EGP_CATEGORIES_B CategoryBasePEO
              , EGP_CATEGORIES_TL CategoryTranslationPEO
            WHERE
              CategoryBasePEO.CATEGORY_ID = CategoryTranslationPEO.CATEGORY_ID(+)
            AND (
                USERENV('LANG')) = CategoryTranslationPEO.LANGUAGE(+)) V284288336
          , (
            SELECT
              CatalogBasePEO.CATALOG_CODE
              , CatalogBasePEO.CATEGORY_SET_ID
              , CatalogTranslationPEO.CATEGORY_SET_ID AS CATEGORY_SET_ID1
              , CatalogTranslationPEO.CATEGORY_SET_NAME
              , CatalogTranslationPEO.LANGUAGE
            FROM
              EGP_CATEGORY_SETS_B CatalogBasePEO
              , EGP_CATEGORY_SETS_TL CatalogTranslationPEO
            WHERE
              CatalogBasePEO.CATEGORY_SET_ID = CatalogTranslationPEO.CATEGORY_SET_ID(+)
            AND (
                USERENV('LANG')) = CatalogTranslationPEO.LANGUAGE(+)) V495893556
          , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
              , ItemBasePEO.ITEM_NUMBER
              , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  1=1))
            AND (
                (
                  (
                    ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) ) V413629137
        WHERE
          (
            V496121952.CATEGORY_ID         = V284288336.CATEGORY_ID(        +)
          AND V496121952.CATEGORY_SET_ID   = V495893556.CATEGORY_SET_ID(    +)
          AND V496121952.INVENTORY_ITEM_ID = V413629137.INVENTORY_ITEM_ID(  +)
          AND V496121952.ORGANIZATION_ID   = V413629137.ORGANIZATION_ID1596(+))
        AND (
            (
              (
                V413629137.ITEM_NUMBER = 'NJ100C' ) ) )) T5381995)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
    from
      SAWITH0 D1
    order by
      c2
      , c3
      , c4
      , c5 ) D1
where
  rownum <= 75001