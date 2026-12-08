-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 756.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH starting_balance AS (
    SELECT 438 AS avail_qty FROM DUAL  -- replace with your source
)
SELECT
    t.seq_num,
    t.outbound_qty,
    t.inbound_qty,
    s.avail_qty
    + SUM(t.inbound_qty - t.outbound_qty) OVER (ORDER BY t.seq_num
                                                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
    AS available_qty
FROM your_table t
CROSS JOIN starting_balance s
ORDER BY t.seq_num;