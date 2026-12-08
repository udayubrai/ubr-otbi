-- ============================================================
-- REPORT  : Customers Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_SETID_ASSIGNMENTS, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_DAILY_CONVERSION_TYPES, GL_DAILY_RATES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU_NAME, :P_CURRENCY, :P_CUST_NO, :P_FROM_DATE, :P_REPORT_TYPE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/MOD@2024-11-12_095923 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
      , HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
  ,CUST_ACCT_SITE_ID ---Added 27OCT24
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
      /*  ,case WHEN :p_currency='USD'and c.INVOICE_CURRENCY_CODE='SAR'       ----Commented on 28OCT24
      then c.AMOUNT_DUE/3.752
      WHEN :p_currency='SAR' AND  c.INVOICE_CURRENCY_CODE='USD'
      THEN (c.AMOUNT_DUE*3.752)
      ELSE c.AMOUNT_DUE
      end AMOUNT_DUE */
      ,c.AMOUNT_DUE * NVL(
      (
        SELECT
          to_number(round(gdr.conversion_rate,3)) -------Added on 28OCT24 for conversion calculation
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
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
          ELSE NVL(PS.AMOUNT_DUE_ORIGINAL,0)
          end ) */
          SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(PS.TRX_DATE)),1))
          -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
          --        into CM_AMT
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          PS.ORG_ID                 = C.ORG_ID
        AND UPPER(PS.CLASS)         = 'CM'
        AND PS.GL_DATE              < (:P_FROM_DATE)
        AND PS.CUSTOMER_ID          = C.CUSTOMER_ID
        AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID  = C.CUST_ACCT_SITE_ID ),0) + NVL(
      (
        SELECT
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
          ELSE NVL(PS.AMOUNT_DUE_ORIGINAL,0)
          end ) */
          SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(PS.TRX_DATE)),1))
          -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
          --into DM_AMT
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          PS.ORG_ID                 = C.ORG_ID
        AND UPPER(PS.CLASS)         = 'DM'
        AND PS.GL_DATE              < (:P_FROM_DATE)
        AND PS.CUSTOMER_ID          = C.CUSTOMER_ID
        AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID  = C.CUST_ACCT_SITE_ID ),0) + NVL(
      (
        SELECT
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
          ELSE NVL(PS.AMOUNT_DUE_ORIGINAL,0)
          end ) */
          SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(PS.TRX_DATE)),1))
          -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
          --        INTO PMT_AMT
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , AR_CASH_RECEIPTS_ALL CR
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          CR.ORG_ID                 = C.ORG_ID
        AND CUSTOMER_ID             = C.CUSTOMER_ID
        AND PS.GL_DATE              < (:P_FROM_DATE)
        AND PS.CASH_RECEIPT_ID      = CR.CASH_RECEIPT_ID
        AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID  = C.CUST_ACCT_SITE_ID ),0) + ABS(NVL(
      (
        SELECT
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
          ELSE NVL(PS.AMOUNT_DUE_ORIGINAL,0)
          end ) */
          SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(PS.TRX_DATE)),1))
          -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
          --        INTO REV_AMT
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , AR_CASH_RECEIPTS_ALL CR
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          CR.ORG_ID            = C.ORG_ID
        AND CUSTOMER_ID        = C.CUSTOMER_ID
        AND PS.GL_DATE         < (:P_FROM_DATE)
        AND PS.CASH_RECEIPT_ID = CR.CASH_RECEIPT_ID
        AND CR.STATUS IN ('REV'
                         ,'NSF'
                         ,'STOP')
        AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID  = C.CUST_ACCT_SITE_ID ) ,0) ) + NVL(
      (
        SELECT
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(PS.AMOUNT_DUE_ORIGINAL,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(PS.AMOUNT_DUE_ORIGINAL,0)*3.752)
          ELSE NVL(PS.AMOUNT_DUE_ORIGINAL,0)
          end ) */
          SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(PS.TRX_DATE)),1))
          -- SUM(NVL(PS.AMOUNT_DUE_ORIGINAL,0)*nvl(PS.EXCHANGE_RATE,1))
          --      into INV_AMT
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          PS.ORG_ID                  = C.ORG_ID
        AND UPPER(SUBSTR(CLASS,1,3)) = 'INV'
        AND PS.GL_DATE               < (:P_FROM_DATE)
        AND PS.CUSTOMER_ID           = C.CUSTOMER_ID
        AND PS.CUSTOMER_SITE_USE_ID  = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID   = C.CUST_ACCT_SITE_ID ) ,0) + NVL(
      (
        SELECT
          /* SUM(case WHEN :p_currency='USD'and PS.INVOICE_CURRENCY_CODE='SAR'
          then NVL(AR_ADJ.AMOUNT,0)/3.752
          WHEN :p_currency='SAR' AND  PS.INVOICE_CURRENCY_CODE='USD'
          THEN (NVL(AR_ADJ.AMOUNT,0)*3.752)
          ELSE NVL(AR_ADJ.AMOUNT,0)
          end ) */
          SUM(NVL(AR_ADJ.AMOUNT,0)* NVL(
          (
            SELECT
              to_number(round(gdr.conversion_rate,3)) ----Added on 28OCT24 for conversion calculation
            FROM
              gl_daily_rates gdr
              , gl_daily_conversion_types gdt
            WHERE
              1                         = 1
            AND gdr.from_currency       = PS.INVOICE_CURRENCY_CODE
            AND gdr.to_currency         = :p_currency
            AND gdt.user_conversion_type= 'Corporate'
            and gdr.conversion_type     =gdt.conversion_type(+)
            AND trunc(conversion_date)  = Trunc(AR_ADJ.APPLY_DATE)),1))
          -- SUM(AR_ADJ.AMOUNT*nvl(PS.EXCHANGE_RATE,1))
          --      into ADJ_AMT
        FROM
          AR_ADJUSTMENTS_ALL AR_ADJ
          , AR_PAYMENT_SCHEDULES_ALL PS
          , HZ_CUST_SITE_USES_ALL HCSU ----Added on 27OCT24
        WHERE
          PS.ORG_ID                    = C.ORG_ID
        AND AR_ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
        AND PS.CUSTOMER_ID             = C.CUSTOMER_ID
        AND AR_ADJ.APPLY_DATE          < (:P_FROM_DATE)
        AND PS.CUSTOMER_SITE_USE_ID    = HCSU.SITE_USE_ID
        AND HCSU.CUST_ACCT_SITE_ID     = C.CUST_ACCT_SITE_ID ),0) OPENING_BALANCE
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
      ,C.CUST_ACCT_SITE_ID ---Added 27OCT24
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
          --,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
          --,TO_CHAR(PS.DUE_DATE,'DD-MM-YYYY','NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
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
          ,HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
          --AND SetIdSet.SET_NAME           = 'IFI KSA Set' --Removed on 9-Sep-24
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
          ,HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
          ,HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
          ,HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
          ,HCAS.CUST_ACCT_SITE_ID ----Added on 27OCT24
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
          ,SITE_DET.CUST_ACCT_SITE_ID ---------Added on 27OCT24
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
    WHERE
      1                   =1
    AND C.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID(+)
    AND C.CUSTOMER_TRX_ID = LOD.CUSTOMER_TRX_ID( +)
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