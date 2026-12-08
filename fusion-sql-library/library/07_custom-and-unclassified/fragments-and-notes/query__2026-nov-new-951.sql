-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 951.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',0)?>
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',xdoxslt:get_variable($_XDOCTX,'runningTotal')+AMOUNT_DUE)?>
<?xdoxslt:get_variable($_XDOCTX,'runningTotal')?>