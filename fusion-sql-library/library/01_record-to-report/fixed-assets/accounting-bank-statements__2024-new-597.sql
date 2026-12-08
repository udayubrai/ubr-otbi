-- ============================================================
-- REPORT  : Accounting Bank Statements (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_ASSET_HISTORY, FA_BOOKS, FA_CATEGORY_BOOKS, FA_CONVENTION_TYPES, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, FND_VS_TYPED_VALUES_VL, GL_CODE, GL_CODE_COMBINATIONS, PO_DETAILS, PO_HEADERS_ALL, PO_NUMBER, POZ_SUPPLIERS_V
-- PARAMS  : :ASSET_NUMBER_FROM, :ASSET_NUMBER_TO, :P_ASSET_BOOK_TYPE, :P_CATEGORY, :P_COMPANY, :P_FROM_DATE_PS, :P_PERIOD_NAME, :P_RETIRED_FLAG, :P_TO_DATE_PS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 597.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_DETAILS AS
  (
    SELECT
      LISTAGG(FAP.CREATION_DATE, '/') WITHIN GROUP(ORDER BY FAP.ASSET_ID) CREATION_DATE
      , LISTAGG(FAP.PO_NUMBER, '/') WITHIN GROUP(ORDER BY FAP.ASSET_ID) PO_NUMBER
      , listagg(FAP.vendor_name, '/') within GROUP(ORDER BY FAP.asset_id) vendor_name
      , listagg(FAP.INVOICE_NUMBER, '/') within GROUP(ORDER BY FAP.asset_id) max_transaction_number
      , FAP.ASSET_ID
    FROM
      (
        SELECT DISTINCT
          FAI.PO_NUMBER
          , FAI.ASSET_ID
          , PHA.CREATION_DATE
          , POV.vendor_name
          , fai.INVOICE_NUMBER
        FROM
          FA_ASSET_INVOICES FAI
          ,PO_HEADERS_ALL PHA
          , poz_suppliers_V POV
        WHERE
          1=1
          -- FAI.ASSET_ID  = FA.ASSET_ID
        AND PHA.SEGMENT1     =FAI.PO_NUMBER
        AND fai.po_vendor_id = POV.vendor_id )FAP
    where
      1=1
    GROUP BY
      FAP.asset_id)
  , GL_Code AS
  (
    SELECT
      /*+ qb_name(AccountBIVO) */
      GCC.CODE_COMBINATION_ID    AS s_g_0
        , GCC.CHART_OF_ACCOUNTS_ID AS s_g_1
        , (decode(GCC.CHART_OF_ACCOUNTS_ID
        ,2001,GCC.SEGMENT1
          ,null)) AS GL_BALANCING_
        , (decode(GCC.CHART_OF_ACCOUNTS_ID
        ,2001,'Company SN_JP_Ledger'
          ,null))                                                                                                                                                                                                                                             AS GL_BALANCING_c
      , GCC.segment2 || '.' || GCC.segment3 || '.' || GCC.segment4 || '.' || GCC.segment5 || '.' || GCC.segment6 || '.' || GCC.segment7 || '.' || GCC.segment8 || '.' || GCC.segment9 || '.' || GCC.segment10 || '.' || GCC.segment11 || '.' || GCC.segment12 AS dep_expense_acct
      , GCC.SEGMENT1
      ,GCC.SEGMENT10
      ,GCC.SEGMENT11
      ,GCC.SEGMENT12
      ,GCC.SEGMENT2
      ,GCC.SEGMENT3
      ,GCC.SEGMENT4
      ,GCC.SEGMENT5
      ,GCC.SEGMENT6
      ,GCC.SEGMENT7
      ,GCC.SEGMENT8
      ,GCC.SEGMENT9
    FROM
      GL_CODE_COMBINATIONS GCC)
  , Company AS
  (
    SELECT
      ValueSetTypedValuePEO.DESCRIPTION
      , ValueSetTypedValuePEO.VALUE
      , ValueSetTypedValuePEO.VALUE_SET_CODE
    FROM
      FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
    WHERE
      ValueSetTypedValuePEO.VALUE_SET_CODE in ('Company SN_JP_Ledger') )
SELECT
  *
FROM
  (
    SELECT
      *
    FROM
      (
        SELECT
          fa.attribute3                 AS LEGACY_ASSET_ID
          , fa.asset_number             AS ASSET_NUMBER
          , fa.description              AS ASSET_DESCRIPTION
          , fa.asset_type               AS ASSET_TYPE
          , fa.attribute_category_code  AS attribute_category_code
          , fa.attribute2               AS DEPARTMENT
          , gcc_KEY.segment4            AS PRODUCT_SUBCATEGORY_CODE
          , FA.manufacturer_name        AS MANUFACTURER
          , FA.model_number             AS MODEL
          , FA.serial_number            AS SERIAL_NUM
          , FA.tag_number               AS TAG_NUMBER
          , fdh.units_assigned          AS units_assigned
          , fb.date_placed_in_service   AS date_placed_in_service
          , fct.prorate_convention_code AS prorate_convention_code
          , fb.prorate_date             AS prorate_date
          , mth.life_in_months          AS life_in_months
          , mth.method_code             AS method_code
          , fb.salvage_value            AS salvage_value
          , fb.percent_salvage_value    AS percent_salvage_value
          , fb.original_cost            AS original_cost
          , fds.ytd_deprn               AS ytd_deprn
          , NULL                        AS ACCUMULATED_DEPRECIATION
          , fds.impairment_reserve      AS impairment_reserve
          , PD.CREATION_DATE            AS CREATION_DATE
          , PD.PO_NUMBER                AS PO_NUMBER
          , PD.vendor_name              AS vendor_name
          , PD.max_transaction_number   AS max_transaction_number
          , GC.dep_expense_acct         AS dep_expense_acct
          , CN.DESCRIPTION              AS company
          , CN.Value                    AS company_code
          , (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END) AS depreciated_months
          , (mth.life_in_months - (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END)) AS remain_months
          , (
            SELECT
              fb.cost              + nvl(SUM(decode(transaction_type_code
                , 'REINSTATEMENT', -fr.cost_retired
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
          , NULL                                                                                                                AS CURRENT_MONTH_DEPRECIATION
          , (
          (
            SELECT
              fb.cost              + nvl(SUM(decode(transaction_type_code
                , 'REINSTATEMENT', -fr.cost_retired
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
            AND trunc(th.transaction_date_entered, 'mm') > to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) - fds.deprn_reserve - fds.impairment_reserve) net_book_value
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
            AND trunc(th.transaction_date_entered, 'mm') <= to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) AS cost_retired
          , (
            SELECT
              CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5 || '.' || CC.segment6 || '.' || CC.segment7 || '.' || CC.segment8 || '.' || CC.segment9 || '.' || CC.segment10 || '.' || CC.segment11 || '.' || CC.segment12
            FROM
              fa_asset_history fah
              , fa_category_books fcb
              , gl_code_combinations CC
            WHERE
              1              =1
            AND fah.asset_id = FA.asset_id
              -- AND fah.book_type_code = :p_book
            AND fah.date_ineffective IS NULL
            AND fcb.category_id = fah.category_id
              -- AND fcb.book_type_code = :p_book
            AND fcb.asset_cost_account_ccid = cc.code_combination_id
            AND ROWNUM                      =1 ) AS ASSET_COST_ACCOUNT
          /*  , gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12 AS dep_expense_acct */
          , (
            CASE
            WHEN
              (
                SELECT
                  fb.cost              + nvl(SUM(decode(transaction_type_code
                    , 'REINSTATEMENT', -fr.cost_retired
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
            END)                                                                                                                                                                                                                                                                                                                     AS retired_flag
          , gcc_KEY.segment1||'.'||gcc_KEY.segment2 || '.' || gcc_KEY.segment3 || '.' || gcc_KEY.segment4 || '.' || gcc_KEY.segment5 || '.' || gcc_KEY.segment6 || '.' || gcc_KEY.segment7 || '.' || gcc_KEY.segment8 || '.' || gcc_KEY.segment9 || '.' || gcc_KEY.segment10 || '.' || gcc_KEY.segment11 || '.' || gcc_KEY.segment12 AS ASSET_KEY
          , (fl.segment1 || '-' || fl.segment2 || '-' || fl.segment3 || '-' || fl.segment4)                                                                                                                                                                                                                                          AS ASSET_location
        FROM
          fa_deprn_summary fds
          , fa_books fb
          , fa_additions_vl fa
          , fa_distribution_history fdh
          , fa_locations fl
          -- , gl_code_combinations gcc
          , gl_code_combinations gcc_KEY
          , fa_methods mth
          , fa_convention_types fct
          , fa_deprn_periods fdp
          , PO_DETAILS PD
          , GL_Code GC
          , Company CN
        WHERE
          1                              =1
        AND FA.ASSET_ID                  = PD.ASSET_ID(+)
        AND fds.book_type_code(       +) = fb.book_type_code
        AND fds.asset_id(             +) = fa.asset_id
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
        AND fdh.code_combination_id = gc.s_g_0(          +)
        AND GC.GL_BALANCING_        = CN.VALUE(          +)
        AND GC.GL_BALANCING_c       = CN.VALUE_SET_CODE( +)
          -- AND FaTransactionExtract.LEDGER_ID    = LedgerPEO.LEDGER_ID(+
        AND FA.ASSET_KEY_CCID     = gcc_KEY.code_combination_id(+)
        AND fb.method_id          = mth.method_id
        AND fb.convention_type_id = fct.convention_type_id
        AND fdh.book_type_code    = fdp.book_type_code
          --AND fa.asset_id = far.asset_id(+)
        AND (
            (
              fdh.book_type_code ) IN (:p_asset_book_type)
          OR COALESCE (:p_asset_book_type,NULL) IS NULL )
        AND (
            (
              CN.DESCRIPTION ) IN (:p_Company)
          OR COALESCE (:p_Company,NULL) IS NULL )
        AND (
            (
              fdp.period_name ) IN (:p_period_name)
          OR COALESCE (:p_period_name,NULL) IS NULL )
        AND (
            (
              fa.attribute_category_code ) IN (:p_Category)
          OR COALESCE (:p_Category,NULL) IS NULL )
        AND trunc(fb.date_placed_in_service) between nvl(:p_from_date_ps,trunc(fb.date_placed_in_service))
        and nvl(:p_to_date_ps,trunc(fb.date_placed_in_service))   -----------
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