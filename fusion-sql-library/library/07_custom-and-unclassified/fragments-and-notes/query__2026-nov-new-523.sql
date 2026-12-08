-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 523.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:(BU_NAME = 'US Commercial Services')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'CA Commercial Services')?>  user@example.com <?end if?>
<?if:(BU_NAME = 'US Government Solutions')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'CA Government Solutions')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'CA Parking Solutions')?>  user@example.com<?end if?>
<?if:(BU_NAME= 'US Parking Solutions')?>  user@example.com <?end if?>