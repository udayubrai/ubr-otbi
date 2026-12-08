-- ============================================================
-- REPORT  : Items Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, HR_LOCATIONS_ALL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL
-- PARAMS  : :P_BUSINESS_UNIT, :P_CATEGORY, :P_ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 323@2025-02-13_131526 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH QTY_ON_HAND AS
  (
    SELECT
      IOP.ORGANIZATION_CODE                   AS ORGANIZATION
      , ESIV.ITEM_NUMBER                      AS ITEM
      , NVL(SUM(IOQD.TRANSACTION_QUANTITY),0) AS TOTAL_QTY_ON_HAND
    FROM
      INV_ONHAND_QUANTITIES_DETAIL IOQD
      , EGP_SYSTEM_ITEMS_V ESIV
      , INV_ORG_PARAMETERS IOP
    WHERE
      IOQD.INVENTORY_ITEM_ID =ESIV.INVENTORY_ITEM_ID
    AND IOQD.ORGANIZATION_ID =ESIV.ORGANIZATION_ID
    AND IOQD.ORGANIZATION_ID =IOP.ORGANIZATION_ID
    GROUP BY
      IOQD.ORGANIZATION_ID
      , ESIV.ITEM_NUMBER
      , IOP.ORGANIZATION_CODE )   -----
  ---
  , Item_category AS
  (
    SELECT
      ECT.DESCRIPTION
      , EIC.INVENTORY_ITEM_ID
      , EIC.ORGANIZATION_ID
      , ECT.CATEGORY_NAME
    FROM
      EGP_CATEGORIES_TL ECT
      , EGP_CATEGORY_SETS_TL ECS
      , EGP_ITEM_CATEGORIES EIC
    WHERE
      1                       =1
    AND ECT.CATEGORY_ID       = EIC.CATEGORY_ID
    AND EIC.CATEGORY_SET_ID   = ECS.CATEGORY_SET_ID
    AND ECS.CATEGORY_SET_NAME = 'Inventory Catalog'
    AND ECT.LANGUAGE          = 'US'
    AND ECS.LANGUAGE          = 'US')
SELECT
  -- PHA.SEGMENT1                                                                                                                AS PO_NUMBER
  --, PLA.LINE_NUM                                                                                                                AS LINE_NUM
  ESIV.ITEM_NUMBER                                                                                                              AS ITEM_NUMBER
  , ESIV.DESCRIPTION                                                                                                            AS ITEM_DESCRIPTION
  , NVL(QOH.TOTAL_QTY_ON_HAND,0)                                                                                                AS Total_Qty_On_hand
  , NULL                                                                                                                        AS Combe_Lot_Number
  , NULL                                                                                                                        AS Supplier_Lot_Number
  , NULL                                                                                                                        AS Status
  , PLA.QUANTITY                                                                                                                AS QUANTITY
  , IC.DESCRIPTION                                                                                                              AS CATEGORY
  , FABUV.BU_NAME                                                                                                               AS PROCUREMENT_BU
  , HRLA.ADDRESS_LINE_1||CHR(9)||HRLA.ADDRESS_LINE_2||CHR(9)||HRLA.TOWN_OR_CITY||CHR(9)||HRLA.POSTAL_CODE||CHR(9)||HRLA.COUNTRY AS LOCATION
FROM
  PO_HEADERS_ALL PHA
  , PO_LINES_ALL PLA
  , EGP_SYSTEM_ITEMS_V ESIV
  -- , EGP_CATEGORIES_B ECB
  , Item_category IC
  , PO_LINE_LOCATIONS_ALL PLLA
  , FUN_ALL_BUSINESS_UNITS_V FABUV
  , HR_LOCATIONS_ALL HRLA
  , QTY_ON_HAND QOH
  -- , INV_LOT_NUMBERS          ILN
WHERE
  PHA.PO_HEADER_ID   =PLA.PO_HEADER_ID
AND HRLA.LOCATION_ID =PLLA.SHIP_TO_LOCATION_ID
AND FABUV.BU_ID      =PHA.PRC_BU_ID
AND PLA.ITEM_ID      =ESIV.INVENTORY_ITEM_ID
  -- AND PLA.CATEGORY_ID                  =ECB.CATEGORY_ID
AND ESIV.INVENTORY_ITEM_ID           = IC.INVENTORY_ITEM_ID(+)
AND ESIV.ORGANIZATION_ID             = IC.ORGANIZATION_ID(  +)
AND PLA.PO_LINE_ID                   =PLLA.PO_LINE_ID
AND PLLA.SHIP_TO_ORGANIZATION_ID     =ESIV.ORGANIZATION_ID
AND ESIV.ITEM_NUMBER                 =QOH.ITEM(+)
AND UPPER(PHA.DOCUMENT_STATUS)       ='OPEN'
AND UPPER(PLLA.DESTINATION_TYPE_CODE)='INVENTORY'
AND (
    (
      ESIV.ITEM_NUMBER) IN (:P_Item_Number)
  OR COALESCE(:P_Item_Number, NULL) IS NULL )
AND (
    (
      FABUV.BU_NAME) IN (:P_Business_Unit)
  OR COALESCE(:P_Business_Unit, NULL) IS NULL )
AND (
    (
      IC.CATEGORY_NAME) IN (:P_Category)
  OR COALESCE(:P_Category, NULL) IS NULL )
  --AND     ILN.INVENTORY_ITEM_ID       =ESIV.INVENTORY_ITEM_ID
  --AND     ILN.ORGANIZATION_ID         =ESIV.ORGANIZATION_ID
ORDER BY
  ESIV.ITEM_NUMBER
  --ORDER BY PHA.SEGMENT1 , PLA.LINE_NUM