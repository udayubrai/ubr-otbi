-- ============================================================
-- REPORT  : Payments Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_STATEMENT_HEADERS, AR_STATEMENT_LINE_CLUSTERS, FND_LOOKUP_VALUES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :CUSTOMER_ID, :LINE_CLUSTER_ID, :MAX_LINE_CLUSTER_ID, :P_REQUEST_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1024.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*====================================================================================================*
|                   			Generate Customer Statement Report                        			 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|---------------------  |------------------ |--------------------------------------------------------|
| 05 Aug 2026    		| Uday Bhasker      | Sum Payments for each transaction					 	 |
*====================================================================================================*
*/
SELECT
         slc.invoice_number invoice_number
       , To_Char(slc.trx_date,'YYYY-MM-DD') trx_date
       , slc.transaction transaction
       , To_Char(slc.due_date,'YYYY-MM-DD') due_date
       ,
         case
         when
           (slc.reference like '%Installment%'
           or (
             ps.number_of_due_dates = 1
             and
             (
                    select
                           Count(1)
                    from   ar_payment_schedules_all ps2
                    where  slc.customer_trx_sequence=ps2.customer_trx_id
                           and rownum<3) >1) )
         then
           substrb((ct.purchase_order
           ||DECODE( ct.purchase_order
                   , '', ''
                   , ' ')
           ||DECODE( ctt.type
                   , 'DEP', 'Deposit'
                     ||' '
                     ||ct.trx_number
                   , 'GUAR', 'Guarantee'
                     ||' '
                     ||ct.trx_number
                   , '')
           ||DECODE( COUNT(*) over
                                   (
                                     partition by ps.customer_trx_id
                                   )
                   , 1, ''
                   , DECODE(ctt.type
                          , 'DEP', ': '
                          , 'GUAR', ': '
                          , ''))
           ||DECODE( COUNT(*) over
                                   (
                                     partition by ps.customer_trx_id
                                   )
                   , 1, ''
                   , 'Installment'
                     ||' '
                     ||to_char(ps.terms_sequence_number) )),1,100)
           ||decode(slc.orig_payment_amount
                  , null,''
                  , ':'
                    ||to_char(slc.orig_payment_amount, '99,999,999.99'))
         else
           slc.reference
           ||decode(slc.orig_payment_amount
                  , null,''
                  , ':'
                    ||to_char(slc.orig_payment_amount, '99,999,999.99'))
         end as reference
       , slc.bill_to_location bill_to_location
       , slc.trx_amount trx_amount
       , slc.amount_due amount_due
       , slc.customer_id line_customer_id
       , slc.general_sequence general_sequence
       , decode(nvl(to_char(slc2.payment_schedule_sequence), to_char(slc.payment_schedule_sequence))
              , '-1', '7'
              , '-2', '8'
              , '-3', slc.bill_to_location
              , '-4', '9'
              , nvl(decode(slc2.transaction_code
                         , 'INV', '1'
                         , 'DEP', '2'
                         , 'CB', '3'
                         , 'DM', '4'
                         , 'CM', '5'
                         , 'GUAR','6'
                         , '9'), '9' ) ) sort_trx_sequence
       , To_Char(slc2.trx_date,'YYYY-MM-DD') sort_trx_date
       , slc2.invoice_number sort_invoice_number
       , To_Char(slc2.due_date,'YYYY-MM-DD') sort_due_date
       , slc.customer_trx_sequence trx_sequence
       , slc.payment_schedule_sequence ps_sequence
       , slc.receipt_currency_code receipt_currency_code
       , slc.amount_applied_from amount_applied_from
       , AR_ARXSGPO_XMLP_PKG.dummy_referenceformula(slc.customer_id, :CUSTOMER_ID, slc.reference
         ||decode ( slc.orig_payment_amount
                  , null , ''
                  , ':'
                    ||to_char ( slc.orig_payment_amount , '99,999,999.99' ) )) dummy_reference
       , AR_ARXSGPO_XMLP_PKG.c_bill_to_locformula(slc.bill_to_location) C_BILL_TO_LOC
         --from       amount_applied_from /* multiple from clause Commented by Madhan for Fusion */
       , trunc(sysdate-slc.due_date) as overdue_days
         ------Added on 5-Aug-26-----------
       , (
                Select
                       SUM(Aslc.trx_amount)
                FROM   ar_statement_line_clusters ASLC
                WHERE  Aslc.transaction in ('Payment'
                                          , 'NSF')
                AND    Aslc.invoice_number=slc.invoice_number) Payment_Amt
       , (
                SELECT
                       flv.tag
                FROM   xle_firstparty_information_v xle
                     , fnd_lookup_values flv
                WHERE  xle.legal_entity_id = ct.legal_entity_id
                AND    flv.description = xle.name
                AND    flv.lookup_type = 'XX_LE_LOGO_MAP'
                AND    flv.enabled_flag = 'Y'
                AND    SYSDATE BETWEEN NVL(flv.start_date_active,SYSDATE-1) AND NVL(flv.end_date_active,SYSDATE+1)) AS le_logo -- Added on 20-Aug-2026
FROM     ar_statement_line_clusters slc
       , ar_statement_line_clusters slc2
       , ar_payment_schedules_all ps
       , ra_customer_trx_all ct
       , ra_cust_trx_types_all ctt
WHERE    slc.line_cluster_id in
         (
                select
                       sh.line_cluster_id
                from   ar_statement_headers sh
                where  sh.customer_id = :customer_id
                and    sh.line_cluster_id between :line_cluster_id and :max_line_cluster_id
                and    sh.request_id = :P_REQUEST_ID
                /* Commented by Madhan for Fusion */
         )
         AND slc.payment_schedule_sequence = slc2.payment_schedule_sequence (+)
         AND slc.request_id = :P_REQUEST_ID
         AND slc2.request_id(+) = :P_REQUEST_ID
         AND slc2.trx_order_sequence (+) = 1
         AND ps.customer_trx_id(+) = slc.customer_trx_sequence
         AND ps.payment_schedule_id(+) = slc.payment_schedule_sequence
         AND ct.customer_trx_id(+) = slc.customer_trx_sequence
         AND ct.CUST_TRX_TYPE_SEQ_ID = ctt.CUST_TRX_TYPE_SEQ_ID(+)
ORDER BY decode(nvl(to_char(slc2.payment_schedule_sequence), to_char(slc.payment_schedule_sequence))
              , '-1', '7'
              , '-2', '8'
              , '-3', slc.bill_to_location
              , '-4', '9'
              , nvl(decode(slc2.transaction_code
                         , 'INV', '1'
                         , 'DEP', '2'
                         , 'CB', '3'
                         , 'DM', '4'
                         , 'CM', '5'
                         , 'GUAR','6'
                         , '9'), '9' ) )
       , slc2.trx_date
       , slc2.invoice_number
       , slc2.due_date
       , slc.customer_trx_sequence
       , slc.payment_schedule_sequence
       , decode( slc.trx_order_sequence
               , 1, 0
               , 1)
       , trunc(slc.trx_date)
       , slc.trx_order_sequence
       , slc.trx_amount
       , slc.reference
       ,
 slc.general_sequence