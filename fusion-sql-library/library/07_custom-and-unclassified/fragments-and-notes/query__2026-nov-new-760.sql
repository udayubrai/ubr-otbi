-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 760.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
The transactions are not coming in date wise order-- 
Sales orders should not show in supply date
On hand is not showing for Work order columns, because of that Available qty is not calculated properly
Available qty should be calculated as a running qty value, add inbound qty and subtract outbound
Region values are not correct
Freight terms is showing code, we need values here
One sales order which is on 02/21/2026 was not showing in the list