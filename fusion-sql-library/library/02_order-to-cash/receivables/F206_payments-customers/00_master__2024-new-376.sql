-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_RANGE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 376.sql (last saved 2025-07-28)
-- FAMILY  : F206 (master)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
                end )             <= trunc(p_date)
            and aps.gl_date_closed> trunc(p_date)
            and aps.customer_id   = p_customer_id ) t_aps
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
      AND RTT.TYPE                                                     = 'INV'
      AND RCT.CUST_TRX_TYPE_SEQ_ID                                      = RTT.CUST_TRX_TYPE_SEQ_ID
      and rct.trx_date between pr.range_start_date and pr.range_end_date
	  -- and rct.trx_number='24519606' 
      GROUP BY
        rct.bill_to_customer_id
    )     --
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
        , Cash_Diff_amount
        , AR_BALANCE
        , AR_BALANCE_END
        , AMOUNT_Diff_amount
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
              round(AMOUNT_Diff_amount/Cash_Diff_amount,2)
            end DSO
            , cust_account_id
            , Cash_Diff_amount
            , AR_BALANCE
            , AR_BALANCE_END
            , AMOUNT_Diff_amount
            -- , rng_days
          from
            AR_BAL
          where
            1 =1
          -- AND AR_BALANCE <> AR_BALANCE_END
        )
      where
        1=1
      -- DSO <> 0
    )
    select
      DSO* (Decode(:P_Range
        , 11, 365
          , 92)) DSO
      , cust_account_id
      , Cash_Diff_amount
      , AR_BALANCE
      , AR_BALANCE_END
      , AMOUNT_Diff_amount
    from
      DSO_MAIN
    where
      -- AR_BALANCE !=0
      -- and DSO!=0
      -- Cash_Diff_amount=0
      cust_account_id=100000032514129