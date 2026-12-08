-- ============================================================
-- REPORT  : Banks Receipts (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : AP_CHECKS_ALL, AR_CASH_RECEIPTS_ALL, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, CE_BANK_BRANCHES_SIMPLE_V, CE_EXTERNAL_TRANSACTIONS, CE_INTERNAL_BANK_ACCTS_V, CE_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_PARTIES, POZ_SUPPLIERS_V
-- PARAMS  : :P_BANK, :P_FROM, :P_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 89@2024-09-19_180626 (last saved 2025-07-28)
-- FAMILY  : F004 (variant)
-- TAGS    : banks, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with open_bal as
  (
    select
      1   as r_no
      , 1 as s_no
      , BANK_ACCOUNT_ID
      , 'Opening Balance' flow_type
      , null BU_NAME
      , null PARTY_NUMBER
      , null PARTY_NAME
      , null RECEIPT_NUMBER
      , to_char(:P_FROM,'DD-Mon-YYYY') RECEIPT_DATE
      , CURRENCY_CODE
      ,
      --sum(AMOUNT_CR)
      null AMOUNT_CR
      ,
      --sum(AMOUNT_DR)
      null AMOUNT_DR
      , sum(BALANCE) BALANCE
      , null STATUS
      , BANK_ACCOUNT_NUM
      , :P_FROM Date1
    from
      (
        select
          CBA.BANK_ACCOUNT_ID
          , 'Cash In' flow_type
          , FABU.BU_NAME                            as BU_NAME
          , HP.PARTY_NUMBER                         as PARTY_NUMBER
          , HP.PARTY_NAME                           as PARTY_NAME
          , ACR.RECEIPT_NUMBER                      as RECEIPT_NUMBER
          , to_char(ACR.RECEIPT_DATE,'DD-Mon-YYYY') as RECEIPT_DATE
          , ACR.CURRENCY_CODE                       as CURRENCY_CODE
          , 0                                       as AMOUNT_CR
          , round((ACR.AMOUNT*nvl(acr.EXCHANGE_RATE,1)),2) AMOUNT_DR
          , round((ACR.AMOUNT*nvl(acr.EXCHANGE_RATE,1)),2) BALANCE
          , ACR.STATUS as STATUS
          , CBA.BANK_ACCOUNT_NUM
          , ACR.RECEIPT_DATE Date1
        from
          FUN_ALL_BUSINESS_UNITS_V FABU
          , HZ_PARTIES HP
          , HZ_CUST_ACCOUNTS HCA
          , AR_CASH_RECEIPTS_ALL ACR
          , CE_BANK_ACCT_USES_ALL cBAUA
          , CE_BANK_ACCOUNTS CBA
        where
          ACR.PAY_FROM_CUSTOMER       =HCA.CUST_ACCOUNT_ID(+)
        and HCA.PARTY_ID              =HP.PARTY_ID(        +)
        and ACR.ORG_ID                =FABU.BU_ID
        and ACR.REMIT_BANK_ACCT_USE_ID=cBAUA.BANK_ACCT_USE_ID
        and cBAUA.BANK_ACCOUNT_ID     =CBA.BANK_ACCOUNT_ID
        and CBA.BANK_ACCOUNT_ID       =nvl(:p_bank ,CBA.BANK_ACCOUNT_ID)
        and trunc(ACR.RECEIPT_DATE)   <:P_FROM
		
		AND ACR.STATUS<> 'REV'
        --APP,UNAPP,REV,UNID
        
        union all
        
        select
          CBA.BANK_ACCOUNT_ID
          , 'Cash Out' flow_type
          , FABU.BU_NAME                                      as BU_NAME
          , PSV.SEGMENT1                                      as VENDOR_NO
          , nvl(PSV.VENDOR_NAME ,aca.VENDOR_NAME)             as VENDOR_NAME
          , to_char(ACA.CHECK_NUMBER )                        as CHECK_NUMBER
          , to_char(ACA.CHECK_DATE ,'DD-Mon-YYYY')            as RECEIPT_DATE
          , ACA.CURRENCY_CODE                                 as CURRENCY_CODE
          , round((ACA.AMOUNT*-1*nvl(aca.EXCHANGE_RATE,1)),2) as AMOUNT_CR
          , 0 AMOUNT_DR
          , round((ACA.AMOUNT*-1*nvl(aca.EXCHANGE_RATE,1)),2) BALANCE
          , ACA.STATUS_LOOKUP_CODE STATUS
          , CBA.BANK_ACCOUNT_NUM as BANK_ACCOUNT_NUM
          , ACA.CHECK_DATE Date1
        from
          CE_BANK_ACCOUNTS CBA
          , CE_BANK_ACCT_USES_ALL CBAU
          , FUN_ALL_BUSINESS_UNITS_V FABU
          , POZ_SUPPLIERS_V PSV
          , AP_CHECKS_ALL ACA
        where
          ACA.VENDOR_ID            =PSV.VENDOR_ID(+)
        and ACA.ORG_ID             =FABU.BU_ID
        and ACA.CE_BANK_ACCT_USE_ID=CBAU.BANK_ACCT_USE_ID
        and CBAU.BANK_ACCOUNT_ID   =CBA.BANK_ACCOUNT_ID
        and CBA.BANK_ACCOUNT_ID    =nvl(:p_bank ,CBA.BANK_ACCOUNT_ID)
        and trunc(ACA.CHECK_DATE)  <:P_FROM
          --NEGOTIABLE,CLEARED,VOIDED
        and ACA.STATUS_LOOKUP_CODE <>'VOIDED'
        
        union all
        
        Select
          ce_xt.bank_account_id
          , 'External Cash' flow_type
          , ou.BU_NAME                                    as BU_NAME
          , null                                          as VENDOR_NO
          , null                                          as VENDOR_NAME
          , to_char(TRANSACTION_ID)                       as CHECK_NUMBER
          , to_char(ce_xt.TRANSACTION_DATE ,'DD-Mon-YYYY')as RECEIPT_DATE
          , ce_xt.currency_code                           as CURRENCY_CODE
          , (
            case
            when
              ce_xt.amount<0
            then
              ce_xt.amount
            else
              0
            end) AMOUNT_DR
          , (
            case
            when
              ce_xt.amount>0
            then
              ce_xt.amount
            else
              0
            end) AMOUNT_CR
          , NVL(ce_xt.amount,0) BALANCE
          , ce_xt.status STATUS
          , ba.BANK_ACCOUNT_NUM
          , ce_xt.TRANSACTION_DATE Date1
        FROM
          ce_external_transactions ce_xt
          , ce_internal_bank_accts_v ba
          , FUN_ALL_BUSINESS_UNITS_V ou
          , CE_LOOKUPS lookup
          , CE_BANK_BRANCHES_SIMPLE_V BRANCHES
        WHERE
          ba.bank_account_id                                 = ce_xt.bank_account_id
        AND BRANCHES.BRANCH_PARTY_ID                         = BA.BANK_BRANCH_ID
        AND ce_xt.bank_account_id                            = NVL(:p_bank, ce_xt.bank_account_id )
        AND ce_xt.TRANSACTION_TYPE                           = lookup.LOOKUP_CODE(+)
        AND lookup.LOOKUP_TYPE(                           +) = 'CE_TRX_TYPE'
        and ce_xt.status                                     <>'VOID'
          --AND ce_xt.TRANSACTION_DATE <= trunc(NVL(:P_AS_OF_DATE, sysdate))
          /* AND ( ce_xt.status = 'UNR'
          OR ( ce_xt.status = 'REC' AND ce_xt.CLEARED_DATE > trunc(NVL(:P_TO, sysdate)))) */
        AND OU.BU_ID(+)                  = ce_xt.BUSINESS_UNIT_ID
        and trunc(ce_xt.TRANSACTION_DATE)<:P_FROM
        
        union all
        
        select --1 as s_no,
          CBA.BANK_ACCOUNT_ID
          , 'Opening Balance' flow_type
          , null BU_NAME
          , null PARTY_NUMBER
          , null PARTY_NAME
          , null RECEIPT_NUMBER
          , to_char(:P_FROM,'DD-Mon-YYYY') RECEIPT_DATE
          , 'SAR' CURRENCY_CODE
          , 0 AMOUNT_CR
          , 0AMOUNT_DR
          , 0 BALANCE
          , null STATUS
          , CBA.BANK_ACCOUNT_NUM
          , :P_FROM Date1
        from
          CE_BANK_ACCOUNTS CBA
        where
          CBA.BANK_ACCOUNT_ID=nvl(:p_bank ,CBA.BANK_ACCOUNT_ID) )
    where
      1=1
    group by
      BANK_ACCOUNT_ID
      , CURRENCY_CODE
      , BANK_ACCOUNT_NUM)
      ,p_act as
  (
    select
      rownum as r_no
      , 2    as s_no
      ,b.*
    from
      (
        select
          a.*
        from
          (
            select
              CBA.BANK_ACCOUNT_ID
              , 'Cash In' flow_type
              , FABU.BU_NAME                            as BU_NAME
              , HP.PARTY_NUMBER                         as PARTY_NUMBER
              , HP.PARTY_NAME                           as PARTY_NAME
              , ACR.RECEIPT_NUMBER                      as RECEIPT_NUMBER
              , to_char(ACR.RECEIPT_DATE,'DD-Mon-YYYY') as RECEIPT_DATE
              , ACR.CURRENCY_CODE                       as CURRENCY_CODE
              , 0                                       as AMOUNT_CR
              , round((ACR.AMOUNT*nvl(acr.EXCHANGE_RATE,1)),2) AMOUNT_DR
              , round((ACR.AMOUNT*nvl(acr.EXCHANGE_RATE,1)),2) BALANCE
              , ACR.STATUS as STATUS
              , CBA.BANK_ACCOUNT_NUM
              , ACR.RECEIPT_DATE Date1
            from
              FUN_ALL_BUSINESS_UNITS_V FABU
              , HZ_PARTIES HP
              , HZ_CUST_ACCOUNTS HCA
              , AR_CASH_RECEIPTS_ALL ACR
              , CE_BANK_ACCT_USES_ALL cBAUA
              , CE_BANK_ACCOUNTS CBA
            where
              ACR.PAY_FROM_CUSTOMER       =HCA.CUST_ACCOUNT_ID(+)
            and HCA.PARTY_ID              =HP.PARTY_ID(        +)
            and ACR.ORG_ID                =FABU.BU_ID
            and ACR.REMIT_BANK_ACCT_USE_ID=cBAUA.BANK_ACCT_USE_ID
            and cBAUA.BANK_ACCOUNT_ID     =CBA.BANK_ACCOUNT_ID
            and CBA.BANK_ACCOUNT_ID       =nvl(:p_bank ,CBA.BANK_ACCOUNT_ID)
            and trunc(ACR.RECEIPT_DATE)   >=:P_FROM
            and trunc(ACR.RECEIPT_DATE)   <=:P_TO
			AND ACR.STATUS<> 'REV'
            --APP,UNAPP,REV,UNID
            
            union all
            
            select
              CBA.BANK_ACCOUNT_ID
              , 'Cash Out' flow_type
              , FABU.BU_NAME                                      as BU_NAME
              , PSV.SEGMENT1                                      as VENDOR_NO
              , nvl(PSV.VENDOR_NAME ,aca.VENDOR_NAME)             as VENDOR_NAME
              , to_char(ACA.CHECK_NUMBER )                        as CHECK_NUMBER
              , to_char(ACA.CHECK_DATE ,'DD-Mon-YYYY')            as RECEIPT_DATE
              , ACA.CURRENCY_CODE                                 as CURRENCY_CODE
              , round((ACA.AMOUNT*-1*nvl(aca.EXCHANGE_RATE,1)),2) as AMOUNT_CR
              , 0 AMOUNT_DR
              , round((ACA.AMOUNT*-1*nvl(aca.EXCHANGE_RATE,1)),2) BALANCE
              , ACA.STATUS_LOOKUP_CODE STATUS
              , CBA.BANK_ACCOUNT_NUM as BANK_ACCOUNT_NUM
              , ACA.CHECK_DATE Date1
            from
              CE_BANK_ACCOUNTS CBA
              , CE_BANK_ACCT_USES_ALL CBAU
              , FUN_ALL_BUSINESS_UNITS_V FABU
              , POZ_SUPPLIERS_V PSV
              , AP_CHECKS_ALL ACA
            where
              ACA.VENDOR_ID            =PSV.VENDOR_ID(+)
            and ACA.ORG_ID             =FABU.BU_ID
            and ACA.CE_BANK_ACCT_USE_ID=CBAU.BANK_ACCT_USE_ID
            and CBAU.BANK_ACCOUNT_ID   =CBA.BANK_ACCOUNT_ID
            and CBA.BANK_ACCOUNT_ID    =nvl(:p_bank ,CBA.BANK_ACCOUNT_ID)
            and trunc(ACA.CHECK_DATE)  >=:P_FROM
            and trunc(ACA.CHECK_DATE)  <=:P_TO
              --NEGOTIABLE,CLEARED,VOIDED
            and ACA.STATUS_LOOKUP_CODE <>'VOIDED'
            
            union all
            
            Select
              ce_xt.bank_account_id
              , 'External Cash' flow_type
              , ou.BU_NAME                                    as BU_NAME
              , null                                          as VENDOR_NO
              , null                                          as VENDOR_NAME
              , to_char(TRANSACTION_ID)                       as CHECK_NUMBER
              , to_char(ce_xt.TRANSACTION_DATE ,'DD-Mon-YYYY')as RECEIPT_DATE
              , ce_xt.currency_code                           as CURRENCY_CODE
              , (
                case
                when
                  ce_xt.amount<0
                then
                  ce_xt.amount
                else
                  0
                end) AMOUNT_DR
              , (
                case
                when
                  ce_xt.amount>0
                then
                  ce_xt.amount
                else
                  0
                end) AMOUNT_CR
              , NVL(ce_xt.amount,0) BALANCE
              , ce_xt.status STATUS
              , ba.BANK_ACCOUNT_NUM
              , ce_xt.TRANSACTION_DATE Date1
            FROM
              ce_external_transactions ce_xt
              , ce_internal_bank_accts_v ba
              , FUN_ALL_BUSINESS_UNITS_V ou
              , CE_LOOKUPS lookup
              , CE_BANK_BRANCHES_SIMPLE_V BRANCHES
            WHERE
              ba.bank_account_id                                 = ce_xt.bank_account_id
            AND BRANCHES.BRANCH_PARTY_ID                         = BA.BANK_BRANCH_ID
            AND ce_xt.bank_account_id                            = NVL(:p_bank, ce_xt.bank_account_id )
            AND ce_xt.TRANSACTION_TYPE                           = lookup.LOOKUP_CODE(+)
            AND lookup.LOOKUP_TYPE(                           +) = 'CE_TRX_TYPE'
            and ce_xt.status                                     <>'VOID'
              --AND ce_xt.TRANSACTION_DATE <= trunc(NVL(:P_AS_OF_DATE, sysdate))
              /* AND ( ce_xt.status = 'UNR'
              OR ( ce_xt.status = 'REC' AND ce_xt.CLEARED_DATE > trunc(NVL(:P_TO, sysdate)))) */
            AND OU.BU_ID(+)                  = ce_xt.BUSINESS_UNIT_ID
            and trunc(ce_xt.TRANSACTION_DATE)>=:P_FROM
            and trunc(ce_xt.TRANSACTION_DATE)<=:P_TO
            
            union all
            
            select
              BANK_ACCOUNT_ID
              , 'Closing Balance' flow_type
              , null BU_NAME
              , null PARTY_NUMBER
              , null PARTY_NAME
              , null RECEIPT_NUMBER
              , to_char(:P_TO,'DD-Mon-YYYY') RECEIPT_DATE
              , 'SAR' CURRENCY_CODE
              , null AMOUNT_CR
              , null AMOUNT_DR
              , null BALANCE
              , null STATUS
              , cba.BANK_ACCOUNT_NUM
              , :P_TO Date1
            from
              CE_BANK_ACCOUNTS CBA
            where
              CBA.BANK_ACCOUNT_ID=nvl(:p_bank ,CBA.BANK_ACCOUNT_ID) )a
        where
          1=1
        order by
          a.Date1 ASC )b
    where
      1=1
    --order by Date1 ASC
  )
  ,clos_bal as
  (
    select
      1   as r_no
      , 3 as s_no
      , 'Total Closing Balance' flow_type
      , null BU_NAME
      , null PARTY_NUMBER
      , null PARTY_NAME
      , null RECEIPT_NUMBER
      , to_char(:P_TO,'DD-Mon-YYYY') RECEIPT_DATE
      , 'SAR' CURRENCY_CODE
      , null AMOUNT_CR
      , null AMOUNT_DR
      , null BALANCE
      , null STATUS
      , cba.BANK_ACCOUNT_NUM BANK_ACCOUNT_NUM
      , :P_TO Date1
    from
      CE_BANK_ACCOUNTS CBA )
select
  a.*
  , (SUM(BALANCE) OVER
                       (
                         PARTITION by BANK_ACCOUNT_ID
                         ORDER BY BANK_ACCOUNT_ID
                           ,s_no
                           ,r_no
                           , Date1
                       )
  ) AS running_total
from
  (
    select
      *
    from
      open_bal
    
    union all
    
    select
      *
    from
      p_act
    /* union all
    select * from clos_bal  */
  )a
where
  1=1
order by
  BANK_ACCOUNT_ID
  ,s_no
  , r_no
  ,Date1 asc