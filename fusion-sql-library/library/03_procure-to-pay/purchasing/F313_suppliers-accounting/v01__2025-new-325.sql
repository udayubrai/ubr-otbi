-- ============================================================
-- REPORT  : Suppliers Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, PO_APPROVED_SUPPLIER_LIST, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_CATEGORY, :P_FROM_DATE, :P_FROM_DUE_DATE, :P_FROM_PO_NUMBER, :P_ITEM_NUMBER, :P_LINE_STATUS, :P_SUPPLIER, :P_TO_DATE, :P_TO_DUE_DATE, :P_TO_PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 325@2025-02-13_140817 (last saved 2025-07-28)
-- FAMILY  : F313 (variant)
-- TAGS    : suppliers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : Open PO Report
MODULE : PO
PURPOSE: Open PO Report
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   02/07/24      K Shivani            INITIAL VERSION 1.0
** 2   16/07/24      K Shivani            Added Due Date as Parameter
** 3   13/02/25      K Shivani            Category from Item master, Lead time from ASL
***************************************************************************/
WITH SUPPLIERS AS
  (
    SELECT
      --PSV.VENDOR_NAME
      ASL.ATTRIBUTE_NUMBER5 L_TIME
      , ASL.ITEM_ID
      , ASL.PRC_BU_ID
      , ASL.VENDOR_ID
    FROM
      PO_APPROVED_SUPPLIER_LIST ASL
      --   POZ_SUPPLIERS_V           PSV
    WHERE
      1 =1
      --AND     PSV.VENDOR_ID = ASL.VENDOR_ID
      -- AND psv.VENDOR_NAME='CCL PUERTO RICO INC'
    AND ASL.ATTRIBUTE_CATEGORY='ASL'
    -- AND asl.item_id=100000003209910
  )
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
  *
FROM
  (
    SELECT
      PHA.SEGMENT1                               AS PO_NUMBER
      ,PLA.LINE_NUM                              AS LINE
      ,PLA.UNIT_PRICE                            AS PRICE
      ,PLA.QUANTITY                              AS PO_QTY
      ,PLA.UOM_CODE                              AS UOM
      ,PLA.UNIT_PRICE*PLA.QUANTITY               AS AMOUNT
      ,PSV.segment1                              AS Supplier
      ,PSV.VENDOR_NAME                           As Supplier_Name
      ,FABUV.bu_name                             AS Business_Unit
      ,PLLA.QUANTITY_RECEIVED                    AS RECEIVED
      ,PLA.QUANTITY-PLLA.QUANTITY_RECEIVED       AS BALANCE
      ,NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE) AS DUE_DATE
      , ITEM.ITEM_NUMBER                         AS ITEM
      , ITEM.DESCRIPTION                         AS ITEM_DESCRIPTION
      , PLA.LINE_STATUS                          AS PO_LINE_STATUS
      , IC.CATEGORY_NAME                          AS CATEGORY_NAME
      ,SYSDATE                                   AS RUN_DATE
      ,PLLA.DESTINATION_TYPE_CODE                AS DESTINATION_TYPE_CODE
      -- ,(NVL(ITEM.PREPROCESSING_LEAD_TIME,0)      +NVL(FULL_LEAD_TIME,0)) AS L_TIME
      , NVL(SUP.L_TIME,0) AS L_TIME
      ,(NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)-(NVL(SUP.L_TIME,0)))SHIP_DATE
      ,(trunc(SYSDATE)                           -NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE))DUE_SEV
      ,(trunc(SYSDATE)                           -(NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)-(NVL(SUP.L_TIME,0))))SHIP_RUN
    FROM
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL PLLA
      , POZ_SUPPLIERS_V PSV
      , FUN_ALL_BUSINESS_UNITS_V FABUV
      , EGP_SYSTEM_ITEMS_VL ITEM
      , SUPPLIERS SUP
      , Item_category IC
      -- , EGP_CATEGORIES_VL category
    WHERE
      1                              =1
    AND PHA.PO_HEADER_ID             =PLA.PO_HEADER_ID
    AND PLA.PO_LINE_ID               =PLLA.PO_LINE_ID
    AND PHA.type_lookup_code         ='STANDARD'
    AND PHA.document_status          ='OPEN'
    AND PHA.vendor_id                =psv.vendor_id
    AND PHA.prc_bu_id                =FABUV.bu_id
    AND PLA.ITEM_ID                  =ITEM.INVENTORY_ITEM_ID(+)
    AND PLLA.SHIP_TO_ORGANIZATION_ID = ITEM.ORGANIZATION_ID( +)
      -- AND PLA.CATEGORY_ID              = Category.CATEGORY_ID( +)
    AND ITEM.STOCK_ENABLED_FLAG  = 'Y'
    AND ITEM.INVENTORY_ITEM_FLAG = 'Y'
    AND ITEM.INVENTORY_ITEM_ID   = IC.INVENTORY_ITEM_ID(+)
    AND ITEM.ORGANIZATION_ID     = IC.ORGANIZATION_ID(  +)
    AND ITEM.INVENTORY_ITEM_ID   = SUP.ITEM_ID(         +)
    AND PHA.VENDOR_ID            = SUP.VENDOR_ID(       +)
    AND FABUV.BU_ID              = SUP.PRC_BU_ID(       +)
    AND UPPER(PLA.LINE_STATUS) NOT                      IN ('CLOSED'
                                      ,'FINALLY CLOSED'
                                      ,'CANCELED')
    AND (
        PLA.QUANTITY-PLLA.QUANTITY_RECEIVED)<>0
    AND UPPER(PLLA.DESTINATION_TYPE_CODE)   ='INVENTORY'
    AND (
        (
          ITEM.ITEM_NUMBER) IN (:P_ITEM_NUMBER)
      OR COALESCE(:P_ITEM_NUMBER, NULL) IS NULL )
    AND (
        (
          PLA.LINE_STATUS) IN (:P_LINE_STATUS)
      OR COALESCE(:P_LINE_STATUS, NULL) IS NULL )
    AND (
        (
          FABUV.bu_name) IN (:P_BUSINESS_UNIT)
      OR COALESCE(:P_BUSINESS_UNIT, NULL) IS NULL )
    AND (
        (
          PSV.segment1) IN (:P_SUPPLIER)
      OR COALESCE(:P_SUPPLIER, NULL) IS NULL )
    AND (
        (
          IC.CATEGORY_NAME) IN (:P_Category)
      OR COALESCE(:P_Category, NULL) IS NULL )
    AND (
        (
          PHA.SEGMENT1 ) BETWEEN NVL(:P_FROM_PO_NUMBER, PHA.SEGMENT1)
      AND NVL(:P_TO_PO_NUMBER, PHA.SEGMENT1) )
    AND (
        (
          TRUNC(PHA.CREATION_DATE) ) BETWEEN NVL(:P_FROM_DATE, TRUNC(PHA.CREATION_DATE))
      AND NVL(:P_TO_DATE, TRUNC(PHA.CREATION_DATE)) )
    ORDER BY
      PHA.SEGMENT1
      ,PLA.LINE_NUM
      ,NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE) DESC )
where
  1=1
AND (
    (
      TRUNC(DUE_DATE) ) BETWEEN NVL(:P_FROM_DUE_DATE, TRUNC(DUE_DATE))
  AND NVL(:P_TO_DUE_DATE, TRUNC(DUE_DATE))
  OR DUE_DATE IS NULL )
  -- AND DUE_DATE IS NULL