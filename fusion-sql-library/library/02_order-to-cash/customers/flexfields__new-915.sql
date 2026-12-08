-- ============================================================
-- REPORT  : Flexfields (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 915.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*ACCOUNT DETAILS*/
WITH CUST_PROFILE AS
  (
    SELECT
      CUSTOMERPROFILE.CUST_ACCOUNT_PROFILE_ID AS PROF_CUST_ACC_PROFILE_ID
    , CUSTOMERPROFILE.CUST_ACCOUNT_ID         AS PROF_CUST_ACCOUNT_ID
    , CUSTOMERPROFILECLASSES.NAME
    , CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID AS PROFILE_PROFILE_CLASS_ID
    FROM
      HZ_CUSTOMER_PROFILES_F  CUSTOMERPROFILE
    , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
    WHERE
      CUSTOMERPROFILE.PROFILE_CLASS_ID      = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
      AND CUSTOMERPROFILE.SITE_USE_ID IS NULL
  )
SELECT DISTINCT
  HCA.ACCOUNT_NUMBER                                            AS ACCOUNT_NUMBER_CUST
, DECODE(HCA.ORIG_SYSTEM_REFERENCE,HCA.ACCOUNT_NUMBER,HCA.ORIG_SYSTEM_REFERENCE,NULL)    AS ACCOUNT_SOURCE_REFERENCE
, HCA.ACCOUNT_NAME                                              AS ACCOUNT_DESCRIPTION
, HCA.CUSTOMER_TYPE                                             AS ACCOUNT_TYPE
, TO_CHAR(HCA.ACCOUNT_ESTABLISHED_DATE,'yyyy-mm-dd hh24:mi:ss') AS ACCOUNT_ESTABLISHED_DATE
, HCA.CUSTOMER_CLASS_CODE                                       AS CUSTOMER_CLASS
, CP.NAME                                                       AS CUSTOMER_PROFILE_CLASS
, HP.PARTY_ID                                                   AS ACCOUNT_PARTY_ID
, HCAA.CUST_ACCOUNT_ID                                          AS CUST_ACCOUNT_ID
, hca.ATTRIBUTE_CATEGORY                                        AS Customer_Account_Descriptive_Flexfield_Context_Prompt
, hca.ATTRIBUTE1                                                AS Customer_Account_Descriptive_Flexfield_Segment_1
, hca.ATTRIBUTE2                                                AS Customer_Account_Descriptive_Flexfield_Segment_2
, hca.ATTRIBUTE3                                                AS Customer_Account_Descriptive_Flexfield_Segment_3
, hca.ATTRIBUTE4                                                AS Customer_Account_Descriptive_Flexfield_Segment_4
, hca.ATTRIBUTE5                                                AS Customer_Account_Descriptive_Flexfield_Segment_5
, hca.ATTRIBUTE6                                                AS Customer_Account_Descriptive_Flexfield_Segment_6
, hca.ATTRIBUTE7                                                AS Customer_Account_Descriptive_Flexfield_Segment_7
, hca.ATTRIBUTE8                                                AS Customer_Account_Descriptive_Flexfield_Segment_8
, hca.ATTRIBUTE9                                                AS Customer_Account_Descriptive_Flexfield_Segment_9
, hca.ATTRIBUTE10                                               AS Customer_Account_Descriptive_Flexfield_Segment_10
, hca.ATTRIBUTE11                                               AS Customer_Account_Descriptive_Flexfield_Segment_11
, hca.ATTRIBUTE12                                               AS Customer_Account_Descriptive_Flexfield_Segment_12
, hca.ATTRIBUTE13                                               AS Customer_Account_Descriptive_Flexfield_Segment_13
, hca.ATTRIBUTE14                                               AS Customer_Account_Descriptive_Flexfield_Segment_14
, hca.ATTRIBUTE15                                               AS Customer_Account_Descriptive_Flexfield_Segment_15
, hca.ATTRIBUTE16                                               AS Customer_Account_Descriptive_Flexfield_Segment_16
, hca.ATTRIBUTE17                                               AS Customer_Account_Descriptive_Flexfield_Segment_17
, hca.ATTRIBUTE18                                               AS Customer_Account_Descriptive_Flexfield_Segment_18
, hca.ATTRIBUTE19                                               AS Customer_Account_Descriptive_Flexfield_Segment_19
, hca.ATTRIBUTE20                                               AS Customer_Account_Descriptive_Flexfield_Segment_20
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_21
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_22
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_23
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_24
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_25
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_26
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_27
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_28
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_29
, NULL                                                          AS Customer_Account_Descriptive_Flexfield_Segment_30
, Null                                                          AS ACCOUNT_ATTRIBUTE1
, Null                                                          AS ACCOUNT_ATTRIBUTE2
, Null                                                          AS ACCOUNT_ATTRIBUTE3
, Null                                                          AS ACCOUNT_ATTRIBUTE4
, Null                                                          AS ACCOUNT_ATTRIBUTE5
, Null                                                          AS ACCOUNT_ATTRIBUTE6
, Null                                                          AS ACCOUNT_ATTRIBUTE7
, Null                                                          AS ACCOUNT_ATTRIBUTE8
, Null                                                          AS ACCOUNT_ATTRIBUTE9
, Null                                                          AS ACCOUNT_ATTRIBUTE10
, Null                                                          AS ACCOUNT_ATTRIBUTE11
, Null                                                          AS ACCOUNT_ATTRIBUTE12
, Null                                                          AS ACCOUNT_ATTRIBUTE13
, Null                                                          AS ACCOUNT_ATTRIBUTE14
, Null                                                          AS ACCOUNT_ATTRIBUTE15
, Null                                                          AS ACCOUNT_ATTRIBUTE16
, Null                                                          AS ACCOUNT_ATTRIBUTE17
, Null                                                          AS ACCOUNT_ATTRIBUTE18
, Null                                                          AS ACCOUNT_ATTRIBUTE19
, Null                                                          AS ACCOUNT_ATTRIBUTE20
, Null                                                          AS ACCOUNT_ATTRIBUTE21
, Null                                                          AS ACCOUNT_ATTRIBUTE22
, Null                                                          AS ACCOUNT_ATTRIBUTE23
, Null                                                          AS ACCOUNT_ATTRIBUTE24
, Null                                                          AS ACCOUNT_ATTRIBUTE25
, Null                                                          AS ACCOUNT_ATTRIBUTE26
, Null                                                          AS ACCOUNT_ATTRIBUTE27
, Null                                                          AS ACCOUNT_ATTRIBUTE28
, Null                                                          AS ACCOUNT_ATTRIBUTE29
, Null                                                          AS ACCOUNT_ATTRIBUTE30
, Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER1
, Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER2
, Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER3
, Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER4
, Null                                                          AS ACCOUNT_ATTRIBUTE_NUMBER5
, Null                                                          AS ACCOUNT_ATTRIBUTE_DATE1
, Null                                                          AS ACCOUNT_ATTRIBUTE_DATE2
, Null                                                          AS ACCOUNT_ATTRIBUTE_DATE3
, Null                                                          AS ACCOUNT_ATTRIBUTE_DATE4
, Null                                                          AS ACCOUNT_ATTRIBUTE_DATE5
FROM
  HZ_CUST_ACCOUNTS       HCA
, HZ_PARTIES             HP
, HZ_CUST_ACCT_SITES_ALL HCAA
, CUST_PROFILE           CP
, HZ_PARTY_SITES         hps
WHERE
  HCA.PARTY_ID            =HP.PARTY_ID
  AND HCA.CUST_ACCOUNT_ID = HCAA.CUST_ACCOUNT_ID
  AND HCA.CUST_ACCOUNT_ID = CP.PROF_CUST_ACCOUNT_ID(+)
  AND HP.PARTY_TYPE       = 'ORGANIZATION'
  AND hp.party_id            = hps.party_id
  AND
  (
    (
      HCA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      HP.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      HCAA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
	 OR
              (
                     HPS.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
              )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )