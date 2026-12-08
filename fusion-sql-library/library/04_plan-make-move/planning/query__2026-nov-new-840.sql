-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_SUPPLIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 840.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
FROM   msc_supplies
where  START_QUANTITY!=new_order_quantity
AND    order_type IN ('3'
                    , '7')