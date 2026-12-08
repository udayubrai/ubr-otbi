-- ============================================================
-- REPORT  : Payments Adjustments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 377.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, adjustments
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
                end ) <= trunc(p_date)
              and aps.gl_date_closed> trunc(p_date)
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
			AND aps.class= 'INV'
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
			AND aps.class= 'INV'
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
    -- select * from (
    /*  select
    arbalances(hca.cust_account_id,'ARB', sysdate ) ARB_amt_aod
    -- , arbalances(hca.cust_account_id,'DUE', sysdate ) + arbalances(hca.cust_account_id,'ADJUSTMENT', sysdate) - arbalances(hca.cust_account_id,'RECAPP', sysdate ) ar_balance
    , hca.cust_account_id
    from
    hz_cust_accounts hca */
    -- where arbalances(hca.cust_account_id,'ARB', sysdate ) !=0
    -- ) where ar_balance<>ARB_amt_aod
    select
      arbalances(100000032514129,'DUE', sysdate ) due_amt
      , arbalances(100000032514129,'DUE', sysdate ) + arbalances(100000032514129,'ADJUSTMENT', sysdate) - arbalances(100000032514129,'RECAPP', sysdate ) ar_balance
      , arbalances(100000032514129,'ADJUSTMENT', sysdate) adj_amt_aod
      , arbalances(100000032514129,'RECAPP', sysdate ) app_amt_aod
      , arbalances(100000032514129,'ARB', sysdate ) ARB_amt_aod
    from
      dual
      -- hz_cust_accounts hca
      -- where
      -- hca.cust_account_id in (select hca1.cust_account_id from hz_cust_accounts hca1 where 1=1 fetch FIRST 100 rows only)