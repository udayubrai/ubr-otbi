-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 422.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select Pll.line_location_id,segment1
from
po_headers_all pha
,po_line_locations_archive_all pll
where 
pha.po_header_id = pll.po_header_id
-- and ph.segment1 = 'PO11010001813'
-- and pll.line_location_id = 29


select * from
(
select
line_location_id,
to_char(PROMISED_DATE,'iw') wk,
to_char(lag(PROMISED_DATE)over(partition by line_location_id order by last_update_date),'iw') lag_dt,
PROMISED_DATE
from
PO_LINE_LOCATIONS_ARCHIVE_ALL
) where wk-lag_dt>1




JT-1848-C
JT-1649-T
JT-1650-T
JT-1871-T
SX-5638-T
NOE-1102-T