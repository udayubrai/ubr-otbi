-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_TXN_SOURCE_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 735.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 
TRANSACTION_SOURCE_TYPE_NAME
, DESCRIPTION
  , DECODE(CREATED_BY, 'SEED_DATA_FROM_APPLICATION', 'System', CREATED_BY) Defined_by
, to_char(START_DATE,'mm/dd/yyyy','nls_date_language=english') START_DATE
, to_char(END_DATE,'mm/dd/yyyy','nls_date_language=english') END_DATE
,  TRANSACTION_SOURCE_TYPE_ID
from 
INV_TXN_SOURCE_TYPES_VL 

