-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 676.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    select
      RT.*,RSH.RECEIPT_NUM
    FROM
      ------Reciepts
      RCV_SHIPMENT_HEADERS RSH
    , RCV_SHIPMENT_LINES   RSL
      ---,INV_MATERIAL_TXNS x
    , RCV_TRANSACTIONS RT
      ----------Supplier
    -- , vend_infor psv
      ---,HZ_PARTIES HZ
      ------Purchase order
    , PO_HEADERS_ALL           PO
    , PO_LINES_all             PL
    , po_line_locations_all    PLL
    , FUN_ALL_BUSINESS_UNITS_V BUS
    where
      1                         =1
      AND RSL.ROUTING_HEADER_ID = 2 -- Inspection Required
      AND RT.TRANSACTION_TYPE   = 'RECEIVE'
      AND RSH.SHIPMENT_HEADER_ID= RSL.SHIPMENT_HEADER_ID
      AND RT.shipment_header_id = RSH.SHIPMENT_HEADER_ID
      AND RT.SHIPMENT_LINE_ID   = RSL.SHIPMENT_LINE_ID
      AND RT.PO_HEADER_ID       = PO.po_header_id
      and RT.PO_HEADER_ID       = PL.po_header_id
      and RT.PO_LINE_ID         = PL.po_line_id
      AND PO.PRC_BU_ID          = BUS.BU_ID
      ---AND rsh.vendor_id = supplier.vendor_id
      -- AND PO.VENDOR_ID              = PSV.VENDOR_ID
      -- AND PO.VENDOR_SITE_ID         = PSV.VENDOR_SITE_ID
      AND PO.PO_HEADER_ID           = RSL.PO_HEADER_ID
      AND PL.PO_LINE_ID             = RSL.PO_LINE_ID
      AND PO.PO_HEADER_ID           = PL.PO_HEADER_ID
      AND PL.po_line_id             = PLL.po_line_id
      AND PL.po_header_id           = PLL.po_header_id
      AND RT.PO_LINE_LOCATION_ID    = PLL.LINE_LOCATION_ID
      AND RSH.RECEIPT_NUM IS NOT NULL
	  and PO.segment1='PUS16633'
	  -- and RT.transaction_id = 4123833