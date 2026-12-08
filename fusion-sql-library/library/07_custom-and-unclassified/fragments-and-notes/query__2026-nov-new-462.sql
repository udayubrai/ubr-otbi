-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 462.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
'T2 Systems Canada Inc.'  'CA Parking Solutions'
'T2 Systems, Inc.' 'US Parking Solutions'

<?if: LEGAL_ENTITY_NAME='T2 Systems Canada Inc.' or LEGAL_ENTITY_NAME='T2 Systems, Inc.'?>user@example.com<?end if?>
<?if:(BU_NAME = 'US Commercial Services')?> user@example.com <?end if?>
<?if:(BU_NAME= 'CA Commercial Services')?> user@example.com <?end if?>
<?if:(BU_NAME = 'US Government Solutions')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'CA Government Solutions')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'CA Parking Solutions')?>  user@example.com <?end if?>
<?if:(BU_NAME= 'US Parking Solutions')?>  user@example.com <?end if?>

1. Logo
2. E-mail
