-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 717.sql (last saved 2026-11-25)
-- FAMILY  : F079 (master)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
    dha.order_number,
    dla.line_number,
    dla.ordered_item,
    dfa.ordered_qty,
    dfa.fulfilled_qty,
    (dfa.ordered_qty - NVL(dfa.fulfilled_qty, 0)) AS pending_or_backordered_qty,
    dfa.status_code as fulfill_line_status
FROM 
    doo_headers_all dha
JOIN 
    doo_lines_all dla ON dha.header_id = dla.header_id
JOIN 
    doo_fulfill_lines_all dfa ON dla.line_id = dfa.line_id
WHERE 
    dfa.status_code = 'BACKORDERED'; -- Filters only lines with a Backordered status
