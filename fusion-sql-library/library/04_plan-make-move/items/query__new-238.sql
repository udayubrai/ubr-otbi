-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SET_VALID_CATS, EGP_ITEM_CATEGORIES, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 238.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T289248.C9030857   as c1
                 , T289248.C38305208  as c2
                 , T289248.C532986276 as c3
                 , T289248.C433637013 as c4
                 , T289248.C393481493 as c5
            from
                   (
                          SELECT
                                 V431779417.CATEGORY_CODE         AS C9030857
                               , V431779417.CATEGORY_NAME         AS C38305208
                               , V196696337.ITEM_NUMBER           AS C532986276
                               , V196696337.NAME2800              AS C433637013
                               , V196696337.INVENTORY_ITEM_ID     AS C393481493
                               , V196696337.ORGANIZATION_ID1596   AS PKA_OrganizationId0
                               , V196696337.ORGANIZATION_ID3      AS PKA_OrganizationUnitTLPEOOrga0
                               , V196696337.EFFECTIVE_START_DATE1 AS PKA_OrganizationUnitTLPEOEffe0
                               , V196696337.EFFECTIVE_END_DATE1   AS PKA_OrganizationUnitTLPEOEffe1
                               , V196696337.LANGUAGE1             AS PKA_OrganizationUnitTLPEOLang0
                               , V431779417.CATEGORY_ID1          AS PKA_CategoryBasePEOCategoryId0
                               , V431779417.CATEGORY_ID2          AS PKA_CategoryTranslationPEOCat0
                               , V431779417.LANGUAGE1             AS PKA_CategoryTranslationPEOLan0
                          FROM
                                 (
                                        SELECT
                                               ItemBasePEO.INVENTORY_ITEM_ID
                                             , ItemBasePEO.ITEM_NUMBER
                                             , ItemBasePEO.ORGANIZATION_ID                AS ORGANIZATION_ID1596
                                             , OrganizationUnitTLPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                             , OrganizationUnitTLPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                             , OrganizationUnitTLPEO.LANGUAGE             AS LANGUAGE1
                                             , OrganizationUnitTLPEO.NAME                 AS NAME2800
                                             , OrganizationUnitTLPEO.ORGANIZATION_ID      AS ORGANIZATION_ID3
                                        FROM
                                               EGP_SYSTEM_ITEMS_B_V        ItemBasePEO
                                             , HR_ALL_ORGANIZATION_UNITS_F OrganizationUnitPEO
                                             , HR_ORGANIZATION_UNITS_F_TL  OrganizationUnitTLPEO
                                        WHERE
                                               (
                                                      ItemBasePEO.ORGANIZATION_ID                  = OrganizationUnitPEO.ORGANIZATION_ID
                                                      AND OrganizationUnitPEO.ORGANIZATION_ID      = OrganizationUnitTLPEO.ORGANIZATION_ID
                                                      AND OrganizationUnitPEO.EFFECTIVE_START_DATE = OrganizationUnitTLPEO.EFFECTIVE_START_DATE
                                                      AND OrganizationUnitPEO.EFFECTIVE_END_DATE   = OrganizationUnitTLPEO.EFFECTIVE_END_DATE
                                                      AND
                                                      (
                                                             USERENV('LANG')
                                                      )
                                                      = OrganizationUnitTLPEO.LANGUAGE
                                                      AND
                                                      (
                                                             DATE'2023-03-01' BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
                                                      )
                                                      AND
                                                      (
                                                             DATE'2023-03-01' BETWEEN OrganizationUnitTLPEO.EFFECTIVE_START_DATE AND OrganizationUnitTLPEO.EFFECTIVE_END_DATE
                                                      )
                                               )
                                               AND
                                               (
                                                      (
                                                             (
                                                                    ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                                                             )
                                                      )
                                               )
                                 )
                                 V196696337
                               , (
                                        SELECT
                                               ItemCategoryPEO.CATEGORY_ID
                                             , ItemCategoryPEO.CATEGORY_SET_ID
                                             , ItemCategoryPEO.INVENTORY_ITEM_ID
                                             , ItemCategoryPEO.ORGANIZATION_ID
                                             , CategoryBasePEO.CATEGORY_ID AS CATEGORY_ID1
                                             , CategoryBasePEO.CATEGORY_CODE
                                             , CategoryTranslationPEO.CATEGORY_ID AS CATEGORY_ID2
                                             , CategoryTranslationPEO.LANGUAGE    AS LANGUAGE1
                                             , CategoryTranslationPEO.CATEGORY_NAME
                                        FROM
                                               EGP_ITEM_CATEGORIES         ItemCategoryPEO
                                             , EGP_CATEGORY_SET_VALID_CATS ValidCategoryPEO
                                             , EGP_CATEGORIES_B            CategoryBasePEO
                                             , EGP_CATEGORIES_TL           CategoryTranslationPEO
                                        WHERE
                                               ItemCategoryPEO.CATEGORY_SET_ID  = ValidCategoryPEO.CATEGORY_SET_ID
                                               AND ItemCategoryPEO.CATEGORY_ID  = ValidCategoryPEO.CATEGORY_ID
                                               AND ValidCategoryPEO.CATEGORY_ID = CategoryBasePEO.CATEGORY_ID
                                               AND CategoryBasePEO.CATEGORY_ID  = CategoryTranslationPEO.CATEGORY_ID
                                               AND
                                               (
                                                      USERENV('LANG')
                                               )
                                               = CategoryTranslationPEO.LANGUAGE
                                 )
                                 V431779417
                          WHERE
                                 (
                                        V196696337.INVENTORY_ITEM_ID       = V431779417.INVENTORY_ITEM_ID(+)
                                        AND V196696337.ORGANIZATION_ID1596 = V431779417.ORGANIZATION_ID(+)
                                 )
                                 AND
                                 (
                                        (
                                               (
                                                      V196696337.INVENTORY_ITEM_ID = 100000010531040.000000
                                               )
                                        )
                                 )
                   )
                   T289248
     )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
     , D1.c6 as c6
from
       (
                select distinct
                         0     as c1
                       , D1.c1 as c2
                       , D1.c2 as c3
                       , D1.c3 as c4
                       , D1.c4 as c5
                       , D1.c5 as c6
                from
                         SAWITH0 D1
                order by
                         c4
                       , c6
                       , c3
                       , c2
                       , c5
       )
       D1
where
       rownum <= 250001