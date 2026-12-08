-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 170.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
,REPLACE(PO_BIP_HELPER.get_ordered_display(Header.PO_HEADER_ID,'0','DRAFT','H',Header.CURRENCY_CODE),',','') + REPLACE(PO_BIP_HELPER.get_global_attr('TOTALTAX'),',','') AS  XXTotalWithTax

,REPLACE(PO_BIP_HELPER.get_global_attr('TOTALTAX'),',','') AS  XXTotalTax


PO310000017--300000005986422 with TAX Lines