-- ============================================================
-- REPORT  : Accounting Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1043.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
,
Category.CATEGORY_NAME AS Product_Category                                                             ,
esi.item_number AS Item                                                                                ,
nvl(esi.Description, ail.DESCRIPTION) AS Item_Description                                              ,
gc.segment4 AS Location                                                                                ,
gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description ,
pha.segment1 AS PO_Number