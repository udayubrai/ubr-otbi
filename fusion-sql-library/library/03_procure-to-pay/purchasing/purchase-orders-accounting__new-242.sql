-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 242.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_ORIG_LINE_LOCATIONS AS
  ( SELECT PO_HEADER_ID
  , LINE_LOCATION_ID
  , ( SELECT MIN(PROMISED_DATE)
    FROM PO_LINE_LOCATIONS_ARCHIVE_ALL pllaa
    WHERE pllaa.ENTITY_CO_DISPOSITION = 'ACCEPTED' AND POLLV.LINE_LOCATION_ID = pllaa.LINE_LOCATION_ID AND pllaa.FROM_CO_SEQ = ( SELECT MIN(FROM_CO_SEQ)
      FROM PO_LINE_LOCATIONS_ARCHIVE_ALL plla
      WHERE plla.LINE_LOCATION_ID = pllaa.LINE_LOCATION_ID AND plla.ENTITY_CO_DISPOSITION = 'ACCEPTED' AND plla.PROMISED_DATE IS NOT NULL ) ) PROMISED_DATE
  , POLLV.promised_date xx_promised_date
  FROM PO_ORIG_LINE_LOCATIONS_ALL_V POLLV
  )
SELECT TO_CHAR(ORIG.PROMISED_DATE-7,'DD-MON-YYYY','nls_date_language=english') New_PROMISED_DATE, xx_promised_date
, TO_CHAR(ORIG.PROMISED_DATE,'DD-MON-YYYY','nls_date_language=english') old_PROMISED_DATE, pha.segment1
FROM PO_ORIG_LINE_LOCATIONS ORIG
,po_headers_all pha
,po_lines_all pla
,po_line_locations_all pll
WHERE orig.PROMISED_DATE IS NOT NULL
AND ORIG.LINE_LOCATION_ID = pll.LINE_LOCATION_ID
and pha.po_header_id = pla.po_header_id
and pla.po_line_id = pll.po_line_id
