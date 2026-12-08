-- ============================================================
-- REPORT  : Aging Bursting (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_LOOKUP_VALUES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES
-- PARAMS  : :P_DAYS_EXPIRY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 966.sql (last saved 2025-07-28)
-- FAMILY  : F050 (variant)
-- TAGS    : aging, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  USER_NA                           AS KEY
  , 'CR EXPIRY NOTIFICATION REPORT' AS TEMPLATE
  , 'EN-US' LOCALE
  , 'PDF' OUTPUT_FORMAT
  , 'EMAIL' DEL_CHANNEL
  ,'SFC_AR_Customer_Registration_Expiry_Report'||'_'||Sysdate OUTPUT_NAME
  ,(
  SELECT
    Meaning
  FROM
    FND_LOOKUP_VALUES
  where
    UPPER(lookup_type)  ='SFC_AR_EMAIL_RECIPIENTS'
  and upper(LOOKUP_CODE)='IFI_AR_EMAIL_RECIPIENTS'
  and LANGUAGE          ='US')PARAMETER1
  -- ,USER_EMAIL PARAMETER1
  ,'user@example.com' PARAMETER3
  ,'SFC AR Customer Registration Expiry Report'||' '||TRUNC(SYSDATE)PARAMETER4
   ,'Hi SFC AR Team'||','||chr(10)||'Please find attached the list of Customers whose Customer Registration number are Expiring/Expired.'||chr(10)||'Kindly take the required action by logging into the Application.' PARAMETER5
  , 'TRUE' PARAMETER6
FROM
  (
    SELECT
      -- *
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
    
      ,USER_NA
      -- ,USER_EMAIL
      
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
          ,'Faheem Ahmad'USER_NA
          -- , 'user@example.com' USER_EMAIL
        FROM
          HZ_CUST_ACCOUNTS HCA
          , HZ_PARTIES HZP
          , HZ_CUST_ACCT_SITES_ALL HCAS
          , HZ_CUST_SITE_USES_ALL HCSU
        WHERE
          1                        = 1
        AND HZP.PARTY_TYPE         = 'ORGANIZATION'
        AND HZP.PARTY_ID           = HCA.PARTY_ID
        AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
        AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
        AND HCSU.SITE_USE_CODE     ='BILL_TO'
    
        AND HCA.CUSTOMER_TYPE='R'

      )
    WHERE
      1=1
    AND (
        (
          DAYS_EXPIRY) IN (:P_DAYS_EXPIRY)
      OR COALESCE(:P_DAYS_EXPIRY, NULL) IS NULL )
    AND DAYS_PAST_DUE<=15 )