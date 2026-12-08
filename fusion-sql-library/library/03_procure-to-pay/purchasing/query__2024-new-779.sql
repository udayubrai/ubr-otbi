-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 779.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
, Version as
(
  SELECT
    VERSION.PO_HEADER_ID
    , Version.CHANGE_ORDER_STATUS
    , CHANGE_ORDER_DESC
  FROM
    po_versions Version
  where
    VERSION.CO_SEQUENCE =
    (
      SELECT
        MAX(CO_SEQUENCE) CO_SEQUENCE
      FROM
        PO_VERSIONS POV
      WHERE
        POV.PO_HEADER_ID = VERSION.PO_HEADER_ID))