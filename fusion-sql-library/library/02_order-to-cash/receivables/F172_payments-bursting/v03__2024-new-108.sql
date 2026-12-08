-- ============================================================
-- REPORT  : Payments Bursting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_BPA_DELIVERY_DETAILS, AR_BPA_PRINT_REQUESTS, AR_PAYMENT_SCHEDULES_ALL, ESS_REQUEST_HISTORY
-- PARAMS  : :P_OUTPUT_TYPE, :TEMPLATE_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 108.sql (last saved 2025-07-28)
-- FAMILY  : F172 (variant)
-- TAGS    : payments, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        del.customer_trx_id
        ||      '_'
        ||      del.payment_schedule_id as "KEY"
      , :TEMPLATE_NAME TEMPLATE
      , 'RTF' TEMPLATE_FORMAT
      , 'PDF' OUTPUT_FORMAT
      , del.trx_number
        ||      '_'
        ||      del.terms_sequence_number output_name
      , del.delivery_method_code DEL_CHANNEL
      , del.contact_email_address PARAMETER1
      , null PARAMETER2
      , del.from_email_name
        ||      '<'
        ||      del.from_email_address
        ||      '>' PARAMETER3
      , del.email_subject PARAMETER4
      , del.email_body PARAMETER5
      , 'true' PARAMETER6
      , del.reply_to_email_address PARAMETER7
FROM
        AR_BPA_DELIVERY_DETAILS
del where (del.billing_request_id=
(
        select
                absparentid
        from
                ess_request_history
        where
                requestid =FND_JOB.REQUEST_ID)
or del.billing_request_id=
(
        select
                parentrequestid
        from
                ess_request_history
        where
                requestid =FND_JOB.REQUEST_ID))

UNION

SELECT
        ps.customer_trx_id
        ||      '_'
        ||      ps.payment_schedule_id as "KEY"
                                           , :TEMPLATE_NAME TEMPLATE
                                           , 'RTF' TEMPLATE_FORMAT
                                           , DECODE(:P_OUTPUT_TYPE
                                           ,'PDF','pdf'
                      ,'XLSX'                ,'xlsx'
                              ,'HTML'        ,'html'
                                      ,'PDFZ','pdfz'
                                              ,'pdf') OUTPUT_FORMAT
      , ps.trx_number
        ||      '_'
        ||      ps.terms_sequence_number output_name
      , null DEL_CHANNEL
      , null PARAMETER1
      , null PARAMETER2
      , null PARAMETER3
      , null PARAMETER4
      , null PARAMETER5
      , 'true' PARAMETER6
      , null PARAMETER7
FROM
        ar_bpa_print_requests pr
      , ar_payment_schedules_all ps
WHERE
        pr.payment_schedule_id = ps.payment_schedule_id
AND     pr.print_flag          ='P'
and     pr.request_id          =FND_JOB.REQUEST_ID