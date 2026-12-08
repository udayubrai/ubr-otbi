-- ============================================================
-- REPORT  : Invoices Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 434.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Use Remit to address in configuration. For the commercial services and government services BUs use 1150 N. Alma School Road,MESA, AZ 85201.   




For US Parking Solutions BU use the PO Box 936599, Atlanta, GA 31193 address.  For CA Parking solutions use
 3480, Gilmore Way, Suite 300, Burnaby, BC V5G 4Y1 if the invoice is NOT in USD currency, if the invoice is in USD use PO Box 936615, Atlanta, GA 31193-6615


<?xdoxslt:sum(.//G_LINE[ITEM_NUMBER!='TARIFF']/EXTENDED_AMOUNT)?


PO Box 936599, Atlanta, GA 31193