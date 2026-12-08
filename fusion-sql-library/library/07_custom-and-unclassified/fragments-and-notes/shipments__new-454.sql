-- ============================================================
-- REPORT  : Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 454.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WND Delivery_id ---headers

WDA Delivery_id, Delivery_detail_id 

WDD Delivery_detail_id ---lines details


and WDD.delivery_detail_id = wda.delivery_detail_id
and wda.deliver_id = wnd.deliver_id