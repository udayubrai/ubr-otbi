-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_MATERIAL_TXNS, INV_SERIAL_NUMBERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 168.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
TRANSACTION_ID=4237884
and INVENTORY_ITEM_ID=300000029934563

XX_1392-5610-00

SERIAL_NUMBER= 'MEL-1062'

SELECT SERIAL_NUMBER FROM INV_SERIAL_NUMBERS WHERE ISN.INVENTORY_ITEM_ID= ESI.INVENTORY_ITEM_ID AND ISN.LAST_TRANSACTION_ID IN select TRANSACTION_ID from INV_MATERIAL_TXNS where

TRANSACTION_SOURCE_TYPE_ID = 5 and

TRANSACTION_TYPE_ID = 44 AND 

WHERE SERIAL_NUMBER= 'MEL-1062'






select TRANSACTION_ID from INV_MATERIAL_TXNS where

TRANSACTION_SOURCE_TYPE_ID = 5 and

TRANSACTION_TYPE_ID = 44 and SUBINVENTORY_CODE='FGS_INV' order by LAST_UPDATE_DATE desc 
