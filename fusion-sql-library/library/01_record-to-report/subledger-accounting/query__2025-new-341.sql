-- ============================================================
-- REPORT  : Query (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : XLA_EVENT_TYPES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 341@2025-02-19_202855 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
FROM
  XLA_EVENT_TYPES_TL
where
  LANGUAGE          ='US'
and upper(name) like '%WORK%'
order by
  EVENT_TYPE_CODE