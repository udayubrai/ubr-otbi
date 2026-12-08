-- ============================================================
-- REPORT  : Receipts Aging (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 589.sql (last saved 2025-07-28)
-- FAMILY  : F201 (master)
-- TAGS    : receipts, aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct 
  CUST_NO  S_CUST_NO
  , sum(
    case
    when
      DAYS_PAST_DUE <30
    then
      (NVL(AMOUNT_DUE,0))
    end )over
              (
                partition by CUST_NO
                order by CUST_NO
              )
  "S_Below 30 Days"
  , sum(
    case
    when
      DAYS_PAST_DUE between 30
      and 44
    then
      (NVL(AMOUNT_DUE,0))
    end )over
              (
                partition by CUST_NO
                order by CUST_NO
              )
  "S_30 to 44 Days"
  , sum(
    case
    when
      DAYS_PAST_DUE between 45
      and 59
    then
      (NVL(AMOUNT_DUE,0))
    end )over
              (
                partition by CUST_NO
                order by CUST_NO
              )
  "S_45 to 59 Days"
  , sum(
    case
    when
      DAYS_PAST_DUE between 60
      and 89
    then
      (NVL(AMOUNT_DUE,0))
    end )over
              (
                partition by CUST_NO
                order by CUST_NO
              )
  "S_60 to 89 Days"
  , sum(
    case
    when
      DAYS_PAST_DUE > to_number('90')
    then
      (NVL(AMOUNT_DUE,0))
    end)over
             (
               partition by CUST_NO
               order by CUST_NO
             )
  "S_Over 90 Days"
from
  (
    SELECT
      c. TRX_NUMBER
      ,c.CLASS
      ,c.AMOUNT_DUE_ORIGINAL
      ,c.INVOICE_TYPE
      ,c.AMOUNT_APPLIED
      ,c.DUE_DATE
      ,c.TRX_DATE
      ,c.CUST_NO
      ,c.CUST_NAME
      ,c.AMOUNT_DUE
      ,c.SO_REFERENCE
      ,to_char(c.GL_DATE,'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
      ,sum(c.AMOUNT_DUE)over
                             (
                               partition by c.CUST_NO
                             )
      Balance_Amt
      ,DAYS_PAST_DUE DAYS_PAST_DUE
    FROM
      (
        --C_INV  --
        SELECT
          PS.CUSTOMER_ID
          , PS.TRX_NUMBER
          , PS.TRX_NUMBER REF_TRX
          , (
            SELECT
              CT_REFERENCE
            FROM
              RA_CUSTOMER_TRX_ALL
            WHERE
              TRX_NUMBER= PS.TRX_NUMBER
            AND rownum  = 1
            -- AND    ORG_ID= @variable('Org ID')
          ) SO_REFERENCE
          , PS.GL_DATE
          , PS.CLASS
          , SUBSTR(PS.CLASS,1,1) CLASS_SHORT
          ,PS.AMOUNT_DUE_ORIGINAL AMOUNT_DUE_ORIGINAL
          , 0 CM_AMT
          , PS.ORG_ID
          ,RCT.NAME INVOICE_TYPE
          ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
          ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
          ,TO_CHAR(PS.TRX_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')TRX_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 1'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- PS.ORG_ID = @variable('Org ID')
          -- AND PS.CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
          -- AND PS.GL_DATE >=(:P_AS_OF_DATE)
        AND PS.GL_DATE               <=(:P_AS_OF_DATE)
        AND UPPER(SUBSTR(CLASS,1,3)) = 'INV'
        AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID       = PARTY.PARTY_ID
        
        UNION ALL
        --     C_PMT --
        SELECT
          PS.CUSTOMER_ID
          , SUBSTR(CR.RECEIPT_NUMBER,1,10)
          , SUBSTR(CR.RECEIPT_NUMBER,1,10) ORIGINAL_TRX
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
          ,TO_CHAR(CR.RECEIPT_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')RECEIPT_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 2'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_CASH_RECEIPTS_ALL CR
          , AR_PAYMENT_SCHEDULES_ALL PS
          -- , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- PS.ORG_ID = @variable('Org ID')
        AND CR.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
          -- AND PS.CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
        AND PS.GL_DATE <= (:P_AS_OF_DATE)
          -- AND PS.GL_DATE >= (:P_AS_OF_DATE)
        AND CR.STATUS NOT IN ('STOP')
          -- AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID     = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID = PARTY.PARTY_ID
        
        UNION
        --     C_REV --
        SELECT
          PS.CUSTOMER_ID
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
          ,TO_CHAR(CR.RECEIPT_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')RECEIPT_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 3'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_CASH_RECEIPTS_ALL CR
          , AR_PAYMENT_SCHEDULES_ALL PS
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- PS.ORG_ID = @variable('Org ID')
        AND CR.CASH_RECEIPT_ID = PS.CASH_RECEIPT_ID
          -- AND PS.CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
        AND PS.GL_DATE <= (:P_AS_OF_DATE)
          -- AND PS.GL_DATE >= (:P_AS_OF_DATE)
        AND CR.STATUS IN ('REV'
                         ,'NSF'
                         ,'STOP')
        AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
        
        UNION
        
        SELECT
          CUSTOMER_ID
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
          ,
          --                TRX_DATE,
          --                CLASS
          NVL(
          (
            SELECT
              T.TYPE
            FROM
              AR_RECEIVABLE_APPLICATIONS_ALL V1
              , RA_CUSTOMER_TRX_ALL V2
              , RA_CUST_TRX_TYPES_ALL T
            WHERE
              V1.APPLIED_CUSTOMER_TRX_ID = V2.CUSTOMER_TRX_ID
            AND V1.CUSTOMER_TRX_ID       = PS.CUSTOMER_TRX_ID
            AND V2.CUST_TRX_TYPE_SEQ_ID  = T.CUST_TRX_TYPE_SEQ_ID
            AND V2.ORG_ID                = PS.ORG_ID
            AND ROWNUM                   = 1) ,CLASS ) REF_CLASS
          , SUBSTR(CLASS,1,1) CLASS_SHORT
          , NVL(PS.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE_ORIGINAL
          , NVL(PS.AMOUNT_DUE_ORIGINAL,0) CM_AMT
          , ps.ORG_ID
          ,RCT.NAME INVOICE_TYPE
          ,nvl(PS.AMOUNT_APPLIED,0) AMOUNT_APPLIED
          ,TO_CHAR(PS.DUE_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')DUE_DATE
          ,TO_CHAR(PS.TRX_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')TRX_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 4'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_PAYMENT_SCHEDULES_ALL PS
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- ORG_ID = @variable('Org ID')
        AND UPPER(SUBSTR(CLASS,1,2)) = 'CM'
          -- AND CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
        AND GL_DATE <= (:P_AS_OF_DATE)
          -- AND GL_DATE >= (:P_AS_OF_DATE)
        AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
        
        UNION
        
        SELECT
          ps.CUSTOMER_ID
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
          ,TO_CHAR(PS.TRX_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')TRX_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(PS.AMOUNT_DUE_ORIGINAL+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 5'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_PAYMENT_SCHEDULES_ALL ps
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- ORG_ID = @variable('Org ID')
        AND UPPER(SUBSTR(CLASS,1,2)) = 'DM'
          -- AND CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
        AND GL_DATE <= (:P_AS_OF_DATE)
          -- AND GL_DATE >= (:P_AS_OF_DATE)
        AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID
        
        UNION
        
        SELECT
          PS.CUSTOMER_ID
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
          ,TO_CHAR(PS.TRX_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')TRX_DATE
          , CUST_ACCT.ACCOUNT_NUMBER AS CUST_NO
          ,PARTY.PARTY_NAME CUST_NAME
          ,(AR_ADJ.AMOUNT+nvl(PS.AMOUNT_APPLIED,0))AMOUNT_DUE
          ,'UNION 6'UNIONS
          ,TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE DAYS_PAST_DUE
        FROM
          AR_ADJUSTMENTS_ALL AR_ADJ
          , AR_PAYMENT_SCHEDULES_ALL PS
          , RA_CUST_TRX_TYPES_ALL RCT
          , HZ_CUST_ACCOUNTS CUST_ACCT
          , HZ_PARTIES PARTY
        WHERE
          1=1
          -- PS.ORG_ID = @variable('Org ID')
        AND AR_ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
          -- AND PS.CUSTOMER_ID = (SELECT CUSTOMER_ID FROM AR_CUSTOMERS WHERE CUSTOMER_NUMBER = @VARIABLE('Customer Number') )
        AND AR_ADJ.APPLY_DATE <= (:P_AS_OF_DATE)
          -- AND AR_ADJ.APPLY_DATE  >= (:P_AS_OF_DATE)
        AND PS.CUST_TRX_TYPE_SEQ_ID =rct.CUST_TRX_TYPE_SEQ_ID
        AND PS.CUSTOMER_ID          = CUST_ACCT.CUST_ACCOUNT_ID
        AND CUST_ACCT.PARTY_ID      = PARTY.PARTY_ID ) C
    WHERE 1=1
      AND CUST_NO in('410003','410006')
      -- UNIONS='UNION 2'
    order by
      CUST_NO)