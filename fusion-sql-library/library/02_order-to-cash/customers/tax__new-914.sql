-- ============================================================
-- REPORT  : Tax (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 914.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Customer details*/
With ORIG_SYSTEM AS
     (
            SELECT
                   OriginalSystemReference.ORIG_SYSTEM_REF_ID
                 , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
                 , OriginalSystemReference.OWNER_TABLE_ID
                 , OriginalSystemReference.OWNER_TABLE_NAME
                 , OrigSystem.ORIG_SYSTEM_ID
                 , OrigSystem.ORIG_SYSTEM_NAME
            FROM
                   HZ_ORIG_SYS_REFERENCES OriginalSystemReference
                 , HZ_ORIG_SYSTEMS_VL     OrigSystem
            WHERE
                   OriginalSystemReference.ORIG_SYSTEM         = OrigSystem.ORIG_SYSTEM(+)
                   and OriginalSystemReference.OWNER_TABLE_NAME='HZ_PARTIES'
     )
SELECT DISTINCT
       'Oracle'        AS SOURCE_SYSTEM_CUSTOMER
     , HP.PARTY_NUMBER AS CUSTOMER_NUMBER
     , DECODE(OS.ORIG_SYSTEM_NAME
                   ,'Century', HP.ORIG_SYSTEM_REFERENCE
                   , NULL)           AS CUSTOMER_SOURCE_REFERENCE
     , HP.PARTY_NAME                 AS CUSTOMER_NAME
     , HP.DUNS_NUMBER_C              AS DUNS_NUMBER
     , HP.JGZZ_FISCAL_CODE           AS TAXPAYER_ID
     , NVL(HP.JGZZ_FISCAL_CODE,NULL) AS TAXPAYER_REGISTRATION_NUMBER
     , HP.GSA_INDICATOR_FLAG         AS CUSTOMER_GSA_INDICATOR
     , HP.PARTY_ID                   AS PARTY_ID
     , NULL                          AS PARTY_ATTRIBUTE1
     , NULL                          AS PARTY_ATTRIBUTE2
     , NULL                          AS PARTY_ATTRIBUTE3
     , NULL                          AS PARTY_ATTRIBUTE4
     , NULL                          AS PARTY_ATTRIBUTE5
FROM
       HZ_PARTIES       HP
     , HZ_CUST_ACCOUNTS HCA
     , ORIG_SYSTEM      OS
	 , HZ_PARTY_SITES         hps
WHERE
       1                 =1
       and HP.PARTY_ID   = OS.OWNER_TABLE_ID(+)
       AND HCA.PARTY_ID  = HP.PARTY_ID
       AND HP.PARTY_TYPE = 'ORGANIZATION'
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
                     HPS.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
              )
              OR
              (
                     :P_FROM_DATE   IS NULL
                     AND :P_TO_DATE IS NULL
              )
       )
       --and hca.account_number='<ACCOUNT_NUMBER>'
       --and hca.account_number='<ACCOUNT_NUMBER>'