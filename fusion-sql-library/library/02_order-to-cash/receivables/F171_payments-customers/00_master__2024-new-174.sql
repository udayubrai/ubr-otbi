-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_DATE, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS_TL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_LINK, :P_PARTY_NAME, :P_POSTED_FLAG, :P_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 174.sql (last saved 2025-07-28)
-- FAMILY  : F171 (master)
-- TAGS    : payments, customers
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
-- select * from(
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
                        , HCA.CUSTOMER_CLASS_CODE CUST_CLASS
                        , HCA.CUSTOMER_TYPE CUST_TYPE
                        , HCA.ACCOUNT_NAME CUST_ACCOUNT
                        , HP.Party_ID
                        , HP.PARTY_NAME
                        , HP.PARTY_NUMBER
                        , HCSU.SITE_USE_ID
                        , HCSU.CUST_ACCT_SITE_ID
                        , HPS.PARTY_SITE_ID
                        , HPS.PARTY_SITE_NAME
                        , HPS.LOCATION_ID
                        , HL.CITY
                        , HPS.PARTY_SITE_NUMBER
                        , HL.STATE
                        , HL.ADDRESS1
                        , HL.ADDRESS2
                        , HL.PROVINCE
                        , HL.POSTAL_CODE
                        , HL.COUNTRY
                        , HL.COUNTY
                        , CustomerProfile.RISK_CODE
                        , CustomerProfile.CREDIT_LIMIT
                        , CUSTOMERPROFILE.ATTRIBUTE10
                        , ar.NAME  AS Collector
                        , rtl.name as Payment_Terms
                FROM
                        HZ_CUST_ACCOUNTS HCA
                        , HZ_CUST_SITE_USES_ALL HCSU
                        , HZ_CUST_ACCT_SITES_ALL HCAS
                        , HZ_PARTY_SITES HPS
                        , HZ_LOCATIONS HL
                        , HZ_PARTIES HP
                        , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
                        , AR_COLLECTORS ar
                        , RA_TERMS_TL RTL
                WHERE
                        HCA.PARTY_ID = HP.PARTY_ID
                        --AND HCA.ACCOUNT_NUMBER ='<ACCOUNT_NUMBER>'
                AND     HCA.CUST_ACCOUNT_ID          =HCAS.CUST_ACCOUNT_ID
                and     HCSU.CUST_ACCT_SITE_ID       = HCAS.CUST_ACCT_SITE_ID
                AND     HCAS.PARTY_SITE_ID           = HPS.PARTY_SITE_ID
                AND     HPS.LOCATION_ID              = HL.LOCATION_ID
                AND     HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
                AND     CUSTOMERPROFILE.collector_id = ar.collector_id(+)
                AND     TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
                AND     TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
                AND     CUSTOMERPROFILE.SITE_USE_ID IS NULL
                AND     RTL.term_id(+)   = CustomerProfile.STANDARD_TERMS
                and     HCSU.PRIMARY_FLAG='Y' )
select
        Customer_Number
        , party_name
        , Customer_Profile_Class
        , Customer_Risk
        , Customer_Address
        , Country_code
        , Collector
        , Payment_Terms
        , DSO
        , Credit_Limit
        , Credit_Insurance
        -- , invoice_currency_code
        , cm_amount
        , cash_amount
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
                        "1 to 30"
                else
                        "1 to 30 Native"
                END ) "1 to 30"
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        amount_due_original
                else
                        amount_due_original_Native
                END ) amount_due_original
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        not_due_amount
                else
                        not_due_amount_Native
                END ) not_due_amount
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        "31 to 60"
                else
                        "31 to 60 Native"
                END ) "31 to 60"
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        "61 to 90"
                else
                        "61 to 90 Native"
                END ) "61 to 90"
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        "91 to 180"
                else
                        "91 to 180 Native"
                END ) "91 to 180"
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        "181 to 360"
                else
                        "181 to 360 Native"
                END ) "181 to 360 Native"
        , (
                Case
                when
                        :P_Currency = 'LC'
                then
                        "More than 360"
                else
                        "More than 360 Native"
                END ) "More than 360 Native"
				, PRIMARY_SALES_REP_NAME
from
        (
                SELECT
                        Customer_Number
                        , party_name
                        , Customer_Profile_Class
                        , Customer_Risk
                        , Customer_Address
                        , Country_code
                        , Collector
                        , Payment_Terms
                        , DSO
                        , Credit_Limit
                        , Credit_Insurance
                        , invoice_currency_code
						, PRIMARY_SALES_REP_NAME
                        , SUM(amount_due_original)     AS amount_due_original_Native
                        , SUM(amount_due_original_USD) AS amount_due_original
                        , SUM("Not Due Amount")        AS not_due_amount
                        , SUM("Not Due Amount Native") AS not_due_amount_Native
                        , -SUM("CM Amount")            AS cm_amount
                        , -SUM("CASH Amount")          AS cash_amount
                        , SUM("1 to 30")               AS "1 to 30"
                        , SUM("1 to 30 Native")        AS "1 to 30 Native"
                        , SUM("31 to 60")              AS "31 to 60"
                        , SUM("31 to 60 Native")       AS "31 to 60 Native"
                        , SUM("61 to 90")              AS "61 to 90"
                        , SUM("61 to 90 Native")       AS "61 to 90 Native"
                        , SUM("91 to 180")             AS "91 to 180"
                        , SUM("91 to 180 Native")      AS "91 to 180 Native"
                        , SUM("181 to 360")            AS "181 to 360"
                        , SUM("181 to 360 Native")     AS "181 to 360 Native"
                        , SUM("More than 360")         AS "More than 360"
                        , SUM("More than 360 Native")  AS "More than 360 Native"
                FROM
                        (
                                select
                                        "Transaction Type Name"
                                        , party_name
                                        , Customer_Number
                                        , PARTY_SITE_NUMBER
                                        , "SALESREP_ID"
                                        , Rep
                                        , Sales
                                        , Email_SM
                                        , Payment_Terms
                                        , purchase_order
                                        , gl_date
                                        , due_date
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
                                        , -1*"CM Amount"*exchange_rate "CM Amount"
                                        , -1*"CASH Amount"*exchange_rate "CASH Amount"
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
                                        , "Transaction Date"
                                        , "Transaction Number"
                                        , invoice_currency_code
                                        , exchange_rate
                                        , amount_due_original
                                        , nvl(amount_due_original,'0')*nvl(exchange_rate,1) amount_due_original_USD
                                        , amount_adjusted
                                        , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0')) "Open_amount_adjusted"
                                        , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0'))*exchange_rate "amount_due_adjusted"
                                        , nvl(amt_due_remaining,'0') amt_due_remaining
                                        , nvl(amt_due_remaining,'0')*nvl(exchange_rate,1) amt_due_remaining_USD
                                        , Customer_Profile_Class
                                        , Customer_Risk
                                        , Customer_Address
                                        , COUNTRY AS Country_code
                                        , Collector
                                        , NULL AS DSO
                                        , Credit_Limit
                                        , Credit_Insurance
                                        ,TYPE
                                        ,Posted_flag
										, PRIMARY_SALES_REP_NAME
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
                                                        , nvl(
                                                        (
                                                                Select
                                                                        LISTAGG(T2.SALES_ORDER, ';') WITHIN GROUP (ORDER BY T2.CUSTOMER_TRX_ID,T2.SALES_ORDER) "Sales"
                                                                FROM
                                                                        (
                                                                                Select DISTINCT
                                                                                        RAL.CUSTOMER_TRX_ID
                                                                                        , RAL.SALES_ORDER
                                                                                FROM
                                                                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                                                                WHERE
                                                                                        RAL.CUSTOMER_TRX_ID = ra.customer_trx_id)T2 ),null) Sales
                                                        , null Email_SM
                                                        , null Milestone1
                                                        , null Milestone2
                                                        , null Milestone3
                                                        , null Milestone4
                                                        , null Milestone5
                                                        -- , nvl(pt.name,null) Payment_Terms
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
                                                        ,
                                                        CASE
                                                        WHEN
                                                                cc.rctg_gl_date = ''
                                                        THEN
                                                                'Not Posted'
                                                        ELSE
                                                                'Posted'
                                                        END Posted_flag
                                                        , (
                                                                CASE
                                                                WHEN
                                                                        :p_link = '2'
                                                                THEN
                                                                        (
                                                                                SELECT
                                                                                        gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7
                                                                                FROM
                                                                                        xla_transaction_entities xte
                                                                                        , xla_events xev
                                                                                        , xla_ae_headers xah
                                                                                        , xla_ae_lines xal
                                                                                        , gl_code_combinations gcc
                                                                                WHERE
                                                                                        1      = 1
                                                                                AND     ROWNUM = '1'
                                                                                        -- AND     GCC.segment2 IN('120010'
                                                                                        -- ,'195000'
                                                                                        -- ,'195100'
                                                                                        -- ,'120159')
                                                                                AND     ra.customer_trx_id = xte.source_id_int_1
                                                                                AND     xev.entity_id      = xte.entity_id
                                                                                AND     xah.event_id       = xev.event_id
                                                                                AND     xah.ae_header_id   = xal.ae_header_id
                                                                                AND     xah.je_category_name IN ('Sales Invoices'
                                                                                                                ,'Receipts'
                                                                                                                ,'Credit Memos'
                                                                                                                ,'Debit Memos')
                                                                                AND     xah.gl_transfer_status_code = 'Y'
                                                                                AND     xah.ledger_id               = (:p_ledger)
                                                                                        -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
                                                                                AND     xah.ledger_id             = xal.ledger_id
                                                                                AND     xal.accounting_class_code = 'RECEIVABLE'
                                                                                AND     xal.code_combination_id   = gcc.code_combination_id )
                                                                ELSE
                                                                        'NA'
                                                                END ) gl_account
                                                        , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ||' '|| Bill_to_CUST.CITY ||' '|| Bill_to_CUST.STATE ||' '|| Bill_to_CUST.COUNTY ||' '|| Bill_to_CUST.POSTAL_CODE) Customer_Address
                                                        ,Bill_to_CUST.CUST_CLASS Customer_Profile_Class
                                                        ,Bill_to_CUST.RISK_CODE Customer_Risk
                                                        ,Bill_to_CUST.Collector
                                                        ,Bill_to_CUST.CREDIT_LIMIT
                                                        ,Bill_to_CUST.ATTRIBUTE10 Credit_Insurance
                                                        ,Bill_to_CUST.COUNTRY
                                                        ,Bill_to_CUST.Payment_Terms
														, BillToPartySales.PARTY_NAME    AS PRIMARY_SALES_REP_NAME
                                                FROM
                                                        ra_customer_trx_all ra
                                                        , ar_payment_schedules_all aps
                                                        , ra_cust_trx_types_all rt
                                                        , hz_cust_accounts hc
                                                        , hz_parties hp
                                                        , hz_cust_acct_sites_all hcasa_bill
                                                        , hz_cust_site_uses_all hcsua_bill
                                                        , hz_party_sites hps_bill
                                                        -- , ra_terms pt
                                                        ,code_combination CC
                                                        ,Bill_to_CUST
														,        (
                SELECT
                        rct.customer_trx_id
                      , hp.party_name
                      , hp.email_address
                FROM
                        HZ_PARTIES hp
                      , jtf_rs_salesreps jrs
                      , ra_customer_trx_all rct
                WHERE
                        hp.party_id(             +) = jrs.resource_id
                AND     jrs.resource_salesrep_id(+) =rct.PRIMARY_RESOURCE_SALESREP_ID
                AND     jrs.status                  ='A' ) BillToPartySales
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
                                                AND     ra.customer_trx_id           =cc.customer_trx_id(            +)
                                                AND     ra.BILL_TO_CUSTOMER_ID       = Bill_to_CUST.CUST_ACCOUNT_ID( +)
                                                AND     ra.BILL_TO_SITE_USE_ID       = Bill_to_CUST.SITE_USE_ID(     +)
                                                        --AND aps.amount_due_remaining <> 0
                                                AND     aps.status IN ('OP'
                                                                      ,'CL')
                                                AND     aps.class          != 'PMT'
                                                AND     aps.gl_date        <= :p_as_of_date
                                                AND     aps.gl_date_closed > :p_as_of_date
												AND     BillToPartySales.customer_trx_id(        +)  = ra.Customer_Trx_ID
                                                        -- AND     (
                                                        -- RT.TYPE IN (:P_Type)
                                                        -- OR COALESCE(:P_Type, NULL) IS NULL )
                                                        /*   AND     (
                                                        (
                                                        :P_CUST_NUM   = 'All'
                                                        AND hc.account_number LIKE '%' )
                                                        OR (
                                                        :P_CUST_NUM   <> 'All'
                                                        AND hc.account_number = :P_CUST_NUM)) */
                                                        -- AND ra.SET_OF_BOOKS_ID = SUBSTR(:P_LEDGER,1,15)
                                                AND     (
                                                                hc.account_number IN (:P_CUST_NUM )
                                                        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                                                AND     ra.SET_OF_BOOKS_ID = (:P_LEDGER)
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
                                                        , null Sales
                                                        , null Email_SM
                                                        , null Milestone1
                                                        , null Milestone2
                                                        , null Milestone3
                                                        , null Milestone4
                                                        , null Milestone5
                                                        -- , null Payment_Terms
                                                        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                                                        , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                                                        , nvl(TRUNC(acr.RECEIPT_DATE),null) "Transaction Date"
                                                        , acr.receipt_number "Transaction Number"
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
                                                        ,null Posted_flag
                                                        , (
                                                                CASE
                                                                WHEN
                                                                        :p_link = '2'
                                                                THEN
                                                                        (
                                                                                SELECT
                                                                                        gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7
                                                                                FROM
                                                                                        xla_transaction_entities xte
                                                                                        , xla_events xev
                                                                                        , xla_ae_headers xah
                                                                                        , xla_ae_lines xal
                                                                                        , gl_code_combinations gcc
                                                                                WHERE
                                                                                        1      = 1
                                                                                AND     ROWNUM = '1'
                                                                                        -- AND     GCC.segment2 IN('120159')
                                                                                AND     acr.cash_receipt_id         = xte.source_id_int_1
                                                                                AND     xev.entity_id               = xte.entity_id
                                                                                AND     xah.event_id                = xev.event_id
                                                                                AND     xah.ae_header_id            = xal.ae_header_id
                                                                                AND     xah.je_category_name        = 'Receipts'
                                                                                AND     xah.gl_transfer_status_code = 'Y'
                                                                                        -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
                                                                                AND     xah.ledger_id             = (:p_ledger)
                                                                                AND     xah.ledger_id             = xal.ledger_id
                                                                                AND     xal.accounting_class_code = 'UNAPP'
                                                                                AND     xal.code_combination_id   = gcc.code_combination_id )
                                                                ELSE
                                                                        'NA'
                                                                END ) gl_account
                                                        ,null Customer_Address
                                                        ,null Customer_Profile_Class
                                                        ,null Customer_Risk
                                                        ,null Collector
                                                        ,null CREDIT_LIMIT
                                                        ,null Credit_Insurance
                                                        ,null COUNTRY
                                                        ,null Payment_Terms
														,null PRIMARY_SALES_REP_NAME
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
                                                        /* AND     (
                                                        (
                                                        :P_CUST_NUM   = 'All'
                                                        AND hc.account_number LIKE '%' )
                                                        OR (
                                                        :P_CUST_NUM   <> 'All'
                                                        AND hc.account_number = :P_CUST_NUM)) */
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
                                                AND     hp.party_id = hc.party_id) a1
                                where
                                        1=1
                                AND     (
                                                TYPE IN (:P_Type)
                                        OR COALESCE(:P_Type, NULL) IS NULL )
                                and     Posted_flag in (:P_Posted_flag))
                GROUP by
                        Customer_Number
                        , party_name
                        , Customer_Profile_Class
                        , Customer_Risk
                        , Customer_Address
                        , Country_code
                        , Collector
                        , Payment_Terms
                        , DSO
                        , Credit_Limit
                        , Credit_Insurance
                        , invoice_currency_code
						, PRIMARY_SALES_REP_NAME
                        -- ,total_days
                ORDER by
                        party_name
                -- )
        )A