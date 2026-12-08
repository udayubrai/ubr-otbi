-- ============================================================
-- REPORT  : Purchase Orders Receipts (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : CMR_PURCHASE_ORDER_DTLS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 236.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
receipt-- 1500 qt
		-4600
		
invoice 1500
		+4600
		
		0
		select * from cmr_purchase_order_dtls where cmr_po_distribution_id=38001