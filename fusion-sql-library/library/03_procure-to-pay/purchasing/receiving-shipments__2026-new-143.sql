-- ============================================================
-- REPORT  : Receiving Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 143.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : receiving, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  IOP.ORGANIZATION_CODE
FROM INV_ORG_PARAMETERS  IOP
  , RCV_SHIPMENT_HEADERS RSH
WHERE 1                 =1
AND RSH.ORGANIZATION_ID = IOP.ORGANIZATION_ID
ORDER BY 1
---------------
SELECT DISTINCT
  SEGMENT1
FROM PO_HEADERS_ALL
WHERE 1                  =1
AND PHA.TYPE_LOOKUP_CODE = 'STANDARD'
ORDER BY 1
-------------------
SELECT DISTINCT
  EGP.ITEM_NUMBER
FROM EGP_SYSTEM_ITEMS_VL EGP
  , PO_LINES_ALL         PLA
WHERE 1              =1
AND PLA.ITEM_ID      = EGP.INVENTORY_ITEM_ID
AND EGP.MASTER_ORG_ID= EGP.ORGANIZATION_ID
ORDER BY 1
--------------------
SELECT DISTINCT
  RECEIPT_NUM
FROM RCV_SHIPMENT_HEADERS
ORDER BY 1