-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS_V, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_BU_NAME, :P_CH_END, :P_CH_START, :P_CUR, :P_END, :P_ITEM_NAME, :P_START, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 2.sql (last saved 2026-11-13)
-- FAMILY  : F375 (master)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date        Programmer           Change Req#  Description
--* ----------  -------------------  ----------   -------------------------------------------------------*
--* 01 Jan 2026 Uday 								New Report	
--* ----------  ------------ ------  ------------ -------------------------------------------------------*
select
         FABU.BU_NAME        AS Business_Unit
       , QPL.NAME            AS Price_List_Name
       , QPL.DESCRIPTION     AS Description
       , qpl.status_code     AS Price_List_Status
       , QPL.START_DATE      AS Start_Date_Header_Level
       , QPL.END_DATE        AS End_Date_Header_Level
       , ESIB.ITEM_NUMBER    AS Item_Number
       , esib.description    item_desc
       , uom.UNIT_OF_MEASURE AS UOM_Code
       , 'Y'                 AS Primary_Pricing_UOM
       , QPLC.BASE_PRICE     AS Base_Price
       , QPL.CURRENCY_CODE   AS Currency
       , QPLC.START_DATE     AS Start_Date
       , QPLC.END_DATE       AS End_Date
       , QPLC.CREATED_BY
       , QPLC.CREATION_DATE
       , QPLC.LAST_UPDATED_BY
       , QPLC.LAST_UPDATE_DATE
       , QPLC.CAN_ADJUST_FLAG
       , QPL.PRICE_LIST_ID
       , QCD.PRICE_TYPE_CODE
       , QCD.CHARGE_TYPE_CODE
       , QCD.CHARGE_SUBTYPE_CODE
       , QCD.NAME        DEFINITIONS_NAME
       , QCD.DESCRIPTION DEFINITIONS_DESCRIPTION
       , QPLI.PRICE_LIST_ITEM_ID
       , QPLC.PRICE_PERIODICITY_CODE
       , QPL.CHARGE_DEFINITION_ID
	   , ESIB.SALES_PRODUCT_TYPE
	   
FROM     QP_PRICE_LIST_CHARGES    QPLC
       , INV_ORG_PARAMETERS_V     IOP
       , FUN_ALL_BUSINESS_UNITS_V FABU
       , EGP_SYSTEM_ITEMS_V       ESIB
       , QP_PRICE_LIST_ITEMS      QPLI
       , QP_PRICE_LISTS_VL        QPL
       , INV_UNITS_OF_MEASURE_vl  uom
       , QP_CHARGE_DEFINITIONS_VL QCD
WHERE    1                       =1
and      uom.UOM_CODE            =QPLI.PRICING_UOM_CODE
AND      QPL.PRICE_LIST_ID       = QPLI.PRICE_LIST_ID
AND      QPLI.ITEM_ID            = ESIB.INVENTORY_ITEM_ID
AND      QPL.ORG_ID              = FABU.BU_ID
AND      ESIB.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
AND      FABU.BU_ID              = IOP.BUSINESS_UNIT_ID
AND      QPLI.PRICE_LIST_ITEM_ID = QPLC.PARENT_ENTITY_ID(+)
AND      QPL.CHARGE_DEFINITION_ID= qcd.CHARGE_DEFINITION_ID
-- AND      QPL.STATUS_CODE         = 'APPROVED'
AND      (
           (
             :p_start is null
             and :p_end is null)
           or(
             (
               :p_start is not null
               and :p_end is not null)
             and (
               NVL(QPL.END_DATE,SYSDATE) between :p_start and :p_end)))
AND      (
           (
             :p_ch_start is null
             and :p_ch_end is null)
           or (
             (
               :p_ch_start is not null
               and :p_ch_end is not null)
             and (
               NVL(QPLc.END_DATE,SYSDATE) between :p_ch_start and :p_ch_end)))
AND      (
           FABU.BU_NAME in(:P_BU_NAME)
           OR COALESCE(:P_BU_NAME,NULL)IS NULL )
AND      (
           ESIB.ITEM_NUMBER in(:P_ITEM_NAME)
           OR COALESCE(:P_ITEM_NAME,NULL)IS NULL )
AND      (
           QPL.CURRENCY_CODE in(:P_cur)
           OR COALESCE(:P_cur,NULL)IS NULL )
AND      (
           QPL.status_code in(:P_status)
           OR COALESCE(:P_status,NULL)IS NULL )
order by FABU.BU_NAME
       , ESIB.ITEM_NUMBER