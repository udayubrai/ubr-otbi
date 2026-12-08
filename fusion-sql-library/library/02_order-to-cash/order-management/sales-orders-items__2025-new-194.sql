-- ============================================================
-- REPORT  : Sales Orders Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES, FUN_ALL_BUSINESS_UNITS_V, INV_UOMINTERCLASS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_LINE_NUMBER, :P_ORDER_NUMBER, :P_TRUCK_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 194@2024-10-23_134519 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
regexp_replace(no_of_truck, '[^.]+\.(.*)$', '0.\1')Residue_QTY
 -- regexp_replace(no_of_truck,0)Residue_QTY
,trunc(no_of_truck)no_of_truck_CAPACITY
-- ,substr(to_char(no_of_truck),instr(to_char(no_of_truck),'.')+1,3)Residue_QTY
-- (trim(regexp_replace(no_of_truck, '[^.]+\.(.*)$','0.\1')))Residue_QTY
-- (substr(no_of_truck,1,instr(no_of_truck,'.',1)-1))no_of_truck_CAPACITY
,PER_TRUCK_QTY
,order_number
,ITEM_NUMBER
,ATTRIBUTE_NUMBER1
,ORDERED_UOM
,no_of_truck
,FULFILL_LINE_NUMBER
,ORDERED_QTY
FROM(
select 
(A.quantity_conversion/A.ATTRIBUTE_NUMBER1)no_of_truck
-- ,TRUNC((A.quantity_conversion/A.ATTRIBUTE_NUMBER1))no_of_truck_SPLIT
-- ,((A.quantity_conversion/A.ATTRIBUTE_NUMBER1)-(TRUNC((A.quantity_conversion/A.ATTRIBUTE_NUMBER1))))DECIMAL_VAL
,CASE WHEN (A.quantity_conversion/A.ATTRIBUTE_NUMBER1)<10 THEN
A.TWENTY_FTTRUCK
WHEN (A.quantity_conversion/A.ATTRIBUTE_NUMBER1)>10 THEN
A.FOURTY_FTTRUCK
END PER_TRUCK_QTY
-- ,(A.ORDERED_QTY*1.25)ORDERED_QTY
,A.order_number
,A.ITEM_NUMBER
,A.ATTRIBUTE_NUMBER1
,A.ORDERED_UOM
,A.FULFILL_LINE_NUMBER
,A.ORDERED_QTY
FROM
(
SELECT
  dha.order_number
  -- ,dla.line_number
  ,dfla.FULFILL_LINE_NUMBER
  ,DLA.ORDERED_QTY
  , dla.ORDERED_UOM
  -- ,dla.inventory_item_id
  ,
  case
  when
    dla.ORDERED_UOM ='BAG'
  THEN
    (DLA.ORDERED_QTY*NVL((select case when to_uom_CODE='KG'THEN (conversion_rate/1000)END from INV_UOMINTERCLASS_V inv where inv.inventory_item_id=dla.inventory_item_id ),1))
  else
    DLA.ORDERED_QTY
  end quantity_conversion
  ,ESIV.ITEM_NUMBER
  ,eff.ATTRIBUTE_NUMBER1
  ,(
    SELECT
      MEANING
    FROM
      FND_LOOKUP_VALUES
    WHERE
      LOOKUP_CODE='20FTTRUCK'
    AND LANGUAGE ='US')TWENTY_FTTRUCK
  ,(
    SELECT
      MEANING
    FROM
      FND_LOOKUP_VALUES
    WHERE
      LOOKUP_CODE='40FTTRUCK'
    AND LANGUAGE ='US')FOURTY_FTTRUCK
 ,( SELECT
      LOOKUP_CODE
    FROM
      FND_LOOKUP_VALUES
    WHERE
      LOOKUP_type='SFC_TRUCK_CAPACITY'
    AND LANGUAGE ='US'
	and rownum=1)TRUCK_TYPE
   -- dha.*
FROM
  doo_headers_all dha
  ,doo_lines_all dla
  , doo_fulfill_lines_all dfla
  ,EGP_SYSTEM_ITEMS_V ESIV
  , ego_item_eff_b EFF
  	 ,fun_all_business_units_v houft
WHERE 1=1
	   -- AND dha.ORG_ID = houft.BU_ID
and  dha.header_id                   =dla.header_id
and dla.line_id                   =dfla.line_id
AND dla.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
AND dla.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
and EFF.INVENTORY_ITEM_ID (+)     =ESIV.INVENTORY_ITEM_ID
and EFF.ORGANIZATION_ID (  +)     =ESIV.ORGANIZATION_ID
and eff.ACD_TYPE (         +)     ='PROD'
and EFF.CONTEXT_CODE (     +)     ='Order Management Attributes'
-- and dha.SUBMITTED_FLAG            ='Y'
and eff.ATTRIBUTE_NUMBER1 is not null
  -- and dla.inventory_item_id=100000001985458
-- and dha.order_number='11205'
-- and ESIV.ITEM_NUMBER='60120'
	   	 AND (
      houft.BU_NAME  IN (:P_BUSINESS_UNIT)
  OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
  AND (
  (
  dfla.FULFILL_LINE_NUMBER) IN (:P_line_number)
  OR COALESCE(:P_line_number, NULL) IS NULL )
  AND (
  (
  dha.order_number ) IN (:P_order_number)
  OR COALESCE(:P_order_number, NULL) IS NULL )
  )A
  WHERE 1=1
  AND (
  (
  A.TRUCK_TYPE ) IN (:P_TRUCK_TYPE)
  OR COALESCE(:P_TRUCK_TYPE, NULL) IS NULL )
  )