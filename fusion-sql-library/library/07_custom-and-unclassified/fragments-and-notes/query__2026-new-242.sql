-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 242.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:LINE_TYPE_CODE='ORA_BUY'?><?sum(current-group()/EXTENDED_PRICE)?><?end if?>

https://your-pod.fa.your-dc.oraclecloud.com/fndSetup/faces/deeplink?objType=@{1}&action=@{2}&objKey=OrderNumber=@{3}