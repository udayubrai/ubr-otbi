-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 51.sql (last saved 2025-07-28)
-- FAMILY  : F230 (master)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
          PS.CUSTOMER_ID
          ,PS.CUSTOMER_TRX_ID
          , PS.TRX_NUMBER
          , PS.TRX_NUMBER REF_TRX
          , (
            SELECT
              CT_REFERENCE
            FROM
              RA_CUSTOMER_TRX_ALL
            WHERE
              TRX_NUMBER= PS.TRX_NUMBER
            AND rownum  = 1 ) SO_REFERENCE
          , PS.GL_DATE
          , PS.CLASS
          , SUBSTR(PS.CLASS,1,1) CLASS_SHORT
          ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE_ORIGINAL
          , 0 CM_AMT
          , PS.ORG_ID
          ,RCT.NAME INVOICE_TYPE
          ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
          ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
          ,PS.TRX_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE
          -- ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
          ,PS.EXCHANGE_RATE
          ,'UNION 1'UNIONS
          , PartySite.PARTY_SITE_NUMBER
          , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
          , HCSU.LOCATION Location_name
          ,CUST_ACCT.CUSTOMER_CLASS_CODE
          ,PS.INVOICE_CURRENCY_CODE
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
          , FUN_ALL_BUSINESS_UNITS_V FUB
          , HZ_CUST_ACCT_SITES_ALL HCAS
          , HZ_CUST_SITE_USES_ALL HCSU
          , FND_SETID_SETS_VL SetIdSet
          -- , FUN_ALL_BUSINESS_UNITS_V FABU
          , FND_SETID_ASSIGNMENTS FSD
          , HZ_PARTY_SITES PartySite
          , HZ_LOCATIONS Location
        WHERE
          1                             =1
        AND PS.GL_DATE                  >=(:P_FROM_DATE)
        AND PS.GL_DATE                  <=(:P_TO_DATE)
        AND UPPER(SUBSTR(PS.CLASS,1,3)) = 'INV'
        AND PS.CUST_TRX_TYPE_SEQ_ID     =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID              = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID          = PARTY.PARTY_ID
        AND FUB.BU_ID                   = PS.ORG_ID
        AND HCAS.CUST_ACCOUNT_ID        = CUST_ACCT.CUST_ACCOUNT_ID
        AND HCAS.SET_ID                 = SetIdSet.SET_ID
        AND SetIdSet.SET_NAME           IN ( 'IFI KSA Set', 'AICA Set')
        AND CUST_ACCT.PARTY_ID          = PARTY.PARTY_ID
        AND PartySite.PARTY_ID          = PARTY.PARTY_ID
        AND HCAS.PARTY_SITE_ID          = PartySite.PARTY_SITE_ID
        AND PS.CUSTOMER_SITE_USE_ID     = HCSU.SITE_USE_ID
        AND HCAS.CUST_ACCT_SITE_ID      = HCSU.CUST_ACCT_SITE_ID
        AND PartySite.LOCATION_ID       = Location.LOCATION_ID
        AND HCAS.status                 = 'A'
        AND FSD.SET_ID                  =SetIdSet.SET_ID
        and FSD.DETERMINANT_VALUE       =FUB.BU_ID
        and FSD.DETERMINANT_TYPE        ='BU'
        and FSD.REFERENCE_GROUP_NAME    ='HZ_CUSTOMER_ACCOUNT_SITE'
		AND CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'