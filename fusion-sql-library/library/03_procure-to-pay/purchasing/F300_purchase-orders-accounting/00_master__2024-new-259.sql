-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_AP_INVOICE_DTLS, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_TRANSACTIONS, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, INV_ORGANIZATION_DEFINITIONS_V, PO_DISTRIBUTIONS_ALL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_BU_NAME, :P_DESTINATION_TYPE, :P_FROM_TRX_DATE, :P_ORG, :P_SUPPLIER, :P_SUPPLIER_TYPE, :P_TO_TRX_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 259.sql (last saved 2025-07-28)
-- FAMILY  : F300 (master)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        bill_to_business_unit
        ,profit_center_business_unit
        ,receipt_number
        ,receipt_transaction_date
        ,purchase_order
        ,purchase_order_line
        ,purchase_order_schedule
        ,purchase_order_distribution
        ,accrual_account
        ,charge_account
        ,supplier
        ,supplier_site
        ,inventory_organization
        ,item
        ,item_description
        ,supplier_type
        ,total_receipt_value
        ,nonrecoverable_tax
        ,recoverable_tax
        ,destination_type_code
        ,accrual_adjustment_not_invoiced
        -- ,accrual_adjustment
        ,SUM(accrual_adjustment) accrual_adjustment
        ,item_price
        -- ,Invoice_Amt
        -- ,INVOICE_NUMBER
FROM
        (
                WITH header_status AS
                        (
                                SELECT
                                        purchaseorderdistribution.po_distribution_id
                                        ,purchaseorderdistribution.code_combination_id                                        AS code_combination_id
                                        ,purchaseorderdistribution.nonrecoverable_tax                                         AS nonrecoverable_tax
                                        ,purchaseorderdistribution.recoverable_tax                                            AS recoverable_tax
                                        ,purchasingdocumentheader.po_header_id                                                AS po_header_id
                                        ,purchasingdocumentheader.segment1                                                    AS segment
                                        ,(po_core_s.Get_order_total('TXN_LINE', purchasingdocumentline.po_line_id, 'N', 'N')) AS po_line_amount
                                        ,purchasingdocumentshipment.line_location_id
                                        ,document_status
                                        ,line_status
                                FROM
                                        po_distributions_all purchaseorderdistribution
                                        ,po_line_locations_all purchasingdocumentshipment
                                        ,po_lines_all purchasingdocumentline
                                        ,po_headers_all purchasingdocumentheader
                                WHERE
                                        (
                                                purchaseorderdistribution.line_location_id = purchasingdocumentshipment.line_location_id
                                        AND purchasingdocumentshipment.po_line_id          = purchasingdocumentline.po_line_id
                                        AND purchasingdocumentline.po_header_id            = purchasingdocumentheader.po_header_id
                                        AND line_status                                    = 'CLOSED FOR RECEIVING'
                                                -- and PurchasingDocumentHeader.segment1      = '320045147'
                                        ) )
                SELECT 
				
                        fabuv.bu_name bill_to_business_unit
                                ,fabuv1.bu_name profit_center_business_unit
                                ,crt.receipt_number receipt_number
                                ,crt.transaction_date receipt_transaction_date
                                ,cpod.po_number purchase_order
                                ,cpod.line_number purchase_order_line
                                ,cpod.shipment_number purchase_order_schedule
                                ,cpod.distribution_number purchase_order_distribution
                                ,gcc1.segment1 || '-' || gcc1.segment2 || '-' || gcc1.segment3 || '-' || gcc1.segment4 || '-' || gcc1.segment5 || '-' || gcc1.segment6 || '-' || gcc1.segment7 accrual_account
                                ,gcc.segment1 || '-' || gcc.segment2 || '-' || gcc.segment3 || '-' || gcc.segment4 || '-' || gcc.segment5 || '-' || gcc.segment6 || '-' || gcc.segment7 charge_account
                                ,psv.vendor_name supplier
                                ,pssv.party_site_name supplier_site
                                ,iodv.organization_name inventory_organization
                                ,esiv.item_number item
                                ,esiv.description item_description
                                ,psv.vendor_type_lookup_code supplier_type
                                ,SUM(Decode(card.invoice_distribution_id
                                , NULL, Nvl(event_accounted_amt, 0)
                                        , 0)) over
                                                   (
                                                           PARTITION BY crs.sold_to_business_unit_id
                                                                   ,crs.accrual_account_id
                                                                   ,crs.chart_of_accounts_id
                                                                   ,crs.cmr_po_distribution_id
                                                                   ,cpod.inventory_item_id
                                                                   ,cpod.uom_code
                                                   )
                        total_receipt_value
                        ,- hs.nonrecoverable_tax AS nonrecoverable_tax
                        ,hs.recoverable_tax      AS recoverable_tax
                        ,crs.destination_type_code
                        -- , NULL              AS Accrual_Adjustment
                        -- , NULL AS Item_Price
                        ,cpod.cmr_po_distribution_id
                        -- , sum (CRT.TRANSACTION_QUANTITY) over (partition by cpod.PO_HEADER_ID) transaction_qty
                        -- , cpod.price*CRT.TRANSACTION_QUANTITY Final_price
                        -- ,null as cmr_rcv_transaction_id
                        ,crs.cmr_accrual_amt + crs.AP_accrual_amt accrual_adjustment_not_invoiced
                        , CARD.EVENT_ACCOUNTED_AMT accrual_adjustment
                        -- , crs.cmr_accrual_amt accrual_adjustment
                        ,crs.cmr_accrual_amt - Nvl(- hs.nonrecoverable_tax, 0) item_price
                        -- , crt.transaction_type
                        -- ,cpod.cmr_po_distribution_id
                        -- ,nvl(caid.INVOICE_AMT,0) Invoice_Amt
                        -- ,caid.INVOICE_NUMBER
                from
                        cmr_accr_reconc_headers crs
                        ,cmr_accr_reconc_dtls card
                        ,cmr_purchase_order_dtls cpod
                        ,fun_all_business_units_v fabuv
                        ,fun_all_business_units_v fabuv1
                        ,gl_code_combinations gcc1
                        ,gl_code_combinations gcc
                        ,inv_organization_definitions_v iodv
                        ,poz_supplier_sites_v pssv
                        ,cmr_rcv_transactions crt
                        ,egp_system_items_vl esiv
                        ,poz_suppliers_v psv
                        ,header_status hs
                        -- ,CMR_AP_INVOICE_DTLS caid
                WHERE
                        1 = 1
                        -- AND    cpod.po_number ='320336175'
                        -- and cpod.Line_Number = '1'
                        -- and RECEIPT_NUMBER ='314'
                AND     crt.transaction_type(+)                                                                                      ='RECEIVE'
                AND     crs.cmr_accr_reconc_header_id                                                                             = card.cmr_accr_reconc_header_id
                AND     cpod.cmr_po_distribution_id                                                                               = crs.cmr_po_distribution_id
                AND     crs.sold_to_business_unit_id                                                                              = fabuv.bu_id
                AND     nvl(cpod.trade_org_profit_center_bu_id, cpod.deliver_to_business_unit_id)                                 = fabuv1.bu_id(                                          +)
                AND     card.cmr_rcv_transaction_id                                                                               = crt.cmr_rcv_transaction_id(                            +)
                AND     gcc1.code_combination_id(                                                                                                          +) = crs.accrual_account_id
                AND     gcc.code_combination_id(                                                                                                           +) = cpod.charge_account_id
                AND     cpod.inventory_item_id                                                                                    = esiv.inventory_item_id(+)
                AND     crs.inventory_organization_id                                                                             = esiv.organization_id(  +)
                AND     iodv.organization_id                                                                                      = crs.inventory_organization_id
                AND     psv.vendor_id                                                                                             = cpod.vendor_id
                AND     pssv.vendor_site_id                                                                                       = cpod.vendor_site_id
                AND     cpod.po_header_id                                                                                         = hs.po_header_id(    +)
                AND     cpod.po_line_location_id                                                                                  = hs.line_location_id(+)
                        -- and cpod.CMR_PO_DISTRIBUTION_ID=caid.CMR_PO_DISTRIBUTION_ID(+)
                        -- and crs.CMR_ACCRUAL_AMT > 0
                AND     (
                                (
                                        fabuv.bu_name) IN (:P_Bu_Name)
                        OR coalesce(:P_Bu_Name, NULL) IS NULL )
                AND     (
                                (
                                        psv.vendor_name) IN (:P_Supplier)
                        OR coalesce(:P_Supplier, NULL) IS NULL )
                AND     (
                                (
                                        psv.vendor_type_lookup_code) IN (:P_Supplier_Type)
                        OR coalesce(:P_Supplier_Type, NULL) IS NULL )
                AND     (
                                (
                                        iodv.organization_name) IN (:P_Org)
                        OR coalesce(:P_Org, NULL) IS NULL )
                AND     (
                                (
                                        trunc(crt.transaction_date)) BETWEEN nvl(:P_FROM_Trx_DATE, trunc(crt.transaction_date))
                        AND nvl(:P_TO_TRX_DATE, trunc(crt.transaction_date))
                        OR crt.transaction_date IS NULL )
                AND     (
                                (
                                        crs.destination_type_code) IN (:P_DESTINATION_TYPE)
                        OR coalesce(:P_DESTINATION_TYPE, NULL) IS NULL )
                
                UNION all
                
                SELECT 
                        fabuv.bu_name bill_to_business_unit
                                ,fabuv1.bu_name profit_center_business_unit
                                ,caid.INVOICE_NUMBER receipt_number
                                ,caid.INVOICE_CREATION_DATE receipt_transaction_date
                                ,cpod.po_number purchase_order
                                ,cpod.line_number purchase_order_line
                                ,cpod.shipment_number purchase_order_schedule
                                ,cpod.distribution_number purchase_order_distribution
                                ,gcc1.segment1 || '-' || gcc1.segment2 || '-' || gcc1.segment3 || '-' || gcc1.segment4 || '-' || gcc1.segment5 || '-' || gcc1.segment6 || '-' || gcc1.segment7 accrual_account
                                ,gcc.segment1 || '-' || gcc.segment2 || '-' || gcc.segment3 || '-' || gcc.segment4 || '-' || gcc.segment5 || '-' || gcc.segment6 || '-' || gcc.segment7 charge_account
                                ,psv.vendor_name supplier
                                ,pssv.party_site_name supplier_site
                                ,iodv.organization_name inventory_organization
                                ,esiv.item_number item
                                ,esiv.description item_description
                                ,psv.vendor_type_lookup_code supplier_type
                                ,SUM(Decode(card.invoice_distribution_id
                                , NULL, Nvl(event_accounted_amt, 0)
                                        , 0)) over
                                                   (
                                                           PARTITION BY crs.sold_to_business_unit_id
                                                                   ,crs.accrual_account_id
                                                                   ,crs.chart_of_accounts_id
                                                                   ,crs.cmr_po_distribution_id
                                                                   ,cpod.inventory_item_id
                                                                   ,cpod.uom_code
                                                   )
                        total_receipt_value
                        ,- hs.nonrecoverable_tax nonrecoverable_tax
                        ,hs.recoverable_tax recoverable_tax
                        ,crs.destination_type_code destination_type_code
                        -- , NULL              AS Accrual_Adjustment
                        -- , NULL AS Item_Price
                        ,cpod.cmr_po_distribution_id cmr_po_distribution_id
                        -- , sum (CRT.TRANSACTION_QUANTITY) over (partition by cpod.PO_HEADER_ID) transaction_qty
                        -- , cpod.price*CRT.TRANSACTION_QUANTITY Final_price
                        -- ,card.cmr_rcv_transaction_id cmr_rcv_transaction_id
                        ,trunc(crs.cmr_accrual_amt,1) + trunc(crs.AP_accrual_amt,1) accrual_adjustment_not_invoiced
                        ,nvl(caid.INVOICE_AMT,0) accrual_adjustment
                        -- , crs.cmr_accrual_amt accrual_adjustment
                        ,crs.cmr_accrual_amt - Nvl(- hs.nonrecoverable_tax, 0) item_price
                        -- , crt.transaction_type
                        -- ,cpod.cmr_po_distribution_id
                        -- ,nvl(caid.INVOICE_AMT,0) Invoice_Amt
                        -- ,caid.INVOICE_NUMBER
                from
                        cmr_accr_reconc_headers crs
                        ,cmr_purchase_order_dtls cpod
                        ,cmr_accr_reconc_dtls card
                        ,CMR_AP_INVOICE_DTLS caid
                        ,fun_all_business_units_v fabuv
                        ,fun_all_business_units_v fabuv1
                        ,gl_code_combinations gcc1
                        ,gl_code_combinations gcc
                        ,poz_suppliers_v psv
                        ,poz_supplier_sites_v pssv
                        ,inv_organization_definitions_v iodv
                        ,egp_system_items_vl esiv
                        ,header_status hs
                where
                        1                           =1
                AND     cpod.cmr_po_distribution_id = crs.cmr_po_distribution_id
                and     cpod.CMR_PO_DISTRIBUTION_ID =caid.CMR_PO_DISTRIBUTION_ID
                        -- AND    cpod.po_number ='320336175'
                        -- and cpod.Line_Number = '1'
                AND     crs.cmr_accr_reconc_header_id                                                               = card.cmr_accr_reconc_header_id
                AND     crs.sold_to_business_unit_id                                                                = fabuv.bu_id
                AND     nvl(cpod.trade_org_profit_center_bu_id, cpod.deliver_to_business_unit_id)                   = fabuv1.bu_id(+)
                AND     gcc1.code_combination_id(                                                                +) = crs.accrual_account_id
                AND     gcc.code_combination_id(                                                                 +) = cpod.charge_account_id
                AND     psv.vendor_id                                                                               = cpod.vendor_id
                AND     pssv.vendor_site_id                                                                         = cpod.vendor_site_id
                AND     iodv.organization_id                                                                        = crs.inventory_organization_id
                AND     cpod.inventory_item_id                                                                      = esiv.inventory_item_id(+)
                AND     crs.inventory_organization_id                                                               = esiv.organization_id(  +)
                AND     cpod.po_header_id                                                                           = hs.po_header_id(       +)
                AND     cpod.po_line_location_id                                                                    = hs.line_location_id(   +)
                and     crs.invoice_qty                                                                             !=0
                AND     caid.INVOICE_DISTRIBUTION_TYPE                                                              = 'ACCRUAL' )
where
        accrual_adjustment_not_invoiced != 0
       and purchase_order='380000019'
	   -- and purchase_order_line='1'
group by
        bill_to_business_unit
        ,profit_center_business_unit
        ,receipt_number
        ,receipt_transaction_date
        ,purchase_order
        ,purchase_order_line
        ,purchase_order_schedule
        ,purchase_order_distribution
        ,accrual_account
        ,charge_account
        ,supplier
        ,supplier_site
        ,inventory_organization
        ,item
        ,item_description
        ,supplier_type
        ,total_receipt_value
        ,nonrecoverable_tax
        ,recoverable_tax
        ,destination_type_code
        ,accrual_adjustment_not_invoiced
        ,item_price
        -- ,Invoice_Amt
        -- ,INVOICE_NUMBER
ORDER BY
        PURCHASE_ORDER
        , PURCHASE_ORDER_LINE