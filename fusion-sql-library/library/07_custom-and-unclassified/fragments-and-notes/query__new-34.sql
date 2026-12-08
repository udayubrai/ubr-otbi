-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 34.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 

DECODE(HCA.ORIG_SYSTEM_REFERENCE,
                              , HCA.ACCOUNT_NUMBER, HCA.ACCOUNT_NUMBER,'0'||HCA.ACCOUNT_NUMBER,HCA.ACCOUNT_NUMBER
                                      , NULL) AS ACCOUNT_SOURCE_REFERENCE
									  
									  from 