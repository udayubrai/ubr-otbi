-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_VERSIONS
-- PARAMS  : :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 380.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  pll.attribute_date6 CO_num_1
, null                CO_num_2
, null                CO_num_3
, null                CO_num_4
, CO_num
, HEADER.Segment1
FROM
  PO_HEADERS_ALL        Header
, PO_VERSIONS           Version
, po_line_locations_all pll
WHERE
  Header.PO_HEADER_ID = Version.PO_HEADER_ID
  AND pll.po_header_id=HEADER.po_header_id
  AND CO_num          = 1
  AND
  (
    :P_PO_Number IS NULL
    OR
    (
      UPPER(HEADER.Segment1) LIKE UPPER('%' ||
        :P_PO_Number                        ||
      '%')
    )
  )
  AND
  (
    (
      TRUNC(pll.attribute_date6)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(pll.attribute_date6)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(pll.attribute_date6))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND pll.attribute_date6       IS NULL
    )
  )
UNION ALL
SELECT
  null                CO_num_1
, pll.attribute_date6 CO_num_2
, null                CO_num_3
, null                CO_num_4
, CO_num
, HEADER.Segment1
FROM
  PO_HEADERS_ALL        Header
, PO_VERSIONS           Version
, po_line_locations_all pll
WHERE
  Header.PO_HEADER_ID = Version.PO_HEADER_ID
  AND pll.po_header_id=HEADER.po_header_id
  AND CO_num          = 2
  AND
  (
    :P_PO_Number IS NULL
    OR
    (
      UPPER(HEADER.Segment1) LIKE UPPER('%' ||
        :P_PO_Number                        ||
      '%')
    )
  )
  AND
  (
    (
      TRUNC(pll.attribute_date6)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(pll.attribute_date6)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(pll.attribute_date6))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND pll.attribute_date6       IS NULL
    )
  )
UNION ALL
SELECT
  null                CO_num_1
, null                CO_num_2
, pll.attribute_date6 CO_num_3
, null                CO_num_4
, CO_num
, HEADER.Segment1
FROM
  PO_HEADERS_ALL        Header
, PO_VERSIONS           Version
, po_line_locations_all pll
WHERE
  Header.PO_HEADER_ID = Version.PO_HEADER_ID
  AND pll.po_header_id=HEADER.po_header_id
  AND CO_num          = 3
  AND
  (
    :P_PO_Number IS NULL
    OR
    (
      UPPER(HEADER.Segment1) LIKE UPPER('%' ||
        :P_PO_Number                        ||
      '%')
    )
  )
  AND
  (
    (
      TRUNC(pll.attribute_date6)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(pll.attribute_date6)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(pll.attribute_date6))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND pll.attribute_date6       IS NULL
    )
  )
UNION ALL
SELECT
  null                CO_num_1
, null                CO_num_2
, null                CO_num_3
, pll.attribute_date6 CO_num_4
, CO_num
, HEADER.Segment1
FROM
  PO_HEADERS_ALL        Header
, PO_VERSIONS           Version
, po_line_locations_all pll
WHERE
  Header.PO_HEADER_ID = Version.PO_HEADER_ID
  AND pll.po_header_id=HEADER.po_header_id
  AND CO_num          = 4
  AND
  (
    :P_PO_Number IS NULL
    OR
    (
      UPPER(HEADER.Segment1) LIKE UPPER('%' ||
        :P_PO_Number                        ||
      '%')
    )
  )
  AND
  (
    (
      TRUNC(pll.attribute_date6)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(pll.attribute_date6)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(pll.attribute_date6))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND pll.attribute_date6       IS NULL
    )
  )