-- ============================================================
-- REPORT  : Customers Aging (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_DATE, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NO, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 939.sql (last saved 2025-07-28)
-- FAMILY  : F203 (variant)
-- TAGS    : customers, aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select count(*) from (
WITH Line_order_details AS
  (
    select
      *
    from
      (
        SELECT
          rctl.INTERFACE_LINE_ATTRIBUTE1  AS sales_order_number
          ,rctl.INTERFACE_LINE_ATTRIBUTE7 AS delivery_name
          ,rct.purchase_order             AS purchase_order_number
          , rct.TRX_NUMBER
          ,rct.customer_trx_id
          , row_number () over
                               (
                                 PARTITION by rct.customer_trx_id
                                 order by rct.customer_trx_id desc
                               )
          rowcunt
        FROM
          ra_customer_trx_lines_all rctl
          ,ra_customer_trx_all rct
        WHERE
          1                     =1
        AND line_type           ='LINE'
        AND rctl.customer_trx_id=rct.customer_trx_id )
    where
      1        =1
    AND rowcunt= 1---
  )
  ,Contact as
  (
    SELECT
      ContactPersonParty.PERSON_FIRST_NAME
                                   , ContactPersonParty.PERSON_LAST_NAME
                                   , ContactPoint.CONTACT_POINT_TYPE
                                   , (DECODE(ContactPoint.CONTACT_POINT_TYPE
                                   , 'EMAIL', ContactPoint.EMAIL_ADDRESS
          , 'WEB'                  , ContactPoint.URL
            , 'PHONE'              , ContactPoint.RAW_PHONE_NUMBER
              , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
                , NULL)) AS CONTACT_POINT_VALUE
      , CustomerAccountContact.CUST_ACCT_SITE_ID
      ,HCSU.PRIMARY_FLAG
      ,HCA.ACCOUNT_NUMBER
      ,HCA.CUST_ACCOUNT_ID
    FROM
      HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
      , HZ_PARTIES ContactPersonParty
      ,HZ_CONTACT_POINTS ContactPoint
      , HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
    WHERE
      CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
    AND CustomerAccountContact.STATUS          = 'A'
    AND ContactPoint.OWNER_TABLE_NAME          = 'HZ_PARTIES'
    AND ContactPoint.RELATIONSHIP_ID IS NOT NULL
    AND CustomerAccountContact.RELATIONSHIP_ID   = ContactPoint.RELATIONSHIP_ID(            +)
    AND CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID(             +)
    AND HCAS.CUST_ACCT_SITE_ID                   = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
    AND HCAS.CUST_ACCT_SITE_ID                   = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID                     = HCA.CUST_ACCOUNT_ID
      -- and HCA.ACCOUNT_NUMBER           ='<ACCOUNT_NUMBER>'
    AND NVL(HCSU.STATUS,'A')                  ='A'
    AND NVL(HCA.STATUS,'A')                   ='A'
    and HCSU.SITE_USE_CODE                    ='BILL_TO'
    and upper(ContactPoint.CONTACT_POINT_TYPE)='EMAIL'
    AND HCSU.PRIMARY_FLAG                     ='Y' )
SELECT
  CUST_NO                         AS KEY
  , 'Customer Statement Original' AS TEMPLATE
  , 'EN-US' LOCALE
  , 'PDF' OUTPUT_FORMAT
  , 'EMAIL' DEL_CHANNEL
  ,CUST_NAME||'_'||'SFC AR Customer' OUTPUT_NAME
  ,
  CASE
  WHEN
    :P_REPORT_TYPE ='Yes - Through Email'
  THEN
    email_address
  ELSE
    'user@example.com'
  END PARAMETER1
  ,'BIPUBLISHER-REPORT@person' PARAMETER3
  ,'SFC AR Customer Statement Report'||' '||TRUNC(SYSDATE) PARAMETER4
  ,'Hi'||' '||PERSON_FIRST_NAME||' '||PERSON_LAST_NAME PARAMETER5
  , 'TRUE' PARAMETER6
FROM
  (
    SELECT
      CUSTOMER.CUST_NO KEY
      ,NVL(RCTA.ATTRIBUTE1,CUSTOMER.TRX_NUMBER)TRX_NUMBER
      ,CUSTOMER.CLASS
      ,CUSTOMER.AMOUNT_DUE_ORIGINAL
      ,CUSTOMER.INVOICE_TYPE
      ,CUSTOMER.AMOUNT_APPLIED
      ,CUSTOMER.DUE_DATE
      ,CUSTOMER.TRX_DATE
      ,CUSTOMER.CUST_NO
      ,CUSTOMER.CUST_NAME
      ,NVL(CUSTOMER.AMOUNT_DUE,0)AMOUNT_DUE
      ,CUSTOMER.SO_REFERENCE
      ,CUSTOMER.GL_DATE
      ,CUSTOMER.Balance_Amt
      ,CUSTOMER.DAYS_PAST_DUE
      ,CUSTOMER.PARTY_SITE_NUMBER
      ,CUSTOMER.Site_Address
      ,CUSTOMER."Below 30 Days"
      ,CUSTOMER."30 to 44 Days"
      ,CUSTOMER."45 to 59 Days"
      ,CUSTOMER."60 to 89 Days"
      ,CUSTOMER."Over 90 Days"
      ,NVL(sum(CUSTOMER."Below 30 Days")over
                                             (
                                               partition by CUSTOMER.CUST_NO
                                               order by CUSTOMER.CUST_NO
                                             )
      ,0) "S_Below 30 Days"
      ,NVL(sum(CUSTOMER."30 to 44 Days")over
                                             (
                                               partition by CUSTOMER.CUST_NO
                                               order by CUSTOMER.CUST_NO
                                             )
      ,0) "S_30 to 44 Days"
      ,NVL(sum(CUSTOMER."45 to 59 Days")over
                                             (
                                               partition by CUSTOMER.CUST_NO
                                               order by CUSTOMER.CUST_NO
                                             )
      ,0) "S_45 to 59 Days"
      ,NVL(sum(CUSTOMER."60 to 89 Days")over
                                             (
                                               partition by CUSTOMER.CUST_NO
                                               order by CUSTOMER.CUST_NO
                                             )
      ,0) "S_60 to 89 Days"
      ,NVL(sum(CUSTOMER."Over 90 Days")over
                                            (
                                              partition by CUSTOMER.CUST_NO
                                              order by CUSTOMER.CUST_NO
                                            )
      ,0) "S_Over 90 Days"
      , (
        select
          :P_AS_OF_DATE P_DATE
        FROM
          DUAL) P_DATE
      , LOD.sales_order_number
      , LOD.delivery_name
      , LOD.purchase_order_number
      ,CON.PERSON_FIRST_NAME
      ,CON.PERSON_LAST_NAME
      ,CON.CONTACT_POINT_VALUE email_address
    FROM
      (
        select
          MAIN.TRX_NUMBER
          ,MAIN.CLASS
          ,MAIN.AMOUNT_DUE_ORIGINAL
          ,MAIN.INVOICE_TYPE
          ,MAIN.AMOUNT_APPLIED
          ,MAIN.DUE_DATE
          ,MAIN.TRX_DATE
          ,MAIN.CUST_NO
          ,MAIN.CUST_NAME
          ,MAIN.AMOUNT_DUE
          ,MAIN.SO_REFERENCE
          ,MAIN.GL_DATE
          ,MAIN.Balance_Amt
          ,MAIN.DAYS_PAST_DUE
          ,:P_REPORT_TYPE REPORT_TYPE
          ,:P_AS_OF_DATE AS_OF_DATE
          ,
          case
          when
            MAIN.DAYS_PAST_DUE <30
          then
            SUM(NVL(MAIN.AMOUNT_DUE,0))
          end "Below 30 Days"
          ,
          case
          when
            MAIN.DAYS_PAST_DUE between 30
            and 44
          then
            SUM(NVL(MAIN.AMOUNT_DUE,0))
          end "30 to 44 Days"
          ,
          case
          when
            MAIN.DAYS_PAST_DUE between 45
            and 59
          then
            SUM(NVL(MAIN.AMOUNT_DUE,0))
          end "45 to 59 Days"
          ,
          case
          when
            MAIN.DAYS_PAST_DUE between 60
            and 89
          then
            SUM(NVL(MAIN.AMOUNT_DUE,0))
          end "60 to 89 Days"
          ,
          case
          when
            MAIN.DAYS_PAST_DUE > to_number('90')
          then
            SUM(NVL(MAIN.AMOUNT_DUE,0))
          end "Over 90 Days"
          ,MAIN.CUSTOMER_TRX_ID
          ,MAIN.CUSTOMER_ID
          ,MAIN.PARTY_SITE_NUMBER
          ,MAIN.Site_Address
          -- ,UNIONS
          -- ,EXCHANGE_RATE
          -- ,ORIGINAL_TRX
        from
          (
            SELECT
              -- NVL(RCTA.ATTRIBUTE1,c.TRX_NUMBER)TRX_NUMBER
              c.TRX_NUMBER TRX_NUMBER
              ,c.CLASS
              ,c.AMOUNT_DUE_ORIGINAL
              ,c.INVOICE_TYPE
              ,c.AMOUNT_APPLIED*(-1)AMOUNT_APPLIED
              ,c.DUE_DATE
              ,c.TRX_DATE
              ,c.CUST_NO
              ,c.CUST_NAME
              ,(c.AMOUNT_DUE* NVL (C.EXCHANGE_RATE, 1)) AMOUNT_DUE
              ,c.SO_REFERENCE
              ,to_char(c.GL_DATE,'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
              ,sum(c.AMOUNT_DUE* NVL (C.EXCHANGE_RATE, 1))over
                                                               (
                                                                 partition by c.CUST_NO
                                                               )
              Balance_Amt
              ,DAYS_PAST_DUE DAYS_PAST_DUE
              ,C.UNIONS
              ,C.EXCHANGE_RATE
              ,C.CUSTOMER_TRX_ID
              ,C.CUSTOMER_ID
              , C.PARTY_SITE_NUMBER
              , C.Site_Address
            FROM
              (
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
                  ,PS.TRX_DATE TRX_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
                  ,'UNION 1'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
                FROM
                  AR_PAYMENT_SCHEDULES_ALL PS
                  , RA_CUST_TRX_TYPES_ALL RCT
                  , HZ_CUST_ACCOUNTS CUST_ACCT
                  , HZ_CUST_ACCT_SITES_ALL HCAS
                  , HZ_CUST_SITE_USES_ALL HCSU
                  , FND_SETID_SETS_VL SetIdSet
                  , HZ_PARTIES PARTY
                  , HZ_PARTY_SITES PartySite
                  , HZ_LOCATIONS Location
                  , FUN_ALL_BUSINESS_UNITS_V FUB
                  , FND_SETID_ASSIGNMENTS FSD
                WHERE
                  1                          =1
                AND PS.GL_DATE               <=(:P_AS_OF_DATE)
                AND UPPER(SUBSTR(CLASS,1,3)) = 'INV'
                AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
                AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                AND HCAS.CUST_ACCOUNT_ID     = HCAS.CUST_ACCOUNT_ID
                AND HCAS.SET_ID              = SetIdSet.SET_ID
                  -- AND SET_NAME                 = 'IFI KSA Set'
                AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
                AND PartySite.PARTY_ID       = PARTY.PARTY_ID
                AND FUB.BU_ID                =PS.ORG_ID
                AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
                AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
                AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
                AND PartySite.LOCATION_ID    = Location.LOCATION_ID
                AND HCAS.status              = 'A'
                AND FSD.SET_ID               =SetIdSet.SET_ID
                and FSD.DETERMINANT_VALUE    =FUB.BU_ID
                and FSD.DETERMINANT_TYPE     ='BU'
                and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                AND PS.AMOUNT_DUE_REMAINING<>0
                
                UNION
                --     C_REV --
                SELECT
                  PS.CUSTOMER_ID
                  ,PS.CUSTOMER_TRX_ID
                  , CR.RECEIPT_NUMBER
                  , CR.RECEIPT_NUMBER ORIGINAL_TRX
                  , '' SO_REFERENCE
                  , PS.GL_DATE
                  , PS.CLASS
                  , 'R' CLASS_SHORT
                  , ABS(PS.AMOUNT_DUE_ORIGINAL) AMOUNT_DUE_ORIGINAL
                  , 0 CM_AMT
                  , PS.ORG_ID
                  ,RCT.NAME INVOICE_TYPE
                  ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
                  ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
                  ,CR.RECEIPT_DATE RECEIPT_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
                  ,'UNION 3'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
                FROM
                  AR_CASH_RECEIPTS_ALL CR
                  , AR_PAYMENT_SCHEDULES_ALL PS
                  , RA_CUST_TRX_TYPES_ALL RCT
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
                  1                    =1
                AND CR.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
                AND PS.GL_DATE         <= (:P_AS_OF_DATE)
                AND CR.STATUS IN ('REV'
                                 ,'NSF'
                                 ,'STOP')
                AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
                AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
                AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
                AND FUB.BU_ID               =PS.ORG_ID
                AND HCAS.SET_ID             = SetIdSet.SET_ID
                AND HCAS.CUST_ACCOUNT_ID    = HCAS.CUST_ACCOUNT_ID
                  -- AND SET_NAME                = 'IFI KSA Set'
                AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
                AND PartySite.PARTY_ID       = PARTY.PARTY_ID
                AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
                AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
                AND PartySite.LOCATION_ID    = Location.LOCATION_ID
                AND HCAS.status              = 'A'
                AND FSD.SET_ID               =SetIdSet.SET_ID
                and FSD.DETERMINANT_VALUE    =FUB.BU_ID
                and FSD.DETERMINANT_TYPE     ='BU'
                and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                
                UNION
                
                SELECT
                  CUSTOMER_ID
                  ,PS.CUSTOMER_TRX_ID
                  , TRX_NUMBER
                  , NVL(
                  (
                    SELECT
                      V2.TRX_NUMBER
                    FROM
                      AR_RECEIVABLE_APPLICATIONS_ALL V1
                      , RA_CUSTOMER_TRX_ALL V2
                    WHERE
                      V1.APPLIED_CUSTOMER_TRX_ID = V2.CUSTOMER_TRX_ID
                    AND V1.CUSTOMER_TRX_ID       = PS.CUSTOMER_TRX_ID
                    AND V2.ORG_ID                = PS.ORG_ID
                    AND ROWNUM                   = 1) ,TRX_NUMBER ) REF_TRX
                  ,                -------------
                  NVL(
                  (
                    SELECT
                      V2.CT_REFERENCE
                    FROM
                      AR_RECEIVABLE_APPLICATIONS_ALL V1
                      , RA_CUSTOMER_TRX_ALL V2
                    WHERE
                      V1.APPLIED_CUSTOMER_TRX_ID = V2.CUSTOMER_TRX_ID
                    AND V1.CUSTOMER_TRX_ID       = PS.CUSTOMER_TRX_ID
                    AND V2.ORG_ID                = PS.ORG_ID
                    AND ROWNUM                   = 1) ,'' ) SO_REFERENCE
                  ,               ---------
                  NVL(
                  (
                    SELECT
                      V2.TRX_DATE
                    FROM
                      AR_RECEIVABLE_APPLICATIONS_ALL V1
                      , RA_CUSTOMER_TRX_ALL V2
                    WHERE
                      V1.APPLIED_CUSTOMER_TRX_ID = V2.CUSTOMER_TRX_ID
                    AND V1.CUSTOMER_TRX_ID       = PS.CUSTOMER_TRX_ID
                    AND V2.ORG_ID                = PS.ORG_ID
                    AND ROWNUM                   = 1) ,GL_DATE ) REF_TRX_DATE
                  , CLASS
                  , SUBSTR(CLASS,1,1) CLASS_SHORT
                  , NVL(PS.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE_ORIGINAL
                  , NVL(PS.AMOUNT_DUE_ORIGINAL,0) CM_AMT
                  , ps.ORG_ID
                  ,RCT.NAME INVOICE_TYPE
                  ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
                  ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
                  ,PS.TRX_DATE TRX_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
                  ,'UNION 4'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
                FROM
                  AR_PAYMENT_SCHEDULES_ALL PS
                  , RA_CUST_TRX_TYPES_ALL RCT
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
                  1                          =1
                AND UPPER(SUBSTR(CLASS,1,2)) = 'CM'
                AND GL_DATE                  <= (:P_AS_OF_DATE)
                AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
                AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
                AND FUB.BU_ID                =PS.ORG_ID
                AND HCAS.SET_ID              = SetIdSet.SET_ID
                AND HCAS.CUST_ACCOUNT_ID     = HCAS.CUST_ACCOUNT_ID
                  -- AND SET_NAME                 = 'IFI KSA Set'
                AND HCAS.status              = 'A'
                AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
                AND PartySite.PARTY_ID       = PARTY.PARTY_ID
                AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
                AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
                AND PartySite.LOCATION_ID    = Location.LOCATION_ID
                AND FSD.SET_ID               =SetIdSet.SET_ID
                and FSD.DETERMINANT_VALUE    =FUB.BU_ID
                and FSD.DETERMINANT_TYPE     ='BU'
                and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                AND PS.AMOUNT_DUE_REMAINING<>0
                
                UNION
                
                SELECT
                  ps.CUSTOMER_ID
                  ,PS.CUSTOMER_TRX_ID
                  , ps.TRX_NUMBER
                  , ps.TRX_NUMBER ORIGINAL_TRX
                  , '' SO_REFERENCE
                  , ps.GL_DATE
                  , ps.CLASS
                  , SUBSTR(ps.CLASS,1,1) CLASS_SHORT
                  , NVL(ps.AMOUNT_DUE_ORIGINAL,0)
                  , 0 CM_AMT
                  , ps.ORG_ID
                  ,RCT.NAME INVOICE_TYPE
                  ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
                  ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
                  ,PS.TRX_DATE TRX_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
                  ,'UNION 5'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
                FROM
                  AR_PAYMENT_SCHEDULES_ALL ps
                  , RA_CUST_TRX_TYPES_ALL RCT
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
                  1                          =1
                AND UPPER(SUBSTR(CLASS,1,2)) = 'DM'
                AND GL_DATE                  <= (:P_AS_OF_DATE)
                AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
                AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
                AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
                AND FUB.BU_ID                =PS.ORG_ID
                AND HCAS.CUST_ACCOUNT_ID     = HCAS.CUST_ACCOUNT_ID
                AND HCAS.SET_ID              = SetIdSet.SET_ID
                  -- AND SET_NAME                 = 'IFI KSA Set'
                AND HCAS.status              = 'A'
                AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
                AND PartySite.PARTY_ID       = PARTY.PARTY_ID
                AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
                AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
                AND PartySite.LOCATION_ID    = Location.LOCATION_ID
                AND FSD.SET_ID               =SetIdSet.SET_ID
                and FSD.DETERMINANT_VALUE    =FUB.BU_ID
                and FSD.DETERMINANT_TYPE     ='BU'
                and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                AND PS.AMOUNT_DUE_REMAINING <>0
                
                UNION
                
                SELECT
                  PS.CUSTOMER_ID
                  ,PS.CUSTOMER_TRX_ID
                  , AR_ADJ.ADJUSTMENT_NUMBER
                  , AR_ADJ.ADJUSTMENT_NUMBER ORIGINAL_TRX
                  , '' SO_REFERENCE
                  , AR_ADJ.APPLY_DATE
                  , PS.CLASS
                  , SUBSTR(PS.CLASS,1,1) CLASS_SHORT
                  , AR_ADJ.AMOUNT ADJUSTMENTS
                  , 0 CM_AMT
                  , PS.ORG_ID
                  ,RCT.NAME INVOICE_TYPE
                  ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
                  ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
                  ,PS.TRX_DATE TRX_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,(AR_ADJ.AMOUNT+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
                  ,'UNION 6'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
                FROM
                  AR_ADJUSTMENTS_ALL AR_ADJ
                  , AR_PAYMENT_SCHEDULES_ALL PS
                  , RA_CUST_TRX_TYPES_ALL RCT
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
                  1                            =1
                AND AR_ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                AND AR_ADJ.APPLY_DATE          <= (:P_AS_OF_DATE)
                  -- AND AR_ADJ.APPLY_DATE  >= (:P_AS_OF_DATE)
                AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
                AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
                AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
                AND FUB.BU_ID               =PS.ORG_ID
                AND HCAS.SET_ID             = SetIdSet.SET_ID
                AND HCAS.CUST_ACCOUNT_ID    = HCAS.CUST_ACCOUNT_ID
                  -- AND SET_NAME                = 'IFI KSA Set'
                AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
                AND PartySite.PARTY_ID       = PARTY.PARTY_ID
                AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
                AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
                AND PartySite.LOCATION_ID    = Location.LOCATION_ID
                AND FSD.SET_ID               =SetIdSet.SET_ID
                and FSD.DETERMINANT_VALUE    =FUB.BU_ID
                and FSD.DETERMINANT_TYPE     ='BU'
                and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                
                UNION
                
                SELECT
                  PS.CUSTOMER_ID
                  ,PS.CUSTOMER_TRX_ID
                  , PS.TRX_NUMBER
                  , NULL ORIGINAL_TRX
                  , '' SO_REFERENCE
                  , PS.GL_DATE
                  , PS.CLASS
                  , SUBSTR(PS.CLASS,1,1) CLASS_SHORT
                  , PS.AMOUNT_DUE_ORIGINAL
                  , 0 CM_AMT
                  , PS.ORG_ID
                  ,'Payment' INVOICE_TYPE
                  ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
                  ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
                  ,PS.TRX_DATE TRX_DATE
                  , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
                  ,PARTY.PARTY_NAME CUST_NAME
                  ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
                  ,'UNION 7'UNIONS
                  ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
                  ,PS.EXCHANGE_RATE
                  , FUB.BU_ID
                  , PartySite.PARTY_SITE_NUMBER
                  , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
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
                AND (
                    (
                      FUB.bu_name ) IN (:P_bu_name)
                  OR COALESCE (:P_bu_name,NULL) IS NULL )
                AND PS.AMOUNT_DUE_REMAINING<>0 ) C
            /*
            , RA_CUSTOMER_TRX_ALL RCTA
            WHERE 1=1
            AND C.CUSTOMER_TRX_ID       = RCTA.CUSTOMER_TRX_ID(+)
            AND CUST_NO in('410013')
            -- UNIONS='UNION 2'
            order by
            CUST_NO */
          )MAIN
        group by
          MAIN.TRX_NUMBER
          ,MAIN.CLASS
          ,MAIN.AMOUNT_DUE_ORIGINAL
          ,MAIN.INVOICE_TYPE
          ,MAIN.AMOUNT_APPLIED
          ,MAIN.DUE_DATE
          ,MAIN.TRX_DATE
          ,MAIN.CUST_NO
          ,MAIN.CUST_NAME
          ,MAIN.AMOUNT_DUE
          ,SO_REFERENCE
          ,MAIN.GL_DATE
          ,MAIN.Balance_Amt
          ,MAIN.DAYS_PAST_DUE
          -- ,MAIN.UNIONS
          -- ,MAIN.EXCHANGE_RATE
          -- ,ORIGINAL_TRX 	
          ,MAIN.CUSTOMER_TRX_ID
          ,MAIN.CUSTOMER_ID
          ,MAIN.PARTY_SITE_NUMBER
          ,MAIN.Site_Address ) CUSTOMER
          ,RA_CUSTOMER_TRX_ALL RCTA
          , Line_order_details LOD
          ,Contact CON
    WHERE
      1                          =1
    AND CUSTOMER.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID(+)
    AND CUSTOMER.CUSTOMER_TRX_ID = LOD.CUSTOMER_TRX_ID( +)
    AND CUSTOMER.CUSTOMER_ID     =CON.CUST_ACCOUNT_ID(  +)
      -- AND CUSTOMER.CUST_NO!='450023'
      -- AND (
      -- CUSTOMER.CUST_NO IN (:P_CUST_NO)
      -- OR COALESCE(:P_CUST_NO, NULL) IS NULL )
    AND (
        (
          :P_CUST_NO         = 'ALL'
        AND CUSTOMER.CUST_NO LIKE '%' )
      OR (
          :P_CUST_NO         <> 'ALL'
        AND CUSTOMER.CUST_NO = :P_CUST_NO))
      -- 1= (Case when :P_CUST_NO <> 'ALL' AND CUSTOMER.CUST_NO IN (:P_CUST_NO)then 1
      -- when :P_CUST_NO ='ALL' THEN 1
      -- END
      -- )
      --AND (CUSTOMER.CUST_NO IN (:P_CUST_NO))
      -- OR 'ALL' IN(:P_CUST_NO))
      -- (
      -- CUSTOMER.CUST_NO IN (:P_CUST_NO)
      -- OR :P_CUST_NO ='ALL'
      -- )
      -- )
    order by
      CUST_NO
      ,PARTY_SITE_NUMBER
      ,CLASS
      , INVOICE_TYPE
      , TRX_DATE )