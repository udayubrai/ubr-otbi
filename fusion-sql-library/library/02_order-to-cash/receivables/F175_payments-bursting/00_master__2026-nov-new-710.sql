-- ============================================================
-- REPORT  : Payments Bursting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_BPA_DELIVERY_DETAILS, AR_BPA_PRINT_REQUESTS, AR_PAYMENT_SCHEDULES_ALL, ESS_REQUEST_HISTORY, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_OUTPUT_TYPE, :TEMPLATE_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 710.sql (last saved 2026-11-25)
-- FAMILY  : F175 (master)
-- TAGS    : payments, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       del.customer_trx_id
       ||'_'
       ||del.payment_schedule_id as "KEY"
     , :TEMPLATE_NAME            TEMPLATE
     , 'RTF'                     TEMPLATE_FORMAT
     , 'PDF'                     OUTPUT_FORMAT
       -- , del.trx_number
       -- ||'_'
       -- ||del.terms_sequence_number output_name
     , HP.PARTY_NAME
       ||'_'
       ||del.trx_number
       ||'_'
       ||TO_CHAR(PS.TRX_DATE,'MM/DD/YYYY') output_name
     , del.delivery_method_code            DEL_CHANNEL
     --, del.contact_email_address           PARAMETER1
	 , 'user@example.com'    PARAMETER1
     , null                                PARAMETER2
     , del.from_email_name
       ||'<'
       ||del.from_email_address
       ||'>' PARAMETER3
       -- , del.email_subject          PARAMETER4
     , HP.PARTY_NAME
       ||' - Trx Num - '
       ||PS.TRX_NUMBER PARAMETER4
       -- , del.email_body             PARAMETER5
     , 'Dear '
       ||HP.PARTY_NAME
       ||','
       ||chr(10)
       ||chr(10)
       ||'Please find the attached receivable transaction number - '
       ||PS.TRX_NUMBER
       ||', dated - '
       ||TO_CHAR(PS.TRX_DATE,'MM/DD/YYYY')
       ||'.'
       ||chr(10)
       ||chr(10)
       ||'If you have any questions, please let us know.

Sincerely'
       ||chr(10)
       ||xep.name                 PARAMETER5
     , 'true'                     PARAMETER6
     , del.reply_to_email_address PARAMETER7
   /*   ,
       CASE
       when
         xep.name in ('T2 Systems, Inc.'
                    , 'T2 Systems Canada Inc.')
       then
         'user@example.com,user@example.com'
       else
         ''
       END PARAMETER8 */
FROM   AR_BPA_DELIVERY_DETAILS
del                         ,
AR_PAYMENT_SCHEDULES_ALL PS ,
HZ_CUST_ACCOUNTS HCA        ,
HZ_PARTIES HP               ,
XLE_ENTITY_PROFILES XEP where (del.billing_request_id=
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
AND DEL.CUSTOMER_TRX_ID= PS.CUSTOMER_TRX_ID( +)
AND HCA.PARTY_ID       = HP.PARTY_ID(        +)
AND PS.CUSTOMER_ID     = HCA.CUST_ACCOUNT_ID(+)
AND PS.LEGAL_ENTITY_ID = XEP.LEGAL_ENTITY_ID(+)
AND DEL.CUSTOMER_TRX_ID = 320724
UNION

SELECT
       ps.customer_trx_id
       ||'_'
       ||ps.payment_schedule_id as "KEY"
     , :TEMPLATE_NAME           TEMPLATE
     , 'RTF'                    TEMPLATE_FORMAT
     , DECODE(:P_OUTPUT_TYPE
            , 'PDF' ,'pdf'
            , 'XLSX','xlsx'
            , 'HTML','html'
            , 'PDFZ','pdfz'
            , 'pdf') OUTPUT_FORMAT
     , ps.trx_number
       ||'_'
       ||ps.terms_sequence_number output_name
     , null                       DEL_CHANNEL
     , null                       PARAMETER1
     , null                       PARAMETER2
     , null                       PARAMETER3
     , null                       PARAMETER4
     , null                       PARAMETER5
     , 'true'                     PARAMETER6
     , null                       PARAMETER7
     -- , null                       PARAMETER8
FROM   ar_bpa_print_requests      pr
     , ar_payment_schedules_all   ps
WHERE  pr.payment_schedule_id = ps.payment_schedule_id
AND    pr.print_flag          ='P'
and    pr.request_id          =FND_JOB.REQUEST_ID
AND    ps.CUSTOMER_TRX_ID = 320724