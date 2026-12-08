-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 166.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select inv_convert.Inv_um_convert(300000006011031,'Inches','Centimeter')
from egp_system_items_vl


INV_CONVERT.INV_UM_CONVERT(300000006011031,null,100,uom_for_dimension,base_uom.base_uom_dim,NULL,NULL) 
