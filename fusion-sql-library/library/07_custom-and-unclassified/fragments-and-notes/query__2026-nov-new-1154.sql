-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1154.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      *
FROM all_tables 
      -- MSC_DATA_9001_DYD d
  --   , msc_system_items  msi2
WHERE  1                   =1
--AND    d.prd_lvl_member_id = msi2.inventory_item_id
--AND ITEM_NAME='201-087507'
and TABLE_NAME like'%MSC_%_DYD%'
