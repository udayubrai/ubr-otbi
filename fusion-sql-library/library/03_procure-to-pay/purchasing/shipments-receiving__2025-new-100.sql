-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, EGP_SYSTEM_ITEMS_V, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 100@2025-01-09_194448 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  NULL                   AS Ship_To_Address
  , PSV.VENDOR_NAME      AS Vendor_Contact
  , PSV.SEGMENT1         as VENDOR_NO
  , NULL                 AS Vendor_Phone
  , PSS.VENDOR_SITE_CODE as VENDOR_SITE
  , PHA.SEGMENT1         as PO_NUMBER
  , RCT.TRANSACTION_DATE AS Date_Received
  , (
    select distinct
      invoice_num
    from
      Ap_invoices_all AP
      ,Ap_invoice_lines_all AILA
    where
      Ap.invoice_id                 = AILA.invoice_id
    and AILA.po_header_id           = PHA.PO_HEADER_ID
    and AILA.po_line_id             = PLA.po_line_id
    and AILA.po_line_location_id    = plla.line_location_id
    and AP.INVOICE_TYPE_LOOKUP_CODE = 'DEBIT'
    and ROWNUM                      = 1) Invoice_Number
  , NULL AS NCMR_Number ---RTV Dff ( NCMR under additional information)
  , ESI.ITEM_NUMBER
  , REPLACE(REPLACE(nvl(ESI.DESCRIPTION,pla.ITEM_DESCRIPTION),CHR(13),''),CHR(10),'') as ITEM_DESCRIPTION
  , pla.po_line_id
  , pla.line_status
  , pla.QUANTITY line_qty
  , plla.QUANTITY line_loc_qty
  , pla.UOM_CODE
  , nvl(pla.UNIT_PRICE , RCT.PO_UNIT_PRICE) PO_UNIT_PRICE
  , nvl((plla.QUANTITY * nvl(pla.UNIT_PRICE , RCT.PO_UNIT_PRICE)),RCT.AMOUNT)AMOUNT
  , RCT.CURRENCY_CODE
  , RCT.CURRENCY_CONVERSION_RATE
  , RCT.CURRENCY_CONVERSION_DATE
  , IOP.ORGANIZATION_CODE
  -- , RCT.TRANSACTION_ID
  , RCT.TRANSACTION_TYPE
  , RSH.SHIPMENT_NUM
  , RSH.RECEIPT_NUM
  , RCT.DESTINATION_TYPE_CODE
  , p_rct.quantity received_qty
  , RCT.SUBINVENTORY
  , RCT.QUANTITY
  , plla.QUANTITY_RECEIVED Total_Qty_Rcvd
  , RCT.COMMENTS
  , RCT.RMA_REFERENCE
  , RSH.BILL_OF_LADING
  , RSH.PACKING_SLIP
  , RSH.SHIPPED_DATE
  , RSH.WAYBILL_AIRBILL_NUM
  , plla.QUANTITY_ACCEPTED
  ,plla.QUANTITY_REJECTED
  ,plla.QUANTITY_BILLED
  ,plla.QUANTITY_CANCELLED
  , pla.LINE_NUM
from
  RCV_TRANSACTIONS RCT
  , RCV_TRANSACTIONS p_RCT
  , EGP_SYSTEM_ITEMS_V ESI
  , INV_ORG_PARAMETERS IOP
  , POZ_SUPPLIER_SITES_V PSS
  , POZ_SUPPLIERS_V PSV
  , PO_HEADERS_ALL PHA
  , PO_lines_ALL PlA
  , po_line_locations_all plla
  , RCV_SHIPMENT_HEADERS RSH
  , RCV_SHIPMENT_LINES RSL
where
  1                          =1
-- AND plla.prc_bu_id           = bu_Prc.bu_id
and rct.PARENT_TRANSACTION_ID= p_rct.TRANSACTION_ID(+)
and RCT.VENDOR_ID            = PSV.VENDOR_ID
and RCT.VENDOR_SITE_ID       = PSS.VENDOR_SITE_ID
and RCT.PO_HEADER_ID         = PHA.PO_HEADER_ID
and RCT.PO_LINE_ID           = PLA.PO_LINE_ID
and PHA.PO_HEADER_ID         = PLA.PO_HEADER_ID
and RCT.PO_LINE_LOCATION_ID  = PLLA.LINE_LOCATION_ID
and PLA.PO_LINE_ID           = PLLA.PO_LINE_ID
and PLA.PO_HEADER_ID         = PLLA.PO_HEADER_ID
and RCT.SHIPMENT_HEADER_ID   = RSH.SHIPMENT_HEADER_ID
and RCT.ORGANIZATION_ID      = IOP.ORGANIZATION_ID
and IOP.ORGANIZATION_ID      = ESI.ORGANIZATION_ID(  +)
and RSL.ITEM_ID              = ESI.INVENTORY_ITEM_ID(+)
and RCT.SHIPMENT_LINE_ID     = RSL.SHIPMENT_LINE_ID
and RCT.SHIPMENT_HEADER_ID   = RSL.SHIPMENT_HEADER_ID
and RSH.SHIPMENT_HEADER_ID   = RSL.SHIPMENT_HEADER_ID
and RCT.TRANSACTION_TYPE     = 'RETURN TO VENDOR'
AND PHA.SEGMENT1             =  'N100006'
-- and (
    -- bu.bu_name in (:P_Proc_BU)
  -- OR coalesce(:P_Proc_BU, NULL) IS NULL ) 