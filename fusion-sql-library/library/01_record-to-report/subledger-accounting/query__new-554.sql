-- ============================================================
-- REPORT  : Query (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 554.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  XLA_TRANSACTION_ENTITIES
where
  transaction_number in ('427'
                       ,'401','217')
  and ENTITY_CODE    ='RECEIVING'
  and LEGAL_ENTITY_ID= 300000001660027