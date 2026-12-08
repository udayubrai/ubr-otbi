-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 868.sql (last saved 2025-07-28)
-- FAMILY  : F403 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Category as
  (
    SELECT
      CategoryTranslationPEO.CATEGORY_NAME
      , ItemBasePEO.ORGANIZATION_ID
      , ItemBasePEO.ITEM_NUMBER
	  , ItemBasePEO.INVENTORY_ITEM_ID
    FROM
      EGP_CATEGORIES_B CategoryBasePEO
      , EGP_CATEGORIES_TL CategoryTranslationPEO
      , EGP_ITEM_CATEGORIES ItemCategoryPEO
      , EGP_SYSTEM_ITEMS_B ItemBasePEO
      , EGP_CATEGORY_SETS_B CatalogBasePEO
    WHERE
      CategoryBasePEO.CATEGORY_ID         = CategoryTranslationPEO.CATEGORY_ID
    AND ItemCategoryPEO.CATEGORY_ID       = CategoryBasePEO.CATEGORY_ID
    AND ItemCategoryPEO.INVENTORY_ITEM_ID = ItemBasePEO.INVENTORY_ITEM_ID
    AND ItemCategoryPEO.ORGANIZATION_ID   = ItemBasePEO.ORGANIZATION_ID
    AND CatalogBasePEO.CATEGORY_SET_ID    = ItemCategoryPEO.CATEGORY_SET_ID
    and CatalogBasePEO.CATALOG_CODE       ='INV'
      -- AND ItemBasePEO.ITEM_NUMBER           = 'NJ100C'
    AND (
        USERENV('LANG')) = CategoryTranslationPEO.LANGUAGE(+))
select
  *
from
  Category