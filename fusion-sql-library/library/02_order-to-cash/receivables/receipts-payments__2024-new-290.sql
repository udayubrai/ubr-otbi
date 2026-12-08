-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, FND_SETID_SETS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_DATE, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU_NAME, :P_CUST_NO, :P_FROM_DATE, :P_REPORT_TYPE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 290.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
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
select
  TRX_NUMBER P_TRX_NUMBER
  ,CLASS P_CLASS
  ,AMOUNT_DUE_ORIGINAL P_AMOUNT_DUE_ORIGINAL
  ,INVOICE_TYPE P_INVOICE_TYPE
  ,AMOUNT_APPLIED P_AMOUNT_APPLIED
  ,DUE_DATE P_DUE_DATE
  ,RECEIPT_DATE P_RECEIPT_DATE
  ,CUST_NO P_CUST_NO
  ,Site_Address P_Site_Address
  ,CUST_NAME P_CUST_NAME
  ,AMOUNT_DUE P_AMOUNT_DUE
  ,SO_REFERENCE P_SO_REFERENCE
  ,GL_DATE P_GL_DATE
  ,OPENING_BALANCE P_OPENING_BALANCE
  ,(sum(AMOUNT_DUE)over
                        (
                          partition by CUST_NO
                          ORDER BY CUST_NO
                            , PARTY_SITE_NUMBER
                            , CLASS
                            , INVOICE_TYPE
                            , RECEIPT_DATE DESC
                        )
  +OPENING_BALANCE) P_CLOSING_BALANCE
  ,(sum(AMOUNT_DUE)over
                        (
                          partition by CUST_NO
                          ORDER BY CUST_NO
                            , PARTY_SITE_NUMBER
                            , CLASS
                            , INVOICE_TYPE
                            , RECEIPT_DATE DESC
                        )
  +OPENING_BALANCE) P_Balance
  ,CUSTOMER_ID              P_CUSTOMER_ID
  ,ORG_ID                   P_ORG_ID
  ,sales_order_number       P_sales_order_number
  ,delivery_name            P_delivery_name
  ,purchase_order_number    P_purchase_order_number
  ,PARTY_SITE_NUMBER        P_PARTY_SITE_NUMBER
  ,:P_REPORT_TYPE REPORT_TYPE
  ,:P_FROM_DATE FROM_DATE
  ,:P_TO_DATE TO_DATE_P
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
      ,c.RECEIPT_DATE
      ,c.CUST_NO
      ,c.CUST_NAME
      ,(c.AMOUNT_DUE*nvl(c.EXCHANGE_RATE,1))AMOUNT_DUE
      ,c.SO_REFERENCE
      ,to_char(c.GL_DATE,'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
      -- ,sum(c.AMOUNT_DUE)over(partition by c.CUST_NO) Balance_Amt
      ,NVL(
      (
        SELECT
          SUM(NVL(PS.AMOUNT_DUE_REMAINING,0)*nvl(PS.EXCHANGE_RATE,1))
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
          SUM(NVL(PS.AMOUNT_DUE_REMAINING,0)*nvl(PS.EXCHANGE_RATE,1))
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
          SUM(NVL(PS.AMOUNT_DUE_REMAINING,0)*nvl(PS.EXCHANGE_RATE,1))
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
          SUM(NVL(PS.AMOUNT_DUE_REMAINING,0)*nvl(PS.EXCHANGE_RATE,1))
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
          SUM(NVL(PS.AMOUNT_DUE_REMAINING,0)*nvl(PS.EXCHANGE_RATE,1))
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
          SUM(AR_ADJ.AMOUNT*nvl(PS.EXCHANGE_RATE,1))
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
    FROM
      (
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
          ,TO_CHAR(PS.TRX_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')RECEIPT_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,PS.AMOUNT_DUE_REMAINING AMOUNT_DUE
          ,PS.EXCHANGE_RATE
          ,'UNION 2'UNIONS
          , PartySite.PARTY_SITE_NUMBER
          , Location.ADDRESS1||','|| Location.ADDRESS2 Site_Address
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
          , FUN_ALL_BUSINESS_UNITS_V FUB
          , HZ_CUST_ACCT_SITES_ALL HCAS
          , HZ_CUST_SITE_USES_ALL HCSU
          , FND_SETID_SETS_VL SetIdSet
          , HZ_PARTY_SITES PartySite
          , HZ_LOCATIONS Location
        WHERE
          1                         =1
        AND PS.GL_DATE              >=(:P_FROM_DATE)
        AND PS.GL_DATE              <=(:P_TO_DATE)
        AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
        AND FUB.BU_ID               =PS.ORG_ID
        AND PS.CLASS                = 'PMT'
        AND HCAS.CUST_ACCOUNT_ID    = CUST_ACCT.CUST_ACCOUNT_ID
        AND HCAS.SET_ID             = SetIdSet.SET_ID
        AND SetIdSet.SET_NAME       = 'IFI KSA Set'
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
        AND PartySite.PARTY_ID      = PARTY.PARTY_ID
        AND HCAS.PARTY_SITE_ID      = PartySite.PARTY_SITE_ID
        AND PS.CUSTOMER_SITE_USE_ID = HCSU.SITE_USE_ID
        AND HCAS.CUST_ACCT_SITE_ID  = HCSU.CUST_ACCT_SITE_ID
        AND PartySite.LOCATION_ID   = Location.LOCATION_ID
        AND HCAS.status             = 'A'
        AND PS.AMOUNT_DUE_REMAINING <>0
        AND (
            (
              FUB.bu_name ) IN (:P_bu_name)
          OR COALESCE (:P_bu_name,NULL) IS NULL ) ) C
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
AND (
    CUST_NO IN (:P_CUST_NO)
  OR COALESCE(:P_CUST_NO, NULL) IS NULL )
  --AND CUST_NO='410066'
ORDER BY
  CUST_NO
  ,PARTY_SITE_NUMBER
  ,CLASS
  , INVOICE_TYPE
  , RECEIPT_DATE DESC
  --  )