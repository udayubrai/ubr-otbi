-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 633.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?Choose:?><?when:CF_TASK_STATUS='Unallocated movement request'?><?SUBINVENTORY_CODE?><?end when?><?otherwise:?><?FR_SUBINV?><?end otherwise?><?end Choose?>
<?Choose:?><?when:CF_TASK_STATUS='Unallocated movement request'?><?PRIMARY_TRANSACTION_QUANTITY?><?end when?><?otherwise:?><?REMAINING_QTY?><?end otherwise?><?end Choose?>