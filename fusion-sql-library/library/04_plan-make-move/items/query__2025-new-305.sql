-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 305@2025-02-04_110322 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct inventory_item_id FROM EGP_SYSTEM_ITEMS_B where item_number IN ('RM1003908-UAT', 'RM1003904-UAT', 'RM1003907-UAT')



RM1003908-UAT- 300000006771303
RM1003904-UAT- 300000006771431
RM1003907-UAT- 300000006771419