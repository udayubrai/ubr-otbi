-- ============================================================
-- REPORT  : Query (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 397.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  -- regexp_substr((VENDOR_NAME),'[^,]+', 1,3) sUPPLIER_nAME
  regexp_count(('Shenzhen Malatti Environmental Art Co., Ltd.'),'[^,]+')  Cnt
from
  POZ_SUPPLIERS_V
WHERE
  VENDOR_NAME like '%Shenzhen Malatti Environmental Art%'
  connect by level <3
-- connect by level <= regexp_count(('Shenzhen Malatti Environmental Art Co., Ltd.'),'[^,]+') + 1


select level 
from dual
connect by level <3