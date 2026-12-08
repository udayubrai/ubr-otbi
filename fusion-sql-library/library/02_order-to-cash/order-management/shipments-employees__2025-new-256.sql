-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_V, HZ_PARTIES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 256@2025-01-13_231450 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  esi.ITEM_NUMBER     AS Item_Number
  , esi.DESCRIPTION   AS Item_Description
  , hp.party_name     AS Cuatomer_name
  , hp.party_number   AS Customer_Number
  , wnd.delivery_name AS Shipment_Number
  , wdd.Shipped_Quantity
FROM
  wsh_delivery_details wdd
  , wsh_delivery_assignments wda
  , wsh_new_deliveries wnd
  , hz_parties hp
  , EGP_SYSTEM_ITEMS_V esi
WHERE
  1                        =1
AND wdd.delivery_detail_id = wda.delivery_detail_id
AND wdd.SOLD_TO_PARTY_ID   = hp.party_id
  --AND wdd.customer_id = hza.PARTY_ID
AND wda.delivery_id       = wnd.delivery_id
AND wdd.inventory_item_id = esi.inventory_item_id
AND wdd.organization_id   = esi.organization_id