-- ============================================================
-- REPORT  : Items Approvals (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS_V
-- PARAMS  : :P_BU_NAME, :P_ITEM_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 413.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : items, approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date        Programmer           Change Req#  Description
--* ----------  -------------------  ----------   -------------------------------------------------------*
--* 02 Jan 2024 Bhavana New Report	
--* ----------  ------------ ------  ------------ -------------------------------------------------------*
select
  'CREATE'                        AS "OPERATION"
  , QPL.PRICE_LIST_ID             AS Source_Price_List_ID
  , QPL.NAME                      AS Price_List_Name
  , FABU.BU_NAME                  AS Business_Unit
  , QPL.DESCRIPTION               AS Description
  , QPL.START_DATE                AS Start_Date_Header_Level
  , QPL.END_DATE                  AS End_Date_Header_Level
  , 'Active'                      AS Price_List_Status
  , QPL.CURRENCY_CODE             AS Currency
  , QPLI.PRICE_LIST_ITEM_ID       AS Source_Price_List_Item_ID
  , NULL                          AS Item_Level
  , NULL                          AS Catalog_Name
  , ESIB.ITEM_NUMBER              AS Item_Number
  , ESIB.PRIMARY_UOM_CODE         AS UOM_Code
  , 'Y'                           AS Primary_Pricing_UOM
  , QPLC.CALCULATION_METHOD_CODE  AS METHOD_CODE
  , QPLC.BASE_PRICE               AS Base_Price
  , QPLC.START_DATE               AS Start_Date
  , QPLC.END_DATE                 AS End_Date
  , NULL                          AS CUSTOMER_ITEM_ID
  , QPLI.PRIMARY_PRICING_UOM_FLAG AS PRIMARY_UOM_FLAG
  , QPLI.STRUCTURE_DATE           AS REVISION_DATE
FROM
  QP_PRICE_LIST_CHARGES QPLC
  , INV_ORG_PARAMETERS_V IOP
  , FUN_ALL_BUSINESS_UNITS_V FABU
  , EGP_SYSTEM_ITEMS_V ESIB
  , QP_PRICE_LIST_ITEMS QPLI
  , QP_PRICE_LISTS_VL QPL
WHERE
  1                            =1
AND QPL.PRICE_LIST_ID          = QPLI.PRICE_LIST_ID
AND QPLI.ITEM_ID               = ESIB.INVENTORY_ITEM_ID
AND QPL.ORG_ID                 = FABU.BU_ID
AND ESIB.ORGANIZATION_ID       = IOP.ORGANIZATION_ID
AND FABU.BU_ID                 = IOP.BUSINESS_UNIT_ID
AND QPLI.PRICE_LIST_ITEM_ID    = QPLC.PARENT_ENTITY_ID(+)
AND QPL.STATUS_CODE            = 'APPROVED'
AND NVL(QPLC.END_DATE,SYSDATE) >= TO_DATE('01/10/2023','DD/MM/YYYY')
AND NVL(QPL.END_DATE,SYSDATE)  >= TO_DATE('01/10/2023','DD/MM/YYYY')
AND (
    FABU.BU_NAME in(:P_BU_NAME)
  OR COALESCE(:P_BU_NAME,NULL)IS NULL )
AND (
    ESIB.ITEM_NUMBER in(:P_ITEM_NAME)
  OR COALESCE(:P_ITEM_NAME,NULL)IS NULL )
  order by FABU.BU_NAME, ESIB.ITEM_NUMBER
  
  -- /Custom/Savola Reports/Pricing/SFC Price List Details Report.xdo 	