-- ============================================================
-- REPORT  : Invoices (otbi-logical-sql)
-- MODULE  : 07_custom-and-unclassified / otbi-logical-sql
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 339@2025-02-19_200948 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select	 "AP_INVOICES_ALL"."INVOICE_NUM" as "INVOICE_NUM",
	 "AP_INVOICES_ALL"."INVOICE_AMOUNT" as "INVOICE_AMOUNT",
	 "AP_INVOICE_LINES"."LINE_NUMBER" as "LINE_NUMBER",
	 "AP_INVOICE_LINES"."ITEM_DESCRIPTION" as "ITEM_DESCRIPTION" 
 from	"FUSION"."AP_INVOICE_LINES" "AP_INVOICE_LINES",
	"FUSION"."AP_INVOICES_ALL" "AP_INVOICES_ALL" 
 where   "AP_INVOICES_ALL"."INVOICE_ID"="AP_INVOICE_LINES"."INVOICE_ID"