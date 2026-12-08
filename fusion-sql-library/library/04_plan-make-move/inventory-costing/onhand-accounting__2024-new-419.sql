-- ============================================================
-- REPORT  : Onhand Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : MTL_CATEGORIES_B, MTL_CATEGORY_SETS_B, MTL_CATEGORY_SETS_TL, MTL_ITEM_CATEGORIES, MTL_ONHAND_QUANTITIES, MTL_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 419.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Develop.Apps_Inv_Util_API.Get_Organization_Code (APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID)
  , Develop.Apps_Inv_Util_API.Get_Organization_Name (APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID)
  , Develop.Apps_Inv_Util_API.Get_Organization_Name (Develop.Apps_Inv_Util_API.Get_Operating_Unit_ID ( APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID) )
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.SEGMENT1
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.DESCRIPTION
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.PRIMARY_UOM_CODE
  ,
  CASE
  WHEN
    APPS_APPL.MTL_SYSTEM_ITEMS_B.SECONDARY_UOM_CODE IS NULL
  THEN
    Apps_INV_Util_API.Get_Item_Secondary_UOM_From_ID ( APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID , APPS_APPL.MTL_SYSTEM_ITEMS_B.INVENTORY_ITEM_ID )
  ELSE
    APPS_APPL.MTL_SYSTEM_ITEMS_B.SECONDARY_UOM_CODE
  END
  , APPS_APPL.MTL_CATEGORY_SETS_TL.CATEGORY_SET_NAME
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT1 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT3 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT4
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT1
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT2
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT3
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT4
  , APPS_APPL.MTL_ONHAND_QUANTITIES.SUBINVENTORY_CODE
  , Develop.Apps_Inv_Util_API.Get_Inventory_Locator_For_ID ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID, APPS_APPL.MTL_ONHAND_QUANTITIES.LOCATOR_ID )
  ,
  CASE
  WHEN
    APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 = 'Sugar'
  THEN
    (Apps_OM_Util_API.Get_List_UOM_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'USC - ADC INTERCOMPANY' ))
  ELSE
    (Apps_OM_Util_API.Get_List_UOM_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'ADC INTERCOMPANY AIC (ADC2AIC)' ))
  END
  ,
  CASE
  WHEN
    APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 = 'Sugar'
  THEN
    (Apps_OM_Util_API.Get_List_Price_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'USC - ADC INTERCOMPANY' ))
  ELSE
    (Apps_OM_Util_API.Get_List_Price_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'ADC INTERCOMPANY AIC (ADC2AIC)' ))
  END
  , Sum(Develop.Apps_Inv_UTIL_API.UTL_Get_Item_Conv_Common ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID, APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, APPS_APPL.MTL_ONHAND_QUANTITIES.TRANSACTION_QUANTITY, DEVELOP.Apps_INV_Util_API.Get_Item_UOM_From_ID ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID , APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID ), 'MT'))
  , Sum(( APPS_APPL.MTL_ONHAND_QUANTITIES.TRANSACTION_QUANTITY ))
  , Sum(
    CASE
    WHEN
      (
        CASE
        WHEN
          APPS_APPL.MTL_ONHAND_QUANTITIES.SECONDARY_UOM_CODE IS NULL
        THEN
          Apps_INV_Util_API.Get_Item_Secondary_UOM_From_ID ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID , APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID )
        ELSE
          APPS_APPL.MTL_ONHAND_QUANTITIES.SECONDARY_UOM_CODE
        END ) IS NULL
    THEN
      0
    ELSE
      ( apps_appl.inv_convert.inv_um_convert ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, NULL, APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID, NULL, APPS_APPL.MTL_ONHAND_QUANTITIES.TRANSACTION_QUANTITY,
      --APPS_APPL.MTL_SYSTEM_ITEMS_B.PRIMARY_UOM_CODE,
      Apps_INV_Util_API.Get_Item_UOM_From_ID (APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID , APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID ), Apps_INV_Util_API.Get_Item_Secondary_UOM_From_ID ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID , APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID ), NULL, NULL) )
    END )
FROM
  APPS_APPL.MTL_SYSTEM_ITEMS_B
  , APPS_APPL.MTL_CATEGORY_SETS_TL
  , APPS_APPL.MTL_CATEGORIES_B
  , APPS_APPL.MTL_ONHAND_QUANTITIES
  , APPS_APPL.MTL_CATEGORY_SETS_B
  , APPS_APPL.MTL_ITEM_CATEGORIES
WHERE
  (
    APPS_APPL.MTL_ITEM_CATEGORIES.INVENTORY_ITEM_ID=APPS_APPL.MTL_SYSTEM_ITEMS_B.INVENTORY_ITEM_ID
  AND APPS_APPL.MTL_ITEM_CATEGORIES.ORGANIZATION_ID=APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID )
AND (
    APPS_APPL.MTL_CATEGORY_SETS_B.CATEGORY_SET_ID=APPS_APPL.MTL_ITEM_CATEGORIES.CATEGORY_SET_ID )
AND (
    APPS_APPL.MTL_CATEGORIES_B.CATEGORY_ID=APPS_APPL.MTL_ITEM_CATEGORIES.CATEGORY_ID )
AND (
    APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID(+)=APPS_APPL.MTL_SYSTEM_ITEMS_B.INVENTORY_ITEM_ID )
AND (
    APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID(+)=APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID )
AND (
    APPS_APPL.MTL_CATEGORY_SETS_TL.CATEGORY_SET_ID=APPS_APPL.MTL_CATEGORY_SETS_B.CATEGORY_SET_ID )
AND (
    APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID IN
    (
      SELECT
        SAV_IN_ORGANIZATION_ORG_ACCESS.organization_id
      FROM
        SAV_IN_ORGANIZATION_ORG_ACCESS
      WHERE
        SAV_IN_ORGANIZATION_ORG_ACCESS.user_id =
        (
          SELECT
            UPPER('wmostafa')
          FROM
            DUAL)) )
AND (
    APPS_APPL.MTL_ITEM_CATEGORIES.ORGANIZATION_ID IN
    (
      SELECT
        SAV_IN_ORGANIZATION_ORG_ACCESS.organization_id
      FROM
        SAV_IN_ORGANIZATION_ORG_ACCESS
      WHERE
        SAV_IN_ORGANIZATION_ORG_ACCESS.user_id =
        (
          SELECT
            UPPER('wmostafa')
          FROM
            DUAL)) )
AND (
    APPS_APPL.MTL_CATEGORY_SETS_TL.LANGUAGE='US' )
AND (
    Develop.Apps_Inv_Util_API.Get_Organization_Code (APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID) IN ('9C3'
                                                                                                      ,'9C1'
                                                                                                      ,'9C2'
                                                                                                      ,'9C4'
                                                                                                      ,'9DE'
                                                                                                      ,'9E1'
                                                                                                      ,'9E2'
                                                                                                      ,'9E3'
                                                                                                      ,'9N1'
                                                                                                      ,'9N2'
                                                                                                      ,'9N3'
                                                                                                      ,'9N4'
                                                                                                      ,'9S1'
                                                                                                      ,'9S2'
                                                                                                      ,'9S3'
                                                                                                      ,'9S4'
                                                                                                      ,'9W1'
                                                                                                      ,'9W2'
                                                                                                      ,'9W3'
                                                                                                      ,'9W4'
                                                                                                      ,'3C1'
                                                                                                      ,'3C2'
                                                                                                      ,'3C3'
                                                                                                      ,'3E1'
                                                                                                      ,'3E2'
                                                                                                      ,'3E3'
                                                                                                      ,'3N1'
                                                                                                      ,'3N2'
                                                                                                      ,'3N3'
                                                                                                      ,'3N4'
                                                                                                      ,'3S1'
                                                                                                      ,'3S2'
                                                                                                      ,'3S3'
                                                                                                      ,'3S4'
                                                                                                      ,'3W1'
                                                                                                      ,'3W2'
                                                                                                      ,'3W3')
  AND APPS_APPL.MTL_CATEGORY_SETS_TL.CATEGORY_SET_NAME IN ('AIC DSR Category') )
GROUP BY
  Develop.Apps_Inv_Util_API.Get_Organization_Code (APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID)
  , Develop.Apps_Inv_Util_API.Get_Organization_Name (APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID)
  , Develop.Apps_Inv_Util_API.Get_Organization_Name (Develop.Apps_Inv_Util_API.Get_Operating_Unit_ID ( APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID) )
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.SEGMENT1
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.DESCRIPTION
  , APPS_APPL.MTL_SYSTEM_ITEMS_B.PRIMARY_UOM_CODE
  ,
  CASE
  WHEN
    APPS_APPL.MTL_SYSTEM_ITEMS_B.SECONDARY_UOM_CODE IS NULL
  THEN
    Apps_INV_Util_API.Get_Item_Secondary_UOM_From_ID ( APPS_APPL.MTL_SYSTEM_ITEMS_B.ORGANIZATION_ID , APPS_APPL.MTL_SYSTEM_ITEMS_B.INVENTORY_ITEM_ID )
  ELSE
    APPS_APPL.MTL_SYSTEM_ITEMS_B.SECONDARY_UOM_CODE
  END
  , APPS_APPL.MTL_CATEGORY_SETS_TL.CATEGORY_SET_NAME
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT1 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT3 || '-' || APPS_APPL.MTL_CATEGORIES_B.SEGMENT4
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT1
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT2
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT3
  , APPS_APPL.MTL_CATEGORIES_B.SEGMENT4
  , APPS_APPL.MTL_ONHAND_QUANTITIES.SUBINVENTORY_CODE
  , Develop.Apps_Inv_Util_API.Get_Inventory_Locator_For_ID ( APPS_APPL.MTL_ONHAND_QUANTITIES.ORGANIZATION_ID, APPS_APPL.MTL_ONHAND_QUANTITIES.LOCATOR_ID )
  ,
  CASE
  WHEN
    APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 = 'Sugar'
  THEN
    (Apps_OM_Util_API.Get_List_UOM_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'USC - ADC INTERCOMPANY' ))
  ELSE
    (Apps_OM_Util_API.Get_List_UOM_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'ADC INTERCOMPANY AIC (ADC2AIC)' ))
  END
  ,
  CASE
  WHEN
    APPS_APPL.MTL_CATEGORIES_B.SEGMENT2 = 'Sugar'
  THEN
    (Apps_OM_Util_API.Get_List_Price_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'USC - ADC INTERCOMPANY' ))
  ELSE
    (Apps_OM_Util_API.Get_List_Price_From_Price_List ( APPS_APPL.MTL_ONHAND_QUANTITIES.INVENTORY_ITEM_ID, 'ADC INTERCOMPANY AIC (ADC2AIC)' ))
  END