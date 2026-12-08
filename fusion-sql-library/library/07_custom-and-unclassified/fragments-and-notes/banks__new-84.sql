-- ============================================================
-- REPORT  : Banks (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 84.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdofx:if (NETBANKAMT_AMOUNT-NETGLAMT_AMOUNT >0 
AND (PLASTICVARAMT_PLASTIC_VAR <0) then ((-(NETBANKAMT_AMOUNT-NETGLAMT_AMOUNT))+(PLASTICVARAMT_PLASTIC_VAR)) )end if?>