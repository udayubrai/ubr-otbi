-- ============================================================
-- REPORT  : Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADDITIONS_TL, FA_ASSET_HISTORY, FA_BOOK_CONTROLS, FA_BOOKS, FA_CALENDAR_PERIODS, FA_CATEGORIES_B, FA_CATEGORY_BOOKS, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_METHODS, FA_TRANSACTION_HEADERS, GL_ACCOUNT, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_BOOK, :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 645.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--****************************--
-- Author: Uday
-- Modification Date:
-- CR,SR :
-- Requester:
-- Approver:
--****************************--
select
  -- ,gl_account
  ledger_name
, segment1           Entity
, cost_account       Account
, segment3           cost_center
, segment5           intercompany
, sum(original_cost) Functional_Amount
, Functional_currency
  -- ,cost_center
from
  (
    SELECT
      tab1.asset_id
    , tab1.asset_number
    , tab1.description
    , tab1.asset_class
    , tab1.minor_category
    , tab1.location
    , tab1.cost_center
    , tab1.product
    , tab1.gl_account
    , tab1.ad_account
    , tab1.cost_account
    , tab1.asset_type
    , tab1.tag_number
    , tab1.serial_number
    , tab1.manufacturer_name
    , tab1.model_number
    , tab1.owned_leased
    , tab1.in_use_flag
    , tab1.inventorial
    , tab1.new_used
    , tab1.CURRENT_UNITS
    , tab1.dpis
    , tab1.transaction_type_code
    , tab1.life_in_months
    , tab1.life_in_yymm
    , tab1.deprn_method_code
    , Tab1.Functional_currency
    , tab1.ledger_name
    , tab1.segment3
    , tab1.segment1
    , Tab1.segment5
    , TAB1.deprn_start_date
    , tab1.period_retired
    , ( nvl(tab1.cost, 0)             * nvl(tab1.exchange_rate, 0) ) cost
    , ( nvl(tab1.original_cost, 0)    * nvl(tab1.exchange_rate,0) )  original_cost
    , ( nvl(tab1.adjusted_cost,0)     * nvl(tab1.exchange_rate, 0) ) adjusted_cost
    , ( nvl(tab1.recoverable_cost, 0) * nvl(tab1.exchange_rate, 0) ) recoverable_cost
    , tab1.fth_period_name
    , tab1.exchange_rate
    , ( nvl(tab1.deprn_reserve, 0) * nvl(tab1.exchange_rate, 0) ) deprn_reserve
    ,
      /* (CASE WHEN TAB1.TRANSACTION_TYPE_CODE = 'Full Retirement' THEN 0 else
      (nvl(TAB1.YTD_DEPRN,0)*nvl(TAB1.EXCHANGE_RATE,0)) end) YTD_DEPRN, */
      nvl(tab1.ytd_deprn,0) * nvl(tab1.exchange_rate, 0) ytd_deprn
    ,
      /* nvl(TAB1.YTD_DEPRN,0)*nvl(TAB1.EXCHANGE_RATE,0)
      -nvl(TAB1.DEPRN_RESERVE_RET,0) *nvl(TAB1.EXCHANGE_RATE,0) YTD_DEPRN, */
      --nvl(TAB1.DEPRN_RESERVE_RET,0) *nvl(TAB1.EXCHANGE_RATE,0) YTD_DISPOSAL,
       tab1.impairment_reserve
    , ( nvl((tab1.cost - tab1.deprn_reserve), 0) * nvl(tab1.exchange_rate, 0) ) net_book_value
    FROM
      (
        SELECT
          fab.asset_id
        , fab.asset_number
        , fat.description
        , fab.manufacturer_name
        , fab.tag_number
        , fab.serial_number
        , fab.model_number
        , fab.current_units
        , fab.parent_asset_id
        , fab.asset_key_ccid
        , initcap(fab.new_used)     new_used
        , initcap(fab.asset_type)   asset_type
        , initcap(fab.in_use_flag)  in_use_flag
        , initcap(fab.owned_leased) owned_leased
        , initcap(fab.inventorial)  inventorial
        , fab.property_type_code
        , fab.property_1245_1250_code
        , books.cost
        , books.original_cost
        , books.recoverable_cost
        , books.adjusted_cost
        , initcap(fth.transaction_type_code) transaction_type_code
        , books.date_ineffective
        , fth.transaction_date_entered
        , books.date_placed_in_service dpis
        , books.deprn_start_date
        , (
            SELECT
              fcb1.segment1
            FROM
              fa_categories_b fcb1
            WHERE
              fcb1.category_id = fab.asset_category_id
          )
          asset_class
        , (
            SELECT
              fcb1.segment2
            FROM
              fa_categories_b fcb1
            WHERE
              fcb1.category_id = fab.asset_category_id
          )
          minor_category
        , (
            SELECT
              meth.method_code
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          deprn_method_code
        , (
            SELECT
              meth.life_in_months
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          life_in_months
        , (
            SELECT
              TO_CHAR(trunc(meth.life_in_months / 12) +(mod(meth.life_in_months, 12) / 100), '9000D00')
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          life_in_yymm
        , (
            SELECT
              period_name
            FROM
              fa_calendar_periods
            WHERE
              1 = 1
              AND fth.transaction_date_entered BETWEEN start_date AND end_date
          )
          fth_period_name
        ,
          /* Get Location */
          (
            SELECT
              LISTAGG(flk.segment4, CHR(10)) WITHIN GROUP( ORDER BY flk.segment4 )
            FROM
              fa_distribution_history fdh
            , fa_locations            flk
            WHERE
              1                              = 1
              AND fdh.book_type_code         = fth.book_type_code
              AND fdh.asset_id               = fab.asset_id
              AND fdh.date_ineffective IS NULL
              AND flk.location_id            = fdh.location_id
          )
          location
        ,
          /* Get Cost Center */
          (
            SELECT
              LISTAGG(gcc1.segment3, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment3 )
            FROM
              gl_code_combinations    gcc1
            , fa_distribution_history fdh1
            WHERE
              1                               = 1
              AND gcc1.code_combination_id    = fdh1.code_combination_id
              AND fdh1.book_type_code         = fth.book_type_code
              AND fdh1.asset_id               = fab.asset_id
              AND fdh1.date_ineffective IS NULL
          )
          cost_center
        ,
          /* Get Product */
            (
              CASE
                WHEN fab.asset_type = 'CIP'
                  THEN NULL
                  ELSE
                       (
                         SELECT
                           LISTAGG(gcc1.segment4, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment4 )
                         FROM
                           gl_code_combinations    gcc1
                         , fa_distribution_history fdh1
                         WHERE
                           1                               = 1
                           AND gcc1.code_combination_id    = fdh1.code_combination_id
                           AND fdh1.book_type_code         = fth.book_type_code
                           AND fdh1.asset_id               = fab.asset_id
                           AND fdh1.date_ineffective IS NULL
                  )
              END
            )
          product
        ,
          /* Get Accounts */
            (
              CASE
                WHEN fab.asset_type = 'CIP'
                  THEN NULL
                  ELSE
                       (
                         SELECT
                           LISTAGG(gcc1.segment2, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment2 )
                         FROM
                           gl_code_combinations    gcc1
                         , fa_distribution_history fdh1
                         WHERE
                           1                               = 1
                           AND gcc1.code_combination_id    = fdh1.code_combination_id
                           AND fdh1.book_type_code         = fth.book_type_code
                           AND fdh1.asset_id               = fab.asset_id
                           AND fdh1.date_ineffective IS NULL
                  )
              END
            )
          gl_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN NULL
                ELSE
                     (
                       SELECT
                         LISTAGG(ccad.segment2, CHR(10)) WITHIN GROUP( ORDER BY ccad.segment2 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations ccad
                       WHERE
                         1                              = 1
                         AND fah.asset_id               = fab.asset_id
                         AND fah.book_type_code         = :p_book
                         AND fah.date_ineffective IS NULL
                         AND fcb.category_id            = fah.category_id
                         AND fcb.book_type_code         = :p_book
                         AND fcb.reserve_account_ccid   = ccad.code_combination_id
                )
            END
          )
          ad_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment2, CHR(10)) WITHIN GROUP( ORDER BY cc.segment2 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment2, CHR(10)) WITHIN GROUP( ORDER BY cc.segment2 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          cost_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment3, CHR(10)) WITHIN GROUP( ORDER BY cc.segment3 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment3, CHR(10)) WITHIN GROUP( ORDER BY cc.segment3 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment3
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment1, CHR(10)) WITHIN GROUP( ORDER BY cc.segment1 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment1, CHR(10)) WITHIN GROUP( ORDER BY cc.segment1 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment1
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment5, CHR(10)) WITHIN GROUP( ORDER BY cc.segment5 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment5, CHR(10)) WITHIN GROUP( ORDER BY cc.segment5 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment5
        ,
          /* Exchange Rate for the Local Book */
          -- (
          -- CASE
          -- WHEN :p_currency = 1 THEN
          -- 1
          -- ELSE
          -- nvl((
          -- SELECT
          -- fmbr.exchange_rate
          -- FROM
          -- fa_mc_books_rates fmbr
          -- WHERE
          -- 1 = 1
          -- AND ROWNUM = 1
          -- AND fmbr.asset_id = fab.asset_id
          -- AND fmbr.book_type_code = books.book_type_code
          -- ), 1)
          -- END
          -- )
          1 exchange_rate
        ,
          /* Get the last Depreciation info from the selected period */
          (
            SELECT
              ds.deprn_reserve
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
              )
          )
          deprn_reserve
        , (
            SELECT
              ds.ytd_deprn
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
                  AND
                  (
                    SELECT
                      FISCAL_YEAR
                    FROM
                      gl_periods
                    WHERE
                      1=1
                      AND
                      (
                        (
                          TRUNC(:P_date)
                        )
                        BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                      )
                      -- period_name = :p_name
                      AND period_set_name = 'COHU GLOBAL CAL'
                  )
                  =
                  (
                    select
                      FISCAL_YEAR
                    from
                      fa_deprn_periods FDP
                    WHERE
                      FDP.period_counter     = ds.period_counter
                      AND FDP.book_type_code = :p_book
                  )
              )
          )
          ytd_deprn
        ,
          /*
          (Case when fth.transaction_type_code = 'FULL RETIREMENT' then
          --DS.DEPRN_RESERVE
          (Select nvl(cost_retired,0) - nvl(nbv_retired,0) from fa_retirements fr
          where 1=1
          AND fr.asset_id = books.asset_id
          AND fr.book_type_code = books.book_type_code
          AND fr.date_retired is not null
          AND fr.status <> 'DELETED'
          )
          else 0 end) DEPRN_RESERVE_RET,
          */
          (
            SELECT
              ds.impairment_reserve
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
              )
          )
          impairment_reserve
        , (
            SELECT
              pd1.period_name
            FROM
              fa_deprn_periods pd1
            WHERE
              1                          = 1
              AND pd1.book_type_code (+) = books.book_type_code
              AND pd1.period_counter (+) = nvl(books.period_counter_fully_retired, 0)
          )
          period_retired
        , (
            select
              b.name
            from
              fa_book_controls a
            , gl_ledgers       b
            where
              a.set_of_books_id  =b.ledger_id
              AND book_type_code = :p_book
              and rownum         =1
          )
          ledger_name
        , (
            select
              b.currency_code
            from
              fa_book_controls a
            , gl_ledgers       b
            where
              a.set_of_books_id  =b.ledger_id
              AND book_type_code = :p_book
              and rownum         =1
          )
          Functional_currency
        ,
          /* To get the last update of the period selected */
          ROW_NUMBER() OVER( PARTITION BY fab.asset_id ORDER BY
                            books.date_ineffective DESC ) AS rn
        FROM
          fa_additions_tl        fat
        , fa_additions_b         fab
        , fa_books               books
        , fa_transaction_headers fth
        WHERE
          1                = 1
          AND fab.asset_id = fat.asset_id
          --            AND fab.asset_id IN ('15114','15133')
          AND books.asset_id = fab.asset_id
          AND fat.language   = userenv('LANG')
          --AND FAB.ASSET_NUMBER = nvl(:P_Asset,FAB.ASSET_NUMBER)
          -- AND fab.asset_type IN (
          -- :p_asset_type
          -- )
          AND books.book_type_code          = :p_book
          AND fth.asset_id                  = books.asset_id
          AND fth.book_type_code            = books.book_type_code
          AND fth.transaction_header_id     = books.transaction_header_id_in
          AND fth.transaction_date_entered <=
          (
            SELECT
              end_date
            FROM
              fa_calendar_periods
            WHERE
              1 = 1
              AND
              (
                (
                  TRUNC(:P_date)
                )
                BETWEEN TRUNC(fa_calendar_periods.START_DATE) AND TRUNC(fa_calendar_periods.END_DATE)
              ) -- AND period_name = :p_name
          )
        -- ORDER BY
        -- fab.asset_number,
        -- books.date_ineffective DESC
        union ALL
        SELECT
          fab.asset_id
        , fab.asset_number
        , fat.description
        , fab.manufacturer_name
        , fab.tag_number
        , fab.serial_number
        , fab.model_number
        , fab.current_units
        , fab.parent_asset_id
        , fab.asset_key_ccid
        , initcap(fab.new_used)     new_used
        , initcap(fab.asset_type)   asset_type
        , initcap(fab.in_use_flag)  in_use_flag
        , initcap(fab.owned_leased) owned_leased
        , initcap(fab.inventorial)  inventorial
        , fab.property_type_code
        , fab.property_1245_1250_code
        , books.cost
        , (
            SELECT
              ds.deprn_reserve
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
              )
          )
          original_cost
        , books.recoverable_cost
        , books.adjusted_cost
        , initcap(fth.transaction_type_code) transaction_type_code
        , books.date_ineffective
        , fth.transaction_date_entered
        , books.date_placed_in_service dpis
        , books.deprn_start_date
        , (
            SELECT
              fcb1.segment1
            FROM
              fa_categories_b fcb1
            WHERE
              fcb1.category_id = fab.asset_category_id
          )
          asset_class
        , (
            SELECT
              fcb1.segment2
            FROM
              fa_categories_b fcb1
            WHERE
              fcb1.category_id = fab.asset_category_id
          )
          minor_category
        , (
            SELECT
              meth.method_code
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          deprn_method_code
        , (
            SELECT
              meth.life_in_months
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          life_in_months
        , (
            SELECT
              TO_CHAR(trunc(meth.life_in_months / 12) +(mod(meth.life_in_months, 12) / 100), '9000D00')
            FROM
              fa_methods meth
            WHERE
              meth.method_id = books.method_id
          )
          life_in_yymm
        , (
            SELECT
              period_name
            FROM
              fa_calendar_periods
            WHERE
              1 = 1
              AND fth.transaction_date_entered BETWEEN start_date AND end_date
          )
          fth_period_name
        ,
          /* Get Location */
          (
            SELECT
              LISTAGG(flk.segment4, CHR(10)) WITHIN GROUP( ORDER BY flk.segment4 )
            FROM
              fa_distribution_history fdh
            , fa_locations            flk
            WHERE
              1                              = 1
              AND fdh.book_type_code         = fth.book_type_code
              AND fdh.asset_id               = fab.asset_id
              AND fdh.date_ineffective IS NULL
              AND flk.location_id            = fdh.location_id
          )
          location
        ,
          /* Get Cost Center */
          (
            SELECT
              LISTAGG(gcc1.segment3, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment3 )
            FROM
              gl_code_combinations    gcc1
            , fa_distribution_history fdh1
            WHERE
              1                               = 1
              AND gcc1.code_combination_id    = fdh1.code_combination_id
              AND fdh1.book_type_code         = fth.book_type_code
              AND fdh1.asset_id               = fab.asset_id
              AND fdh1.date_ineffective IS NULL
          )
          cost_center
        ,
          /* Get Product */
            (
              CASE
                WHEN fab.asset_type = 'CIP'
                  THEN NULL
                  ELSE
                       (
                         SELECT
                           LISTAGG(gcc1.segment4, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment4 )
                         FROM
                           gl_code_combinations    gcc1
                         , fa_distribution_history fdh1
                         WHERE
                           1                               = 1
                           AND gcc1.code_combination_id    = fdh1.code_combination_id
                           AND fdh1.book_type_code         = fth.book_type_code
                           AND fdh1.asset_id               = fab.asset_id
                           AND fdh1.date_ineffective IS NULL
                  )
              END
            )
          product
        ,
          /* Get Accounts */
            (
              CASE
                WHEN fab.asset_type = 'CIP'
                  THEN NULL
                  ELSE
                       (
                         SELECT
                           LISTAGG(gcc1.segment2, CHR(10)) WITHIN GROUP( ORDER BY gcc1.segment2 )
                         FROM
                           gl_code_combinations    gcc1
                         , fa_distribution_history fdh1
                         WHERE
                           1                               = 1
                           AND gcc1.code_combination_id    = fdh1.code_combination_id
                           AND fdh1.book_type_code         = fth.book_type_code
                           AND fdh1.asset_id               = fab.asset_id
                           AND fdh1.date_ineffective IS NULL
                  )
              END
            )
          gl_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN NULL
                ELSE
                     (
                       SELECT
                         LISTAGG(ccad.segment2, CHR(10)) WITHIN GROUP( ORDER BY ccad.segment2 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations ccad
                       WHERE
                         1                              = 1
                         AND fah.asset_id               = fab.asset_id
                         AND fah.book_type_code         = :p_book
                         AND fah.date_ineffective IS NULL
                         AND fcb.category_id            = fah.category_id
                         AND fcb.book_type_code         = :p_book
                         AND fcb.reserve_account_ccid   = ccad.code_combination_id
                )
            END
          )
          ad_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN NULL
                ELSE
                     (
                       SELECT
                         LISTAGG(ccad.segment2, CHR(10)) WITHIN GROUP( ORDER BY ccad.segment2 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations ccad
                       WHERE
                         1                              = 1
                         AND fah.asset_id               = fab.asset_id
                         AND fah.book_type_code         = :p_book
                         AND fah.date_ineffective IS NULL
                         AND fcb.category_id            = fah.category_id
                         AND fcb.book_type_code         = :p_book
                         AND fcb.reserve_account_ccid   = ccad.code_combination_id
                )
            END
          )
          cost_account
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment3, CHR(10)) WITHIN GROUP( ORDER BY cc.segment3 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment3, CHR(10)) WITHIN GROUP( ORDER BY cc.segment3 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment3
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment1, CHR(10)) WITHIN GROUP( ORDER BY cc.segment1 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment1, CHR(10)) WITHIN GROUP( ORDER BY cc.segment1 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment1
        ,
          (
            CASE
              WHEN fab.asset_type = 'CIP'
                THEN
                (
                  SELECT
                    LISTAGG(cc.segment5, CHR(10)) WITHIN GROUP( ORDER BY cc.segment5 )
                  FROM
                    fa_asset_history     fah
                  , fa_category_books    fcb
                  , gl_code_combinations cc
                  WHERE
                    1                              = 1
                    AND fah.asset_id               = fab.asset_id
                    AND fah.book_type_code         = :p_book
                    AND fah.date_ineffective IS NULL
                    AND fcb.category_id            = fah.category_id
                    AND fcb.book_type_code         = :p_book
                    AND fcb.wip_cost_account_ccid  = cc.code_combination_id
                )
                ELSE
                     (
                       SELECT
                         LISTAGG(cc.segment5, CHR(10)) WITHIN GROUP( ORDER BY cc.segment5 )
                       FROM
                         fa_asset_history     fah
                       , fa_category_books    fcb
                       , gl_code_combinations cc
                       WHERE
                         1                               = 1
                         AND fah.asset_id                = fab.asset_id
                         AND fah.book_type_code          = :p_book
                         AND fah.date_ineffective  IS NULL
                         AND fcb.category_id             = fah.category_id
                         AND fcb.book_type_code          = :p_book
                         AND fcb.asset_cost_account_ccid = cc.code_combination_id
                )
            END
          )
          segment5
        ,
          /* Exchange Rate for the Local Book */
          -- (
          -- CASE
          -- WHEN :p_currency = 1 THEN
          -- 1
          -- ELSE
          -- nvl((
          -- SELECT
          -- fmbr.exchange_rate
          -- FROM
          -- fa_mc_books_rates fmbr
          -- WHERE
          -- 1 = 1
          -- AND ROWNUM = 1
          -- AND fmbr.asset_id = fab.asset_id
          -- AND fmbr.book_type_code = books.book_type_code
          -- ), 1)
          -- END
          -- )
          1 exchange_rate
        ,
          /* Get the last Depreciation info from the selected period */
          (
            SELECT
              ds.deprn_reserve
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
              )
          )
          deprn_reserve
        , (
            SELECT
              ds.ytd_deprn
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
                  AND
                  (
                    SELECT
                      FISCAL_YEAR
                    FROM
                      gl_periods
                    WHERE
                      1=1
                      AND
                      (
                        (
                          TRUNC(:P_date)
                        )
                        BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                      )
                      -- period_name = :p_name
                      AND period_set_name = 'COHU GLOBAL CAL'
                  )
                  =
                  (
                    select
                      FISCAL_YEAR
                    from
                      fa_deprn_periods FDP
                    WHERE
                      FDP.period_counter     = ds.period_counter
                      AND FDP.book_type_code = :p_book
                  )
              )
          )
          ytd_deprn
        ,
          /*
          (Case when fth.transaction_type_code = 'FULL RETIREMENT' then
          --DS.DEPRN_RESERVE
          (Select nvl(cost_retired,0) - nvl(nbv_retired,0) from fa_retirements fr
          where 1=1
          AND fr.asset_id = books.asset_id
          AND fr.book_type_code = books.book_type_code
          AND fr.date_retired is not null
          AND fr.status <> 'DELETED'
          )
          else 0 end) DEPRN_RESERVE_RET,
          */
          (
            SELECT
              ds.impairment_reserve
            FROM
              fa_deprn_summary ds
            WHERE
              1                     = 1
              AND ds.asset_id       = books.asset_id
              AND ds.book_type_code = books.book_type_code
              AND ds.period_counter =
              (
                SELECT
                  MAX(ds1.period_counter)
                FROM
                  fa_deprn_summary ds1
                WHERE
                  ds1.asset_id            = ds.asset_id
                  AND ds1.period_counter <= nvl(
                                                 (
                                                   SELECT
                                                     period_counter
                                                   FROM
                                                     fa_deprn_periods
                                                   WHERE
                                                     1=1
                                                     AND
                                                     (
                                                       (
                                                         TRUNC(:P_date)
                                                       )
                                                       BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                     )
                                                     -- period_name = :p_name
                                                     AND book_type_code = :p_book
                                                )
                                                , ds1.period_counter)
                  AND ds1.book_type_code = ds.book_type_code
              )
          )
          impairment_reserve
        , (
            SELECT
              pd1.period_name
            FROM
              fa_deprn_periods pd1
            WHERE
              1                          = 1
              AND pd1.book_type_code (+) = books.book_type_code
              AND pd1.period_counter (+) = nvl(books.period_counter_fully_retired, 0)
          )
          period_retired
        , (
            select
              b.name
            from
              fa_book_controls a
            , gl_ledgers       b
            where
              a.set_of_books_id  =b.ledger_id
              AND book_type_code = :p_book
              and rownum         =1
          )
          ledger_name
        , (
            select
              b.currency_code
            from
              fa_book_controls a
            , gl_ledgers       b
            where
              a.set_of_books_id  =b.ledger_id
              AND book_type_code = :p_book
              and rownum         =1
          )
          Functional_currency
        ,
          /* To get the last update of the period selected */
          ROW_NUMBER() OVER( PARTITION BY fab.asset_id ORDER BY
                            books.date_ineffective DESC ) AS rn
        FROM
          fa_additions_tl        fat
        , fa_additions_b         fab
        , fa_books               books
        , fa_transaction_headers fth
        WHERE
          1                = 1
          AND fab.asset_id = fat.asset_id
          --            AND fab.asset_id IN ('15114','15133')
          AND books.asset_id = fab.asset_id
          AND fat.language   = userenv('LANG')
          --AND FAB.ASSET_NUMBER = nvl(:P_Asset,FAB.ASSET_NUMBER)
          -- AND fab.asset_type IN (
          -- :p_asset_type
          -- )
          AND books.book_type_code          = :p_book
          AND fth.asset_id                  = books.asset_id
          AND fth.book_type_code            = books.book_type_code
          AND fth.transaction_header_id     = books.transaction_header_id_in
          AND fth.transaction_date_entered <=
          (
            SELECT
              end_date
            FROM
              fa_calendar_periods
            WHERE
              1 = 1
              AND
              (
                (
                  TRUNC(:P_date)
                )
                BETWEEN TRUNC(fa_calendar_periods.START_DATE) AND TRUNC(fa_calendar_periods.END_DATE)
              ) -- AND period_name = :p_name
          )
          -- ORDER BY
          -- fab.asset_number,
           -- books.date_ineffective DESC
      )
      tab1
    WHERE
      tab1.rn = 1
  )
group BY
  -- ,cost_center
  ledger_name
, segment1
, cost_account
, segment3
, segment5
, Functional_currency
order by
  ledger_name
, segment1
, cost_account
, segment3
, segment5