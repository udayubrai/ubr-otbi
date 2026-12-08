-- ============================================================
-- REPORT  : Suppliers Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_CATEGORY, :P_FROM_DATE, :P_FROM_PO_NUMBER, :P_ITEM_NUMBER, :P_LINE_STATUS, :P_SUPPLIER, :P_TO_DATE, :P_TO_PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 958.sql (last saved 2025-07-28)
-- FAMILY  : F316 (master)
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
** 1   02/07/24      UDAY BHASKAR           INITIAL VERSION 1.0
***************************************************************************/
SELECT
  PHA.SEGMENT1                                                  AS PO_NUMBER
  ,PLA.LINE_NUM                                                 AS LINE
  ,PLA.UNIT_PRICE                                               AS PRICE
  ,PLA.QUANTITY                                                 AS PO_QTY
  ,PLA.UOM_CODE                                                 AS UOM
  ,PLA.UNIT_PRICE*PLA.QUANTITY                                  AS AMOUNT
  ,PSV.segment1                                                 AS Supplier
  ,PSV.VENDOR_NAME                                              As Supplier_Name
  ,FABUV.bu_name                                                AS Business_Unit
  ,PLLA.QUANTITY_RECEIVED                                       AS RECEIVED
  ,PLA.QUANTITY-PLLA.QUANTITY_RECEIVED                          AS BALANCE
  ,NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)                    AS DUE_DATE
  , ITEM.ITEM_NUMBER                                            AS ITEM
  , ITEM.DESCRIPTION                                            AS ITEM_DESCRIPTION
  , PLA.LINE_STATUS                                             AS PO_LINE_STATUS
  ,Category.CATEGORY_NAME                                       AS CATEGORY_NAME
  ,SYSDATE                                                      AS RUN_DATE
  ,(NVL(ITEM.PREPROCESSING_LEAD_TIME,0)      +NVL(FULL_LEAD_TIME,0)) AS L_TIME
  ,(NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)-(NVL(ITEM.PREPROCESSING_LEAD_TIME,0)+NVL(FULL_LEAD_TIME,0)))SHIP_DATE
  ,(trunc(SYSDATE)                           -NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE))DUE_SEV
  ,(trunc(SYSDATE)                           -(NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)-(NVL(ITEM.PREPROCESSING_LEAD_TIME,0)+NVL(FULL_LEAD_TIME,0))))SHIP_RUN
FROM
  PO_HEADERS_ALL PHA
  , PO_LINES_ALL PLA
  , PO_LINE_LOCATIONS_ALL PLLA
  , POZ_SUPPLIERS_V PSV
  , FUN_ALL_BUSINESS_UNITS_V FABUV
  , EGP_SYSTEM_ITEMS_VL ITEM
  , EGP_CATEGORIES_VL category
WHERE
  1                              =1
AND PHA.PO_HEADER_ID             =PLA.PO_HEADER_ID
AND PLA.PO_LINE_ID               =PLLA.PO_LINE_ID
AND PHA.type_lookup_code         ='STANDARD'
AND PHA.document_status          ='OPEN'
AND PHA.vendor_id                =psv.vendor_id
AND PHA.prc_bu_id                =FABUV.bu_id
AND PLA.ITEM_ID                  =ITEM.INVENTORY_ITEM_ID (+)
AND PLLA.SHIP_TO_ORGANIZATION_ID = ITEM.ORGANIZATION_ID(  +)
AND PLA.CATEGORY_ID              = Category.CATEGORY_ID(  +)
AND (PLA.QUANTITY-PLLA.QUANTITY_RECEIVED)<>0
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
      Category.CATEGORY_NAME) IN (:P_Category)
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
  ,NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE) DESC