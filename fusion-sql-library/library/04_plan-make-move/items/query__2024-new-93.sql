-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 93.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        *
from
        egp_system_items_vl
where
        organization_code = 'IMO'
and     trunc(creation_date) between '2023-07-17' and '2023-07-21'
order by
        creation_date desc