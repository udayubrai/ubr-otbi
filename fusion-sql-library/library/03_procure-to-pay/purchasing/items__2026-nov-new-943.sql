-- ============================================================
-- REPORT  : Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 943.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       pol.PO_HEADER_ID                                                                                     AS PoHeaderId
     , pol.PO_LINE_ID                                                                                       AS PoLineId
     , pol.LINE_NUM                                                                                         AS LineNumber
     , pol.LINE_START_DATE                                                                                  AS LineStartDate
     , pol.EXPIRATION_DATE                                                                                  AS LineEndDate
     , pol.LINE_STATUS                                                                                      AS LineStatus
     , pol.ITEM_DESCRIPTION                                                                                 AS ItemDescription
     , pol.UOM_CODE                                                                                         AS AgreementUomLine
     , pol.QUANTITY_COMMITTED                                                                               AS AgreementQtyLine
     , NVL(PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID),0)                                       AS ReleasedQtyLine
     , (NVL(pol.QUANTITY_COMMITTED, 0) - NVL((PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID)), 0)) AS OpenQtyLine
     , pol.UNIT_PRICE                                                                                       AS Price
     , pol.ATTRIBUTE1                                                                                       AS ShippingMethod
     , pol.ATTRIBUTE2                                                                                       AS ShipToOrg
     , pol.AMOUNT_RELEASED                                                                                  LINE_AMOUNT_RELEASED
     , CAST(NULL AS NUMBER)                                                                                 AS AgreementQtyPrimaryUom
     , CAST(NULL AS NUMBER)                                                                                 AS ReleasedQtyPrimaryUom
     , ESIV.Item_Number                                                                                     AS ItemNumber
     , ESIV.PRIMARY_UOM_CODE                                                                                AS ItemPrimaryUom
     , mcv.CATEGORY_NAME                                                                                    AS CategoryName
     , ESIV.INVENTORY_ITEM_ID
       ---
FROM   PO_LINES_ALL             pol
     , EGP_SYSTEM_ITEMS_VL      ESIV
     , PO_SYSTEM_PARAMETERS_ALL POSP
     , EGP_CATEGORIES_VL        mcv
WHERE  1                              = 1
AND    pol.CATEGORY_ID                = mcv.CATEGORY_ID(+)
AND    NVL(pol.LINE_STATUS, 'OPEN')   != 'FINALLY_CLOSED'
AND    pol.ITEM_ID                    = ESIV.INVENTORY_ITEM_ID(+)
AND    POSP.INVENTORY_ORGANIZATION_ID = ESIV.organization_id
AND    POL.PRC_BU_ID                  = POSP.PRC_BU_ID
AND pol.UOM_CODE!=ESIV.PRIMARY_UOM_CODE