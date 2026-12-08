-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_EXCEPTIONS, WSH_PICKING_BATCHES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 38.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       WPB.BATCH_ID
     , WPB.PICKING_BATCH_NAME
     , WPB.REQUEST_ID
     , WPB.ACTUAL_SHIP_DATE
     , WPB.SOURCE_LINE_TYPE
	 , WE.MESSAGE
	 , WE.STATUS
	 , WE.DELIVERY_DETAIL_ID
	 , WE.INVENTORY_ITEM_ID
	 , WE.UNIT_OF_MEASURE
	 , WE.QUANTITY
from
       WSH_PICKING_BATCHES WPB
     , WSH_EXCEPTIONS      WE
where
       WPB.BATCH_ID=WE.BATCH_ID
       AND WPB.CREATION_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE