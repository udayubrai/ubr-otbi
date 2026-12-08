-- ============================================================
-- REPORT  : Items Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 146@2024-10-07_173645 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH LINE_DFF AS
  (
    SELECT
      dfle.FULFILL_LINE_ID
      ,dfle.ATTRIBUTE_CHAR1 UPC_ID
      ,dfle.ATTRIBUTE_CHAR4 CBE_UPC_EX
      ,dfle.ATTRIBUTE_CHAR5 PRODUCT_ALIAS
      ,dfle.ATTRIBUTE_CHAR18 QTY_RECEIPT_PER
    from
      DOO_FULFILL_LINES_EFF_B dfle
    where
      dfle.CONTEXT_CODE='EDI_850_LCDATA1' )
SELECT
  DLA.HEADER_ID        AS HEADER_ID
  ,ESIV.ITEM_NUMBER    AS PRODUCT_ID
  ,DFF.QTY_RECEIPT_PER AS QTY_RECEIPT_PER
  ,
  Case
  when
    DFLA.STATUS_CODE='CANCELED'
  THEN
    CASE
    WHEN
      DFLA.RETURN_REASON_CODE='CORP DISC'
    THEN
      'R3'
    WHEN
      DFLA.RETURN_REASON_CODE='PRICE_INCR'
    THEN
      'R2'
    WHEN
      DFLA.RETURN_REASON_CODE='PRICE-CUST'
    THEN
      'R2'
    ELSE
      'IR'
    END
  ELSE
    'IA'
  END                      AS VAR_INTL_CD
  ,NULL                    AS REASON_CD
  ,DFLA.LAST_UPDATE_DATE   AS LAST_UPDATE_DATE
  ,DFLA.ORDERED_QTY        AS QTY_ORDERED
  ,DFLA.ORDERED_UOM        AS UOM_PER
  ,DFLA.UNIT_SELLING_PRICE AS CBE_QTY1
  ,DFF.CBE_UPC_EX          AS CBE_UPC_EX
  ,DFF.PRODUCT_ALIAS       AS PRODUCT_ALIAS
  ,DFF.UPC_ID              AS UPC_ID
  ,NULL                    AS ORDER_INT_LINE_NO
  ,NULL                    AS CBE_AMT1
  ,NULL                    AS NET_PRICE
  ,DFLA.FULFILL_LINE_ID
FROM
  DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , EGP_SYSTEM_ITEMS_V ESIV
  ,LINE_DFF DFF
WHERE
  1                               =1
AND DLA.LINE_ID                   =DFLA.LINE_ID
AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND DFLA.FULFILL_LINE_ID          =DFF.FULFILL_LINE_ID (+)