-- ============================================================
-- REPORT  : Payments Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 214@2024-10-29_171236 (last saved 2025-07-28)
-- FAMILY  : F204 (variant)
-- TAGS    : payments, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
              PS.CUSTOMER_ID
              ,PS.CUSTOMER_TRX_ID
              , PS.TRX_NUMBER
              , NULL ORIGINAL_TRX
              , '' SO_REFERENCE
              , PS.GL_DATE
              , PS.CLASS
              , SUBSTR(PS.CLASS,1,1) CLASS_SHORT
              , PS.AMOUNT_DUE_ORIGINAL * NVL(PS.EXCHANGE_RATE,1) AMOUNT_DUE_ORIGINAL
              , 0 CM_AMT
              , PS.ORG_ID
              ,'Payment' INVOICE_TYPE
              ,nvl(
              (
                SELECT
                  SUM (NVL (ara.ACCTD_AMOUNT_APPLIED_TO, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                 AND ara.payment_schedule_id = ps.payment_schedule_id
				and ARA.STATUS= 'APP'
                -- AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0)  AMOUNT_APPLIED
              ,nvl(PS.AMOUNT_CREDITED,0)  * NVL(PS.EXCHANGE_RATE,1) AMOUNT_CREDITED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              -- ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE
              -- ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
              ,(PS.AMOUNT_DUE_ORIGINAL * NVL(PS.EXCHANGE_RATE,1) + nvl(
              (
                SELECT
                  SUM (NVL (ara.ACCTD_AMOUNT_APPLIED_TO, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                -- AND ara.applied_customer_trx_id     = ps.customer_trx_id
				and ARA.STATUS= 'APP'
                -- AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0)) AMOUNT_DUE
              ,'UNION 7'UNIONS
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              ,PS.EXCHANGE_RATE
              , FUB.BU_ID
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_CUST_ACCT_SITES_ALL HCAS
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTIES PARTY
              , HZ_PARTY_SITES PartySite
              , FUN_ALL_BUSINESS_UNITS_V FUB
              , HZ_CUST_SITE_USES_ALL HCSU
              , HZ_LOCATIONS Location
              , FND_SETID_ASSIGNMENTS FSD
            WHERE
              1                      =1
            AND PS.GL_DATE           <= (:P_AS_OF_DATE)
            AND PS.CUSTOMER_ID       = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID   = PARTY.PARTY_ID
            AND FUB.BU_ID            =PS.ORG_ID
            AND PS.CLASS             = 'PMT'
            AND HCAS.CUST_ACCOUNT_ID = HCAS.CUST_ACCOUNT_ID
            AND HCAS.SET_ID          = SetIdSet.SET_ID
            AND HCAS.PARTY_SITE_ID   = PartySite.PARTY_SITE_ID
            AND PartySite.PARTY_ID   = PARTY.PARTY_ID
              -- AND SET_NAME                = 'IFI KSA Set'
            AND HCAS.status              = 'A'
            AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
            AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
            AND PartySite.LOCATION_ID    = Location.LOCATION_ID
            AND FSD.SET_ID               =SetIdSet.SET_ID
            and FSD.DETERMINANT_VALUE    =FUB.BU_ID
            and FSD.DETERMINANT_TYPE     ='BU'
            and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
						and CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
			and PS.TRX_NUMBER= '4479'