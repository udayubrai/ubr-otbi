-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : HZ_LOCATIONS, RCV_SHIPMENT_HEADERS, WSH_DELIVERY_ASSIGNMENTS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 948.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : Packing Slip Data Model
MODULE : Shiiping
PURPOSE:
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   12/07/24      UDAY BHASKAR           INITIAL VERSION 1.0
***************************************************************************/
select
  wnd.ORGANIZATION_ID
  ,po_bip_helper.get_formatted_address(loc1.city, loc1.address2, loc1.address3, loc1.address4, loc1.address1, loc1.postal_code, loc1.province, loc1.state, loc1.county, loc1.floor_number, loc1.building, loc1.country, '', '', '', '', '', 'N') SHIP_TO_ADDRESS1
  ,po_bip_helper.get_formatted_address(loc2.city, loc2.address2, loc2.address3, loc2.address4, loc2.address1, loc2.postal_code, loc2.province, loc2.state, loc2.county, loc2.floor_number, loc2.building, loc2.country, '', '', '', '', '', 'N') Bill_TO_ADDRESS1
  , wnd.ultimate_dropoff_location_id
  ,wnd.seal_code seal_number
  , nvl(wnd.actual_ship_date, wnd.initial_pickup_date) shipment_date
  ,rsh.ATTRIBUTE2 carrier
  ,rsh.SHIPMENT_NUM "Order"
  ,rsh.ATTRIBUTE_DATE2 ETD
  ,rsh.ATTRIBUTE_DATE3 ETA
  ,rsh.Attribute3 Trailer
  ,NULL "Load"
  ,NULL "Vessel"
  ,NULL "Port"
  ,NULL "Trailer Size"
  ,NULL "Booking"
  ,NULL "Pro"
From
  hz_locations loc1
  , hz_locations loc2
  , wsh_new_deliveries wnd
  , rcv_shipment_headers rsh
  , (
    SELECT
      wdd.bill_to_location_id bill_to_location_id
      , wdd.delivery_detail_id delivery_detail_id
      , wdd.bill_to_contact_id contact_id
      , wdd.bill_to_party_id
      , wdd.bill_to_party_site_id
    FROM
      wsh_delivery_details wdd
      , wsh_delivery_assignments wda
    WHERE
      wdd.delivery_detail_id = wda.delivery_detail_id
    AND ROWNUM               < 2 ) bill_to
where
  1                      =1
AND loc1.location_id     = wnd.ultimate_dropoff_location_id
AND loc2.location_id (                             +) = bill_to.bill_to_location_id
AND wnd.SOURCE_HEADER_ID = rsh.SHIPMENT_HEADER_ID (+)
AND rsh.SHIPMENT_NUM     = '4001'