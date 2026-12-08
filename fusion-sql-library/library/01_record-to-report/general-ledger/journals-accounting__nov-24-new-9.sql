-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS_ALL_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ENTITY, :P_LEDGER, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 9.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  B.ACCOUNT
  ,b.account_type
  ,B.ACC_DESCRIPTION
  ,nvl(A.EGP_AMOUNT ,0) EGP_AMOUNT
  ,nvl(A.USD_EGP_AMOUNT,0) USD_EGP_AMOUNT
  ,nvl(A.EUR_AMOUNT,0) EUR_AMOUNT
  ,nvl(A.USD_EUR_AMOUNT,0) USD_EUR_AMOUNT
  ,nvl(A.USD_AMOUNT,0) USD_AMOUNT
  ,nvl(a.SAR_AMOUNT,0) SAR_AMOUNT
  ,nvl(a.USD_SAR_AMOUNT,0) USD_SAR_AMOUNT
  ,nvl(A.AED_AMOUNT,0) AED_AMOUNT
  ,nvl(A.USD_AED_AMOUNT,0) USD_AED_AMOUNT
  ,nvl(A.GBP_AMOUNT,0) GBP_AMOUNT
  ,nvl(A.USD_GBP_AMOUNT,0) USD_GBP_AMOUNT
  ,nvl(A.USD_AMOUNT ,0) USD_USD_AMOUNT
  ,nvl(A.TOTAL_usd_amount,0)TOTAL_usd_amount
FROM
  (
    select
      GL.LEDGER_NAME as LEDGER_NAME
      , xep.name entity_name
      ,
      --sum((nvl(GJL.ACCOUNTED_DR,0)-nvl(GJL.ACCOUNTED_CR,0))) net_accounted,
      --sum((nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))) net_ENTERED,
      sum(DECODE(GJL.CURRENCY_CODE
        ,'EGP',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) EGP_AMOUNT
        , sum(DECODE(GJL.CURRENCY_CODE
        ,'EGP', (
          (
            select
              GDR.CONVERSION_RATE
            from
              GL_DAILY_RATES GDR
            where
              1                     =1
            and GDR.CONVERSION_TYPE ='Corporate'
            and GDR.TO_CURRENCY     ='USD'
            and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
            and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE)*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0)))
          ,0)) USD_EGP_AMOUNT
          , sum(DECODE(GJL.CURRENCY_CODE
          ,'EUR',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) EUR_AMOUNT
        , sum(DECODE(GJL.CURRENCY_CODE
        ,'EUR', (
          (
            select
              GDR.CONVERSION_RATE
            from
              GL_DAILY_RATES GDR
            where
              1                     =1
            and GDR.CONVERSION_TYPE ='Corporate'
            and GDR.TO_CURRENCY     ='USD'
            and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
            and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE)*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0)))
          ,0)) USD_EUR_AMOUNT
          , sum(DECODE(GJL.CURRENCY_CODE
          ,'AED',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) AED_AMOUNT
        , sum(DECODE(GJL.CURRENCY_CODE
        ,'AED', (
          (
            select
              GDR.CONVERSION_RATE
            from
              GL_DAILY_RATES GDR
            where
              1                     =1
            and GDR.CONVERSION_TYPE ='Corporate'
            and GDR.TO_CURRENCY     ='USD'
            and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
            and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE)*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0)))
          ,0)) USD_AED_AMOUNT
          , sum(DECODE(GJL.CURRENCY_CODE
          ,'SAR',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) SAR_AMOUNT
        , sum(DECODE(GJL.CURRENCY_CODE
        ,'SAR', (
          (
            select
              GDR.CONVERSION_RATE
            from
              GL_DAILY_RATES GDR
            where
              1                     =1
            and GDR.CONVERSION_TYPE ='Corporate'
            and GDR.TO_CURRENCY     ='USD'
            and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
            and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE)*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0)))
          ,0)) USD_SAR_AMOUNT
          , sum(DECODE(GJL.CURRENCY_CODE
          ,'GBP',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) GBP_AMOUNT
        , sum(DECODE(GJL.CURRENCY_CODE
        ,'GBP', (
          (
            select
              GDR.CONVERSION_RATE
            from
              GL_DAILY_RATES GDR
            where
              1                     =1
            and GDR.CONVERSION_TYPE ='Corporate'
            and GDR.TO_CURRENCY     ='USD'
            and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
            and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE)*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0)))
          ,0)) USD_GBP_AMOUNT
          , sum(DECODE(GJL.CURRENCY_CODE
          ,'USD',(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))
          ,0)) USD_AMOUNT
      , GCC.SEGMENT3
      , gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 3, GCC.segment3) AS account
      ,
      --GJL.CURRENCY_CODE ,
      --GJH.POST_CURRENCY_CODE ,
      GJL.PERIOD_NAME
        ,ROUND(sum(DECODE(GJL.CURRENCY_CODE
        , 'USD',1
          ,(
              select
                GDR.CONVERSION_RATE
              from
                GL_DAILY_RATES GDR
              where
                1                     =1
              and GDR.CONVERSION_TYPE ='Corporate'
              and GDR.TO_CURRENCY     ='USD'
              and GDR.FROM_CURRENCY   =GJL.CURRENCY_CODE
              and GDR.CONVERSION_DATE = GJH.DEFAULT_EFFECTIVE_DATE))*(nvl(GJL.ENTERED_DR,0)-nvl(GJL.ENTERED_CR,0))),2) TOTAL_usd_amount
    from
      GL_CODE_COMBINATIONS GCC
      , GL_JE_LINES GJL
      , GL_JE_HEADERS GJH
      , GL_LEDGERS_ALL_V GL
      , XLE_ENTITY_PROFILES xep
    where
      1                     =1
    and GJH.LEGAL_ENTITY_ID =xep.LEGAL_ENTITY_ID
    and xep.name =:p_entity
    and GJH.JE_HEADER_ID       =GJL.JE_HEADER_ID
    and GL.LEDGER_ID           =GJH.LEDGER_ID
    and GJL.CODE_COMBINATION_ID=GCC.CODE_COMBINATION_ID
    and GJL.PERIOD_NAME =:P_period
    and GL.LEDGER_name =:P_LEDGER
    and GCC.SEGMENT3 in ('112001'
                        ,'113001'
                        ,'115001'
                        ,'131001'
                        ,'132001'
                        ,'363201'
                        ,'311001'
                        ,'313001'
                        ,'371001'
                        ,'361001'
                        ,'321001'
                        ,'321501')
      --('112000','113000','115000','131000','132000','363200','311000','313000','371000','361000','321000','321500')
    group by
      GCC.SEGMENT3
      ,
      --GJL.CURRENCY_CODE
      GCC.chart_of_accounts_id
      ,
      --GJH.POST_CURRENCY_CODE ,
      GJL.PERIOD_NAME
      ,GL.LEDGER_NAME
      ,xep.name
    ORDER BY
      GCC.SEGMENT3--,GJL.CURRENCY_CODE
  )A
  , (
    select
      FV.FLEX_VALUE    as ACCOUNT
      , FV.DESCRIPTION as ACC_DESCRIPTION
      , (
        CASE
        WHEN
          FLEX_VALUE in ('112001'
                        ,'113001'
                        ,'115001'
                        ,'131001'
                        ,'132001'
                        ,'363201')
        THEN
          'Assets'
        else
          'Liabilities'
        end)account_type
    from
      FND_FLEX_VALUE_SETS FVS
      , FND_FLEX_VALUES_VL FV
    where
      FV.FLEX_VALUE_SET_ID      =FVS.FLEX_VALUE_SET_ID
    and FVS.FLEX_VALUE_SET_NAME ='SFC_ACCOUNT'
    and FV.FLEX_VALUE in ('112001'
                         ,'113001'
                         ,'115001'
                         ,'131001'
                         ,'132001'
                         ,'363201'
                         ,'311001'
                         ,'313001'
                         ,'371001'
                         ,'361001'
                         ,'321001'
                         ,'321501')
    --order by FV.FLEX_VALUE ASC
    
    union all
    
    select
      FV.FLEX_VALUE    as ACCOUNT
      , FV.DESCRIPTION as ACC_DESCRIPTION
      , 'Liabilities' account_type
    from
      FND_FLEX_VALUE_SETS FVS
      , FND_FLEX_VALUES_VL FV
    where
      FV.FLEX_VALUE_SET_ID      =FVS.FLEX_VALUE_SET_ID
    and FVS.FLEX_VALUE_SET_NAME ='SFC_ACCOUNT'
    and FV.FLEX_VALUE           ='363201' )B
WHERE
  1          =1
AND B.ACCOUNT=A.SEGMENT3(+)
ORDER BY
  b.account_type
  ,B.ACCOUNT