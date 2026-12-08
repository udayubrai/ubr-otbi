-- ============================================================
-- REPORT  : Aging Bursting (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES
-- PARAMS  : :P_DAYS_EXPIRY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 971.sql (last saved 2025-07-28)
-- FAMILY  : F051 (master)
-- TAGS    : aging, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CUSTOMER_CONTACT AS(SELECT
  CP.CONTACT_POINT_ID
                               , CP.CONTACT_POINT_TYPE
                               , (DECODE(CP.CONTACT_POINT_TYPE
                               , 'EMAIL', CP.EMAIL_ADDRESS
      , 'WEB'                  , CP.URL
        , 'PHONE'              , CP.RAW_PHONE_NUMBER
          , 'INSTANT_MESSAGING', CP.INSTANT_MESSAGING_ADDRESS
            , NULL)) AS CONTACT_POINT_VALUE
  , CP.OWNER_TABLE_ID
  , CP.RELATIONSHIP_ID
  , CHP.PERSON_FIRST_NAME
  , CHP.PERSON_MIDDLE_NAME
  , CHP.PERSON_LAST_NAME
  , CAR.CUST_ACCOUNT_ID
FROM
  HZ_CONTACT_POINTS CP
  ,HZ_CUST_ACCOUNT_ROLES CAR
  , HZ_PARTIES CHP
  -- , HZ_CUST_ACCOUNTS HCA
WHERE
  CP.OWNER_TABLE_NAME = 'HZ_PARTIES'
AND CP.RELATIONSHIP_ID IS NOT NULL
and CAR.CONTACT_PERSON_ID = CHP.PARTY_ID
and UPPER(CAR.STATUS)     = UPPER('A')
AND CAR.CONTACT_PERSON_ID = CP.OWNER_TABLE_ID(           +)
AND CAR.RELATIONSHIP_ID   = CP.RELATIONSHIP_ID(          +)
-- and HCA.CUST_ACCOUNT_ID          = CAR.CUST_ACCOUNT_ID(+)
-- and HCA.ACCOUNT_NUMBER           ='<ACCOUNT_NUMBER>'
)

SELECT
  PARTY_NAME                        AS KEY
  , 'CR EXPIRY NOTIFICATION REPORT' AS TEMPLATE
  , 'EN-US' LOCALE
  , 'PDF' OUTPUT_FORMAT
  , 'EMAIL' DEL_CHANNEL
  ,PARTY_NAME||'_'||'CR_Expiry' OUTPUT_NAME
  ,EMAIL_ADDRESS PARAMETER1
  ,'BIPUBLISHER-REPORT@person' PARAMETER3
  ,'SFC AR Customer Registration Expiry Report'||' '||TRUNC(SYSDATE) PARAMETER4
   ,'Hi'||' '||PERSON_FIRST_NAME||' '||PERSON_LAST_NAME||','||chr(10)||'Your Customer Registration Number '||CR_NUMBER||' is Expiring/Expired on '||CR_EXPIRATION_DATE||'.'||chr(10)||'Kindly get in touch with SFC Accounts Receivable Team.'||chr(10)||'Thank You'||chr(10)||'SFC Accounts Receivable Team.' PARAMETER5
  , 'TRUE' PARAMETER6
FROM
  (
    SELECT

      PARTY_NAME
      ,ACCOUNT_NUMBER
      ,CR_NUMBER
      ,DAYS_PAST_DUE
      ,CR_EXPIRATION_DATE
      ,DAYS_EXPIRY
      ,SALES_CHANNEL
      ,SALES_PERSON
      ,REGION
      ,CUSTOMER_TYPE
      ,EMAIL_ADDRESS
     ,PERSON_FIRST_NAME
     ,PERSON_LAST_NAME
    FROM
      (
        SELECT
          HZP.PARTY_NAME       AS PARTY_NAME
          , HCA.ACCOUNT_NUMBER AS ACCOUNT_NUMBER
          , HCA.ATTRIBUTE4     AS CR_NUMBER
          ,CEIL(HCA.ATTRIBUTE_DATE1-TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR') ) DAYS_PAST_DUE
          ,TO_CHAR(HCA.ATTRIBUTE_DATE1 ,'DD-MON-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')CR_EXPIRATION_DATE
          ,HCAS.ATTRIBUTE1 SALES_CHANNEL
          ,HCSU.ATTRIBUTE2 SALES_PERSON
          ,HCSU.ATTRIBUTE1 REGION
          ,
          CASE
          WHEN
            CEIL(HCA.ATTRIBUTE_DATE1-TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR') ) <1
          THEN
            'EXPIRED'
          WHEN
            CEIL(HCA.ATTRIBUTE_DATE1-TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR') )>=1
          THEN
            'EXPIRING IN'
          END DAYS_EXPIRY
            ,HCA.CUSTOMER_TYPE
            -- ,decode(hzp.party_name
            -- ,'UAT Customer 01','user@example.com'
              -- ,'user@example.com')email_address
			  ,'user@example.com'email_address
          , 'UDAY.BHASKAR@person' USER_NA
		  ,CC.PERSON_FIRST_NAME
		  ,CC.PERSON_LAST_NAME
        FROM
          HZ_CUST_ACCOUNTS HCA
          , HZ_PARTIES HZP
          , HZ_CUST_ACCT_SITES_ALL HCAS
          , HZ_CUST_SITE_USES_ALL HCSU
		  ,CUSTOMER_CONTACT CC
        WHERE
          1                        = 1
        AND HZP.PARTY_TYPE         = 'ORGANIZATION'
        AND HZP.PARTY_ID           = HCA.PARTY_ID
        AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
        AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
        AND HCSU.SITE_USE_CODE     ='BILL_TO'
          -- AND HCA.ACCOUNT_NUMBER   = '<ACCOUNT_NUMBER>'
        AND HCA.CUSTOMER_TYPE='R'
       AND  HCA.CUST_ACCOUNT_ID=CC.CUST_ACCOUNT_ID(+)
        -- and HZP.PARTY_NAME in('UAT Customer 01','Herfy Food Services Co.')
		)
    WHERE
      1=1
    AND (
        (
          DAYS_EXPIRY) IN (:P_DAYS_EXPIRY)
      OR COALESCE(:P_DAYS_EXPIRY, NULL) IS NULL )
    AND DAYS_PAST_DUE<=15 )