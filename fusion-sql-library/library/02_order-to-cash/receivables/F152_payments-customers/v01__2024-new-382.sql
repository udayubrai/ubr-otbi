-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_SALESREPS, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_DSO, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_PARTY_NAME, :P_RANGE, :P_TRANS_TYPE, :P_TRX_CL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 382.sql (last saved 2025-07-28)
-- FAMILY  : F152 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- (Hp.Party_Name||'-'||'('||hc.account_number||')')
--*----------------------------------------------------------------------------------------------*
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------------------*
--* 20 July 2023   Uday Bhaskar Intial Development of the report
--* 28 July 2023   Uday Bhaskar Added GL code combination
--* -------------   -------------------  ------------ -------------------------------------------------------*
-- select * from(
WITH

function arbalances
  /* Currency conversion rate function */
  ( p_customer_id IN number
  ,p_type         IN varchar2 default 'NONE'
  ,p_date         in date default sysdate )
  return             number is
  cursor c_cur is
    select
      *
    from
      (
        SELECT
          t_aaa.adj_amt adj_amt
          , t_ara.app_amt app_amt
          , t_aps.due_amt due_amt
          , nvl(t_aps.due_amt,0)+ nvl(t_aaa.adj_amt,0) - nvl(t_ara.app_amt,0) Arb_amt
        FROM
          (
            select
              sum(nvl(aps.amount_due_original,0)) due_amt
            from
              ar_payment_schedules_all aps
              , ra_customer_trx_all rct
              , ra_batch_sources_all rbs
            where
              1                         =1
            and aps.class               = 'INV'
            and aps.customer_trx_id     = rct.customer_trx_id
            and rct.BATCH_SOURCE_SEQ_ID = rbs.BATCH_SOURCE_SEQ_ID(+)
            and (
                case
                  rbs.name
                when
                  'MD Conversion Century Transaction'
                then
                  APS.trx_date
                when
                  'MD Century Transaction'
                then
                  aps.trx_date
                else
                  APS.gl_date
                end ) <= trunc(p_date)
              -- and aps.gl_date_closed> trunc(p_date)
            and aps.customer_id = p_customer_id ) t_aps
          , (
            SELECT
              sum(nvl(aaa.AMOUNT ,0)) adj_amt
            FROM
              ar_adjustments_all aaa
              , ar_payment_schedules_all aps
            WHERE
              1                         =1
            and aps.customer_id         = p_customer_id
            and aaa.payment_schedule_id = aps.payment_schedule_id
            AND aaa.gl_date             <= trunc(p_date)
            AND aaa.postable            = 'Y'
            AND aps.class               = 'INV'
            -- and 'ADJUSTMENT'            = upper(p_type)
          ) t_aaa
          , (
            SELECT
              SUM (NVL (ara.amount_applied, 0)) app_amt
            FROM
              ar_receivable_applications_all ara
              , ar_payment_schedules_all aps
            WHERE
              1                                 =1
            and aps.customer_id                 = p_customer_id
            and ara.applied_payment_schedule_id = aps.payment_schedule_id
            AND ara.gl_date                     <= trunc(p_date)
            AND aps.class                       = 'INV'
            -- AND 'RECAPP'                        = upper(p_type)
          ) t_ara
        where
          1=1 );
    v_adj_amt number;
    v_app_amt number;
    v_due_amt number;
    v_Arb_amt number;
    v_date    date;
      begin
        -- if  p_date is null then
        -- return null;
        -- else
        open c_cur;
        fetch c_cur
        into
          v_adj_amt
          , v_app_amt
          , v_due_amt
          , v_Arb_amt;
        if
          p_type ='ADJUSTMENT'
        then
          return round(nvl(v_adj_amt,0),2);
        elsif
          p_type = 'RECAPP'
        then
          return round(nvl(v_app_amt,0),2);
        elsif
          p_type ='DUE'
        then
          return round(nvl(v_due_amt,0),2);
        elsif
          p_type ='ARB'
        then
          return round(nvl(v_Arb_amt,0),2);
        else
          return 0;
        end if;
        -- end if;
      end arbalances;
    periodrange AS
    (
      SELECT
        PERIOD_NAME PREVIOUS_PERIOD_NAME
        , START_DATE PREVIOUS_START_DATE
        -- , END_DATE Range_start_date
        , START_DATE Range_start_date
        , :P_AS_OF_DATE Range_END_date
        -- , END_DATE-START_DATE rng_days
        -- , 1 rng_days
      FROM
        GL_PERIODS
      WHERE
        UPPER(PERIOD_SET_NAME)='MD FISCAL'
      AND START_DATE          <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range))
      AND END_DATE            >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range)) )--
    ,Party_rollup as
    (
      select
        -- hp.party_name
        hca.cust_account_id
        , hca.account_name
        , pr.range_start_date range_start_date
        , arbalances(hca.cust_account_id,'ARB', pr.range_start_date ) ar_balance
        -- , arbalances(hca.cust_account_id,'DUE', pr.range_start_date ) + arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_start_date) - arbalances(hca.cust_account_id,'RECAPP', pr.range_start_date ) ar_balance
        -- , arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_start_date) adj_amt_aod
        -- , arbalances(hca.cust_account_id,'RECAPP', pr.range_start_date ) app_amt_aod
        -- , pr.range_end_date range_end_date
        , arbalances(hca.cust_account_id,'ARB', trunc(sysdate) ) ar_balance_end
        -- , arbalances(hca.cust_account_id,'DUE', pr.range_end_date ) + arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) - arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) ar_balance_end
        -- , arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) adj_amt_aod_end
        -- , arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) app_amt_aod_end
        -- , pr.rng_days
      from
        hz_cust_accounts hca
        -- , hz_parties hp
        , periodrange pr
      where
        1 =1
      -- and hca.party_id = hp.party_id
    )--
    , code_combination AS
    (
      SELECT
        rctg.customer_trx_id
        ,( gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8)gl_code_combination
        , rctg.gl_date rctg_gl_date
      FROM
        -- ra_customer_trx_lines_all rctla
        ra_cust_trx_line_gl_dist_all rctg
        ,gl_code_combinations gcc
      WHERE
        1=1
        -- rctla.customer_trx_line_id = rctg.customer_trx_line_id
        -- AND    rctla.customer_trx_id = rctg.customer_trx_id
      AND rctg.code_combination_id = gcc.code_combination_id
      AND rctg.account_class       ='REC' ) --
    ,Bill_to_CUST AS
    (
      SELECT
        HCA.CUST_ACCOUNT_ID
        , HCA.ACCOUNT_NUMBER CUST_ACCT_NUMBER
        , CUSTOMERPROFILECLASSES.NAME CUST_CLASS
        , HCA.CUSTOMER_TYPE CUST_TYPE
        , HCA.ACCOUNT_NAME CUST_ACCOUNT
        , HP.Party_ID
        , HP.PARTY_NAME
        , HP.PARTY_NUMBER
        -- , HCSU.SITE_USE_ID
        -- , HCSU.CUST_ACCT_SITE_ID
        -- , HPS.PARTY_SITE_ID
        -- , HPS.PARTY_SITE_NAME
        -- , HPS.LOCATION_ID
        , HP.CITY
        -- , HPS.PARTY_SITE_NUMBER
        , HP.STATE
        , HP.ADDRESS1
        , HP.ADDRESS2
        , HP.PROVINCE
        , HP.POSTAL_CODE
        , HP.COUNTRY
        , HP.COUNTY
        , CustomerProfile.RISK_CODE
        , CustomerProfile.CREDIT_LIMIT
        , to_number(CUSTOMERPROFILE.ATTRIBUTE3) ATTRIBUTE3
        , ar.NAME  AS Collector
        , rtl.name as Payment_Terms
      FROM
        HZ_CUST_ACCOUNTS HCA
        -- , HZ_CUST_SITE_USES_ALL HCSU
        -- , HZ_CUST_ACCT_SITES_ALL HCAS
        -- , HZ_PARTY_SITES HPS
        -- , HZ_LOCATIONS HL
        , HZ_PARTIES HP
        , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
        , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
        , AR_COLLECTORS ar
        , RA_TERMS_TL RTL
      WHERE
        HCA.PARTY_ID = HP.PARTY_ID
        --AND HCA.ACCOUNT_NUMBER ='<ACCOUNT_NUMBER>'
        -- AND     HCA.CUST_ACCOUNT_ID    =HCAS.CUST_ACCOUNT_ID
        -- and     HCSU.CUST_ACCT_SITE_ID = HCAS.CUST_ACCT_SITE_ID
        -- AND     HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
      AND CUSTOMERPROFILE.PROFILE_CLASS_ID = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
        -- AND    HPS.LOCATION_ID              = HL.LOCATION_ID
      AND HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
      AND CUSTOMERPROFILE.collector_id = ar.collector_id(+)
      AND TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
      AND TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
      AND CUSTOMERPROFILE.SITE_USE_ID IS NULL
      AND RTL.term_id(+) = CustomerProfile.STANDARD_TERMS
      -- and     HCSU.PRIMARY_FLAG='Y'
    ) , TRX_CL AS
    (
      Select
        LOOKUP_CODE
        , MEANING TRX_CLASS
      from
        AR_LOOKUPS
      Where
        LOOKUP_TYPE = 'INV/CM' ) , Trx_type as
    (
      Select
        rctt.CUST_TRX_TYPE_ID
        , rctt.NAME Trx_type_name
        , rctt.DESCRIPTION Trx_type_desc
        , rctt.TYPE Trx_type_code
        , rctt.ACCOUNTING_AFFECT_FLAG
        , rctt.CUST_TRX_TYPE_SEQ_ID
      from
        RA_CUST_TRX_TYPES_ALL rctt) ---
    --
    , CREDIT_SALES AS
    (
      select
        rct.bill_to_customer_id
        ,SUM(NVL(RCTLA.EXTENDED_AMOUNT,0))Cash_Diff_amount
        -- rctla.*
      FROM
        RA_CUSTOMER_TRX_ALL RCT
        , RA_CUSTOMER_TRX_LINES_ALL RCTLA
        -- , RA_CUSTOMER_TRX_LINES_ALL TAX
        , RA_CUST_TRX_TYPES_ALL RTT
        , RA_TERMS_TL RT
        , periodrange PR
      where
        1                    =1
      and rct.customer_trx_id= rctla.customer_trx_id
      and rct.term_id        =rt.term_id
      AND RCT.complete_flag  = 'Y'
      AND UPPER(RT.NAME) NOT IN('IMMEDIATE'
                                ,'PREPAYMENT')
        -- and rctla.line_type                                              ='LINE'
        -- and rctla.customer_trx_line_id                                   = Tax.link_to_cust_trx_line_id(+)
        -- and tax.line_type(                                            +) ='TAX'
      AND RTT.TYPE                 = 'INV'
      AND RCT.CUST_TRX_TYPE_SEQ_ID = RTT.CUST_TRX_TYPE_SEQ_ID
      and rct.trx_date between pr.range_start_date and pr.range_end_date
        -- and rct.trx_number='24519606'
      GROUP BY
        rct.bill_to_customer_id )     --
    , AR_BAL AS
    (
      SELECT
        ((PR.AR_BALANCE+PR.AR_BALANCE_END)/2) AMOUNT_DIFF_AMOUNT
        , Cash_Diff_amount
        , PR.AR_BALANCE
        , PR.AR_BALANCE_END
        , PR.cust_account_id
        -- , rng_days
        -- , pr.party_name
      FROM
        CREDIT_SALES CS
        , Party_rollup PR
      WHERE
        1                    = 1
      AND PR.cust_account_id = CS.bill_to_customer_id(+)
      -- and Cash_Diff_amount!=0
    ) --
    , DSO_MAIN AS
    (
      SELECT
        DSO
        , cust_account_id
        -- , Cash_Diff_amount
        -- , AR_BALANCE
        -- , AR_BALANCE_END
        -- , AMOUNT_Diff_amount
        -- , rng_days
      FROM
        (
          select
            /* ROUND(decode(AMOUNT_Diff_amount
            ,0,1, AMOUNT_Diff_amount)/decode(Cash_Diff_amount
            ,0,1, Cash_Diff_amount),2)  */
            -- (Case when AMOUNT_Diff_amount=0 then 1
            -- else AMOUNT_Diff_amount end)/ (case when Cash_Diff_amount=0 then 1 else Cash_Diff_amount end)
            case
            when
              nvl(Cash_Diff_amount,0) =0
            then
              0
            else
              AMOUNT_Diff_amount/Cash_Diff_amount
            end DSO
            , cust_account_id
            -- , Cash_Diff_amount
            -- , AR_BALANCE
            -- , AR_BALANCE_END
            -- , AMOUNT_Diff_amount
            -- , rng_days
          from
            AR_BAL
          where
            1        =1
          and :P_DSO = 'Y'
          
          union ALL
          
          select
            To_number(null) DSO
            , to_number(Null) cust_account_id
            -- , Cash_Diff_amount
            -- , AR_BALANCE
            -- , AR_BALANCE_END
            -- , AMOUNT_Diff_amount
            -- , rng_days
          from
            Dual
          where
            1        =1
          and :P_DSO = 'N'
          -- AND AR_BALANCE <> AR_BALANCE_END
        )
      where
        1=1
      -- DSO <> 0
    )
    select
      ACCOUNT_NAME
      , ACCOUNT_NUMBER
      , Customer_Profile_Class
      , Customer_Risk
      , Customer_Address
      , CITY
      , STATE
      , POSTAL_CODE
      , Country_code
      , Collector
      , Payment_Terms
      , Credit_Limit
      , Credit_Insurance
      , cm_amount
      , cash_amount
      , invoice_currency_code
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "1 to 30"
        else
          "1 to 30 Native"
        END ) "1 to 30"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          not_due_amount
        else
          not_due_amount_Native
        END ) not_due_amount
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "31 to 60"
        else
          "31 to 60 Native"
        END ) "31 to 60"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "61 to 90"
        else
          "61 to 90 Native"
        END ) "61 to 90"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "91 to 180"
        else
          "91 to 180 Native"
        END ) "91 to 180"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "181 to 360"
        else
          "181 to 360 Native"
        END ) "181 to 360 Native"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          "More than 360"
        else
          "More than 360 Native"
        END ) "More than 360 Native"
      , (
        Case
        when
          :P_Currency = 'Ledger Currency'
        then
          amt_due_remaining
        else
          amt_due_remaining_Native
        END ) amt_due_remaining
      , PRIMARY_SALES_REP_NAME
      , CUSTOMER_NUMBER
      , CUSTOMER_NAME
      -- , DSO
      ,
      Case
      when
        :P_DSO = 'Y'
      Then
        DM.DSO* (Decode(:P_Range
          , 11, 365
            , 92))
      Else
        to_number(NULL)
      END DSO
      , bill_to_customer_id
	  , total_days
    from
      (
        SELECT
          ACCOUNT_NAME
          , ACCOUNT_NUMBER
          , Customer_Profile_Class
          , Customer_Risk
          , Customer_Address
          , CITY
          , STATE
          , POSTAL_CODE
          , Country_code
          , Collector
          , Payment_Terms
          , Credit_Limit
          , Credit_Insurance
          , invoice_currency_code
          , PRIMARY_SALES_REP_NAME
          , SUM(amt_due_remaining)       AS amt_due_remaining_Native
          , SUM(amt_due_remaining_USD)   AS amt_due_remaining
          , SUM("Not Due Amount")        AS not_due_amount
          , SUM("Not Due Amount Native") AS not_due_amount_Native
          , -SUM("CM Amount")            AS cm_amount
          , -SUM("CASH Amount")          AS cash_amount
          , SUM("1 to 30")               AS "1 to 30"
          , SUM("1 to 30 Native")        AS "1 to 30 Native"
          , SUM("31 to 60")              AS "31 to 60"
          , SUM("31 to 60 Native")       AS "31 to 60 Native"
          , SUM("61 to 90")              AS "61 to 90"
          , SUM("61 to 90 Native")       AS "61 to 90 Native"
          , SUM("91 to 180")             AS "91 to 180"
          , SUM("91 to 180 Native")      AS "91 to 180 Native"
          , SUM("181 to 360")            AS "181 to 360"
          , SUM("181 to 360 Native")     AS "181 to 360 Native"
          , SUM("More than 360")         AS "More than 360"
          , SUM("More than 360 Native")  AS "More than 360 Native"
          , CUSTOMER_NUMBER
          , CUSTOMER_NAME
          -- , DSO
          , bill_to_customer_id
		  , total_days
          -- , "Transaction Number"
        FROM
          (
            select
              ACCOUNT_NAME
              , ACCOUNT_Number
              , Payment_Terms
              , purchase_order
              , gl_date
              , due_date
              , total_days
              ,
              case
              when
                total_days < 1
              then
                amt_due_remaining*exchange_rate
              end "Not Due Amount"
              ,
              case
              when
                total_days < 1
              then
                amt_due_remaining
              end "Not Due Amount Native"
              , -1*"CM Amount"*exchange_rate "CM Amount"
              , -1*"CASH Amount"*exchange_rate "CASH Amount"
              ,
              case
              when
                total_days between 1
                and 30
              then
                amt_due_remaining*exchange_rate
              end "1 to 30"
              ,
              case
              when
                total_days between 1
                and 30
              then
                amt_due_remaining
              end "1 to 30 Native"
              ,
              case
              when
                total_days between 31
                and 60
              then
                amt_due_remaining*exchange_rate
              end "31 to 60"
              ,
              case
              when
                total_days between 31
                and 60
              then
                amt_due_remaining
              end "31 to 60 Native"
              ,
              case
              when
                total_days between 61
                and 90
              then
                amt_due_remaining*exchange_rate
              end "61 to 90"
              ,
              case
              when
                total_days between 61
                and 90
              then
                amt_due_remaining
              end "61 to 90 Native"
              ,
              case
              when
                total_days between 91
                and 180
              then
                amt_due_remaining*exchange_rate
              end "91 to 180"
              ,
              case
              when
                total_days between 91
                and 180
              then
                amt_due_remaining
              end "91 to 180 Native"
              ,
              case
              when
                total_days between 181
                and 360
              then
                amt_due_remaining*exchange_rate
              end "181 to 360"
              ,
              case
              when
                total_days between 181
                and 360
              then
                amt_due_remaining
              end "181 to 360 Native"
              ,
              case
              when
                total_days > 360
              then
                amt_due_remaining*exchange_rate
              end "More than 360"
              ,
              case
              when
                total_days > 360
              then
                amt_due_remaining
              end "More than 360 Native"
              , "Transaction Date"
              , "Transaction Number"
              , (
                Case
                when
                  :P_Currency = 'Ledger Currency'
                then
                  'USD'
                else
                  invoice_currency_code
                END ) invoice_currency_code
              , exchange_rate
              , amount_due_original
              , nvl(amount_due_original,'0')*nvl(exchange_rate,1) amount_due_original_USD
              , amount_adjusted
              , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0')) "Open_amount_adjusted"
              , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0'))*exchange_rate "amount_due_adjusted"
              , nvl(amt_due_remaining,'0') amt_due_remaining
              , nvl(amt_due_remaining,0)*nvl(exchange_rate,1) amt_due_remaining_USD
              , Customer_Profile_Class
              , Customer_Risk
              , Customer_Address
              , CITY
              , STATE
              , POSTAL_CODE
              , COUNTRY AS Country_code
              , Collector
              , Credit_Limit
              , Credit_Insurance
              , PRIMARY_SALES_REP_NAME
              , CUSTOMER_NUMBER
              , CUSTOMER_NAME
              , TRX_CLASS
              -- , DM.DSO* (Decode(:P_Range, 11, 365, 92)) DSO
              -- , DM.DSO
              , bill_to_customer_id
              -- , NULL AS DSO
            from
              (
                Select
                  /*+ materialize */
                  hc.ACCOUNT_NAME Account_name
                  , hc.account_number Account_Number
                  , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                  , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                  , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                  , nvl(TRUNC(ra.trx_date),null) "Transaction Date"
                  , ra.trx_number "Transaction Number"
                  , nvl(ra.purchase_order,null) purchase_order
                  , aps.invoice_currency_code
                  , nvl(aps.exchange_rate,1) exchange_rate
                  , aps.amount_due_original
                  , aps.amount_adjusted
                  , nvl(
                  (
                    SELECT
                      SUM(app1.amount_applied)
                    FROM
                      ar_receivable_applications_all app1
                      , ra_customer_trx_all rct1
                      , ar_payment_schedules_all ps_cm1
                    where
                      app1.application_type          = 'CM'
                    and app1.applied_customer_trx_id = rct1.customer_trx_id
                    and app1.payment_schedule_id     = ps_cm1.payment_schedule_id
                    and TRUNC (app1.gl_date)         <= :p_as_of_date
                    and rct1.trx_number              = ra.trx_number
                    and ps_cm1.org_id                = ra.org_id ),null) "CM Amount"
                  , nvl(
                  (
                    SELECT
                      SUM(app2.amount_applied)
                    FROM
                      ar_receivable_applications_all app2
                      , ar_cash_receipts_all rcpt2
                      , ar_payment_schedules_all ps_rcpt2
                      , ra_customer_trx_all inv2
                    where
                      app2.application_type              = 'CASH'
                    and app2.applied_customer_trx_id     = inv2.customer_trx_id
                    and app2.cash_receipt_id             = rcpt2.cash_receipt_id
                    and app2.payment_schedule_id         = ps_rcpt2.payment_schedule_id
                    and app2.applied_payment_schedule_id = aps.payment_schedule_id
                    and TRUNC (app2.gl_date)             <= :p_as_of_date
                    and inv2.trx_number                  = aps.trx_number
                    and ps_rcpt2.org_id                  = aps.org_id ),null) "CASH Amount"
                  , (
                    Case
                      TRX_CL.TRX_CLASS
                    When
                      'Credit Memo'
                    Then
                      (aps.amount_due_original + nvl(
                      (
                        SELECT
                          SUM (NVL (ara.amount_applied, 0))
                        FROM
                          ar_receivable_applications_all ara
                        WHERE
                          1=1
                          --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                          --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                        AND ara.customer_trx_id     = aps.customer_trx_id
                        AND ara.payment_schedule_id = aps.payment_schedule_id
                        AND (
                            (
                              ara.REVERSAL_GL_DATE is Null)
                          OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                        AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + NVL(
                      (
                        SELECT
                          sum(nvl(aaa.amount,0))
                        FROM
                          ar_adjustments_all aaa
                        WHERE
                          aaa.payment_schedule_id = aps.payment_schedule_id
                        AND aaa.postable          = 'Y'
                        AND aaa.gl_date           <= :p_as_of_date ),0) )
                    else
                      (aps.amount_due_original - nvl(
                      (
                        SELECT
                          SUM (NVL (ara.amount_applied, 0))
                        FROM
                          ar_receivable_applications_all ara
                        WHERE
                          1                                 =1
                        AND ara.applied_customer_trx_id     = aps.customer_trx_id
                        AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                          --                               AND ara.customer_trx_id = aps.customer_trx_id
                          --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                        AND (
                            (
                              ara.REVERSAL_GL_DATE is Null)
                          OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                        AND TRUNC (ara.gl_date)          <= :p_as_of_date ),0) + NVL(
                      (
                        SELECT
                          sum(nvl(aaa.amount,0))
                        FROM
                          ar_adjustments_all aaa
                        WHERE
                          aaa.payment_schedule_id = aps.payment_schedule_id
                        AND aaa.postable          = 'Y'
                        AND aaa.gl_date           <= :p_as_of_date ),0) )
                    end ) amt_due_remaining
                  , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ) Customer_Address
                  , Bill_to_CUST.CITY
                  , Bill_to_CUST.STATE
                  , Bill_to_CUST.POSTAL_CODE
                  , Bill_to_CUST.CUST_CLASS Customer_Profile_Class
                  , Bill_to_CUST.RISK_CODE Customer_Risk
                  , Bill_to_CUST.Collector
                  , Bill_to_CUST.CREDIT_LIMIT
                  , Bill_to_CUST.ATTRIBUTE3 Credit_Insurance
                  , Bill_to_CUST.COUNTRY
                  , Bill_to_CUST.Payment_Terms
                  , RAS.NAME        AS PRIMARY_SALES_REP_NAME
                  , HP.PARTY_NUMBER AS CUSTOMER_NUMBER
                  , HP.PARTY_NAME   AS CUSTOMER_NAME
                  , TRX_CL.TRX_CLASS
                  , Trx_type.Trx_type_name
                  , ra.bill_to_customer_id
                FROM
                  ra_customer_trx_all ra
                  , ar_payment_schedules_all aps
                  , hz_cust_accounts hc
                  , hz_parties hp
                  , hz_cust_acct_sites_all hcasa_bill
                  , hz_cust_site_uses_all hcsua_bill
                  , hz_party_sites hps_bill
                  , Bill_to_CUST
                  , RA_SALESREPS RAS
                  , TRX_CL
                  , Trx_type
                WHERE
                  1                              = 1
                AND Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
                AND RA.CUST_TRX_TYPE_SEQ_ID      =Trx_type.CUST_TRX_TYPE_SEQ_ID
                AND Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
                AND ra.customer_trx_id           = aps.customer_trx_id
                AND ra.org_id                    = aps.org_id
                AND ra.complete_flag             = 'Y'
                AND ra.bill_to_customer_id       = hc.cust_account_id
                AND hc.status                    = 'A'
                AND hp.party_id                  = hc.party_id
                AND hcasa_bill.cust_account_id   = ra.bill_to_customer_id
                AND hcasa_bill.cust_acct_site_id = hcsua_bill.cust_acct_site_id
                AND hcsua_bill.site_use_code     = 'BILL_TO'
                AND hcsua_bill.site_use_id       = ra.bill_to_site_use_id
                AND hps_bill.party_site_id       = hcasa_bill.party_site_id
                AND hcasa_bill.status            = 'A'
                AND hcsua_bill.status            = 'A'
                AND ra.BILL_TO_CUSTOMER_ID       = Bill_to_CUST.CUST_ACCOUNT_ID(+)
                AND aps.status                                                  IN ('OP'
                                  ,'CL')
                AND aps.class                      != 'PMT'
                AND aps.gl_date                    <= :p_as_of_date
                AND aps.gl_date_closed             > :p_as_of_date
                AND RA.PRIMARY_RESOURCE_SALESREP_ID= RAS.RESOURCE_SALESREP_ID(+)
                AND (
                    Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
                  OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
                AND (
                    hc.account_number IN (:P_CUST_NUM )
                  OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                AND ra.SET_OF_BOOKS_ID = (:P_LEDGER)
                AND (
                    hc.ACCOUNT_NAME IN (:P_Party_Name )
                  OR COALESCE(:P_Party_Name, NULL) IS NULL )
                AND (
                    (
                      :P_Currency = 'Ledger Currency')
                  or (
                      :P_Currency = 'Entered Currency'
                    AND (
                        aps.invoice_currency_code IN (:P_invoice_currency_code )
                      OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
                -- AND hc.account_number= '<ACCOUNT_NUMBER>'
                
                UNION ALL
                
                Select
                  hc.ACCOUNT_NAME ACCOUNT_NAME
                  , hc.account_number ACCOUNT_NUMBER
                  , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                  , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                  , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                  , nvl(TRUNC(acr.RECEIPT_DATE),null) "Transaction Date"
                  , acr.receipt_number "Transaction Number"
                  , '' purchase_order
                  , aps.invoice_currency_code
                  , nvl(aps.exchange_rate,1) exchange_rate
                  , aps.amount_due_original
                  , aps.amount_adjusted
                  , 0 "CM Amount"
                  , 0 "CASH Amount"
                  , ( -nvl(
                  (
                    select
                      sum(ara.amount_applied)
                    from
                      ar_cash_receipts_all acr1
                      , AR_RECEIVABLE_APPLICATIONS_ALL ara
                    where
                      1                      =1
                    AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                    AND acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
                    AND ara.status IN ( 'ACC'
                                      , 'UNAPP' )
                    AND (
                        (
                          ara.REVERSAL_GL_DATE is Null)
                      OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                    AND ara.gl_date                  <= :p_as_of_date ),0) ) AMT_DUE_REMAINING
                  -- , 'CR'            AS TYPE
                  , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ) AS Customer_Address
                  , Bill_to_CUST.CITY
                  , Bill_to_CUST.STATE
                  , Bill_to_CUST.POSTAL_CODE
                  , Bill_to_CUST.CUST_CLASS    AS Customer_Profile_Class
                  , Bill_to_CUST.RISK_CODE     AS Customer_Risk
                  , Bill_to_CUST.Collector     AS Collector
                  , Bill_to_CUST.CREDIT_LIMIT  AS CREDIT_LIMIT
                  , Bill_to_CUST.ATTRIBUTE3    AS Credit_Insurance
                  , Bill_to_CUST.COUNTRY       AS COUNTRY
                  , Bill_to_CUST.Payment_Terms AS Payment_Terms
                  , null                       as PRIMARY_SALES_REP_NAME
                  , HP.PARTY_NUMBER            AS CUSTOMER_NUMBER
                  , HP.PARTY_NAME              AS CUSTOMER_NAME
                  , 'Payment' TRX_CLASS
                  , NULL Trx_type_name
                  , NULL bill_to_customer_id
                FROM
                  ar_cash_receipts_all acr
                  , ar_payment_schedules_all aps
                  , hz_cust_accounts hc
                  , hz_parties hp
                  , Bill_to_CUST
                where
                  1                     = 2
                and acr.set_of_books_id = (:P_LEDGER)
                and acr.cash_receipt_id = aps.cash_receipt_id
                AND acr.status IN ('UNAPP'
                                  ,'APP')
                AND aps.gl_date           <= :p_as_of_date
                AND aps.gl_date_closed    > :p_as_of_date
                AND acr.pay_from_customer = hc.cust_account_id(          +)
                AND acr.pay_from_customer = Bill_to_CUST.CUST_ACCOUNT_ID(+)
                AND hc.status             = 'A'
                AND (
                    hc.account_number IN (:P_CUST_NUM )
                  OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                AND (
                    hc.ACCOUNT_NAME IN (:P_Party_Name )
                  OR COALESCE(:P_Party_Name, NULL) IS NULL )
                AND (
                    (
                      :P_Currency = 'Ledger Currency')
                  or (
                      :P_Currency = 'Entered Currency'
                    AND (
                        aps.invoice_currency_code IN (:P_invoice_currency_code )
                      OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
                AND hp.party_id = hc.party_id) a1
              -- , DSO_MAIN DM
            WHERE
              1=1
            -- AND A1.bill_to_customer_id= DM.cust_account_id(+)
          )
        WHERE
          1=1
        AND (
            TRX_CLASS IN (:P_TRX_CL )
          OR COALESCE(:P_TRX_CL, NULL) IS NULL )
        GROUP by
          ACCOUNT_NAME
          , ACCOUNT_NUMBER
          , Customer_Profile_Class
          , Customer_Risk
          , Customer_Address
          , CITY
          , STATE
          , POSTAL_CODE
          , Country_code
          , Collector
          , Payment_Terms
          , Credit_Limit
          , Credit_Insurance
          , invoice_currency_code
          , PRIMARY_SALES_REP_NAME
          , CUSTOMER_NUMBER
          , CUSTOMER_NAME
		  , total_days
          -- , DSO
          , bill_to_customer_id
          -- , "Transaction Number"
        ORDER by
          ACCOUNT_NAME
        -- )
      )A
      , DSO_MAIN DM
    WHERE
      1                      =1
    AND A.bill_to_customer_id= DM.cust_account_id(+)
      -- where dso is not null
	  and total_days>360