-- ============================================================
-- REPORT  : Subledger Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, FUN_BU_PERF_V, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_LOOKUPS, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :P_ACCOUNT_NUMBER, :P_BU_NAME, :P_FROM_TRX_DATE, :P_PARTY_NAME, :P_PERIOD_NAME, :P_TO_TRX_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 701.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : subledger, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			VM- Invoice Report|
|---------------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 		|
|---------------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    								|
|---------------------  |------------------ |---------------------------------------------------------------|
| 24 April 2026    		| Uday Bhasker      | Added Parameter TRX Date, cust name, cust acc					|
| 24 April 2026    		| Uday Bhasker      | Added Accounting status										|
*===========================================================================================================*
*/
WITH LOOKUP_DETAILS AS
     (
            SELECT
                   LookupPEO.LOOKUP_CODE
                 , LookupPEO.LOOKUP_TYPE
                 , LookupPEO.MEANING
            FROM   XLA_LOOKUPS LookupPEO
            WHERE  LookupPEO.LOOKUP_TYPE = 'XLA_ACCOUNTING_ENTRY_STATUS' )
     --
   , Subledgr_Jrnl AS
     (
                     SELECT distinct
                                     /*+ qb_name(SubledgrJrnlDistPVO) */
                                     XDL.SOURCE_DISTRIBUTION_ID_NUM_1
                                   , XDL.SOURCE_DISTRIBUTION_TYPE
                                   , XAH.ACCOUNTING_ENTRY_STATUS_CODE
                     FROM            XLA_DISTRIBUTION_LINKS XDL
                                   , XLA_AE_LINES XAL
                                   , XLA_AE_HEADERS XAH
                                   , gl_periods GPS
                     WHERE           XDL.AE_HEADER_ID = XAL.AE_HEADER_ID
                     AND             XDL.AE_LINE_NUM = XAL.AE_LINE_NUM
                     AND             XDL.APPLICATION_ID = XAL.APPLICATION_ID
                     AND             XAL.AE_HEADER_ID = XAH.AE_HEADER_ID
                     AND             XDL.SOURCE_DISTRIBUTION_TYPE = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
                     AND             xal.Accounting_date BETWEEN gps.start_date AND gps.end_date
                     AND             gps.period_name = nvl(:p_period_name, gps.period_name) )
     ---
   , RCT_DETAILS AS
     (
                     SELECT distinct
                                     RCTA.CUSTOMER_TRX_ID AS CUSTOMER_TRX_ID2
                                   , RCTA.TRX_NUMBER
                                   , LookupPEO.MEANING
                     FROM            RA_CUST_TRX_LINE_GL_DIST_ALL RCTLD
                                   , RA_CUSTOMER_TRX_ALL RCTA
                                   , FUN_BU_PERF_V BusinessUnit
                                   , LOOKUP_DETAILS LookupPEO
                                   , Subledgr_Jrnl
                     WHERE           RCTLD.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
                     AND             RCTLD.ORG_ID = BusinessUnit.BU_ID
                     AND             Subledgr_Jrnl.ACCOUNTING_ENTRY_STATUS_CODE = LookupPEO.LOOKUP_CODE(+)
                     AND             Subledgr_Jrnl.SOURCE_DISTRIBUTION_ID_NUM_1(+) = RCTLD.CUST_TRX_LINE_GL_DIST_ID
                     AND             LookupPEO.MEANING is not null )
-- SELECT
       -- *
-- FROM   (
                SELECT
                         (
                                SELECT
                                       xle.name
                                FROM   xle_firstparty_information_v xle
                                WHERE  xle.legal_entity_id = trx.legal_entity_id ) legal_entity_name
                       ,
                         /*(
                         SELECT
                         fabu.bu_name
                         FROM
                         fun_all_business_units_v fabu
                         WHERE
                         fabu.bu_id = trx.org_id
                         			)*/
                         fabu.bu_name business_unit
                       , to_char(trx.trx_date, 'MM/DD/YYYY') trx_date
                       , gp.period_name period
                       ,
                         --rctta.type,
                         rctta.NAME as "type"
                       , trx.trx_number document_number
                       ,
                         ---decode(trx.complete_flag, 'Y', 'Completed')
                         CASE
                         WHEN
                           nvl(apsa.amount_applied, 0) = 0
                         THEN
                           'Not Paid'
                         WHEN
                           nvl(apsa.amount_applied, 0) < apsa.amount_due_original
                         THEN
                           'Partially Paid'
                         WHEN
                           nvl(apsa.amount_applied, 0) = apsa.amount_due_original
                         THEN
                           'Fully Paid'
                         ELSE
                           'Partially Paid'
                         END payment_status
                       , hca.account_number customer_number
                       , hp.party_name customer_name
                       , SUM(trx_line.extended_amount) amount
                       , trx.invoice_currency_code currency
                       ,
                         --apsa.amount_due_original amount_paid	,
                         nvl(apsa.amount_applied, 0) amount_paid
                       , ( nvl(apsa.amount_due_original, 0) + nvl((- 1 * apsa.amount_applied), 0) + nvl(apsa.amount_credited, 0) + nvl(apsa.amount_adjusted, 0) + nvl(apsa.discount_remaining, 0) + nvl(apsa.receivables_charges_remaining, 0) ) amount_remaining
                       , rd.meaning Accounting_status
                         ---
                FROM     ra_customer_trx_all trx
                       , ra_cust_trx_types_all rctta
                       , hz_parties hp
                       , hz_cust_accounts hca
                       , ra_customer_trx_lines_all trx_line
                       , gl_periods gp
                       , ar_payment_schedules_all apsa
                       , fun_all_business_units_v fabu
                       , RCT_DETAILS RD
                WHERE    1 = 1
                AND      trx.cust_trx_type_seq_id = rctta.cust_trx_type_seq_id
                         --AND trx.ship_to_party_id = hp.party_id (+)
                AND      trx.bill_to_customer_id = hca.cust_account_id
                AND      hp.party_id = hca.party_id
                AND      trx.customer_trx_id = trx_line.customer_trx_id
                         --AND trx_line.line_type = 'LINE'
                AND      trx.org_id = trx_line.org_id
                         --AND trx.complete_flag = 'N'
                AND      trx.trx_date BETWEEN gp.start_date AND gp.end_date
                AND      gp.period_name = nvl(:p_period_name, gp.period_name)
                AND      trx.customer_trx_id = apsa.customer_trx_id(+)
                AND      trx.org_id = fabu.bu_id
                AND      trx.customer_trx_id = RD.CUSTOMER_TRX_ID2(+)
                AND      (
                           fabu.bu_name IN ( :p_bu_name )
                           OR least(:p_bu_name) IS NULL )
                AND      trunc(trx.trx_date) between nvl(:p_from_trx_date,trunc(trx.trx_date)) and nvl(:p_to_trx_date,trunc(trx.trx_date))
                AND      (
                           hca.account_number IN (:P_ACCOUNT_NUMBER )
                           OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL )
                AND      (
                           hp.party_name IN (:P_PARTY_NAME )
                           OR COALESCE(:P_PARTY_NAME, NULL) IS NULL )
						   -- AND trx.TRX_NUMBER='3000133'
                GROUP BY fabu.bu_name
                       , to_char(trx.trx_date, 'MM/DD/YYYY')
                       , gp.period_name
                       , rctta.type
                       , rctta.NAME
                       , trx.trx_number
                       , trx.complete_flag
                       , hca.account_number
                       , hp.party_name
                       , trx.legal_entity_id
                       , trx.org_id
                       , trx.invoice_currency_code
                       , ( nvl(apsa.amount_due_original, 0) + nvl((- 1 * apsa.amount_applied), 0) + nvl(apsa.amount_credited, 0) + nvl(apsa.amount_adjusted, 0) + nvl(apsa.discount_remaining, 0) + nvl(apsa.receivables_charges_remaining, 0) )
                       , nvl(apsa.amount_applied, 0)
                       ,
                         CASE
                         WHEN
                           nvl(apsa.amount_applied, 0) = 0
                         THEN
                           'Not Paid'
                         WHEN
                           nvl(apsa.amount_applied, 0) < apsa.amount_due_original
                         THEN
                           'Partially Paid'
                         WHEN
                           nvl(apsa.amount_applied, 0) = apsa.amount_due_original
                         THEN
                           'Fully Paid'
                         ELSE
                           'Partially Paid'
                         END
                       , rd.meaning
                order by hca.account_number
                       , trx.trx_number
    )