-- ============================================================
-- REPORT  : Flexfields (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_BOOKS, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DISTRIBUTION_HISTORY, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS
-- PARAMS  : :P_BOOK_TYPE, :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 604.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  asset_number
  ,"Category"
  ,"Cost of Removal"
  ,"Assets Disposal"
  ,acquisition_date
  , current_remaining_life
  ,"VAT"
  , current_ytd
  ,accumulated_deprn
  , description
  ,"acquisition value"
  ,"Total Sales Value Exc.VAT"
  , net_book_value
  , "gain_loss"
  ,current_cost
  ,"Depreciable Basis Amount"
  ,nbv
  ,DATE_RETIRED
  ,STATUS
  ,Book_All
FROM
  (
    SELECT distinct
      fab.asset_number
        ,fab.ATTRIBUTE_CATEGORY_CODE "Category"
        , fb.LTD_COST_OF_REMOVAL "Cost of Removal"
        , fr.cost_retired "Assets Disposal"
        , to_char(fb.date_placed_in_service, 'DD-MON-YYYY') AS acquisition_date
        , decode(fb.period_counter_fully_retired
        , NULL , greatest(nvl(fm.life_in_months, 0) - trunc(months_between(sysdate, fb.date_placed_in_service)) , 0)
          , 0) current_remaining_life
      , (fr.proceeds_of_sale) - (fr.proceeds_of_sale-(15/100*fr.proceeds_of_sale))"VAT"
      , fdd.ytd_deprn current_ytd
      , fdd.deprn_reserve accumulated_deprn
      , fab.description
      , fb.cost "acquisition value"
      , ( nvl(fb.cost, 0) - nvl(fdd.deprn_reserve, 0) ) net_book_value
      , fb.cost AS current_cost
      , fr.proceeds_of_sale "Total Sales Value Exc.VAT"
      ,NVL(
        case
        when
          (fr.NBV_RETIRED) >0
        then
          ' '||(fr.NBV_RETIRED) ||' '
        when
          (fr.NBV_RETIRED)<0
        then
          '('||substr((fr.NBV_RETIRED),2,Length(fr.NBV_RETIRED))||')'
        end,0) nbv
      ,NVL(
        case
        when
          ((fr.proceeds_of_sale)-(fr.NBV_RETIRED)) >0
        then
          ' '||((fr.proceeds_of_sale)-(fr.NBV_RETIRED)) ||' '
        when
          ((fr.proceeds_of_sale)-(fr.NBV_RETIRED)) <0
        then
          '('||substr(((fr.proceeds_of_sale)-(fr.NBV_RETIRED)),2,Length(fr.NBV_RETIRED))||')'
        end,0) "gain_loss"
      , to_char(fr.DATE_RETIRED, 'MON-YY','NLS_DATE_LANGUAGE =ENGLISH') DATE_RETIRED
      , fb.ADJUSTED_COST "Depreciable Basis Amount"
      ,fr.STATUS STATUS
      ,nvl(:p_book_type,'All') Book_All
    FROM
      fa_additions_vl fab
      ,fa_books fb
      , fa_transaction_headers fth
      , fa_distribution_history fdh
      , fa_methods fm
      , fa_deprn_detail fdd
      , fa_retirements fr
      ,fa_deprn_periods fdp
    WHERE
      1 = 1
      -- and fb.asset_id = 2987
    AND fth.book_type_code = fb.book_type_code
    AND fth.asset_id       = fdh.asset_id
    AND fb.asset_id        = fdh.asset_id
    AND fdh.asset_id       = fab.asset_id
    AND fab.asset_id       = fb.asset_id
    AND fb.method_id       = fm.method_id
    AND fth.asset_id       = fab.asset_id
      -- AND fth.transaction_type_code ='REINSTATEMENT'
    AND fb.book_type_code  = fr.book_type_code (+)
    AND fdp.period_counter = fdd.period_counter
    AND fdp.book_type_code = fdd.book_type_code
    AND fab.asset_id       = fr.asset_id(+)
    and fr.status          <>'DELETED'
    AND fb.date_ineffective IS NULL
    AND fdh.date_ineffective IS NULL
    AND fab.asset_id        = fdd.asset_id
    AND fdd.distribution_id = fdh.distribution_id
    AND fdd.period_counter  =
      (
        SELECT
          MAX(period_counter)
        FROM
          fa_deprn_detail fddi
        WHERE
          asset_id              = fdd.asset_id
        AND fdd.distribution_id = fdd.distribution_id
        AND fdd.distribution_id = fdh.distribution_id)
    AND (
        fb.book_type_code IN ( :p_book_type )
      OR coalesce(:p_book_type, NULL) IS NULL )
    and fdd.period_counter between NVL(:P_FROM_DATE,fdd.period_counter)
    and NVL(:P_TO_DATE,fdd.period_counter)
    -- AND
    -- (
    -- (
    -- TRUNC(fr.DATE_RETIRED)
    -- )
    -- BETWEEN NVL(:P_FROM_DATE, TRUNC(fr.DATE_RETIRED)) AND NVL(:P_TO_DATE, TRUNC(fr.DATE_RETIRED))
    -- )
  ) a
WHERE
  1=1
ORDER BY
  to_number(ASSET_NUMBER)