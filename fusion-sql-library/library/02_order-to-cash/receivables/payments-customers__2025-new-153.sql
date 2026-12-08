-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_SALESREPS, RA_TERMS
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 153@2024-10-08_164259 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
              PS.CUSTOMER_ID
              , PS.CUSTOMER_SITE_USE_ID
              , PS.CUSTOMER_TRX_ID
              , PS.PAYMENT_SCHEDULE_ID
              , PS.CLASS CLASS_INV
              , NVL (CT.PRIMARY_RESOURCE_SALESREP_ID, -3 ) PRIMARY_SALESREP_ID
              --, PS.DUE_DATE DUE_DATE_INV
              --, PS.DUE_DATE
      -----------ADDED TO CORRECT THE DUE DATE FOR THE BELOW CUSTOMERS DUE TO THE WRONG UPLOAD OF DUE DATE FOR PAYMENT TERM 60 DAYS
    
      ----------------------------------------------------------------------------                
              , (
                Case
                  PS.CLASS
                When
                  'CM'
                Then
                  (ps.amount_due_original + nvl(
                  (
                    SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1=1
                      --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                      --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                    AND ara.customer_trx_id     = ps.customer_trx_id
                    AND ara.payment_schedule_id = ps.payment_schedule_id
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),(nvl(PS.AMOUNT_APPLIED,0)*-1)) + NVL(
                  (
                    SELECT
                      sum(nvl(aaa.amount,0))
                    FROM
                      ar_adjustments_all aaa
                    WHERE
                      aaa.payment_schedule_id = ps.payment_schedule_id
                    AND aaa.postable          = 'Y'
                    AND aaa.gl_date           <= :p_as_of_date ),0) )
                else
                  (ps.amount_due_original - nvl(
                  (
                    SELECT
                      SUM (NVL (ara.amount_applied, 0))
                    FROM
                      ar_receivable_applications_all ara
                    WHERE
                      1                                 =1
                    AND ara.applied_customer_trx_id     = ps.customer_trx_id
                    AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                      --                               AND ara.customer_trx_id = aps.customer_trx_id
                      --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + NVL(
                  (
                    SELECT
                      sum(nvl(aaa.amount,0))
                    FROM
                      ar_adjustments_all aaa
                    WHERE
                      aaa.payment_schedule_id = ps.payment_schedule_id
                    AND aaa.postable          = 'Y'
                    AND aaa.gl_date           <= :p_as_of_date ),0) )
                end ) AMOUNT_DUE_REMAINING
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              ,PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
              , RCT.NAME INVOICE_TYPE
              , 'UNION 3'LOWER_UNION
              -- ,PT.NAME PAYMENT_TERM
              ,(
                SELECT
                  SALES.name
                FROM
                  RA_SALESREPS sales
                  -- , Hz_parties party
                WHERE
                  sales.RESOURCE_SALESREP_ID = CT.PRIMARY_RESOURCE_SALESREP_ID
                -- AND sales.RESOURCE_ID        = party.party_id
              ) primary_salesrep_name
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , RA_CUSTOMER_TRX_ALL CT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , RA_CUST_TRX_TYPES_ALL RCT
              ,ra_terms pt
              , FUN_ALL_BUSINESS_UNITS_V FUB
            WHERE
              1                          =1
            AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
            AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
              -- AND PS.CLASS                 !='CM'
            AND PS.TERM_ID =PT.TERM_ID(+)
            AND PS.GL_DATE <= (:P_AS_OF_DATE)
            AND FUB.BU_ID =PS.ORG_ID
            AND (
                (
                  FUB.bu_name ) IN (:P_bu_name)
              OR COALESCE (:P_bu_name,NULL) IS NULL )
			  AND PS.TRX_NUMBER='24111003659'