-- ============================================================
-- REPORT  : Purchase Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_PURCHASE_ORDER_DTLS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 237.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       card.*
from
       cmr_accr_reconc_headers crs
       , cmr_purchase_order_dtls cpod
       -- , cmr_rcv_transactions crt
       ,cmr_accr_reconc_dtls card
where
       1                             =1
AND    cpod.cmr_po_distribution_id   = crs.cmr_po_distribution_id
-- AND    crt.transaction_type          ='RECEIVE'
AND    crs.cmr_accr_reconc_header_id = card.cmr_accr_reconc_header_id
-- AND    card.cmr_rcv_transaction_id   = crt.cmr_rcv_transaction_id(+)
AND    cpod.po_number                = '320334054'
and    cpod.Line_Number              = '12'