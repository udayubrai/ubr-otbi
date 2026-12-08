-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_BPA_DELIVERY_DETAILS, AR_BPA_PRINT_REQUESTS, AR_PAYMENT_SCHEDULES_ALL, ESS_REQUEST_HISTORY, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_VL, FND_LOOKUPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 527.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       del.customer_trx_id
       ||'_'
       ||del.payment_schedule_id AS "KEY"
     , doc.DM_VERSION_NUMBER     AS "ATTACHMENT_ID"
FROM   AR_BPA_DELIVERY_DETAILS
del                       ,
fnd_attached_documents att,
FND_DOCUMENTS_VL doc WHERE att.entity_name = 'RA_CUSTOMER_TRX_ALL'
AND att.pk1_value                          = TO_CHAR(del.CUSTOMER_TRX_ID)
AND doc.DOCUMENT_ID                        =att.DOCUMENT_ID
AND (del.billing_request_id=
(
       select
              instanceparentid
       from   ess_request_history
       where  requestid =FND_JOB.REQUEST_ID)
or del.billing_request_id=
(
       select
              parentrequestid
       from   ess_request_history
       where  requestid =FND_JOB.REQUEST_ID))
AND att.Category_Name IN
(
       SELECT
              Lookup_Code
       FROM   Fnd_Lookups
       WHERE  LOOKUP_TYPE  = 'AR_PRINT_ATTACHMENT_CATEGORIES'
       AND    ENABLED_FLAG = 'Y'
       AND    (
                TRUNC(SYSDATE) BETWEEN nvl(Start_Date_Active,TRUNC(SYSDATE)) AND nvl(End_Date_Active,TRUNC(SYSDATE))) )

UNION

SELECT
       ps.customer_trx_id
       ||'_'
       ||ps.payment_schedule_id AS "KEY"
     , docum.DM_VERSION_NUMBER  AS "ATTACHMENT_ID"
FROM   ar_bpa_print_requests    pr
     , ar_payment_schedules_all ps
     , fnd_attached_documents   attac
     , FND_DOCUMENTS_VL         docum
WHERE  pr.payment_schedule_id = ps.payment_schedule_id
AND    pr.print_flag          ='P'
and    pr.request_id          =FND_JOB.REQUEST_ID
AND    attac.entity_name      = 'RA_CUSTOMER_TRX_ALL'
AND    attac.pk1_value        = TO_CHAR(ps.CUSTOMER_TRX_ID)
AND    docum.DOCUMENT_ID      =attac.DOCUMENT_ID
AND    attac.Category_Name IN
       (
              SELECT
                     Lookup_Code
              FROM   Fnd_Lookups
              WHERE  LOOKUP_TYPE  = 'AR_PRINT_ATTACHMENT_CATEGORIES'
              AND    ENABLED_FLAG = 'Y'
              AND    (
                       TRUNC(SYSDATE) BETWEEN nvl(Start_Date_Active,TRUNC(SYSDATE)) AND nvl(End_Date_Active,TRUNC(SYSDATE)))
  )