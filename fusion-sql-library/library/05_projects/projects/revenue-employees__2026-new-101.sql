-- ============================================================
-- REPORT  : Revenue Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PER_PERSON_NAMES_F_V, PJB_REV_DISTRIBUTIONS, PJC_EXP_ITEMS_ALL, PJF_PROJECTS_ALL_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 101.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  rev_Amount.*
  , (rev_amount_ind+rev_amount_cont+rev_amount_us) rev_total_amount
  , (cost_amount_ind+cost_amount_cont+cost_amount_us) cost_total_amount
  , (rev_amount_ind - cost_amount_ind) Margin_ind
  , (rev_amount_cont - cost_amount_cont) Margin_Cont
  , (rev_amount_us- cost_amount_us) margin_us
  , ((rev_amount_ind+rev_amount_cont+rev_amount_us)-(cost_amount_ind+cost_amount_cont+cost_amount_us))total_Margin
  ,
  CASE
  WHEN
    rev_amount_ind != 0
  THEN
    TO_CHAR(ROUND(((rev_amount_ind - cost_amount_ind) / NULLIF(rev_amount_ind, 0)) * 100)) || '%'
  ELSE
    'NA'
  END AS Margin_ind_per
  ,
  CASE
  WHEN
    rev_amount_cont != 0
  THEN
    TO_CHAR(ROUND(((rev_amount_cont - cost_amount_cont) / NULLIF(rev_amount_cont, 0)) * 100)) || '%'
  ELSE
    'NA'
  END AS Margin_cont_per
  ,
  CASE
  WHEN
    rev_amount_us != 0
  THEN
    TO_CHAR(ROUND(((rev_amount_us - cost_amount_us) / NULLIF(rev_amount_us, 0)) * 100)) || '%'
  ELSE
    'NA'
  END AS Margin_us_per
  ,
  CASE
  WHEN
    (rev_amount_ind + rev_amount_cont + rev_amount_us) != 0
  THEN
    TO_CHAR(ROUND((((rev_amount_ind + rev_amount_cont + rev_amount_us) - (cost_amount_ind + cost_amount_cont + cost_amount_us)) / NULLIF((rev_amount_ind + rev_amount_cont + rev_amount_us), 0)) * 100)) || '%'
  ELSE
    'NA'
  END AS Margin_total_per
from (
    select
      project_name rev_project_name
      , nvl(sum(amount_ind),0)rev_amount_ind
      , nvl(sum(amount_cont),0)rev_amount_cont
      , nvl(sum(amount_us),0)rev_amount_us
      , replace(substr(formatted_date, 1, 8), '-', '') rev_period_name
      , nvl(sum(cost_amount_ind),0)cost_amount_ind
      , nvl(sum(cost_amount_cont),0)cost_amount_cont
      , nvl(sum(cost_amount_us),0)cost_amount_us
      , project_id
      , ROW_NUMBER() OVER
                          (
                            PARTITION BY formatted_date
                            ORDER BY formatted_date
                          )
      AS serial_number
    from (
        select
          (
            CASE
            WHEN
              PERSON_TYPE = 'EMP'
              AND legislation_code = 'IN'
            THEN
              nvl(SUM(prb.revenue_curr_amt),0)
            ELSE
              NULL
            END ) amount_ind
          , (
            CASE
            WHEN
              PERSON_TYPE = 'CWK'
              AND legislation_code = 'US'
            THEN
              nvl( SUM(prb.revenue_curr_amt),0)
            ELSE
              NULL
            END ) amount_cont
          , (
            CASE
            WHEN
              PERSON_TYPE = 'EMP'
              AND legislation_code = 'US'
            THEN
              nvl(SUM(prb.revenue_curr_amt),0)
            ELSE
              NULL
            END ) amount_us
          , prj.name project_name
          ,
          --prb.PA_PERIOD_NAME,
          prj.project_id
          , (
            CASE
            WHEN
              PERSON_TYPE = 'EMP'
              AND legislation_code = 'IN'
            THEN
              nvl(SUM(peia.PROJECT_RAW_COST),0)
            ELSE
              NULL
            END ) cost_amount_ind
          , (
            CASE
            WHEN
              PERSON_TYPE = 'CWK'
              AND legislation_code = 'US'
            THEN
              nvl( SUM(peia.PROJECT_RAW_COST),0)
            ELSE
              NULL
            END ) cost_amount_cont
          , (
            CASE
            WHEN
              PERSON_TYPE = 'EMP'
              AND legislation_code = 'US'
            THEN
              nvl(SUM(peia.PROJECT_RAW_COST),0)
            ELSE
              NULL
            END ) cost_amount_us
          , to_date(to_char(peia.PROJECT_RATE_DATE, 'YYMM'), 'YYMM') formatted_date
        from pjf_projects_all_tl prj
          , pjb_rev_distributions prb
          , PJC_EXP_ITEMS_ALL peia
          , PER_PERSON_NAMES_F_V peo
        where 1=1
          /*and prb.transaction_id=11000 */
        and prj.project_id=prb.linked_project_id (+)
        and peia.expenditure_item_id = prb.transaction_id (+)
        AND peo.person_id(+) = peia.incurred_by_person_id
        AND prj.project_id = peia.project_id(+)
        group BY prj.project_id
          , prj.name
          , to_date(to_char(peia.PROJECT_RATE_DATE, 'YYMM'), 'YYMM')
          , PERSON_TYPE
          , legislation_code )
    group by project_name
      , formatted_date
      , project_id )rev_Amount
order by serial_number