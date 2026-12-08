-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_TRANSFER_ORDER_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 730.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Listagg(itol.creation_date,', ') within group (order by itol.line_number)                        STO_line
, Listagg(to_char(itol.creation_date, 'DD-MM-YYYY'),', ') within group (order by itol.line_number) STO_line_creation_date
from
  INV_TRANSFER_ORDER_LINES itol