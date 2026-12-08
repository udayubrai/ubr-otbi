-- ============================================================
-- REPORT  : Payments Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_DATE, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_PARTY_NAME, :P_TRX_NUMBER, :P_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 214.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- (Hp.Party_Name||'-'||'('||hc.account_number||')')
--*----------------------------------------------------------------------------------------------*
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------------------*
--* 20 July 2023   Uday Bhaskar Intial Development of the report
--* 28 July 2023   Uday Bhaskar Added GL code combination
--* -------------   -------------------  ------------ -------------------------------------------------------*
SELECT
        Customer_Number
        , party_name
        , DSO
        , Transaction_Date
        , Transaction_Number
        , due_date
        , type
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        'USD'
                else
                        invoice_currency_code
                END ) invoice_currency_code
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        amt_due_remaining
                else
                        amt_due_remaining_Native
                END ) amt_due_remaining
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        CASH_Amount
                else
                        CASH_Amount_Native
                END ) CASH_Amount
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        CM_Amount
                else
                        CM_Amount_native
                END ) CM_Amount
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        amount_due_original
                else
                        amount_due_original_NATIVE
                END ) amount_due_original
FROM
        (
                select
                        "Transaction Type Name"
                        , party_name
                        , Customer_Number
                        , PARTY_SITE_NUMBER
                        , "SALESREP_ID"
                        , Rep
                        , Email_SM
                        -- , Payment_Terms
                        , purchase_order
                        , gl_date
                        -- , due_date
                        , total_days
                        ,
                        case
                        when
                                total_days < 1
                        then
                                amt_due_remaining*exchange_rate
                        end "Not Due Amount"
                        ,
                        case
                        when
                                total_days < 1
                        then
                                amt_due_remaining
                        end "Not Due Amount Native"
                        , -1*"CM Amount"*exchange_rate CM_Amount_native
                        , -1*"CM Amount" CM_Amount
                        , -1*"CASH Amount"*exchange_rate CASH_Amount_Native
                        , -1*"CASH Amount" CASH_Amount
                        ,
                        case
                        when
                                total_days between 1
                                and 30
                        then
                                amt_due_remaining*exchange_rate
                        end "1 to 30"
                        ,
                        case
                        when
                                total_days between 1
                                and 30
                        then
                                amt_due_remaining
                        end "1 to 30 Native"
                        ,
                        case
                        when
                                total_days between 31
                                and 60
                        then
                                amt_due_remaining*exchange_rate
                        end "31 to 60"
                        ,
                        case
                        when
                                total_days between 31
                                and 60
                        then
                                amt_due_remaining
                        end "31 to 60 Native"
                        ,
                        case
                        when
                                total_days between 61
                                and 90
                        then
                                amt_due_remaining*exchange_rate
                        end "61 to 90"
                        ,
                        case
                        when
                                total_days between 61
                                and 90
                        then
                                amt_due_remaining
                        end "61 to 90 Native"
                        ,
                        case
                        when
                                total_days between 91
                                and 180
                        then
                                amt_due_remaining*exchange_rate
                        end "91 to 180"
                        ,
                        case
                        when
                                total_days between 91
                                and 180
                        then
                                amt_due_remaining
                        end "91 to 180 Native"
                        ,
                        case
                        when
                                total_days between 181
                                and 360
                        then
                                amt_due_remaining*exchange_rate
                        end "181 to 360"
                        ,
                        case
                        when
                                total_days between 181
                                and 360
                        then
                                amt_due_remaining
                        end "181 to 360 Native"
                        ,
                        case
                        when
                                total_days > to_number('360')
                        then
                                amt_due_remaining*exchange_rate
                        end "More than 360"
                        ,
                        case
                        when
                                total_days > to_number('360')
                        then
                                amt_due_remaining
                        end "More than 360 Native"
                        , Transaction_Date
                        , Transaction_Number
                        , invoice_currency_code
                        , exchange_rate
                        , amount_due_original
                        , nvl(amount_due_original,'0')*nvl(exchange_rate,1) amount_due_original_NATIVE
                        , amount_adjusted
                        , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0')) "Open_amount_adjusted"
                        , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0'))*exchange_rate "amount_due_adjusted"
                        , nvl(amt_due_remaining,'0') amt_due_remaining
                        , nvl(amt_due_remaining,'0')*nvl(exchange_rate,1) AMT_DUE_REMAINING_NATIVE
                        , NULL AS DSO
                        , due_date
                        , type
                from
                        (
                                Select
                                        RT.NAME "Transaction Type Name"
                                        -- , hp.party_name
                                        ,hc.ACCOUNT_NAME party_name
                                        , hc.account_number Customer_Number
                                        , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                                        , hps_bill.PARTY_SITE_NUMBER
                                        , nvl(ra.PRIMARY_RESOURCE_SALESREP_ID,null) "SALESREP_ID"
                                        , null Rep
                                        , null Email_SM
                                        , null Milestone1
                                        , null Milestone2
                                        , null Milestone3
                                        , null Milestone4
                                        , null Milestone5
                                        -- , nvl(pt.name,null) Payment_Terms
                                        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                                        , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                                        , nvl(TRUNC(ra.trx_date),null) Transaction_Date
                                        , ra.trx_number Transaction_Number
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
                                                        RT.NAME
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
                                        , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Bill_To_Cust_Ref"
                                        , nvl(hcasa_bill.ORIG_SYSTEM_REFERENCE,null) "Orig_Sys_Bill_to_Cus_Add_Ref"
                                        , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Ship_to_Cus_Acc_Ref"
                                        , nvl(hcasa_bill.ORIG_SYSTEM_REFERENCE,null) "Orig_Ship_Cus_Acc_Add_Ref"
                                        , RT.TYPE
                                FROM
                                        ra_customer_trx_all ra
                                        , ar_payment_schedules_all aps
                                        , ra_cust_trx_types_all rt
                                        , hz_cust_accounts hc
                                        , hz_parties hp
                                        , hz_cust_acct_sites_all hcasa_bill
                                        , hz_cust_site_uses_all hcsua_bill
                                        , hz_party_sites hps_bill
                                WHERE
                                        1 = 1
                                        -- AND     ra.TERM_ID                   = pt.TERM_ID(+)
                                AND     ra.customer_trx_id           = aps.customer_trx_id
                                AND     ra.org_id                    = aps.org_id
                                AND     ra.complete_flag             = 'Y'
                                AND     ra.cust_trx_type_seq_id      = rt.cust_trx_type_seq_id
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
                                        -- AND     ra.customer_trx_id           =cc.customer_trx_id(            +)
                                        -- AND     ra.BILL_TO_CUSTOMER_ID       = Bill_to_CUST.CUST_ACCOUNT_ID( +)
                                        -- AND     ra.BILL_TO_SITE_USE_ID       = Bill_to_CUST.SITE_USE_ID(     +)
                                        --AND aps.amount_due_remaining <> 0
                                AND     aps.status IN ('OP'
                                                      ,'CL')
                                AND     aps.class          != 'PMT'
                                AND     aps.gl_date        <= :p_as_of_date
                                AND     aps.gl_date_closed > :p_as_of_date
                                AND     (
                                                hc.account_number IN (:P_CUST_NUM )
                                        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                                AND     ra.SET_OF_BOOKS_ID = (:P_LEDGER)
                                AND     (
                                                hc.ACCOUNT_NAME IN (:P_Party_Name )
                                        OR COALESCE(:P_Party_Name, NULL) IS NULL )
                                AND     (
                                                :P_Trx_number IS NULL
                                        OR (
                                                        UPPER( ra.trx_number) LIKE UPPER('%' || :P_Trx_number || '%') ) )
                                AND     (
                                                (
                                                        :P_Currency = 'LC')
                                        or (
                                                        :P_Currency = 'EC'
                                                AND (
                                                                aps.invoice_currency_code IN (:P_invoice_currency_code )
                                                        OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
                                
                                UNION ALL
                                
                                Select
                                        '' "Transaction Type Name"
                                        -- , hp.party_name
                                        ,hc.ACCOUNT_NAME party_name
                                        , hc.account_number "Customer_Number"
                                        , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                                        , '' PARTY_SITE_NUMBER
                                        , null SALESREP_ID
                                        , null Rep
                                        -- , null Sales
                                        , null Email_SM
                                        , null Milestone1
                                        , null Milestone2
                                        , null Milestone3
                                        , null Milestone4
                                        , null Milestone5
                                        -- , null Payment_Terms
                                        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                                        , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                                        , nvl(TRUNC(acr.RECEIPT_DATE),null) Transaction_Date
                                        , acr.receipt_number Transaction_Number
                                        , '' purchase_order
                                        , aps.invoice_currency_code
                                        , nvl(aps.exchange_rate,1) exchange_rate
                                        , aps.amount_due_original
                                        , aps.amount_adjusted
                                        , null "CM Amount"
                                        , null "CASH Amount"
                                        , ( -nvl(
                                        (
                                                select
                                                        sum(ara.amount_applied)
                                                from
                                                        ar_cash_receipts_all acr1
                                                        , AR_RECEIVABLE_APPLICATIONS_ALL ara
                                                where
                                                        1                    =1
                                                AND     acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                                                AND     acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
                                                AND     ara.status IN ( 'ACC'
                                                                      , 'UNAPP' )
                                                AND     (
                                                                (
                                                                        ara.REVERSAL_GL_DATE is Null)
                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                AND     ara.gl_date                    <= :p_as_of_date ),0) )amt_due_remaining
                                        , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Bill_To_Cust_Ref"
                                        , null "Orig_Sys_Bill_to_Cus_Add_Ref"
                                        , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Ship_to_Cus_Acc_Ref"
                                        , null "Orig_Ship_Cus_Acc_Add_Ref"
                                        , 'CR' TYPE
                                FROM
                                        ar_cash_receipts_all acr
                                        , ar_payment_schedules_all aps
                                        , hz_cust_accounts hc
                                        , hz_parties hp
                                where
                                        1=1
                                        -- and acr.set_of_books_id = SUBSTR(:P_LEDGER,1,15)
                                and     acr.set_of_books_id = (:P_LEDGER)
                                and     acr.cash_receipt_id = aps.cash_receipt_id
                                AND     acr.status IN ('UNAPP'
                                                      ,'APP')
                                AND     aps.gl_date           <= :p_as_of_date
                                AND     aps.gl_date_closed    > :p_as_of_date
                                AND     acr.pay_from_customer = hc.cust_account_id
                                AND     hc.status             = 'A'
                                AND     (
                                                hc.account_number IN (:P_CUST_NUM )
                                        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                                AND     (
                                                hc.ACCOUNT_NAME IN (:P_Party_Name )
                                        OR COALESCE(:P_Party_Name, NULL) IS NULL )
                                AND     (
                                                (
                                                        :P_Currency = 'LC')
                                        or (
                                                        :P_Currency = 'EC'
                                                AND (
                                                                aps.invoice_currency_code IN (:P_invoice_currency_code )
                                                        OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
														  AND     (
                                                :P_Trx_number IS NULL
                                        OR (
                                                        UPPER( acr.receipt_number) LIKE UPPER('%' || :P_Trx_number || '%') ) )
                                AND     hp.party_id = hc.party_id) a1
                where
                        1=1
                AND     (
                                TYPE IN (:P_Type)
                        OR COALESCE(:P_Type, NULL) IS NULL ) )