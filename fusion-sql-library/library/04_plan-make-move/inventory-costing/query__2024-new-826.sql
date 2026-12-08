-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 826.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH  TO1 AS
  (
    select
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR5 PO_NUMBER
      , ITOL.ATTRIBUTE_CHAR6 PO_LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR7 PO_SCH_NUMBER
    from
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
    where
      ITOH.HEADER_ID         = ITOL.HEADER_ID
    and itol.ATTRIBUTE_CHAR5 = '20100767')
  , TO2 AS
  (
    select
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR5 PO_NUMBER
      , ITOL.ATTRIBUTE_CHAR6 PO_LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR7 PO_SCH_NUMBER
    from
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
    where
      ITOH.HEADER_ID         = ITOL.HEADER_ID
    and itol.ATTRIBUTE_CHAR5 = '20100767')
SELECT
  TO1.HEADER_NUMBER TO1_HEADER_NUMBER
  ,TO1.LINE_NUMBER TO1_LINE_NUMBER
  ,TO2.HEADER_NUMBER TO2_HEADER_NUMBER
  ,TO2.LINE_NUMBER TO2_LINE_NUMBER
FROM
  TO1
  , TO2
WHERE 1=1
AND TO1.PO_NUMBER      = TO2.PO_NUMBER
AND TO1.PO_LINE_NUMBER = TO2.PO_LINE_NUMBER
AND TO1.PO_SCH_NUMBER  = TO2.PO_SCH_NUMBER