-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_ORIG_LINE_LOCATIONS_ALL_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 194.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PO_HEADER_ID
, LINE_LOCATION_ID
, (
    SELECT
      MIN(PROMISED_DATE)
    FROM
      PO_LINE_LOCATIONS_ARCHIVE_ALL pllaa
    WHERE
      pllaa.ENTITY_CO_DISPOSITION = 'ACCEPTED'
      AND POLLV.LINE_LOCATION_ID  = pllaa.LINE_LOCATION_ID
      AND pllaa.FROM_CO_SEQ       =
      (
        SELECT
          MIN(FROM_CO_SEQ)
        FROM
          PO_LINE_LOCATIONS_ARCHIVE_ALL plla
        WHERE
          plla.LINE_LOCATION_ID            = pllaa.LINE_LOCATION_ID
          AND plla.ENTITY_CO_DISPOSITION   = 'ACCEPTED'
          AND plla.PROMISED_DATE IS NOT NULL
      )
  )
  PROMISED_DATE
  , POLLV.promised_date xx_promised_date
FROM
  PO_ORIG_LINE_LOCATIONS_ALL_V POLLV
  po_header_all pha
  where 1=1
  pha.po_headers_all = pollv.po_header_id
  pha.segment1='PO110000002'