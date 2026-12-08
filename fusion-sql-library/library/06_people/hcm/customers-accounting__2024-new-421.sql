-- ============================================================
-- REPORT  : Customers Accounting (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_OPERATING_UNITS, MTL_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 421.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- PRICE LIST QUERIES
SELECT 
     'CREATE' "OPERATION",
     QLH_B.LIST_HEADER_ID "Source Price List ID"
    ,QLH_TL.NAME "Price List Name"
    --,(SELECT ORG_ID FROM OE_ORDER_HEADERS_ALL WHERE PRICE_LIST_ID = QLH_B.LIST_HEADER_ID AND ORG_ID IN (28,43,7302,4806,5392,5982,7461,8724) AND ROWNUM = 1 ) "Org ID"
    ,(SELECT NAME FROM OE_ORDER_HEADERS_ALL X1,hr_operating_units X2 WHERE X2.organization_id = X1.org_id  AND X1.PRICE_LIST_ID = QLH_B.LIST_HEADER_ID AND ORG_ID IN (28,43,7302,4806,5392,5982,7461,8724) AND ROWNUM = 1 ) "Business Unit"
    --,(SELECT name FROM hr_operating_units WHERE organization_id = ooha.org_id) XXX
    ,QLH_TL.DESCRIPTION "Description"
    ,QLH_B.START_DATE_ACTIVE "Start Date (Header Level)"
    ,QLH_B.END_DATE_ACTIVE "End Date (Header Level)"
    ,'Active' "Price List Status"
    ,QLH_B.CURRENCY_CODE "Currency"
    ---------------------
    ,QLH_B.LIST_HEADER_ID "Source Price List ID"
    ,QPLL.LIST_LINE_ID "Source Price List Item ID"
    ,'' "Item Level"
    ,''	"Catalog Name"
    ,MSI.SEGMENT1	"Item Number"
    ,APPS_APPL.QP_PRICE_LIST_PVT.GET_PRODUCT_UOM_CODE (QPLL.LIST_LINE_ID)	"UOM Code"	
--    ,MSI.PRIMARY_UNIT_OF_MEASURE "UOM Name"	
    ,'Y' "Primary Pricing UOM"
    ------------------------------
--    ,APPS_APPL.QP_PRICE_LIST_PVT.GET_PRODUCT_UOM_CODE (QPLL.LIST_LINE_ID) UOM_CODE
    ,QPLL.ARITHMETIC_OPERATOR METHOD_CODE
    ,QPLL.OPERAND "Base Price"
--    ,QPLL.GENERATE_USING_FORMULA_ID PRICING_RULE_ID
--    ,'Y' REPRICE_FLAG
    ,QPLL.START_DATE_ACTIVE "Start Date"
    ,QPLL.END_DATE_ACTIVE "End Date"
    ,APPS_APPL.QP_PRICE_LIST_PVT.GET_CUSTOMER_ITEM_ID (QPLL.LIST_LINE_ID) CUSTOMER_ITEM_ID
    ,QPLL.PRIMARY_UOM_FLAG
    ,QPLL.REVISION_DATE
FROM APPS_APPL.MTL_SYSTEM_ITEMS_B   MSI
    ,APPS_APPL.QP_LIST_HEADERS_B    QLH_B
    ,APPS_APPL.QP_LIST_HEADERS_TL   QLH_TL
    ,APPS_APPL.QP_LIST_LINES        QPLL
WHERE MSI.INVENTORY_ITEM_ID = APPS_APPL.QP_PRICE_LIST_PVT.GET_INVENTORY_ITEM_ID (QPLL.LIST_LINE_ID)
AND MSI.ORGANIZATION_ID = APPS_APPL.QP_UTIL.GET_ITEM_VALIDATION_ORG
AND QPLL.LIST_LINE_TYPE_CODE = 'PLL'
AND QLH_B.LIST_HEADER_ID = QPLL.LIST_HEADER_ID
AND QLH_B.LIST_HEADER_ID = QLH_TL.LIST_HEADER_ID
AND QLH_TL.LANGUAGE = 'US'
and QLH_B.ACTIVE_FLAG = 'Y'
AND NVL(QPLL.END_DATE_ACTIVE,SYSDATE) >= TO_DATE('01/10/2023','DD/MM/YYYY')
AND NVL(QLH_B.END_DATE_ACTIVE,SYSDATE) >= TO_DATE('01/10/2023','DD/MM/YYYY')