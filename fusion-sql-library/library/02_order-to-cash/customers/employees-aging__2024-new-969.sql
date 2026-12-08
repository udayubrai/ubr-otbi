-- ============================================================
-- REPORT  : Employees Aging (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES
-- PARAMS  : :P_BU_NAME, :P_DAYS_EXPIRY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 969.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME :Savola Customer Registration Expiry for Customer Repor
MODULE : AR
PURPOSE:  Savola Customer Registration Expiry for Customer Report
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   10 /12/23       SHIVANI KURLAPALLY            INITIAL VERSION 1.0
***************************************************************************/
With BU_NAM AS
  (
    select
      "FND_SETID_SETS_VL"."SET_ID"                   as "SET_ID"
      , "FND_SETID_SETS_VL"."SET_CODE"               as "SET_CODE"
      , "FND_SETID_SETS_VL"."SET_NAME"               as "SET_NAME"
      , "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"  as "DETERMINANT_VALUE"
      , "FUN_ALL_BUSINESS_UNITS_V_1"."BU_NAME"       as "BU_NAME"
      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCT_SITE_ID" as "CUST_ACCT_SITE_ID"
      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCOUNT_ID"   as "CUST_ACCOUNT_ID"
      , "HZ_CUST_ACCT_SITES_ALL"."PARTY_SITE_ID"     as "PARTY_SITE_ID"
    from
      "FUSION"."HZ_CUST_ACCT_SITES_ALL" "HZ_CUST_ACCT_SITES_ALL"
      , "FUSION"."FUN_ALL_BUSINESS_UNITS_V" "FUN_ALL_BUSINESS_UNITS_V_1"
      , "FUSION"."FND_SETID_ASSIGNMENTS" "FND_SETID_ASSIGNMENTS"
      , "FUSION"."FND_SETID_SETS_VL" "FND_SETID_SETS_VL"
    where
      "FND_SETID_ASSIGNMENTS"."SET_ID"                 ="FND_SETID_SETS_VL"."SET_ID"
    and "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"    ="FUN_ALL_BUSINESS_UNITS_V_1"."BU_ID"
    and "FND_SETID_SETS_VL"."SET_ID"                   ="HZ_CUST_ACCT_SITES_ALL"."SET_ID"
    and "FND_SETID_ASSIGNMENTS"."DETERMINANT_TYPE"     ='BU'
    and "FND_SETID_ASSIGNMENTS"."REFERENCE_GROUP_NAME" ='HZ_CUSTOMER_ACCOUNT_SITE')
SELECT
  -- *
  PARTY_NAME
    ,ACCOUNT_NUMBER
    ,CR_NUMBER
    ,DAYS_PAST_DUE
    ,DECODE(CR_EXPIRATION_DATE
    ,'31-DEC-4712',NULL
      ,CR_EXPIRATION_DATE)CR_EXPIRATION_DATE
  ,DAYS_EXPIRY
  ,SALES_CHANNEL
  ,SALES_PERSON
  ,REGION
  ,CUSTOMER_TYPE
  -- ,USER_NA||PARTY_NAME USER_CUST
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
, BN.BU_NAME

    FROM
      HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HZP
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_SITE_USES_ALL HCSU
      , BU_NAM BN
	  		  ,CUSTOMER_CONTACT CC
    WHERE
      1                        = 1
    AND HZP.PARTY_TYPE         = 'ORGANIZATION'
    AND HZP.PARTY_ID           = HCA.PARTY_ID
    AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND BN.CUST_ACCOUNT_ID     = HCA.CUST_ACCOUNT_ID
    AND HCSU.SITE_USE_CODE     ='BILL_TO'
      -- AND HCA.ACCOUNT_NUMBER   = '<ACCOUNT_NUMBER>'
      -- AND HCA.ATTRIBUTE3 IS NOT NULL
    AND HCA.CUSTOMER_TYPE='R' )
WHERE
  1=1
AND (
    (
      DAYS_EXPIRY) IN (:P_DAYS_EXPIRY)
  OR COALESCE(:P_DAYS_EXPIRY, NULL) IS NULL )
AND (
    (
      BU_NAME) IN (:P_BU_NAME)
  OR COALESCE(:P_BU_NAME, NULL) IS NULL )
AND DAYS_PAST_DUE<=15