-- ============================================================
-- REPORT  : Customers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 290.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Subscription Number
Subscription Product Puid
Subscription Serial Number
Subscription Lot Number
Subscription ID
Product Line
Product Name
Order Number
Product Number
Customer Number
Customer Name
Subscription Description
Creation Date
Business Unit Name
Subscription Profile Name


SELECT distinct oss.subscription_number SubscriptionNumber,

OSP.SUBSCRIPTION_PRODUCT_ID SubscriptionProductPuid,

osp.EXTN_ATTRIBUTE_CHAR003 SubscriptionSerial_c,

osp.EXTN_ATTRIBUTE_CHAR004 SubscriptionLot_c,

osp.EXTN_ATTRIBUTE_CHAR005 ProductLine_c
 