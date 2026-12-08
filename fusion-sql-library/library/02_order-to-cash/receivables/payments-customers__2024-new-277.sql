-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_SALESREPS, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_PARTY_NAME, :P_TRANS_TYPE, :P_TRX_CL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 277.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH code_combination AS
        (
                SELECT
                        rctg.customer_trx_id
                        ,( gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8)gl_code_combination
                        , rctg.gl_date rctg_gl_date
                FROM
                        -- ra_customer_trx_lines_all rctla
                        ra_cust_trx_line_gl_dist_all rctg
                        ,gl_code_combinations gcc
                WHERE
                        1=1
                        -- rctla.customer_trx_line_id = rctg.customer_trx_line_id
                        -- AND    rctla.customer_trx_id = rctg.customer_trx_id
                AND     rctg.code_combination_id = gcc.code_combination_id
                AND     rctg.account_class       ='REC' )
        ,Bill_to_CUST AS
        (
                SELECT
                        HCA.CUST_ACCOUNT_ID
                        , HCA.ACCOUNT_NUMBER CUST_ACCT_NUMBER
                        , CUSTOMERPROFILECLASSES.NAME CUST_CLASS
                        , HCA.CUSTOMER_TYPE CUST_TYPE
                        , HCA.ACCOUNT_NAME CUST_ACCOUNT
                        , HP.Party_ID
                        , HP.PARTY_NAME
                        , HP.PARTY_NUMBER
                        , HP.CITY
                        , HP.STATE
                        , HP.ADDRESS1
                        , HP.ADDRESS2
                        , HP.PROVINCE
                        , HP.POSTAL_CODE
                        , HP.COUNTRY
                        , HP.COUNTY
                        , CustomerProfile.RISK_CODE
                        , CustomerProfile.CREDIT_LIMIT
                        , CUSTOMERPROFILE.ATTRIBUTE10
                        , ar.NAME  AS Collector
                        , rtl.name as Payment_Terms
                FROM
                        HZ_CUST_ACCOUNTS HCA
                        -- , HZ_CUST_SITE_USES_ALL HCSU
                        -- , HZ_CUST_ACCT_SITES_ALL HCAS
                        -- , HZ_PARTY_SITES HPS
                        -- , HZ_LOCATIONS HL
                        , HZ_PARTIES HP
                        , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
                        , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
                        , AR_COLLECTORS ar
                        , RA_TERMS_TL RTL
                WHERE
                        HCA.PARTY_ID                     = HP.PARTY_ID
                AND     CUSTOMERPROFILE.PROFILE_CLASS_ID = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
                AND     HCA.CUST_ACCOUNT_ID              = CUSTOMERPROFILE.CUST_ACCOUNT_ID
                AND     TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
                AND     TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
                AND     CUSTOMERPROFILE.SITE_USE_ID IS NULL
                AND     RTL.term_id(                                   +)              = CustomerProfile.STANDARD_TERMS
                AND     CUSTOMERPROFILE.collector_id = ar.collector_id(+) )
        , TRX_CL AS
        (
                Select
                        LOOKUP_CODE
                        , MEANING TRX_CLASS
                from
                        AR_LOOKUPS
                Where
                        LOOKUP_TYPE = 'INV/CM' )
        , Trx_type as
        (
                Select
                        rctt.CUST_TRX_TYPE_ID
                        , rctt.NAME Trx_type_name
                        , rctt.DESCRIPTION Trx_type_desc
                        , rctt.TYPE Trx_type_code
                        , rctt.ACCOUNTING_AFFECT_FLAG
                        , rctt.CUST_TRX_TYPE_SEQ_ID
                from
                        RA_CUST_TRX_TYPES_ALL rctt)
Select
        hc.ACCOUNT_NAME Account_name
        , hc.account_number Account_Number
        , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
        , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
        , nvl(TRUNC(ra.trx_date),null) "Transaction Date"
        , ra.trx_number "Transaction Number"
        , nvl(ra.purchase_order,null) purchase_order
        , aps.invoice_currency_code
        , nvl(aps.exchange_rate,1) exchange_rate
        , aps.amount_due_original
        , aps.amount_adjusted
        , nvl(
        (
                SELECT
                        SUM(app1.amount_applied)
                FROM
                        ar_receivable_applications_all app1
                        , ra_customer_trx_all rct1
                        , ar_payment_schedules_all ps_cm1
                where
                        app1.application_type        = 'CM'
                and     app1.applied_customer_trx_id = rct1.customer_trx_id
                and     app1.payment_schedule_id     = ps_cm1.payment_schedule_id
                and     TRUNC (app1.gl_date)         <= :p_as_of_date
                and     rct1.trx_number              = ra.trx_number
                and     ps_cm1.org_id                = ra.org_id ),null) "CM Amount"
        , nvl(
        (
                SELECT
                        SUM(app2.amount_applied)
                FROM
                        ar_receivable_applications_all app2
                        , ar_cash_receipts_all rcpt2
                        , ar_payment_schedules_all ps_rcpt2
                        , ra_customer_trx_all inv2
                where
                        app2.application_type            = 'CASH'
                and     app2.applied_customer_trx_id     = inv2.customer_trx_id
                and     app2.cash_receipt_id             = rcpt2.cash_receipt_id
                and     app2.payment_schedule_id         = ps_rcpt2.payment_schedule_id
                and     app2.applied_payment_schedule_id = aps.payment_schedule_id
                and     TRUNC (app2.gl_date)             <= :p_as_of_date
                and     inv2.trx_number                  = aps.trx_number
                and     ps_rcpt2.org_id                  = aps.org_id ),null) "CASH Amount"
        , (
                Case
                        TRX_CL.TRX_CLASS
                When
                        'Credit Memo'
                Then
                        (aps.amount_due_original + nvl(
                        (
                                SELECT
                                        SUM (NVL (ara.amount_applied, 0))
                                FROM
                                        ar_receivable_applications_all ara
                                WHERE
                                        1=1
                                        --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                                        --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                                AND     ara.customer_trx_id     = aps.customer_trx_id
                                AND     ara.payment_schedule_id = aps.payment_schedule_id
                                AND     (
                                                (
                                                        ara.REVERSAL_GL_DATE is Null)
                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                AND     TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                        (
                                SELECT
                                        sum(nvl(aaa.amount,0))
                                FROM
                                        ar_adjustments_all aaa
                                WHERE
                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                AND     aaa.postable            = 'Y'
                                AND     aaa.gl_date             <= :p_as_of_date ),0) )
                else
                        (aps.amount_due_original - nvl(
                        (
                                SELECT
                                        SUM (NVL (ara.amount_applied, 0))
                                FROM
                                        ar_receivable_applications_all ara
                                WHERE
                                        1                               =1
                                AND     ara.applied_customer_trx_id     = aps.customer_trx_id
                                AND     ara.applied_payment_schedule_id = aps.payment_schedule_id
                                        --                               AND ara.customer_trx_id = aps.customer_trx_id
                                        --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                                AND     (
                                                (
                                                        ara.REVERSAL_GL_DATE is Null)
                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                AND     TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                        (
                                SELECT
                                        sum(nvl(aaa.amount,0))
                                FROM
                                        ar_adjustments_all aaa
                                WHERE
                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                AND     aaa.postable            = 'Y'
                                AND     aaa.gl_date             <= :p_as_of_date ),0) )
                end ) amt_due_remaining
        , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ||' '|| Bill_to_CUST.CITY ||' '|| Bill_to_CUST.STATE ||' '|| Bill_to_CUST.COUNTY ||' '|| Bill_to_CUST.POSTAL_CODE) Customer_Address
        ,Bill_to_CUST.CUST_CLASS Customer_Profile_Class
        ,Bill_to_CUST.RISK_CODE Customer_Risk
        ,Bill_to_CUST.Collector
        ,Bill_to_CUST.CREDIT_LIMIT
        ,Bill_to_CUST.ATTRIBUTE10 Credit_Insurance
        ,Bill_to_CUST.COUNTRY
        ,Bill_to_CUST.Payment_Terms
        ,RAS.NAME         AS PRIMARY_SALES_REP_NAME
        , HP.PARTY_NUMBER AS CUSTOMER_NUMBER
        , HP.PARTY_NAME   AS CUSTOMER_NAME
        , TRX_CL.TRX_CLASS
        , Trx_type.Trx_type_name
        , ra.BILL_TO_CUSTOMER_ID
FROM
        ra_customer_trx_all ra
        , ar_payment_schedules_all aps
        , hz_cust_accounts hc
        , hz_parties hp
        , hz_cust_acct_sites_all hcasa_bill
        , hz_cust_site_uses_all hcsua_bill
        , hz_party_sites hps_bill
        -- , ra_terms pt
        ,code_combination CC
        ,Bill_to_CUST
        ,RA_SALESREPS RAS
        , TRX_CL
        , Trx_type
WHERE
        1                            = 1
AND     Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
AND     RA.CUST_TRX_TYPE_SEQ_ID      =Trx_type.CUST_TRX_TYPE_SEQ_ID
AND     Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
AND     ra.customer_trx_id           = aps.customer_trx_id
AND     ra.org_id                    = aps.org_id
AND     ra.complete_flag             = 'Y'
AND     ra.bill_to_customer_id       = hc.cust_account_id
AND     hc.status                    = 'A'
AND     hp.party_id                  = hc.party_id
AND     hcasa_bill.cust_account_id   = ra.bill_to_customer_id
AND     hcasa_bill.cust_acct_site_id = hcsua_bill.cust_acct_site_id
AND     hcsua_bill.site_use_code     = 'BILL_TO'
AND     hcsua_bill.site_use_id       = ra.bill_to_site_use_id
AND     hps_bill.party_site_id       = hcasa_bill.party_site_id
AND     hcasa_bill.status            = 'A'
AND     hcsua_bill.status            = 'A'
AND     ra.customer_trx_id           = cc.customer_trx_id( +)
        AND     ra.BILL_TO_CUSTOMER_ID       = Bill_to_CUST.CUST_ACCOUNT_ID(+)
AND     aps.status IN ('OP'
                      ,'CL')
AND     aps.class                      != 'PMT'
AND     aps.gl_date                    <= :p_as_of_date
AND     aps.gl_date_closed             > :p_as_of_date
AND     RA.PRIMARY_RESOURCE_SALESREP_ID= RAS.RESOURCE_SALESREP_ID(+)
-- and     ra.trx_number                  ='12021'
AND     (
                Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
        OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
AND     (
                TRX_CL.TRX_CLASS IN (:P_TRX_CL )
        OR COALESCE(:P_TRX_CL, NULL) IS NULL )
AND     (
                hc.account_number IN (:P_CUST_NUM )
        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
AND     ra.SET_OF_BOOKS_ID = (:P_LEDGER)
AND     (
                hc.ACCOUNT_NAME IN (:P_Party_Name )
        OR COALESCE(:P_Party_Name, NULL) IS NULL )
AND     (
                (
                        :P_Currency = 'Ledger Currency')
        or (
                        :P_Currency = 'Entered Currency'
                AND (
                                aps.invoice_currency_code IN (:P_invoice_currency_code )
                        OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
						and hc.account_number= '<ACCOUNT_NUMBER>'