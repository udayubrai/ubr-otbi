-- ============================================================
-- REPORT  : Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 938.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
       ar_cash_receipts_all
where
       receipt_number
	   
	   in ('1002'
,'1003'
,'BR24'
,'BR24B'
,'MT-2593'
,'MT-2593-01'
,'MTMXN00002'
,'Promise 1'
,'REC-104179'
,'REC-104192'
,'REC-104193'
,'Rcpt-001')


(300000095149161
,300000038776258
,300000036914978
,300000039378411
,300000036914983
,300000095149131
,300000036914950
,300000093011163
,300000093011169
,300000037865534
,300000039378387
,300000070291079
,300000093658739)
