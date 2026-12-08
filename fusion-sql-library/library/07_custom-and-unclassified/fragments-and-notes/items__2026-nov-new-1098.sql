-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1098.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?for-each-group:G_1;ORGANIZATION_CODE?><?sort:ORGANIZATION_CODE?><?for-each-group:current-group();WORK_DEFINITION_HEADER_NAME?><?sort:WORK_DEFINITION_HEADER_NAME?>Organization
<?for-each-group:G_1;ORGANIZATION_CODE?><?sort:ORGANIZATION_CODE?><?for-each-group:current-group();WORK_DEFINITION_HEADER_NAME?><?sort:WORK_DEFINITION_HEADER_NAME?>Organization

<?for-each-group:current-group();ITEM_NUMBER?><?sort:ITEM_NUMBER?><?ITEM_NUMBER?>
<?for-each-group:current-group();ITEM_NUMBER?><?sort:ITEM_NUMBER?><?ITEM_NUMBER?>

<?if:count(current-group()[ITEM_NUMBER_2!=''])>0?>
<?if:count(current-group()[ITEM_NUMBER_2!=''])>0?>

<?for-each:current-group()[ITEM_NUMBER_2!='']?><?sort:ITEM_NUMBER_2?><?if:ITEM_NUMBER_2!=''?>
<?for-each:current-group()[ITEM_NUMBER_2!='']?><?sort:ITEM_NUMBER_2?><?if:ITEM_NUMBER_2!=''?>