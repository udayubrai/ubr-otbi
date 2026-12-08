-- ============================================================
-- REPORT  : Payments Adjustments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_RANGE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 374.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, adjustments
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
        FROM
          (
            select
              /*+ materialize */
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
                else
                  APS.gl_date
                end )             <= p_date
            and aps.gl_date_closed> p_date
            and aps.customer_id   = p_customer_id ) t_aps
          , (
            SELECT
              /*+ materialize */
              sum(nvl(aaa.AMOUNT ,0)) adj_amt
            FROM
              ar_adjustments_all aaa
              , ar_payment_schedules_all aps
            WHERE
              1                         =1
            and aps.customer_id         = p_customer_id
            and aaa.payment_schedule_id = aps.payment_schedule_id
            AND aaa.gl_date             <= p_date
            AND aaa.postable            = 'Y'
            and 'ADJUSTMENT'            = upper(p_type)) t_aaa
          , (
            SELECT
              /*+ materialize */
              SUM (NVL (ara.amount_applied, 0)) app_amt
            FROM
              ar_receivable_applications_all ara
              , ar_payment_schedules_all aps
            WHERE
              1                                 =1
            and aps.customer_id                 = p_customer_id
            and ara.applied_payment_schedule_id = aps.payment_schedule_id
            AND ara.gl_date                     <= p_date
            AND 'RECAPP'                        = upper(p_type)) t_ara
        where
          1=1 );
    v_adj_amt number;
    v_app_amt number;
    v_due_amt number;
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
          , v_due_amt;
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
        , creation_date Range_start_date
        , :P_AS_OF_DATE Range_END_date
      FROM
        GL_PERIODS
      WHERE
        UPPER(PERIOD_SET_NAME)='MD FISCAL'
      AND START_DATE          <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range))
      AND END_DATE            >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range)) )--
    ,Party_rollup as
    (
      select
       
        hp.party_name
        , hca.cust_account_id
        , hca.account_name
        , pr.range_start_date range_start_date
        , arbalances(hca.cust_account_id,'DUE', pr.range_start_date ) due_amt
        , arbalances(hca.cust_account_id,'DUE', pr.range_start_date ) + arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_start_date) - arbalances(hca.cust_account_id,'RECAPP', pr.range_start_date ) ar_balance
        , arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_start_date) adj_amt_aod
        , arbalances(hca.cust_account_id,'RECAPP', pr.range_start_date ) app_amt_aod
        -- , pr.range_end_date range_end_date
        , arbalances(hca.cust_account_id,'DUE', trunc(sysdate) ) due_amt_end
        , arbalances(hca.cust_account_id,'DUE', pr.range_end_date ) + arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) - arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) ar_balance_end
        , arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) adj_amt_aod_end
        , arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) app_amt_aod_end
      from
        hz_cust_accounts hca
        , hz_parties hp
        , periodrange pr
      where
        1              =1
      and hca.party_id = hp.party_id )--
    --
    , CREDIT_SALES AS
    (
    select
    rct.bill_to_customer_id
    ,SUM(NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)) Cash_Diff_amount
    FROM
    RA_CUSTOMER_TRX_ALL RCT
    , RA_CUSTOMER_TRX_LINES_ALL RCTLA
    , RA_CUSTOMER_TRX_LINES_ALL TAX
    , RA_TERMS_TL RT
    where
    1                    =1
    and rct.customer_trx_id= rctla.customer_trx_id
    and rct.term_id        =rt.term_id
    AND RCT.complete_flag  = 'Y'
    AND UPPER(RT.NAME) NOT IN('IMMEDIATE'
    ,'PREPAYMENT')
    and rctla.line_type                                              ='LINE'
    and rctla.customer_trx_line_id                                   = Tax.link_to_cust_trx_line_id(+)
    and tax.line_type(                                            +) ='TAX'
    GROUP BY
    rct.bill_to_customer_id
    -- having
    -- SUM(NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0))>0
	) 
    --
    , AR_BAL AS
    (
      SELECT
      
        ((PR.AR_BALANCE+PR.AR_BALANCE_END)/2) AMOUNT_DIFF_AMOUNT
        -- 2 AMOUNT_DIFF_AMOUNT
        , Cash_Diff_amount
         , PR.AR_BALANCE
        , PR.AR_BALANCE_END
        , PR.cust_account_id
      FROM
        CREDIT_SALES CS
        ,Party_rollup PR
      WHERE
        1 = 1
      AND PR.cust_account_id = CS.bill_to_customer_id
	  -- and Cash_Diff_amount!=0
    ) --
    , DSO_MAIN AS
    (
      SELECT
        DSO
        , cust_account_id
      FROM
        (
          select
           /* ROUND(decode(AMOUNT_Diff_amount
                  ,0,1, AMOUNT_Diff_amount)/decode(Cash_Diff_amount
              ,0,1, Cash_Diff_amount),2)  */
			  -- (Case when AMOUNT_Diff_amount=0 then 1 
			  -- else AMOUNT_Diff_amount end)/ (case when Cash_Diff_amount=0 then 1 else Cash_Diff_amount end)
			  AMOUNT_Diff_amount/Cash_Diff_amount  DSO
            , cust_account_id
          from
            AR_BAL
          where
            1            =1
          -- AND AR_BALANCE <> AR_BALANCE_END 
		  )
      where 1=1
        -- DSO <> 0 
		
		)
    select
      *

    from
      DSO_MAIN