-- ============================================================
-- REPORT  : Sales Orders (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_SUPPLIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 799.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * FROM msc_supplies where ORDER_NUMBER='KS1251059'
select * FROM wie_work_orders_b where work_order_number IN ('KS1251016', 'KS1251059')