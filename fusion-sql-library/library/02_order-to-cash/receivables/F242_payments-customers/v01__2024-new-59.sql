-- ============================================================
-- REPORT  : Payments Adjustments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 59.sql (last saved 2025-07-28)
-- FAMILY  : F242 (variant)
-- TAGS    : payments, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
                        RT.NAME "Transaction Type Name"
                      , hp.party_name
                      , hc.account_number "Customer_Number"
                      , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                      , hps_bill.PARTY_SITE_NUMBER
                      , nvl(ra.PRIMARY_RESOURCE_SALESREP_ID,null) "SALESREP_ID"
                      , nvl(pt.name,null) "Payment Terms"
                      , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                      , nvl(TRUNC(ra.trx_date),null) "Transaction Date"
                      , ra.trx_number "Transaction Number"
                      , nvl(ra.purchase_order,null) purchase_order
                      , aps.invoice_currency_code
                      , nvl(aps.exchange_rate,1) exchange_rate
                      , aps.amount_due_original
                      , aps.amount_adjusted
                      ,
                        
                        (
                                Case
                                        RT.NAME
                                        --When  'Credit Memo' Then
                                When
                                        'Conversion CM'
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
                                                AND     TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + (NVL(
                                        (
                                                SELECT
                                                        sum(nvl(aaa.amount,0))
                                                FROM
                                                        ar_adjustments_all aaa
                                                WHERE
                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                AND     aaa.postable            = 'Y'
                                                AND     aaa.gl_date             <= :p_as_of_date ),0)) )
                                end ) amt_due_remaining
                      , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Bill_To_Cust_Ref"
                      , nvl(hcasa_bill.ORIG_SYSTEM_REFERENCE,null) "Orig_Sys_Bill_to_Cus_Add_Ref"
                      , hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Ship_to_Cus_Acc_Ref"
                      , nvl(hcasa_bill.ORIG_SYSTEM_REFERENCE,null) "Orig_Ship_Cus_Acc_Add_Ref"
					  ,(SELECT
                                                        sum(nvl(aaa.amount,0))
                                                FROM
                                                        ar_adjustments_all aaa
                                                WHERE
                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                AND     aaa.postable            = 'Y'
												 AND    aaa.gl_date             <= :p_as_of_date) adjustments_Amt
                FROM
                        ra_customer_trx_all ra
                      , ar_payment_schedules_all aps
                      , ra_cust_trx_types_all rt
                      , hz_cust_accounts hc
                      , hz_parties hp
                      , hz_cust_acct_sites_all hcasa_bill
                      , hz_cust_site_uses_all hcsua_bill
                      , hz_party_sites hps_bill
                      , ra_terms pt
                WHERE
                        1                            = 1
                AND     ra.TERM_ID                   = pt.TERM_ID(+)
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
                AND     aps.status IN ('OP'
                                    ,'CL')
                AND     aps.class          != 'PMT'
				and ra.trx_number='11000'
                