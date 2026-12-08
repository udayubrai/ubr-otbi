-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 944.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select ROUND(inv_convert.Inv_um_convert(100000028558132,4,1,'Pounds','Kilograms',null,null),4) convert from dual
select ROUND(inv_convert.Inv_um_convert(100000028558132,4,1,null,null,'Case','Each'),4) convert from dual

-- 100000028556945

select 

100000028618407

INV_UOM_CONVERSIONS