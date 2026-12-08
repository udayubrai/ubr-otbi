-- ============================================================
-- REPORT  : Bank Statements Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_BOOKS, FA_CONVENTION_TYPES, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_MC_BOOKS, FA_MC_DEPRN_SUMMARY, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, GL_CODE_COMBINATIONS, POZ_SUPPLIERS_INT
-- PARAMS  : :ASSET_NUMBER_FROM, :ASSET_NUMBER_TO, :P_ASSET_BOOK_TYPE, :P_PERIOD_NAME, :P_RETIRED_FLAG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 582.sql (last saved 2025-07-28)
-- FAMILY  : F009 (master)
-- TAGS    : bank-statements, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  *
FROM
  (
    SELECT
      *
    FROM
      (
        SELECT
          fa.attribute3                                                                     AS LEGACY_ASSET_ID
          , fa.asset_number                                                                 AS ASSET_NUMBER
          , fa.description                                                                  AS ASSET_DESCRIPTION
          , fa.asset_type                                                                   AS ASSET_TYPE
          , fa.attribute_category_code                                                      AS attribute_category_code
          , (fl.segment1 || '-' || fl.segment2 || '-' || fl.segment3 || '-' || fl.segment4) AS ASSET_location
          , fa.attribute2                                                                   AS DEPARTMENT
          , Null                                                                            AS PRODUCT_SUBCATEGORY_CODE
          , NULL                                                                            AS ASSET_KEY
          , FA.manufacturer_name                                                            AS MANUFACTURER
          , FA.model_number                                                                 AS MODEL
          , serial_number                                                                   AS SERIAL_NUM
          , tag_number                                                                      AS TAG_NUMBER
          , NULL                                                                            AS PURCHASE_DATE
          , (
            SELECT
              listagg(fai.po_number, '/') within GROUP(ORDER BY fai.asset_id)
            FROM
              (
                SELECT DISTINCT
                  fai.po_number
                  , fai.asset_id
                FROM
                  fa_asset_invoices fai
                WHERE
                  fai.asset_id = fa.asset_id) fai
            GROUP BY
              fai.asset_id) AS po_number
          , (
            SELECT
              listagg(fai.vendor_name, '/') within GROUP(ORDER BY fai.asset_id)
            FROM
              (
                SELECT DISTINCT
                  posi.vendor_name
                  , fai.asset_id
                FROM
                  fa_asset_invoices fai
                  , poz_suppliers_int posi
                WHERE
                  fai.asset_id       = fa.asset_id
                AND fai.po_vendor_id = posi.vendor_id) fai
            GROUP BY
              fai.asset_id) AS vendor_name
          , NULL            AS max_transaction_number
          , fdh.units_assigned
          , to_char(fb.date_placed_in_service, 'YYYY-MM-DD') AS date_placed_in_service
          , fct.prorate_convention_code
          , to_char(fb.prorate_date, 'YYYY-MM-DD') AS prorate_date
          , mth.life_in_months
          , mth.method_code
          , (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(
			  riod_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END) AS depreciated_months
          , (mth.life_in_months - (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END))                                    AS remain_months
          , nvl(fbm.original_cost, fb.original_cost) AS original_cost
          , (
            SELECT
              nvl(fbm.cost, fb.cost) + nvl(SUM(decode(transaction_type_code
                , 'REINSTATEMENT',   -fr.cost_retired
                  , fr.cost_retired)), 0)
            FROM
              fa_transaction_headers th
              , fa_retirements fr
            WHERE
              fa.asset_id         = th.asset_id
            AND fb.book_type_code = th.book_type_code
            AND th.transaction_type_code IN ('FULL RETIREMENT'
                                            , 'PARTIAL RETIREMENT'
                                            , 'REINSTATEMENT')
            AND th.transaction_header_id = decode(transaction_type_code
                , 'REINSTATEMENT', fr.transaction_header_id_out
                  , fr.transaction_header_id_in)
            AND trunc(th.transaction_date_entered, 'mm') > to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) AS current_cost
          , nvl(fbm.salvage_value, fb.salvage_value)                                                                            AS salvage_value
          , nvl(fbm.percent_salvage_value, fb.percent_salvage_value)                                                            AS percent_salvage_value
          , NULL                                                                                                                AS CURRENT_MONTH_DEPRECIATION
          , (
            CASE
            WHEN
              fdsm.ytd_deprn IS NOT NULL
              AND fdsm.ytd_deprn != '0'
            THEN
              fdsm.ytd_deprn
            WHEN
              fdsm.ytd_deprn IS NOT NULL
              AND fdsm.ytd_deprn = '0'
            THEN
              round(fds.ytd_deprn, 2)
            ELSE
              fds.ytd_deprn
            END) ytd_deprn
          , NULL AS ACCUMULATED_DEPRECIATION
          , nvl(fdsm.impairment_reserve, fds.impairment_reserve) impairment_reserve
          , (
          (
            SELECT
              nvl(fbm.cost, fb.cost) + nvl(SUM(decode(transaction_type_code
                , 'REINSTATEMENT',   -fr.cost_retired
                  , fr.cost_retired)), 0)
            FROM
              fa_transaction_headers th
              , fa_retirements fr
            WHERE
              fa.asset_id         = th.asset_id
            AND fb.book_type_code = th.book_type_code
            AND th.transaction_type_code IN ('FULL RETIREMENT'
                                            , 'PARTIAL RETIREMENT'
                                            , 'REINSTATEMENT')
            AND th.transaction_header_id = decode(transaction_type_code
                , 'REINSTATEMENT', fr.transaction_header_id_out
                  , fr.transaction_header_id_in)
            AND trunc(th.transaction_date_entered, 'mm') > to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) - nvl(fdsm.deprn_reserve, nvl(fdsm.deprn_reserve, fds.deprn_reserve)) - fds.impairment_reserve) net_book_value
          ,(
            SELECT
              listagg(temp.date_retired, '/') within GROUP(ORDER BY temp.date_retired)
            FROM
              (
                SELECT DISTINCT
                  (
                    CASE
                    WHEN
                      transaction_type = 'FULL RETIREMENT'
                    THEN
                      to_char(date_retired, 'YYYY-MM-DD')
                    ELSE
                      NULL
                    END) date_retired
                FROM
                  (
                    SELECT
                      th.transaction_header_id   AS transaction_number
                      , th.transaction_type_code AS transaction_type
                      , fr.date_retired
                      , (
                        SELECT
                          MAX(transaction_header_id)
                        FROM
                          (
                            SELECT
                              transaction_header_id
                            FROM
                              fa_transaction_headers
                            WHERE
                              asset_id                                = fa.asset_id
                            AND book_type_code                        = fb.book_type_code
                            AND trunc(transaction_date_entered, 'mm') <= to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')
                            AND transaction_type_code IN ('FULL RETIREMENT'
                                                         , 'REINSTATEMENT'))) AS max_transaction_number
                    FROM
                      fa_transaction_headers th
                      , fa_retirements fr
                    WHERE
                      fr.asset_id                                = th.asset_id
                    AND fr.book_type_code                        = th.book_type_code
                    AND fa.asset_id                              = th.asset_id
                    AND fb.book_type_code                        = th.book_type_code
                    AND trunc(th.transaction_date_entered, 'mm') <= to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')
                    AND th.transaction_type_code IN ('FULL RETIREMENT'
                                                    , 'REINSTATEMENT'))
                WHERE
                  transaction_number = max_transaction_number) temp) AS date_retired
          , (
            SELECT
              SUM(decode(transaction_type_code
                , 'REINSTATEMENT', -fr.cost_retired
                  , fr.cost_retired))
            FROM
              fa_transaction_headers th
              , fa_retirements fr
            WHERE
              fa.asset_id         = th.asset_id
            AND fb.book_type_code = th.book_type_code
            AND th.transaction_type_code IN ('FULL RETIREMENT'
                                            , 'PARTIAL RETIREMENT'
                                            , 'REINSTATEMENT')
            AND th.transaction_header_id = decode(transaction_type_code
                , 'REINSTATEMENT', fr.transaction_header_id_out
                  , fr.transaction_header_id_in)
            AND trunc(th.transaction_date_entered, 'mm') <= to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'))                                                                                                                                  AS cost_retired
          , NULL                                                                                                                                                                                                                                                  AS ASSET_COST_ACCOUNT
          , gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12 AS dep_expense_acct
          , (
            CASE
            WHEN
              (
                SELECT
                  nvl(fbm.cost, fb.cost) + nvl(SUM(decode(transaction_type_code
                    , 'REINSTATEMENT',   -fr.cost_retired
                      , fr.cost_retired)), 0)
                FROM
                  fa_transaction_headers th
                  , fa_retirements fr
                WHERE
                  fa.asset_id         = th.asset_id
                AND fb.book_type_code = th.book_type_code
                AND th.transaction_type_code IN ('FULL RETIREMENT'
                                                , 'PARTIAL RETIREMENT'
                                                , 'REINSTATEMENT')
                AND th.transaction_header_id = decode(transaction_type_code
                    , 'REINSTATEMENT', fr.transaction_header_id_out
                      , fr.transaction_header_id_in)
                AND trunc(th.transaction_date_entered, 'mm') > to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) != 0
            THEN
              'N'
            ELSE
              'Y'
            END) AS retired_flag
        FROM
          fa_deprn_summary fds
          , fa_books fb
          , fa_additions_vl fa
          , fa_distribution_history fdh
          , fa_locations fl
          , gl_code_combinations gcc
          , fa_methods mth
          , fa_convention_types fct
          , fa_deprn_periods fdp
          , fa_mc_deprn_summary fdsm
          , fa_mc_books fbm
          --end added
        WHERE
          1                       =1
        AND fds.book_type_code(+) = fb.book_type_code
        AND fds.asset_id(      +) = fa.asset_id
          --AND fds.deprn_source_code(+) = 'DEPRN'
        AND (
            fds.deprn_run_date =
            (
              SELECT
                MAX(fds1.deprn_run_date)
              FROM
                fa_deprn_summary fds1
              WHERE
                fds1.book_type_code = fds.book_type_code
              AND fds1.asset_id     = fds.asset_id
                --AND fds1.deprn_source_code = 'DEPRN'
              AND fds1.deprn_run_date <= nvl(fdp.period_close_date, SYSDATE))
          OR fds.deprn_run_date IS NULL)
        AND fb.asset_id        = fa.asset_id
        AND fa.asset_id        = fdh.asset_id
        AND fdh.book_type_code = fb.book_type_code
        AND fdh.location_id    = fl.location_id
        AND fb.date_ineffective IS NULL
        AND fdh.date_ineffective IS NULL
        AND fdh.code_combination_id = gcc.code_combination_id(+)
        AND fb.method_id            = mth.method_id
        AND fb.convention_type_id   = fct.convention_type_id
        AND fdh.book_type_code      = fdp.book_type_code
          --AND fa.asset_id = far.asset_id(+)
        AND (
            fdh.book_type_code = (:p_asset_book_type)
          OR (
              :p_asset_book_type) IS NULL)
        AND (
            fdp.period_name = (:p_period_name)
          OR :p_period_name IS NULL)
          --added by Twinkle@2018-04-07
        AND fdsm.book_type_code(+) = fds.book_type_code
        AND fdsm.asset_id(      +) = fds.asset_id
          --AND fdsm.deprn_source_code(+) = 'DEPRN'
        AND (
            fdsm.deprn_run_date =
            (
              SELECT
                MAX(fds2.deprn_run_date)
              FROM
                fa_mc_deprn_summary fds2
              WHERE
                fds2.book_type_code = fdsm.book_type_code
              AND fds2.asset_id     = fdsm.asset_id
                --AND fds2.deprn_source_code = 'DEPRN'
              AND fds2.deprn_run_date <= nvl(fdp.period_close_date, SYSDATE))
          OR fdsm.deprn_run_date IS NULL)
        AND fbm.asset_id(      +) = fb.asset_id
        AND fbm.book_type_code(+) = fb.book_type_code
        AND fbm.date_ineffective IS NULL
        --end added
        /*and fb.book_type_code = 'SN_HK_IFRS'
        and fdp.period_name = 'Mar-2019'
        and fa.asset_number = '100041'*/
      )
      ,
      --param
      (
        SELECT
          CASE
          WHEN
            (:asset_number_from) IS NULL
          THEN
            (
              SELECT
                MIN(asset_number)
              FROM
                fa_additions_vl)
          ELSE
            :asset_number_from
          END number_from
        FROM
          dual) asset_number_from
      , (
        SELECT
          CASE
          WHEN
            (:asset_number_to) IS NULL
          THEN
            (
              SELECT
                MAX(asset_number)
              FROM
                fa_additions_vl)
          ELSE
            :asset_number_to
          END number_to
        FROM
          dual) asset_number_to
    WHERE
      asset_number   >= (asset_number_from.number_from)
    AND asset_number <= (asset_number_to.number_to)) ab
WHERE --(ab.retired_flag = (:p_retired_flag) OR (:p_retired_flag) is null)
  (
    CASE
    WHEN
      :p_retired_flag = 'Y'
    THEN
      'Y'
    ELSE
      ab.retired_flag
    END) = :p_retired_flag
ORDER BY
  ab.attribute_category_code
  , ab.asset_number