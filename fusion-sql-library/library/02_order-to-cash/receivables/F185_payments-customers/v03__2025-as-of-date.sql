-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_DAILY_CONVERSION_TYPES, GL_DAILY_RATES, GL_DATE, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CURRENCY, :P_CUST_NO, :P_REPORT_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/As of date@2024-11-12_095726 (last saved 2025-07-28)
-- FAMILY  : F185 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
------As of date logic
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
  ,CUSTOMER.Location_name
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
  ,:p_currency p_currency
  ,customer.INVOICE_CURRENCY_CODE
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
      ,MAIN.PARTY_SITE_NUMBER
      ,MAIN.Site_Address
      ,MAIN.Location_name
      ,MAIN.INVOICE_CURRENCY_CODE
      -- ,UNIONS
      -- ,EXCHANGE_RATE
      -- ,ORIGINAL_TRX
    from
      (
        SELECT
          -- NVL(RCTA.ATTRIBUTE1,c.TRX_NUMBER)TRX_NUMBER
          c.TRX_NUMBER TRX_NUMBER
          ,c.CLASS
          /*           ,
          case
          WHEN
          :p_currency                ='USD'
          and c.INVOICE_CURRENCY_CODE='SAR'
          then
          c.AMOUNT_DUE_ORIGINAL/3.752
          WHEN
          :p_currency                ='SAR'
          AND c.INVOICE_CURRENCY_CODE='USD'
          THEN
          (c.AMOUNT_DUE_ORIGINAL*3.752)
          ELSE
          c.AMOUNT_DUE_ORIGINAL
          end AMOUNT_DUE_ORIGINAL */
          , c.AMOUNT_DUE_ORIGINAL * NVL(
          (
            SELECT
              to_number(gdr.conversion_rate) -------Added on 27OCT24
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = c.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(c.TRX_DATE)),1) AMOUNT_DUE_ORIGINAL
          ,c.INVOICE_TYPE
          /*  ,
          case
          WHEN
          :p_currency                ='USD'
          and c.INVOICE_CURRENCY_CODE='SAR'
          then
          (c.AMOUNT_APPLIED*(-1)+c.AMOUNT_CREDITED)/3.752
          WHEN
          :p_currency                ='SAR'
          AND c.INVOICE_CURRENCY_CODE='USD'
          THEN
          (c.AMOUNT_APPLIED*(-1)+c.AMOUNT_CREDITED)*3.752
          ELSE
          c.AMOUNT_APPLIED*(-1)+c.AMOUNT_CREDITED
          end AMOUNT_APPLIED */
          ,(c.AMOUNT_APPLIED*(-1))* NVL(
          (
            SELECT
              to_number(gdr.conversion_rate) -------Added on 27OCT24
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = c.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(c.TRX_DATE)),1) AMOUNT_APPLIED
          ,c.DUE_DATE
          ,c.TRX_DATE
          ,c.CUST_NO
          ,c.CUST_NAME
          /* ,
          case
          WHEN
          :p_currency                ='USD'
          and c.INVOICE_CURRENCY_CODE='SAR'
          THEN
          (c.AMOUNT_DUE)/3.752
          WHEN
          :p_currency                ='SAR'
          AND c.INVOICE_CURRENCY_CODE='USD'
          THEN
          (c.AMOUNT_DUE*3.752)
          ELSE
          c.AMOUNT_DUE
          END AMOUNT_DUE */
          , c.AMOUNT_DUE * NVL(
          (
            SELECT
              to_number(gdr.conversion_rate) -------Added on 27OCT24
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = c.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(c.TRX_DATE)),1) AMOUNT_DUE
          ,c.SO_REFERENCE
          ,to_char(c.GL_DATE,'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
          /* ,sum(c.AMOUNT_DUE* NVL (C.EXCHANGE_RATE, 1))over
          (
          partition by c.CUST_NO
          )
          Balance_Amt */
          ,sum(c.AMOUNT_DUE* NVL(
          (
            SELECT
              to_number(gdr.conversion_rate) -------Added on 27OCT24
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = c.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(c.TRX_DATE)),1))over
                                                                    (
                                                                      partition by c.CUST_NO
                                                                    )
          Balance_Amt
          ,DAYS_PAST_DUE DAYS_PAST_DUE
          ,C.UNIONS
          ,C.EXCHANGE_RATE
          ,C.CUSTOMER_TRX_ID
          , C.PARTY_SITE_NUMBER
          , C.Location_name
          , C.Site_Address
          , C.INVOICE_CURRENCY_CODE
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
              -- ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
              ,nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) AMOUNT_APPLIED
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
              --,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              -----------ADDED TO CORRECT THE DUE DATE FOR THE BELOW CUSTOMERS DUE TO THE WRONG UPLOAD OF DUE DATE FOR PAYMENT TERM 60 DAYS
              , TO_CHAR(
                (
                  CASE
                  WHEN
                    PS.CLASS       = 'INV'
                    AND PS.GL_DATE = TO_DATE('31-08-2024','DD-MM-YYYY')
                    AND CUST_ACCT.ACCOUNT_NUMBER IN ('600198'
                                                    ,'600843'
                                                    ,'602793'
                                                    ,'602649'
                                                    ,'601775'
                                                    ,'104790'
                                                    ,'104796'
                                                    ,'108155'
                                                    ,'108476'
                                                    ,'110895'
                                                    ,'110902'
                                                    ,'110995'
                                                    , '111007'
                                                    ,'115259'
                                                    ,'115879'
                                                    ,'115909'
                                                    ,'116047'
                                                    ,'122233'
                                                    ,'122284'
                                                    ,'122285'
                                                    ,'122287'
                                                    ,'122509'
                                                    ,'123227'
                                                    ,'123230'
                                                    ,'125101'
                                                    ,'125235'
                                                    ,'125373'
                                                    ,'125717'
                                                    , '126613'
                                                    ,'130026'
                                                    ,'130436'
                                                    ,'131148'
                                                    ,'131578'
                                                    ,'131580'
                                                    ,'131585'
                                                    ,'207840'
                                                    ,'207851'
                                                    ,'222011'
                                                    ,'222012'
                                                    ,'222015'
                                                    ,'222017'
                                                    ,'222018'
                                                    ,'222023'
                                                    ,'222027'
                                                    , '222028'
                                                    ,'222029'
                                                    ,'222030'
                                                    ,'222031'
                                                    ,'222032'
                                                    ,'222034'
                                                    ,'222036'
                                                    ,'222040'
                                                    ,'222041'
                                                    ,'222046'
                                                    ,'222051'
                                                    ,'222052'
                                                    ,'222056'
                                                    ,'222059'
                                                    ,'222108'
                                                    ,'222112'
                                                    , '222115'
                                                    ,'222116'
                                                    ,'222123'
                                                    ,'222134'
                                                    ,'222136'
                                                    ,'222141'
                                                    ,'222147'
                                                    ,'222148'
                                                    ,'222149'
                                                    ,'222150'
                                                    ,'222152'
                                                    ,'222157'
                                                    ,'222160'
                                                    ,'222165'
                                                    ,'222171'
                                                    ,'222181'
                                                    , '222184'
                                                    ,'222185'
                                                    ,'222186'
                                                    ,'222198'
                                                    ,'222212'
                                                    ,'222227'
                                                    ,'222248'
                                                    ,'222252'
                                                    ,'222254'
                                                    ,'222255'
                                                    ,'222257'
                                                    ,'222259'
                                                    ,'222265'
                                                    ,'222266'
                                                    ,'222272'
                                                    ,'222273'
                                                    , '222281'
                                                    ,'222288'
                                                    ,'222315'
                                                    ,'222356'
                                                    ,'500062'
                                                    ,'600182'
                                                    ,'600190'
                                                    ,'600191'
                                                    ,'602987'
                                                    ,'603178'
                                                    ,'604684'
                                                    ,'604698'
                                                    ,'604701'
                                                    ,'604714'
                                                    ,'604718'
                                                    ,'604719'
                                                    , '604722'
                                                    ,'604753'
                                                    ,'604754'
                                                    ,'604755'
                                                    ,'604760'
                                                    ,'604762'
                                                    ,'604768'
                                                    ,'604779'
                                                    ,'604802'
                                                    ,'604804'
                                                    ,'604810'
                                                    ,'604826'
                                                    ,'604833'
                                                    ,'604860'
                                                    ,'604884'
                                                    ,'604894'
                                                    , '604895'
                                                    ,'604909'
                                                    ,'604910'
                                                    ,'604919'
                                                    ,'604940'
                                                    ,'604942'
                                                    ,'604969'
                                                    ,'604977'
                                                    ,'604979'
                                                    ,'604980'
                                                    ,'604981'
                                                    ,'604982'
                                                    ,'604999')
                  THEN
                    PS.DUE_DATE +60
                  ELSE
                    PS.DUE_DATE
                  END), 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH') DUE_DATE
              ,PS.TRX_DATE TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              ,(ps.amount_due_original - nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + NVL(
              (
                SELECT
                  sum(nvl(aaa.amount,0))
                FROM
                  ar_adjustments_all aaa
                WHERE
                  aaa.payment_schedule_id = ps.payment_schedule_id
                AND aaa.postable          = 'Y'
                AND aaa.gl_date           <= :P_AS_OF_DATE ),0) ) AMOUNT_DUE
              ,'UNION 1'UNIONS
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              ,PS.EXCHANGE_RATE
              , FUB.BU_ID
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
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
            -- AND PS.AMOUNT_DUE_REMAINING<>0
            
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
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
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
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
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
              ,nvl(nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0),0) AMOUNT_APPLIED
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              ,(ps.amount_due_original - nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + NVL(
              (
                SELECT
                  sum(nvl(aaa.amount,0))
                FROM
                  ar_adjustments_all aaa
                WHERE
                  aaa.payment_schedule_id = ps.payment_schedule_id
                AND aaa.postable          = 'Y'
                AND aaa.gl_date           <= :P_AS_OF_DATE ),0) ) AMOUNT_DUE
              ,'UNION 4'UNIONS
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              ,PS.EXCHANGE_RATE
              , FUB.BU_ID
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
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
              -- ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
              ,nvl(nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0),0) AMOUNT_APPLIED
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              ,(ps.amount_due_original - nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                                 =1
                AND ara.applied_customer_trx_id     = ps.customer_trx_id
                AND ara.applied_payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
              (
                SELECT
                  SUM (NVL (ara.amount_applied, 0))
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.customer_trx_id     = ps.customer_trx_id
                AND ara.payment_schedule_id = ps.payment_schedule_id
                  -- AND ara.customer_trx_id     = ps.customer_trx_id
                  -- AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + NVL(
              (
                SELECT
                  sum(nvl(aaa.amount,0))
                FROM
                  ar_adjustments_all aaa
                WHERE
                  aaa.payment_schedule_id = ps.payment_schedule_id
                AND aaa.postable          = 'Y'
                AND aaa.gl_date           <= :P_AS_OF_DATE ),0) ) AMOUNT_DUE
              ,'UNION 5'UNIONS
              ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
              ,PS.EXCHANGE_RATE
              , FUB.BU_ID
              , PartySite.PARTY_SITE_NUMBER
              , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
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
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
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
              , HCSU.LOCATION Location_name
              ,PS.INVOICE_CURRENCY_CODE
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
              ,nvl(
              (
                SELECT
                  round(SUM (NVL (ara.amount_applied, 0)* nvl(ara.TRANS_TO_RECEIPT_RATE,1)),2)
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.status              ='APP'
                AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) AMOUNT_APPLIED
              ,nvl(PS.AMOUNT_CREDITED,0) AMOUNT_CREDITED
              ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
              ,PS.TRX_DATE TRX_DATE
              , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
              ,PARTY.PARTY_NAME CUST_NAME
              -- ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE
              --,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
              ,-1*((abs(ps.amount_due_original) - nvl(
              (
                SELECT
                  round(SUM (NVL (ara.amount_applied, 0)* nvl(ara.TRANS_TO_RECEIPT_RATE,1)),2)
                FROM
                  ar_receivable_applications_all ara
                WHERE
                  1                         =1
                AND ara.status              ='APP'
                AND ara.payment_schedule_id = ps.payment_schedule_id
                AND (
                    (
                      ara.REVERSAL_GL_DATE is Null)
                  OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0))) AMOUNT_DUE --Added new logic on 4NOV24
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
            AND NOT EXists
              (
                Select
                  1
                From
                  ar_cash_receipt_history_all acr_hist
                Where
                  acr_hist.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
                and acr_hist.STATUS        = 'REVERSED'
                and acr_hist.creation_date =
                  (
                    Select
                      max(acr_hist1.creation_date)
                    From
                      ar_cash_receipt_history_all acr_hist1
                    Where
                      1                          =1
                    and acr_hist1.CASH_RECEIPT_ID=PS.CASH_RECEIPT_ID)) --------Added to avoid reversal Payments 5NOV24
            AND (
                (
                  FUB.bu_name ) IN (:P_bu_name)
              OR COALESCE (:P_bu_name,NULL) IS NULL )
            --AND PS.AMOUNT_DUE_REMAINING<>0
          ) C
        where
          round(AMOUNT_DUE)<>0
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
      ,MAIN.PARTY_SITE_NUMBER
      ,MAIN.Site_Address
      ,MAIN.Location_name
      ,MAIN.INVOICE_CURRENCY_CODE ) CUSTOMER
      ,RA_CUSTOMER_TRX_ALL RCTA
      , Line_order_details LOD
WHERE
  1                          =1
AND CUSTOMER.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID(+)
AND CUSTOMER.CUSTOMER_TRX_ID = LOD.CUSTOMER_TRX_ID( +)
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
  --AND CUSTOMER.CUST_NO='450023'
  --AND CUSTOMER.TRX_NUMBER='4479'
order by
  CUST_NO
  ,PARTY_SITE_NUMBER
  ,CLASS
  , INVOICE_TYPE
  , TRX_DATE