-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_B, HZ_PARTY_SITES, INV_ORG_PARAMETERS, WSH_DELIVERY_DETAILS
-- PARAMS  : :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/kCO Kill and fill .sql (last saved 2026-07-03)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       dha.source_order_system
       ||':'
       ||dha.source_order_id order_key
     , dha.header_id
     , dfla.fulfill_line_id
     , dfla.status_code
     , iop.integrated_system_code
     , iop.organization_code
     , dha.order_number
     , dla.display_line_number
       ||' - '
       ||dfla.fulfill_line_number line_number
     , wdd.delivery_detail_id
     , esi.item_number
     , dfla.ordered_qty quantity
     , doc.doc_id
     , dha.status_code header_status
     , (
              SELECT
                     dha1.order_number
              FROM   doo_headers_all dha1
              WHERE  dha1.source_order_system = dha.source_order_system
              AND    dha1.source_order_id     = dha.source_order_id
              AND    dha1.status_code         = 'DOO_DRAFT') draft_order
     , (hps.party_site_number
       ||'-'
       ||hps.party_site_name)  party_site
FROM   doo_fulfill_lines_all   dfla
     , doo_headers_all         dha
     , doo_lines_all           dla
     , inv_org_parameters      iop
     , wsh_delivery_details    wdd
     , egp_system_items_b      esi
     , doo_document_references doc
     , hz_party_sites          hps
WHERE  dha.header_id = dfla.header_id
       --and dha.submitted_flag = 'Y'
AND    iop.organization_id = dfla.fulfill_org_id
AND    dla.line_id         = dfla.line_id
ANd    dla.header_id       = dha.header_id
AND    NOT EXISTS
       (
              SELECT
                     1
              FROM   doo_headers_all dha1
              WHERE  dha1.source_order_system = dha.source_order_system
              AND    dha1.source_order_id     = dha.source_order_id
              AND    dha1.status_code         = 'DOO_APPROVAL_PENDING')
AND    dfla.status_code NOT IN ('CANCELED'
                              , 'CANCEL_PENDING'
                              , 'DOO_CANCEL_REQUESTED'
                              , 'CLOSED')
AND    dfla.actual_ship_date IS NULL
AND    dha.order_type_code IS NOT NULL
AND    wdd.source_shipment_id = NVL(dfla.split_from_fline_id,dfla.fulfill_line_id)
AND    doc.fulfill_line_id(+) = NVL(dfla.split_from_fline_id,dfla.fulfill_line_id)
AND    (
         :P_ORDER IS NULL
         OR dha.order_number = :P_ORDER)
AND    esi.inventory_item_id = dfla.inventory_item_id
AND    esi.organization_id   = iop.organization_id
AND    wdd.released_status   <> 'C'
AND    wdd.released_status   <> 'D'
AND    dfla.shippable_flag   = 'Y'
AND    (
         EXISTS
         (
                SELECT
                       1
                FROM   doo_fulfill_lines_all dfla1
                WHERE  dfla1.header_id   = dfla.header_id
                AND    dfla1.status_code ='CLOSED'
                AND    dfla1.actual_ship_date IS NOT NULL ) )
AND    (
         (
           dfla.status_code IN ('BACKORDERED'
                              , 'PARTIAL_BACK')
           AND iop.integrated_system_code ='ORA_RCS_IS_WMS')
         OR (
           dfla.status_code IN ('AWAIT_SHIP'
                              , 'BACKORDERED'
                              , 'PARTIAL_BACK')
           AND iop.integrated_system_code ='ORA_RCS_IS_INVMGMT')
         OR (
           dfla.status_code               ='AWAIT_SHIP'
           AND iop.integrated_system_code ='ORA_RCS_IS_3PL') )
AND    hps.party_site_id = dfla.ship_to_party_site_id