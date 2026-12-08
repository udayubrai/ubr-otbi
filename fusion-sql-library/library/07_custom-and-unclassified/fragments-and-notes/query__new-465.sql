-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 465.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdofx:
if C_ITEM_DESC!='' then
C_ITEM_DESC
else
  IF ITEM_COMMENTS='' THEN
    LINE_DESCRIPTION
  else
    if C_ITEM_DESC='' then
      ITEM_COMMENTS
    end if?>