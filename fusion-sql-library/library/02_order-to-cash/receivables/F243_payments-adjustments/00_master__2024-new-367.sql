-- ============================================================
-- REPORT  : Payments Adjustments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_RANGE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 367.sql (last saved 2025-07-28)
-- FAMILY  : F243 (master)
-- TAGS    : payments, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH

function arbalances
    /* Currency conversion rate function */
    ( p_customer_id IN number
    ,p_type         IN varchar2 default 'NONE'
    ,p_date         in date default sysdate )
    return number is cursor c_cur is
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
                                       sum(nvl(aps.amount_due_original,0)) due_amt
                                from
                                       ar_payment_schedules_all aps
                                     , ra_customer_trx_all rct
                                     , ra_batch_sources_all rbs
                                where
                                       1                       =1
                                and    aps.class               = 'INV'
                                and    aps.customer_trx_id     = rct.customer_trx_id
                                and    rct.BATCH_SOURCE_SEQ_ID = rbs.BATCH_SOURCE_SEQ_ID(+)
                                and    (
                                           case
                                               rbs.name
                                           when
                                               'MD Conversion Century Transaction'
                                           then
                                               APS.trx_date
                                           else
                                               APS.gl_date
                                           end )         <= p_date
                                and    aps.gl_date_closed> p_date
                                and    aps.customer_id   = p_customer_id ) t_aps
                       , (
                                SELECT
                                       sum(nvl(aaa.AMOUNT ,0)) adj_amt
                                FROM
                                       ar_adjustments_all aaa
                                     , ar_payment_schedules_all aps
                                WHERE
                                       1                       =1
                                and    aps.customer_id         = p_customer_id
                                and    aaa.payment_schedule_id = aps.payment_schedule_id
                                AND    aaa.gl_date             <= p_date
                                AND    aaa.postable            = 'Y'
                                and    'ADJUSTMENT'            = upper(p_type)) t_aaa
                       , (
                                SELECT
                                       SUM (NVL (ara.amount_applied, 0)) app_amt
                                FROM
                                       ar_receivable_applications_all ara
                                     , ar_payment_schedules_all aps
                                WHERE
                                       1                               =1
                                and    aps.customer_id                 = p_customer_id
                                and    ara.applied_payment_schedule_id = aps.payment_schedule_id
                                AND    ara.gl_date                     <= p_date
                                AND    'RECAPP'                        = upper(p_type)) t_ara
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
		
		
        -- Daterange as
        -- (
               -- SELECT
                      -- (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
               -- FROM
                      -- DUAL CONNECT BY LEVEL < 400) --
         periodrange AS
        (
               SELECT
                      /*+ materialize */
                      PERIOD_NAME PREVIOUS_PERIOD_NAME
                    , START_DATE PREVIOUS_START_DATE
                    -- , END_DATE Range_start_date
                    , creation_date Range_start_date
                    , :P_AS_OF_DATE Range_END_date
               FROM
                      GL_PERIODS
               WHERE
                      UPPER(PERIOD_SET_NAME)='MD FISCAL'
               AND    START_DATE            <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range))
               AND    END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range)) )         --
        --
        --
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
             -- , arbalances(hca.cust_account_id,'DUE', pr.range_end_date ) + arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) - arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) ar_balance_end
             -- , arbalances(hca.cust_account_id,'ADJUSTMENT', pr.range_end_date) adj_amt_aod_end
             -- , arbalances(hca.cust_account_id,'RECAPP', pr.range_end_date ) app_amt_aod_end
        from
              hz_cust_accounts hca
             , hz_parties hp
             , periodrange pr
        where
               1               =1
        and    hca.party_id    = hp.party_id
   --     and    cust_account_id = :p_customer