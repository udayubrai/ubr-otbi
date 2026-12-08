-- ============================================================
-- REPORT  : Customers Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_DATE, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU_NAME, :P_CURRENCY, :P_CUST_NO, :P_FROM_DATE, :P_REPORT_TYPE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 54@2024-09-09_223551 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- The mistake is mine
--select count(*) from ( 410008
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
  , SITE_DET AS
  (
    SELECT
      PartySite.PARTY_ID
      ,HCSU.SITE_USE_ID
      ,HCAS.CUST_ACCOUNT_ID
      ,FUB.BU_ID
      , PartySite.PARTY_SITE_NUMBER
      , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
      , HCSU.LOCATION Location_name
      ,FUB.bu_name
    FROM
      HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_SITE_USES_ALL HCSU
      , FND_SETID_SETS_VL SetIdSet
      , HZ_PARTY_SITES PartySite
      , HZ_LOCATIONS Location
      , FND_SETID_ASSIGNMENTS FSD
      , FUN_ALL_BUSINESS_UNITS_V FUB
    WHERE
      1                          =1
    AND HCAS.PARTY_SITE_ID       = PartySite.PARTY_SITE_ID
    AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
    AND PartySite.LOCATION_ID    = Location.LOCATION_ID
    AND HCAS.status              = 'A'
    AND HCAS.SET_ID              = SetIdSet.SET_ID
    AND FSD.SET_ID               =SetIdSet.SET_ID
    and FSD.DETERMINANT_VALUE    =FUB.BU_ID
    and FSD.DETERMINANT_TYPE     ='BU'
    and FSD.REFERENCE_GROUP_NAME ='HZ_CUSTOMER_ACCOUNT_SITE' )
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
  CUST_NO                    AS KEY
  , 'Customer Statement MOD' AS TEMPLATE
  , 'EN-US' LOCALE
  , 'PDF' OUTPUT_FORMAT
  , 'EMAIL' DEL_CHANNEL
  ,CUST_NAME||'_'||'SFC AR Customer Statement' OUTPUT_NAME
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
  ,'SFC AR Customer Statement Report MOD'||' '||TRUNC(SYSDATE) PARAMETER4
  ,'Hi'||' '||PERSON_FIRST_NAME||' '||PERSON_LAST_NAME PARAMETER5
  , 'TRUE' PARAMETER6
from
  (
    select
      TRX_NUMBER
      ,CLASS
      ,AMOUNT_DUE_ORIGINAL
      ,INVOICE_TYPE
      ,AMOUNT_APPLIED
      ,DUE_DATE
      ,TRX_DATE
      ,CUST_NO
      ,Site_Address
      ,CUST_NAME
      ,AMOUNT_DUE
      ,SO_REFERENCE
      ,GL_DATE
      -- ,Balance_Amt
      ,OPENING_BALANCE
      ,(sum(AMOUNT_DUE)over
                            (
                              partition by CUST_NO
                                , PARTY_SITE_NUMBER
                              ORDER BY CUST_NO
                                , PARTY_SITE_NUMBER
                                , CLASS
                                , INVOICE_TYPE
                                , TRX_DATE
                                , TRX_NUMBER
                            )
      +OPENING_BALANCE)CLOSING_BALANCE
      ,(sum(AMOUNT_DUE)over
                            (
                              partition by CUST_NO
                                ,PARTY_SITE_NUMBER
                              ORDER BY CUST_NO
                                , PARTY_SITE_NUMBER
                                , CLASS
                                , INVOICE_TYPE
                                , TRX_DATE
                                , TRX_NUMBER
                            )
      +OPENING_BALANCE)Balance
      ,CUSTOMER_ID
      ,ORG_ID
      ,:P_REPORT_TYPE REPORT_TYPE
      ,:P_FROM_DATE FROM_DATE
      ,:P_TO_DATE TO_DATE_P
      ,sales_order_number
      ,delivery_name
      ,purchase_order_number
      ,PARTY_SITE_NUMBER
      ,Location_name
      ,CUSTOMER_CLASS_CODE
      ,EXCHANGE_RATE
      ,INVOICE_CURRENCY_CODE
      ,PERSON_FIRST_NAME
      ,PERSON_LAST_NAME
      ,email_address
    from
      (
        SELECT
          NVL(RCTA.ATTRIBUTE1,c.TRX_NUMBER)TRX_NUMBER
          -- c.TRX_NUMBER
          ,c.CLASS
          ,c.AMOUNT_DUE_ORIGINAL
          ,c.INVOICE_TYPE
          ,c.AMOUNT_APPLIED
          ,c.DUE_DATE
          ,c.TRX_DATE
          ,c.CUST_NO
          ,c.CUST_NAME
          ,
          case
          WHEN
            :p_currency                ='USD'
            and c.INVOICE_CURRENCY_CODE='SAR'
          then
            c.AMOUNT_DUE/3.752
          WHEN
            :p_currency                ='SAR'
            AND c.INVOICE_CURRENCY_CODE='USD'
          THEN
            (c.AMOUNT_DUE*3.752)
          ELSE
            c.AMOUNT_DUE
          end AMOUNT_DUE
          /* ,
          CASE
          WHEN
          :P_CURRENCY ='USD'
          THEN
          (c.AMOUNT_DUE*nvl(c.EXCHANGE_RATE,1))*0.27
          ELSE
          (c.AMOUNT_DUE*nvl(c.EXCHANGE_RATE,1))
          END AMOUNT_DUE */
          ,c.SO_REFERENCE
          ,to_char(c.GL_DATE,'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
          -- ,sum(c.AMOUNT_DUE)over(partition by c.CUST_NO) Balance_Amt
          ,NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
                ELSE
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)
                end )
              -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
              --        into CM_AMT
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
            WHERE
              PS.ORG_ID         = C.ORG_ID
            AND UPPER(PS.CLASS) = 'CM'
            AND PS.GL_DATE      < (:P_FROM_DATE)
            AND PS.CUSTOMER_ID  = C.CUSTOMER_ID),0) + NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
                ELSE
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)
                end )
              -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
              --into DM_AMT
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
            WHERE
              PS.ORG_ID         = C.ORG_ID
            AND UPPER(PS.CLASS) = 'DM'
            AND PS.GL_DATE      < (:P_FROM_DATE)
            AND PS.CUSTOMER_ID  = C.CUSTOMER_ID),0) + NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
                ELSE
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)
                end )
              -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
              --        INTO PMT_AMT
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , AR_CASH_RECEIPTS_ALL CR
            WHERE
              CR.ORG_ID            = C.ORG_ID
            AND CUSTOMER_ID        = C.CUSTOMER_ID
            AND PS.GL_DATE         < (:P_FROM_DATE)
            AND PS.CASH_RECEIPT_ID = CR.CASH_RECEIPT_ID),0) + ABS(NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
                ELSE
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)
                end )
              -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
              --        INTO REV_AMT
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , AR_CASH_RECEIPTS_ALL CR
            WHERE
              CR.ORG_ID            = C.ORG_ID
            AND CUSTOMER_ID        = C.CUSTOMER_ID
            AND PS.GL_DATE         < (:P_FROM_DATE)
            AND PS.CASH_RECEIPT_ID = CR.CASH_RECEIPT_ID
            AND CR.STATUS IN ('REV'
                             ,'NSF'
                             ,'STOP')) ,0) ) + NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
                ELSE
                  NVL(PS.AMOUNT_DUE_ORIGINAL,0)
                end )
              -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
              --      into INV_AMT
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
            WHERE
              PS.ORG_ID                  = C.ORG_ID
            AND UPPER(SUBSTR(CLASS,1,3)) = 'INV'
            AND PS.GL_DATE               < (:P_FROM_DATE)
            AND PS.CUSTOMER_ID           = C.CUSTOMER_ID) ,0) + NVL(
          (
            SELECT
              SUM(
                case
                WHEN
                  :p_currency                 ='USD'
                  and PS.INVOICE_CURRENCY_CODE='SAR'
                then
                  NVL(AR_ADJ.AMOUNT,0)/3.752
                WHEN
                  :p_currency                 ='SAR'
                  AND PS.INVOICE_CURRENCY_CODE='USD'
                THEN
                  (NVL(AR_ADJ.AMOUNT,0)*3.752)
                ELSE
                  NVL(AR_ADJ.AMOUNT,0)
                end )
              -- SUM(AR_ADJ.AMOUNT*nvl(PS.EXCHANGE_RATE,1))
              --      into ADJ_AMT
            FROM
              AR_ADJUSTMENTS_ALL AR_ADJ
              , AR_PAYMENT_SCHEDULES_ALL PS
            WHERE
              PS.ORG_ID                    = C.ORG_ID
            AND AR_ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
            AND PS.CUSTOMER_ID             = C.CUSTOMER_ID
            AND AR_ADJ.APPLY_DATE          < (:P_FROM_DATE) ),0) OPENING_BALANCE
          , C.ORG_ID
          , C.CUSTOMER_ID
          , C.PARTY_SITE_NUMBER
          , C.Site_Address
          , LOD.sales_order_number
          , LOD.delivery_name
          , LOD.purchase_order_number
          , C.Location_name
          , C.CUSTOMER_CLASS_CODE
          , C.EXCHANGE_RATE
          ,C.INVOICE_CURRENCY_CODE
          ,CON.PERSON_FIRST_NAME
          ,CON.PERSON_LAST_NAME
          ,CON.CONTACT_POINT_VALUE email_address
        FROM
          (
            --C_INV  --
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
              --  AND SetIdSet.SET_NAME           = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND PartySite.PARTY_ID       = PARTY.PARTY_ID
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
            -- AND PS.AMOUNT_DUE_REMAINING<>0
            
            UNION ALL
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
              ,CR.RECEIPT_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              -- ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
              ,(PS.AMOUNT_DUE_ORIGINAL)AMOUNT_DUE
              ,PS.EXCHANGE_RATE
              ,'UNION 3'UNIONS
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,CUST_ACCT.CUSTOMER_CLASS_CODE
              ,PS.INVOICE_CURRENCY_CODE
            FROM
              AR_CASH_RECEIPTS_ALL CR
              , AR_PAYMENT_SCHEDULES_ALL PS
              , RA_CUST_TRX_TYPES_ALL RCT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_PARTIES PARTY
              , FUN_ALL_BUSINESS_UNITS_V FUB
              , HZ_CUST_ACCT_SITES_ALL HCAS
              , HZ_CUST_SITE_USES_ALL HCSU
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_LOCATIONS Location
              -- , FUN_ALL_BUSINESS_UNITS_V FABU
              , FND_SETID_ASSIGNMENTS FSD
            WHERE
              1                    =1
            AND CR.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
            AND PS.GL_DATE         >=(:P_FROM_DATE)
            AND PS.GL_DATE         <=(:P_TO_DATE)
            AND CR.STATUS IN ('REV'
                             ,'NSF'
                             ,'STOP')
            AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
            AND FUB.BU_ID               =PS.ORG_ID
            AND HCAS.CUST_ACCOUNT_ID    = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.SET_ID             = SetIdSet.SET_ID
              -- AND SetIdSet.SET_NAME       = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND PartySite.PARTY_ID       = PARTY.PARTY_ID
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
              , PS.GL_DATE
              , CLASS
              , SUBSTR(CLASS,1,1) CLASS_SHORT
              , NVL(PS.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE_ORIGINAL
              , NVL(PS.AMOUNT_DUE_ORIGINAL,0) CM_AMT
              , ps.ORG_ID
              ,RCT.NAME INVOICE_TYPE
              ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              -- ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
              ,NVL(PS.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE
              ,PS.EXCHANGE_RATE
              ,'UNION 4'UNIONS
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
              , HZ_PARTY_SITES PartySite
              , HZ_LOCATIONS Location
              -- , FUN_ALL_BUSINESS_UNITS_V FABU
              , FND_SETID_ASSIGNMENTS FSD
            WHERE
              1                          =1
            AND UPPER(SUBSTR(CLASS,1,2)) = 'CM'
            AND PS.GL_DATE               >=(:P_FROM_DATE)
            AND PS.GL_DATE               <=(:P_TO_DATE)
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND FUB.BU_ID                =PS.ORG_ID
            AND HCAS.CUST_ACCOUNT_ID     = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.SET_ID              = SetIdSet.SET_ID
              -- AND SetIdSet.SET_NAME        = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND PartySite.PARTY_ID       = PARTY.PARTY_ID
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
            -- AND PS.AMOUNT_DUE_REMAINING<>0
            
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
              ,PS.TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              -- ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
              ,NVL(ps.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE
              ,PS.EXCHANGE_RATE
              ,'UNION 5'UNIONS
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,CUST_ACCT.CUSTOMER_CLASS_CODE
              ,PS.INVOICE_CURRENCY_CODE
            FROM
              AR_PAYMENT_SCHEDULES_ALL ps
              , RA_CUST_TRX_TYPES_ALL RCT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_PARTIES PARTY
              , FUN_ALL_BUSINESS_UNITS_V FUB
              , HZ_CUST_ACCT_SITES_ALL HCAS
              , HZ_CUST_SITE_USES_ALL HCSU
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_LOCATIONS Location
              -- ,FUN_ALL_BUSINESS_UNITS_V FABU
              , FND_SETID_ASSIGNMENTS FSD
            WHERE
              1                          =1
            AND UPPER(SUBSTR(CLASS,1,2)) = 'DM'
            AND PS.GL_DATE               >=(:P_FROM_DATE)
            AND PS.GL_DATE               <=(:P_TO_DATE)
            AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND FUB.BU_ID                =PS.ORG_ID
            AND HCAS.CUST_ACCOUNT_ID     = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.SET_ID              = SetIdSet.SET_ID
              -- AND SetIdSet.SET_NAME        = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND PartySite.PARTY_ID       = PARTY.PARTY_ID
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
            -- AND PS.AMOUNT_DUE_REMAINING <>0
            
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
              ,PS.TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              ,(AR_ADJ.AMOUNT)AMOUNT_DUE
              ,PS.EXCHANGE_RATE
              ,'UNION 6'UNIONS
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,CUST_ACCT.CUSTOMER_CLASS_CODE
              ,PS.INVOICE_CURRENCY_CODE
            FROM
              AR_ADJUSTMENTS_ALL AR_ADJ
              , AR_PAYMENT_SCHEDULES_ALL PS
              , RA_CUST_TRX_TYPES_ALL RCT
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_PARTIES PARTY
              , FUN_ALL_BUSINESS_UNITS_V FUB
              , HZ_CUST_ACCT_SITES_ALL HCAS
              , HZ_CUST_SITE_USES_ALL HCSU
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_LOCATIONS Location
              -- , FUN_ALL_BUSINESS_UNITS_V FABU
              , FND_SETID_ASSIGNMENTS FSD
            WHERE
              1                            =1
            AND AR_ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
            AND PS.GL_DATE                 >=(:P_FROM_DATE)
            AND PS.GL_DATE                 <=(:P_TO_DATE)
            AND PS.CUST_TRX_TYPE_SEQ_ID    =rct.CUST_TRX_TYPE_SEQ_ID
            AND PS.CUSTOMER_ID             = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID         = PARTY.PARTY_ID
            AND FUB.BU_ID                  =PS.ORG_ID
            AND HCAS.CUST_ACCOUNT_ID       = CUST_ACCT.CUST_ACCOUNT_ID
            AND HCAS.SET_ID                = SetIdSet.SET_ID
              -- AND SetIdSet.SET_NAME          = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
            AND PartySite.PARTY_ID       = PARTY.PARTY_ID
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
            
            UNION
            --     C_PMT --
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
              ,'Payment'INVOICE_TYPE
              ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE
              ,PS.EXCHANGE_RATE
              ,'UNION 2'UNIONS
              , NVL(SITE_DET.PARTY_SITE_NUMBER,'0000')PARTY_SITE_NUMBER
              , SITE_DET.Site_Address
              , SITE_DET.Location_name
              ,CUST_ACCT.CUSTOMER_CLASS_CODE
              ,PS.INVOICE_CURRENCY_CODE
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , HZ_PARTIES PARTY
              -- , FUN_ALL_BUSINESS_UNITS_V FUB
              -- , HZ_CUST_ACCT_SITES_ALL HCAS
              -- , HZ_CUST_SITE_USES_ALL HCSU
              -- , FND_SETID_SETS_VL SetIdSet
              -- , HZ_PARTY_SITES PartySite
              -- , HZ_LOCATIONS Location
              -- , FUN_ALL_BUSINESS_UNITS_V FABU
              -- , FND_SETID_ASSIGNMENTS  FSD
              ,SITE_DET
              , AR_CASH_RECEIPTS_ALL RCPT
            WHERE
              1                              =1
            AND PS.GL_DATE                   >=(:P_FROM_DATE)
            AND PS.GL_DATE                   <=(:P_TO_DATE)
            AND PS.CUSTOMER_ID               = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.PARTY_ID           = PARTY.PARTY_ID
            AND SITE_DET.BU_ID (+)           =PS.ORG_ID
            AND PS.CLASS                     = 'PMT'
            AND SITE_DET.CUST_ACCOUNT_ID (+) = CUST_ACCT.CUST_ACCOUNT_ID
              -- AND HCAS.SET_ID             = SetIdSet.SET_ID
              -- AND SetIdSet.SET_NAME       = 'IFI KSA Set'
            AND CUST_ACCT.PARTY_ID    = PARTY.PARTY_ID
            AND SITE_DET.PARTY_ID (+) = PARTY.PARTY_ID
              -- AND HCAS.PARTY_SITE_ID      = PartySite.PARTY_SITE_ID
            AND PS.CUSTOMER_SITE_USE_ID = SITE_DET.SITE_USE_ID(+)
            and RCPT.CASH_RECEIPT_ID    = PS.CASH_RECEIPT_ID
            AND Not EXISTS
              (
                select
                  1
                from
                  AR_CASH_RECEIPT_HISTORY_ALL History
                where
                  1                         =1
                AND History.CASH_RECEIPT_ID = RCPT.CASH_RECEIPT_ID
                AND History.STATUS          = 'REVERSED' )
              -- AND HCAS.CUST_ACCT_SITE_ID  = HCSU.CUST_ACCT_SITE_ID
              -- AND PartySite.LOCATION_ID   = Location.LOCATION_ID
              -- AND HCAS.status             = 'A'
              -- AND PS.AMOUNT_DUE_REMAINING <>0
              -- AND FSD.SET_ID                  =SetIdSet.SET_ID
              -- and FSD.DETERMINANT_VALUE       =FUB.BU_ID
              -- and FSD.DETERMINANT_TYPE        ='BU'
              -- and FSD.REFERENCE_GROUP_NAME    ='HZ_CUSTOMER_ACCOUNT_SITE'
              -- and  CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
            AND (
                (
                  SITE_DET.bu_name ) IN (:P_bu_name)
              OR COALESCE (:P_bu_name,NULL) IS NULL
              OR SITE_DET.bu_name IS NULL ) ) C
          -- where c.CUST_NO='410066'
          , RA_CUSTOMER_TRX_ALL RCTA
          ,Line_order_details LOD
          ,CONTACT CON
        WHERE
          1                   =1
        AND C.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID(+)
        AND C.CUSTOMER_TRX_ID = LOD.CUSTOMER_TRX_ID( +)
        AND C.CUSTOMER_ID     =CON.CUST_ACCOUNT_ID(  +)
        -- CUST_NO='410003'
        -- UNIONS='UNION 2'
        -- order by
        -- CUST_NO
      )
    WHERE
      1=1
      -- AND (
      -- CUST_NO IN (:P_CUST_NO)
      -- OR COALESCE(:P_CUST_NO, NULL) IS NULL )
    AND (
        (
          :P_CUST_NO = 'ALL'
        AND CUST_NO  LIKE '%' )
      OR (
          :P_CUST_NO <> 'ALL'
        AND CUST_NO  = :P_CUST_NO))
      -- AND CUST_NO='450023'
      -- AND CUSTOMER_CLASS_CODE='B2E'
    ORDER BY
      CUST_NO
      ,PARTY_SITE_NUMBER
      ,CLASS
      , INVOICE_TYPE
      , TRX_DATE
    --  )
  )