-- ============================================================
-- REPORT  : Adjustments Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ASSET_HISTORY, FA_BOOK_CONTROLS, FA_BOOKS, FA_CATEGORIES_B, FA_CATEGORY_BOOKS, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 942.sql (last saved 2025-07-28)
-- FAMILY  : F005 (variant)
-- TAGS    : adjustments, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       ledger_name
     ,
       (
              CASE
                     WHEN tab2.asset_type = 'CIP'
                            THEN tab2.cip_ENTITY
                            ELSE tab2.bs_ENTITY
              END
       )
       ENTITY
     ,
       (
              CASE
                     WHEN tab2.asset_type = 'CIP'
                            THEN tab2.cip_Account
                            ELSE tab2.bs_Account
              END
       )
       Account
     ,
       (
              CASE
                     WHEN tab2.asset_type = 'CIP'
                            THEN tab2.cip_COST_CENTER
                            ELSE tab2.bs_COST_CENTER
              END
       )
       COST_CENTER
     ,
       (
              CASE
                     WHEN tab2.asset_type = 'CIP'
                            THEN tab2.cip_INTERCOMPANY
                            ELSE tab2.bs_INTERCOMPANY
              END
       )
                    INTERCOMPANY
     , SUM(end_bal) Functional_Amount
     , Functional_currency
FROM
       (
       -----------------BS ACCOUNT----
       (
                SELECT
                         tab1.REF
                       , tab1.asset_class
                       , tab1.asset_minor
                       , tab1.asset_number
                       , tab1.asset_id
                       , tab1.asset_type
                       , tab1.bs_ENTITY
                       , tab1.bs_Account
                       , tab1.bs_COST_CENTER
                       , tab1.bs_INTERCOMPANY
                       , tab1.cip_ENTITY
                       , tab1.cip_Account
                       , tab1.cip_COST_CENTER
                       , tab1.cip_INTERCOMPANY
                         -- , tab1.ad_gl
                       , tab1.exp_gl
                         -- , tab1.deprn_reserve                                                    beg_deprn_reserve
                         -- , 0                                                                     end_deprn_reserve
                       , SUM(tab1.deprn_reserve_add)                                           beg_deprn_reserve_add
                       , 0                                                                     end_deprn_reserve_add
                       , tab1.deprn_reserve_reinst                                             beg_deprn_reserve_reinst
                       , 0                                                                     end_deprn_reserve_reinst
                       , tab1.deprn_reserve_ret                                                beg_deprn_reserve_ret
                       , 0                                                                     end_deprn_reserve_ret
                       , SUM(tab1.deprn_reserve_par_ret)                                       beg_deprn_reserve_par_ret
                       , 0                                                                     end_deprn_reserve_par_ret
                       , tab1.ytd_deprn                                                        beg_ytd_deprn
                       , 0                                                                     END_YTD_DEPRN
                       , SUM(add1)                                                             beg_adds
                       , 0                                                                     end_adds
                       , SUM(ret1)                                                             beg_rets
                       , 0                                                                     end_rets
                       , SUM(adjustin1) - SUM(adjustout1)                                      beg_adjs
                       , 0                                                                     end_adjs
                       , SUM(rein1)                                                            beg_reins
                       , 0                                                                     end_reins
                       , SUM(add1) + SUM(adjustin1) - SUM(adjustout1) - SUM(ret1) + SUM(rein1) beg_bal
                       , 0                                                                     end_bal
                       , tab1.ledger_name
                       , tab1.Functional_currency
                FROM
                         (
                                  SELECT
                                           'Opening' REF
                                         , fth.asset_id
                                         , fth.transaction_header_id
                                         , ad.asset_type
                                         , ad.asset_number
                                         , fcb1.segment1    asset_class
                                         , fcb1.segment2    asset_minor
                                         , cc.segment1      bs_ENTITY
                                         , cc.segment2      bs_Account
                                         , cc.segment3      bs_COST_CENTER
                                         , cc.segment5      bs_INTERCOMPANY
                                         , wipcost.segment1 cip_ENTITY
                                         , wipcost.segment2 cip_Account
                                         , wipcost.segment3 cip_COST_CENTER
                                         , wipcost.segment5 cip_INTERCOMPANY
                                         , ccad.segment2    ad_gl
                                         , ccexp.segment2   exp_gl
                                         , fth.transaction_type_code
                                         , (
                                                  SELECT
                                                         original_cost
                                                  FROM
                                                         fa_books fb1
                                                  WHERE
                                                         fb1.asset_id                     = fth.asset_id
                                                         -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                         AND books.book_type_code         = 'MT MEX CORP'
                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                           )
                                           original1
                                         , (
                                                  SELECT
                                                         date_ineffective
                                                  FROM
                                                         fa_books fb1
                                                  WHERE
                                                         fb1.asset_id                     = fth.asset_id
                                                         -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                         AND books.book_type_code         = 'MT MEX CORP'
                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                           )
                                           date_ineffective
                                         , (
                                                  SELECT
                                                         date_effective
                                                  FROM
                                                         fa_books fb1
                                                  WHERE
                                                         fb1.asset_id                     = fth.asset_id
                                                         AND books.book_type_code         = 'MT MEX CORP'
                                                         -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                           )
                                           date_effective
                                         ,
                                           (
                                                    CASE
                                                             WHEN (
                                                                               transaction_type_code    = 'ADDITION'
                                                                               OR transaction_type_code = 'CIP ADDITION'
                                                                      )
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    cost
                                                                             FROM
                                                                                    fa_books fb1
                                                                             WHERE
                                                                                    fb1.asset_id                     = fth.asset_id
                                                                                    -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                    AND books.book_type_code         = 'MT MEX CORP'
                                                                                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                    AND fth.date_effective           <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                   books.book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           add1
                                         ,
                                           (
                                                             (
                                                                      CASE
                                                                               WHEN (
                                                                                                 transaction_type_code = 'REINSTATEMENT'
                                                                                        )
                                                                                        THEN
                                                                                        (
                                                                                               SELECT
                                                                                                      cost
                                                                                               FROM
                                                                                                      fa_books fb1
                                                                                               WHERE
                                                                                                      fb1.asset_id                     = fth.asset_id
                                                                                                      -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                                      AND books.book_type_code         = 'MT MEX CORP'
                                                                                                      AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                                      AND fth.date_effective           <
                                                                                                      (
                                                                                                             select
                                                                                                                    period_open_date
                                                                                                             from
                                                                                                                    FA_DEPRN_PERIODS
                                                                                                             where
                                                                                                                    -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                    AND books.book_type_code         = 'MT MEX CORP'
                                                                                                                    and (
                                                                                                                           (
                                                                                                                                  TRUNC(:P_date)
                                                                                                                           )
                                                                                                                           BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                    )
                                                                                                      )
                                                                                        )
                                                                                        ELSE 0
                                                                      END
                                                             )
                                                    -
                                                             (
                                                                      CASE
                                                                               WHEN (
                                                                                                 transaction_type_code = 'REINSTATEMENT'
                                                                                        )
                                                                                        THEN
                                                                                        (
                                                                                               SELECT
                                                                                                      cost
                                                                                               FROM
                                                                                                      fa_books fb1
                                                                                               WHERE
                                                                                                      fb1.asset_id                      = fth.asset_id
                                                                                                      -- AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                                      AND books.book_type_code         = 'MT MEX CORP'
                                                                                                      AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                                      AND fth.date_effective            <
                                                                                                      (
                                                                                                             select
                                                                                                                    period_open_date
                                                                                                             from
                                                                                                                    FA_DEPRN_PERIODS
                                                                                                             where
                                                                                                                    -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                     books.book_type_code         = 'MT MEX CORP'
                                                                                                                    and (
                                                                                                                           (
                                                                                                                                  TRUNC(:P_date)
                                                                                                                           )
                                                                                                                           BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                    )
                                                                                                      )
                                                                                        )
                                                                                        ELSE 0
                                                                      END
                                                             )
                                           )
                                           rein1
                                         ,
                                           (
                                                    CASE
                                                             WHEN (
                                                                               transaction_type_code    = 'ADJUSTMENT'
                                                                               OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                      )
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    cost
                                                                             FROM
                                                                                    fa_books fb1
                                                                             WHERE
                                                                                    fb1.asset_id                     = fth.asset_id
                                                                                    -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                    AND books.book_type_code         = 'MT MEX CORP'
                                                                                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                    AND fth.date_effective           <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                  books.book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           adjustin1
                                         ,
                                           (
                                                    CASE
                                                             WHEN (
                                                                               transaction_type_code    = 'ADJUSTMENT'
                                                                               OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                      )
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    cost
                                                                             FROM
                                                                                    fa_books fb1
                                                                             WHERE
                                                                                    fb1.asset_id                      = fth.asset_id
                                                                                    -- AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                    AND books.book_type_code         = 'MT MEX CORP'
                                                                                    AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                    AND fth.date_effective            <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                  books.book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           adjustout1
                                         , nvl(
                                                (
                                                       SELECT
                                                              cost_retired
                                                       FROM
                                                              fa_retirements fr1
                                                       WHERE
                                                              fr1.asset_id                     = fth.asset_id
                                                              AND fr1.transaction_header_id_in = fth.transaction_header_id
                                                              AND fth.date_effective           <
                                                              (
                                                                     select
                                                                            period_open_date
                                                                     from
                                                                            FA_DEPRN_PERIODS
                                                                     where
                                                                            -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                            books.book_type_code         = 'MT MEX CORP'
                                                                            and
                                                                            (
                                                                                   (
                                                                                          TRUNC(:P_date)
                                                                                   )
                                                                                   BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                            )
                                                              )
                                                              -- to remove
                                                              --                            AND fr1.STATUS <> 'DELETED'
                                               )
                                               , 0) ret1
                                         ,
                                           (
                                                    CASE
                                                             WHEN (
                                                                               transaction_type_code = 'ADDITION'
                                                                      )
                                                                      THEN
                                                                               (
                                                                                        case
                                                                                                 when ds.deprn_run_id is NULL
                                                                                                          then 0
                                                                                                          else ds.deprn_reserve
                                                                                        end
                                                                               )
                                                                      ELSE 0
                                                    END
                                           )
                                           deprn_reserve_add
                                         ,
                                           (
                                                    CASE
                                                             WHEN transaction_type_code = 'REINSTATEMENT'
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    -fr.UNREVALUED_COST_RETIRED
                                                                             FROM
                                                                                    fa_retirements fr
                                                                             WHERE
                                                                                    1                                = 1
                                                                                    AND fr.asset_id                  = ds.asset_id
                                                                                    AND fr.book_type_code            = ds.book_type_code
                                                                                    AND fr.transaction_header_id_out = fth.transaction_header_id
                                                                                    AND fth.date_effective           <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                  book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           deprn_reserve_reinst
                                         ,
                                           (
                                                    CASE
                                                             WHEN transaction_type_code = 'FULL RETIREMENT'
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                             FROM
                                                                                    fa_retirements fr
                                                                             WHERE
                                                                                    1                               = 1
                                                                                    AND fr.asset_id                 = ds.asset_id
                                                                                    AND fr.book_type_code           = ds.book_type_code
                                                                                    AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                    AND fr.date_retired   IS NOT NULL
                                                                                    AND fth.date_effective          <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                  book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           deprn_reserve_ret
                                         ,
                                           (
                                                    CASE
                                                             WHEN transaction_type_code = 'PARTIAL RETIREMENT'
                                                                      THEN
                                                                      (
                                                                             SELECT
                                                                                    nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                             FROM
                                                                                    fa_retirements fr
                                                                             WHERE
                                                                                    1                               = 1
                                                                                    AND fr.asset_id                 = ds.asset_id
                                                                                    AND fr.book_type_code           = ds.book_type_code
                                                                                    AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                    AND fr.date_retired   IS NOT NULL
                                                                                    AND fth.date_effective          <
                                                                                    (
                                                                                           select
                                                                                                  period_open_date
                                                                                           from
                                                                                                  FA_DEPRN_PERIODS
                                                                                           where
                                                                                                  -- BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                  book_type_code         = 'MT MEX CORP'
                                                                                                  and (
                                                                                                         (
                                                                                                                TRUNC(:P_date)
                                                                                                         )
                                                                                                         BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                  )
                                                                                    )
                                                                      )
                                                                      ELSE 0
                                                    END
                                           )
                                           deprn_reserve_par_ret
                                         ,
                                           (
                                                    CASE
                                                             WHEN (
                                                                               transaction_type_code = 'ADDITION'
                                                                      )
                                                                      THEN ds.deprn_reserve
                                                                      ELSE 0
                                                    END
                                           )
                                                        deprn_reserve
                                         , ds.ytd_deprn ytd_deprn
                                         , (
                                                  select
                                                         b.name
                                                  from
                                                         fa_book_controls a
                                                       , gl_ledgers       b
                                                  where
                                                         a.set_of_books_id  =b.ledger_id
                                                         -- AND book_type_code = 'MT MEX CORP'
                                                         AND books.book_type_code         = 'MT MEX CORP'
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
                                                         -- AND book_type_code = 'MT MEX CORP'
                                                         AND books.book_type_code         = 'MT MEX CORP'
                                                         and rownum         =1
                                           )
                                           Functional_currency
                                  FROM
                                           fa_transaction_headers fth
                                         , fa_books               books
                                         , fa_deprn_summary       ds
                                         , fa_additions_b         ad
                                         , fa_categories_b        fcb1
                                         , fa_asset_history       fah
                                         , fa_category_books      fcb
                                         , gl_code_combinations   cc
                                         , gl_code_combinations   wipcost
                                         , gl_code_combinations   ccad
                                         , gl_code_combinations   ccexp
                                  WHERE
                                           1                      = 1
                                           AND fth.book_type_code = 'MT MEX CORP'
                                           AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                                                               , 'TRANSFER' )
                                           AND fth.transaction_date_entered <
                                           (
                                                  SELECT
                                                         start_date
                                                  FROM
                                                         gl_periods
                                                  WHERE
                                                         (
                                                                (
                                                                       TRUNC(:P_date)
                                                                )
                                                                BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                                                         )
                                                         AND period_set_name IN ('METCO COA'
                                                                               , 'GLOBAL COA')
                                           )
                                           AND books.asset_id               = fth.asset_id
                                           -- AND books.book_type_code         = 'MT MEX CORP'
                                           AND books.book_type_code         = 'MT MEX CORP'
                                           AND books.date_ineffective IS NULL
                                           AND ds.asset_id                  = books.asset_id
                                           AND ds.book_type_code            = books.book_type_code
                                           AND ds.deprn_source_code         = 'DEPRN'
                                           AND ds.period_counter            =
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
                                                                                                      period_counter - 1
                                                                                               FROM
                                                                                                      fa_deprn_periods
                                                                                               WHERE
                                                                                                      (
                                                                                                             (
                                                                                                                    TRUNC(:P_date)
                                                                                                             )
                                                                                                             BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                      )
                                                                                                      AND books.book_type_code         = 'MT MEX CORP'
                                                                                                      -- AND book_type_code = 'MT MEX CORP'
                                                                                       )
                                                                                       , ds1.period_counter)
                                                         AND ds1.book_type_code = 'MT MEX CORP'
                                           )
                                           -- AND fth.book_type_code = 'MT MEX CORP'
                                           AND FTH.book_type_code    = 'MT MEX CORP'
                                         
                                           AND fth.asset_id       = ad.asset_id
                                           AND fcb1.category_id   = ad.asset_category_id
                                           AND fah.asset_id       = ad.asset_id
                                           -- AND ad.asset_type IN ( :p_asset )
                                           -- AND fah.book_type_code             = 'MT MEX CORP'
                                           AND fah.book_type_code         = 'MT MEX CORP'
                                           AND fah.date_ineffective     IS NULL
                                           AND fcb.category_id                = fah.category_id
                                           -- AND fcb.book_type_code             = 'MT MEX CORP'
                                           AND fcb.book_type_code         = 'MT MEX CORP'
                                           AND fcb.asset_cost_account_ccid    = cc.code_combination_id
                                           AND fcb.wip_cost_account_ccid      = wipcost.code_combination_id
                                           AND fcb.deprn_expense_account_ccid = ccexp.code_combination_id
                                           AND fcb.reserve_account_ccid       = ccad.code_combination_id
                                           AND
                                           (
                                                    (
                                                             fth.transaction_type_code IN ('ADDITION'
                                                                                         ,'ADJUSTMENT'
                                                                                         ,'UNIT ADJUSTMENT'
                                                                                         ,'FULL RETIREMENT'
                                                                                         ,'PARTIAL RETIREMENT'
                                                                                         ,'REINSTATEMENT')
                                                             AND ad.asset_type = 'CAPITALIZED'
                                                    )
                                                    OR
                                                    (
                                                             fth.transaction_type_code IN ('CIP ADDITION'
                                                                                         ,'CIP ADJUSTMENT')
                                                             AND ad.asset_type = 'CIP'
                                                    )
                                           )
                                  ORDER BY
                                           fth.transaction_header_id
                         )
                         tab1
                GROUP BY
                         tab1.REF
                       , tab1.asset_class
                       , tab1.asset_minor
                       , tab1.asset_number
                       , tab1.asset_id
                       , tab1.asset_type
                       , tab1.bs_ENTITY
                       , tab1.bs_Account
                       , tab1.bs_COST_CENTER
                       , tab1.bs_INTERCOMPANY
                       , tab1.cip_ENTITY
                       , tab1.cip_Account
                       , tab1.cip_COST_CENTER
                       , tab1.cip_INTERCOMPANY
                         -- , tab1.ad_gl
                       , tab1.exp_gl
                         -- , tab1.deprn_reserve
                       , tab1.deprn_reserve_add
                       , tab1.deprn_reserve_reinst
                       , tab1.deprn_reserve_ret
                       , tab1.deprn_reserve_par_ret
                       , tab1.ytd_deprn
                       , tab1.ledger_name
                       , tab1.Functional_currency
       )
UNION ALL
          (
                   SELECT
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.bs_ENTITY
                          , tab1.bs_Account
                          , tab1.bs_COST_CENTER
                          , tab1.bs_INTERCOMPANY
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , 0                                                                     beg_deprn_reserve
                            -- , tab1.deprn_reserve                                                    end_deprn_reserve
                          , 0                                                                     beg_deprn_reserve_add
                          , SUM(tab1.deprn_reserve_add)                                           end_deprn_reserve_add
                          , 0                                                                     beg_deprn_reserve_reinst
                          , tab1.deprn_reserve_reinst                                             end_deprn_reserve_reinst
                          , 0                                                                     beg_deprn_reserve_ret
                          , tab1.deprn_reserve_ret                                                end_deprn_reserve_ret
                          , 0                                                                     beg_deprn_reserve_par_ret
                          , SUM(tab1.deprn_reserve_par_ret)                                       end_deprn_reserve_par_ret
                          , 0                                                                     beg_ytd_deprn
                          , tab1.ytd_deprn                                                        end_ytd_deprn
                          , 0                                                                     beg_adds
                          , SUM(add1)                                                             end_adds
                          , 0                                                                     beg_rets
                          , SUM(ret1)                                                             end_rets
                          , 0                                                                     beg_adjs
                          , SUM(adjustin1) - SUM(adjustout1)                                      end_adjs
                          , 0                                                                     beg_reins
                          , SUM(rein1)                                                            end_reins
                          , 0                                                                     beg_bal
                          , SUM(add1) + SUM(adjustin1) - SUM(adjustout1) - SUM(ret1) + SUM(rein1) end_bal
                          , tab1.ledger_name
                          , tab1.Functional_currency
                   FROM
                            (
                                     SELECT
                                              'Closing' REF
                                            , fth.asset_id
                                            , fth.transaction_header_id
                                            , ad.asset_type
                                            , ad.asset_number
                                            , fcb1.segment1    asset_class
                                            , fcb1.segment2    asset_minor
                                            , cc.segment1      bs_ENTITY
                                            , cc.segment2      bs_Account
                                            , cc.segment3      bs_COST_CENTER
                                            , cc.segment5      bs_INTERCOMPANY
                                            , wipcost.segment1 cip_ENTITY
                                            , wipcost.segment2 cip_Account
                                            , wipcost.segment3 cip_COST_CENTER
                                            , wipcost.segment5 cip_INTERCOMPANY
                                            , ccad.segment2    ad_gl
                                            , ccexp.segment2   exp_gl
                                            , fth.transaction_type_code
                                            , (
                                                     SELECT
                                                            original_cost
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            -- AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.book_type_code         = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              original1
                                            , (
                                                     SELECT
                                                            date_ineffective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_ineffective
                                            , (
                                                     SELECT
                                                            date_effective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_effective
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADDITION'
                                                                                  OR transaction_type_code = 'CIP ADDITION'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              add1
                                            ,
                                              (
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                     = fth.asset_id
                                                                                                         AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                                         AND fth.date_effective          <=
                                                                                                         (
                                                                                                                select
                                                                                                                       period_close_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                                       -
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                      = fth.asset_id
                                                                                                         AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                                         AND fth.date_effective           <=
                                                                                                         (
                                                                                                                select
                                                                                                                       period_close_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                              )
                                              rein1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustin1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                      = fth.asset_id
                                                                                       AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective           <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustout1
                                            , nvl(
                                                   (
                                                          SELECT
                                                                 cost_retired
                                                          FROM
                                                                 fa_retirements fr1
                                                          WHERE
                                                                 fr1.asset_id                     = fth.asset_id
                                                                 AND fr1.transaction_header_id_in = fth.transaction_header_id
                                                                 AND fth.date_effective          <=
                                                                 (
                                                                        select
                                                                               period_close_date
                                                                        from
                                                                               FA_DEPRN_PERIODS
                                                                        where
                                                                               BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                               and
                                                                               (
                                                                                      (
                                                                                             TRUNC(:P_date)
                                                                                      )
                                                                                      BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                               )
                                                                 )
                                                                 --                            AND fr1.STATUS <> 'DELETED'
                                                  )
                                                  , 0) ret1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code = 'ADDITION'
                                                                         )
                                                                         THEN
                                                                                  (
                                                                                           case
                                                                                                    when ds.deprn_run_id is NULL
                                                                                                             then 0
                                                                                                             else ds.deprn_reserve
                                                                                           end
                                                                                  )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_add
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'REINSTATEMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       -fr.UNREVALUED_COST_RETIRED
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                                = 1
                                                                                       AND fr.asset_id                  = ds.asset_id
                                                                                       AND fr.book_type_code            = ds.book_type_code
                                                                                       AND fr.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_reinst
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'FULL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective         <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'PARTIAL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective         <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_par_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'ADDITION'
                                                                         THEN ds.deprn_reserve
                                                                         ELSE 0
                                                       END
                                              )
                                                           deprn_reserve
                                            , ds.ytd_deprn ytd_deprn
                                            , (
                                                     select
                                                            b.name
                                                     from
                                                            fa_book_controls a
                                                          , gl_ledgers       b
                                                     where
                                                            a.set_of_books_id  =b.ledger_id
                                                            AND book_type_code = 'MT MEX CORP'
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
                                                            AND book_type_code = 'MT MEX CORP'
                                                            and rownum         =1
                                              )
                                              Functional_currency
                                     FROM
                                              fa_transaction_headers fth
                                            , fa_books               books
                                            , fa_deprn_summary       ds
                                            , fa_additions_b         ad
                                            , fa_categories_b        fcb1
                                            , fa_asset_history       fah
                                            , fa_category_books      fcb
                                            , gl_code_combinations   cc
                                            , gl_code_combinations   wipcost
                                            , gl_code_combinations   ccad
                                            , gl_code_combinations   ccexp
                                     WHERE
                                              1                      = 1
                                              AND fth.book_type_code = 'MT MEX CORP'
                                              AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                                                                  , 'TRANSFER' )
                                              AND fth.transaction_date_entered <=
                                              (
                                                     SELECT
                                                            end_date
                                                     FROM
                                                            gl_periods
                                                     WHERE
                                                            (
                                                                   (
                                                                          TRUNC(:P_date)
                                                                   )
                                                                   BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                                                            )
                                                            AND period_set_name IN ('METCO COA'
                                                                                  , 'GLOBAL COA')
                                              )
                                              AND books.asset_id               = fth.asset_id
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              AND books.date_ineffective IS NULL
                                              AND ds.asset_id                  = books.asset_id
                                              AND ds.book_type_code            = books.book_type_code
                                              AND ds.deprn_source_code         = 'DEPRN'
                                              AND ds.period_counter            =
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
                                                                                                         (
                                                                                                                (
                                                                                                                       TRUNC(:P_date)
                                                                                                                )
                                                                                                                BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                         )
                                                                                                         AND book_type_code = 'MT MEX CORP'
                                                                                          )
                                                                                          , ds1.period_counter)
                                                            AND ds1.book_type_code = 'MT MEX CORP'
                                              )
                                              AND fth.book_type_code = 'MT MEX CORP'
                                              -- AND ad.asset_type IN ( :p_asset )
                                              AND fth.asset_id                   = ad.asset_id
                                              AND fcb1.category_id               = ad.asset_category_id
                                              AND fah.asset_id                   = ad.asset_id
                                              AND fah.book_type_code             = 'MT MEX CORP'
                                              AND fah.date_ineffective     IS NULL
                                              AND fcb.category_id                = fah.category_id
                                              AND fcb.book_type_code             = 'MT MEX CORP'
                                              AND fcb.asset_cost_account_ccid    = cc.code_combination_id
                                              AND fcb.wip_cost_account_ccid      = wipcost.code_combination_id
                                              AND fcb.deprn_expense_account_ccid = ccexp.code_combination_id
                                              AND fcb.reserve_account_ccid       = ccad.code_combination_id
                                              AND
                                              (
                                                       (
                                                                fth.transaction_type_code IN ('ADDITION'
                                                                                            ,'ADJUSTMENT'
                                                                                            ,'UNIT ADJUSTMENT'
                                                                                            ,'FULL RETIREMENT'
                                                                                            ,'PARTIAL RETIREMENT'
                                                                                            ,'REINSTATEMENT')
                                                                AND ad.asset_type = 'CAPITALIZED'
                                                       )
                                                       OR
                                                       (
                                                                fth.transaction_type_code IN ('CIP ADDITION'
                                                                                            ,'CIP ADJUSTMENT')
                                                                AND ad.asset_type = 'CIP'
                                                       )
                                              )
                                     ORDER BY
                                              fth.transaction_header_id
                            )
                            tab1
                   GROUP BY
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.bs_ENTITY
                          , tab1.bs_Account
                          , tab1.bs_COST_CENTER
                          , tab1.bs_INTERCOMPANY
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , tab1.deprn_reserve
                          , tab1.deprn_reserve_add
                          , tab1.deprn_reserve_reinst
                          , tab1.deprn_reserve_ret
                          , tab1.deprn_reserve_par_ret
                          , tab1.ytd_deprn
                          , tab1.ledger_name
                          , tab1.Functional_currency
          )
UNION ALL ---------ad_gl---
          (
                   SELECT
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.AD_ENTITY       bs_ENTITY
                          , tab1.AD_Account      bs_Account
                          , tab1.AD_COST_CENTER  bs_COST_CENTER
                          , tab1.AD_INTERCOMPANY bs_INTERCOMPANY
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , tab1.deprn_reserve                                                    beg_deprn_reserve
                            -- , 0                                                                     end_deprn_reserve
                          , SUM(tab1.deprn_reserve_add)      beg_deprn_reserve_add
                          , 0                                end_deprn_reserve_add
                          , tab1.deprn_reserve_reinst        beg_deprn_reserve_reinst
                          , 0                                end_deprn_reserve_reinst
                          , tab1.deprn_reserve_ret           beg_deprn_reserve_ret
                          , 0                                end_deprn_reserve_ret
                          , SUM(tab1.deprn_reserve_par_ret)  beg_deprn_reserve_par_ret
                          , 0                                end_deprn_reserve_par_ret
                          , tab1.ytd_deprn                   beg_ytd_deprn
                          , 0                                END_YTD_DEPRN
                          , SUM(add1)                        beg_adds
                          , 0                                end_adds
                          , SUM(ret1)                        beg_rets
                          , 0                                end_rets
                          , SUM(adjustin1) - SUM(adjustout1) beg_adjs
                          , 0                                end_adjs
                          , SUM(rein1)                       beg_reins
                          , 0                                end_reins
                          , SUM(tab1.deprn_reserve)          beg_bal
                          , 0                                end_bal
                          , tab1.ledger_name
                          , tab1.Functional_currency
                   FROM
                            (
                                     SELECT
                                              'Opening' REF
                                            , fth.asset_id
                                            , fth.transaction_header_id
                                            , ad.asset_type
                                            , ad.asset_number
                                            , fcb1.segment1    asset_class
                                            , fcb1.segment2    asset_minor
                                            , cc.segment1      bs_ENTITY
                                            , cc.segment2      bs_Account
                                            , cc.segment3      bs_COST_CENTER
                                            , cc.segment5      bs_INTERCOMPANY
                                            , wipcost.segment1 cip_ENTITY
                                            , wipcost.segment2 cip_Account
                                            , wipcost.segment3 cip_COST_CENTER
                                            , wipcost.segment5 cip_INTERCOMPANY
                                            , ccad.segment1    AD_ENTITY
                                            , ccad.segment2    AD_Account
                                            , ccad.segment3    AD_COST_CENTER
                                            , ccad.segment5    AD_INTERCOMPANY
                                            , ccexp.segment2   exp_gl
                                            , fth.transaction_type_code
                                            , (
                                                     SELECT
                                                            original_cost
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              original1
                                            , (
                                                     SELECT
                                                            date_ineffective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_ineffective
                                            , (
                                                     SELECT
                                                            date_effective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_effective
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADDITION'
                                                                                  OR transaction_type_code = 'CIP ADDITION'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective           <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              add1
                                            ,
                                              (
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                     = fth.asset_id
                                                                                                         AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                                         AND fth.date_effective           <
                                                                                                         (
                                                                                                                select
                                                                                                                       period_open_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                                       -
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                      = fth.asset_id
                                                                                                         AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                                         AND fth.date_effective            <
                                                                                                         (
                                                                                                                select
                                                                                                                       period_open_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                              )
                                              rein1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective           <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustin1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                      = fth.asset_id
                                                                                       AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective            <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustout1
                                            , nvl(
                                                   (
                                                          SELECT
                                                                 cost_retired
                                                          FROM
                                                                 fa_retirements fr1
                                                          WHERE
                                                                 fr1.asset_id                     = fth.asset_id
                                                                 AND fr1.transaction_header_id_in = fth.transaction_header_id
                                                                 AND fth.date_effective           <
                                                                 (
                                                                        select
                                                                               period_open_date
                                                                        from
                                                                               FA_DEPRN_PERIODS
                                                                        where
                                                                               BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                               and
                                                                               (
                                                                                      (
                                                                                             TRUNC(:P_date)
                                                                                      )
                                                                                      BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                               )
                                                                 )
                                                                 -- to remove
                                                                 --                            AND fr1.STATUS <> 'DELETED'
                                                  )
                                                  , 0) ret1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code = 'ADDITION'
                                                                         )
                                                                         THEN
                                                                                  (
                                                                                           case
                                                                                                    when ds.deprn_run_id is NULL
                                                                                                             then 0
                                                                                                             else ds.deprn_reserve
                                                                                           end
                                                                                  )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_add
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'REINSTATEMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       -fr.UNREVALUED_COST_RETIRED
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                                = 1
                                                                                       AND fr.asset_id                  = ds.asset_id
                                                                                       AND fr.book_type_code            = ds.book_type_code
                                                                                       AND fr.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective           <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_reinst
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'FULL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective          <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'PARTIAL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective          <
                                                                                       (
                                                                                              select
                                                                                                     period_open_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_par_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code = 'ADDITION'
                                                                         )
                                                                         THEN ds.deprn_reserve
                                                                         ELSE 0
                                                       END
                                              )
                                                           deprn_reserve
                                            , ds.ytd_deprn ytd_deprn
                                            , (
                                                     select
                                                            b.name
                                                     from
                                                            fa_book_controls a
                                                          , gl_ledgers       b
                                                     where
                                                            a.set_of_books_id  =b.ledger_id
                                                            AND book_type_code = 'MT MEX CORP'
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
                                                            AND book_type_code = 'MT MEX CORP'
                                                            and rownum         =1
                                              )
                                              Functional_currency
                                     FROM
                                              fa_transaction_headers fth
                                            , fa_books               books
                                            , fa_deprn_summary       ds
                                            , fa_additions_b         ad
                                            , fa_categories_b        fcb1
                                            , fa_asset_history       fah
                                            , fa_category_books      fcb
                                            , gl_code_combinations   cc
                                            , gl_code_combinations   wipcost
                                            , gl_code_combinations   ccad
                                            , gl_code_combinations   ccexp
                                     WHERE
                                              1                      = 1
                                              AND fth.book_type_code = 'MT MEX CORP'
                                              AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                                                                  , 'TRANSFER' )
                                              AND fth.transaction_date_entered <
                                              (
                                                     SELECT
                                                            start_date
                                                     FROM
                                                            gl_periods
                                                     WHERE
                                                            (
                                                                   (
                                                                          TRUNC(:P_date)
                                                                   )
                                                                   BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                                                            )
                                                            AND period_set_name IN ('METCO COA'
                                                                                  , 'GLOBAL COA')
                                              )
                                              AND books.asset_id               = fth.asset_id
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              AND books.date_ineffective IS NULL
                                              AND ds.asset_id                  = books.asset_id
                                              AND ds.book_type_code            = books.book_type_code
                                              AND ds.deprn_source_code         = 'DEPRN'
                                              AND ds.period_counter            =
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
                                                                                                         period_counter - 1
                                                                                                  FROM
                                                                                                         fa_deprn_periods
                                                                                                  WHERE
                                                                                                         (
                                                                                                                (
                                                                                                                       TRUNC(:P_date)
                                                                                                                )
                                                                                                                BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                         )
                                                                                                         AND book_type_code = 'MT MEX CORP'
                                                                                          )
                                                                                          , ds1.period_counter)
                                                            AND ds1.book_type_code = 'MT MEX CORP'
                                              )
                                              AND fth.book_type_code = 'MT MEX CORP'
                                              AND fth.asset_id       = ad.asset_id
                                              AND fcb1.category_id   = ad.asset_category_id
                                              AND fah.asset_id       = ad.asset_id
                                              -- AND ad.asset_type IN ( :p_asset )
                                              AND fah.book_type_code             = 'MT MEX CORP'
                                              AND fah.date_ineffective     IS NULL
                                              AND fcb.category_id                = fah.category_id
                                              AND fcb.book_type_code             = 'MT MEX CORP'
                                              AND fcb.asset_cost_account_ccid    = cc.code_combination_id
                                              AND fcb.wip_cost_account_ccid      = wipcost.code_combination_id
                                              AND fcb.deprn_expense_account_ccid = ccexp.code_combination_id
                                              AND fcb.reserve_account_ccid       = ccad.code_combination_id
                                              AND
                                              (
                                                       (
                                                                fth.transaction_type_code IN ('ADDITION'
                                                                                            ,'ADJUSTMENT'
                                                                                            ,'UNIT ADJUSTMENT'
                                                                                            ,'FULL RETIREMENT'
                                                                                            ,'PARTIAL RETIREMENT'
                                                                                            ,'REINSTATEMENT')
                                                                AND ad.asset_type = 'CAPITALIZED'
                                                       )
                                                       OR
                                                       (
                                                                fth.transaction_type_code IN ('CIP ADDITION'
                                                                                            ,'CIP ADJUSTMENT')
                                                                AND ad.asset_type = 'CIP'
                                                       )
                                              )
                                     ORDER BY
                                              fth.transaction_header_id
                            )
                            tab1
                   GROUP BY
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                          , tab1.AD_ENTITY
                          , tab1.AD_Account
                          , tab1.AD_COST_CENTER
                          , tab1.AD_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , tab1.deprn_reserve
                          , tab1.deprn_reserve_add
                          , tab1.deprn_reserve_reinst
                          , tab1.deprn_reserve_ret
                          , tab1.deprn_reserve_par_ret
                          , tab1.ytd_deprn
                          , tab1.ledger_name
                          , tab1.Functional_currency
          )
UNION ALL
          (
                   SELECT
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.AD_ENTITY       bs_ENTITY
                          , tab1.AD_Account      bs_Account
                          , tab1.AD_COST_CENTER  bs_COST_CENTER
                          , tab1.AD_INTERCOMPANY bs_INTERCOMPANY
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , 0                                                                     beg_deprn_reserve
                            -- , tab1.deprn_reserve                                                    end_deprn_reserve
                          , 0                                beg_deprn_reserve_add
                          , SUM(tab1.deprn_reserve_add)      end_deprn_reserve_add
                          , 0                                beg_deprn_reserve_reinst
                          , tab1.deprn_reserve_reinst        end_deprn_reserve_reinst
                          , 0                                beg_deprn_reserve_ret
                          , tab1.deprn_reserve_ret           end_deprn_reserve_ret
                          , 0                                beg_deprn_reserve_par_ret
                          , SUM(tab1.deprn_reserve_par_ret)  end_deprn_reserve_par_ret
                          , 0                                beg_ytd_deprn
                          , tab1.ytd_deprn                   end_ytd_deprn
                          , 0                                beg_adds
                          , SUM(add1)                        end_adds
                          , 0                                beg_rets
                          , SUM(ret1)                        end_rets
                          , 0                                beg_adjs
                          , SUM(adjustin1) - SUM(adjustout1) end_adjs
                          , 0                                beg_reins
                          , SUM(rein1)                       end_reins
                          , 0                                beg_bal
                          , SUM(tab1.deprn_reserve)          end_bal
                          , tab1.ledger_name
                          , tab1.Functional_currency
                   FROM
                            (
                                     SELECT
                                              'Closing' REF
                                            , fth.asset_id
                                            , fth.transaction_header_id
                                            , ad.asset_type
                                            , ad.asset_number
                                            , fcb1.segment1    asset_class
                                            , fcb1.segment2    asset_minor
                                            , cc.segment1      bs_ENTITY
                                            , cc.segment2      bs_Account
                                            , cc.segment3      bs_COST_CENTER
                                            , cc.segment5      bs_INTERCOMPANY
                                            , wipcost.segment1 cip_ENTITY
                                            , wipcost.segment2 cip_Account
                                            , wipcost.segment3 cip_COST_CENTER
                                            , wipcost.segment5 cip_INTERCOMPANY
                                            , ccad.segment1    AD_ENTITY
                                            , ccad.segment2    AD_Account
                                            , ccad.segment3    AD_COST_CENTER
                                            , ccad.segment5    AD_INTERCOMPANY
                                            , ccexp.segment2   exp_gl
                                            , fth.transaction_type_code
                                            , (
                                                     SELECT
                                                            original_cost
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              original1
                                            , (
                                                     SELECT
                                                            date_ineffective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_ineffective
                                            , (
                                                     SELECT
                                                            date_effective
                                                     FROM
                                                            fa_books fb1
                                                     WHERE
                                                            fb1.asset_id                     = fth.asset_id
                                                            AND fb1.book_type_code           = 'MT MEX CORP'
                                                            AND fb1.transaction_header_id_in = fth.transaction_header_id
                                              )
                                              date_effective
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADDITION'
                                                                                  OR transaction_type_code = 'CIP ADDITION'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              add1
                                            ,
                                              (
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                     = fth.asset_id
                                                                                                         AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                                         AND fth.date_effective          <=
                                                                                                         (
                                                                                                                select
                                                                                                                       period_close_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                                       -
                                                                (
                                                                         CASE
                                                                                  WHEN (
                                                                                                    transaction_type_code = 'REINSTATEMENT'
                                                                                           )
                                                                                           THEN
                                                                                           (
                                                                                                  SELECT
                                                                                                         cost
                                                                                                  FROM
                                                                                                         fa_books fb1
                                                                                                  WHERE
                                                                                                         fb1.asset_id                      = fth.asset_id
                                                                                                         AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                                         AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                                         AND fth.date_effective           <=
                                                                                                         (
                                                                                                                select
                                                                                                                       period_close_date
                                                                                                                from
                                                                                                                       FA_DEPRN_PERIODS
                                                                                                                where
                                                                                                                       BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                                       and (
                                                                                                                              (
                                                                                                                                     TRUNC(:P_date)
                                                                                                                              )
                                                                                                                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                                       )
                                                                                                         )
                                                                                           )
                                                                                           ELSE 0
                                                                         END
                                                                )
                                              )
                                              rein1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                     = fth.asset_id
                                                                                       AND fb1.book_type_code           = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustin1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code    = 'ADJUSTMENT'
                                                                                  OR transaction_type_code = 'CIP ADJUSTMENT'
                                                                         )
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       cost
                                                                                FROM
                                                                                       fa_books fb1
                                                                                WHERE
                                                                                       fb1.asset_id                      = fth.asset_id
                                                                                       AND fb1.book_type_code            = 'MT MEX CORP'
                                                                                       AND fb1.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective           <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              adjustout1
                                            , nvl(
                                                   (
                                                          SELECT
                                                                 cost_retired
                                                          FROM
                                                                 fa_retirements fr1
                                                          WHERE
                                                                 fr1.asset_id                     = fth.asset_id
                                                                 AND fr1.transaction_header_id_in = fth.transaction_header_id
                                                                 AND fth.date_effective          <=
                                                                 (
                                                                        select
                                                                               period_close_date
                                                                        from
                                                                               FA_DEPRN_PERIODS
                                                                        where
                                                                               BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                               and
                                                                               (
                                                                                      (
                                                                                             TRUNC(:P_date)
                                                                                      )
                                                                                      BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                               )
                                                                 )
                                                                 --                            AND fr1.STATUS <> 'DELETED'
                                                  )
                                                  , 0) ret1
                                            ,
                                              (
                                                       CASE
                                                                WHEN (
                                                                                  transaction_type_code = 'ADDITION'
                                                                         )
                                                                         THEN
                                                                                  (
                                                                                           case
                                                                                                    when ds.deprn_run_id is NULL
                                                                                                             then 0
                                                                                                             else ds.deprn_reserve
                                                                                           end
                                                                                  )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_add
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'REINSTATEMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       -fr.UNREVALUED_COST_RETIRED
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                                = 1
                                                                                       AND fr.asset_id                  = ds.asset_id
                                                                                       AND fr.book_type_code            = ds.book_type_code
                                                                                       AND fr.transaction_header_id_out = fth.transaction_header_id
                                                                                       AND fth.date_effective          <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_reinst
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'FULL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective         <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'PARTIAL RETIREMENT'
                                                                         THEN
                                                                         (
                                                                                SELECT
                                                                                       nvl(cost_retired, 0) - nvl(nbv_retired, 0)
                                                                                FROM
                                                                                       fa_retirements fr
                                                                                WHERE
                                                                                       1                               = 1
                                                                                       AND fr.asset_id                 = ds.asset_id
                                                                                       AND fr.book_type_code           = ds.book_type_code
                                                                                       AND fr.transaction_header_id_in = fth.transaction_header_id
                                                                                       AND fr.date_retired   IS NOT NULL
                                                                                       AND fth.date_effective         <=
                                                                                       (
                                                                                              select
                                                                                                     period_close_date
                                                                                              from
                                                                                                     FA_DEPRN_PERIODS
                                                                                              where
                                                                                                     BOOK_TYPE_CODE = 'MT MEX CORP'
                                                                                                     and (
                                                                                                            (
                                                                                                                   TRUNC(:P_date)
                                                                                                            )
                                                                                                            BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                     )
                                                                                       )
                                                                         )
                                                                         ELSE 0
                                                       END
                                              )
                                              deprn_reserve_par_ret
                                            ,
                                              (
                                                       CASE
                                                                WHEN transaction_type_code = 'ADDITION'
                                                                         THEN ds.deprn_reserve
                                                                         ELSE 0
                                                       END
                                              )
                                                           deprn_reserve
                                            , ds.ytd_deprn ytd_deprn
                                            , (
                                                     select
                                                            b.name
                                                     from
                                                            fa_book_controls a
                                                          , gl_ledgers       b
                                                     where
                                                            a.set_of_books_id  =b.ledger_id
                                                            AND book_type_code = 'MT MEX CORP'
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
                                                            AND book_type_code = 'MT MEX CORP'
                                                            and rownum         =1
                                              )
                                              Functional_currency
                                     FROM
                                              fa_transaction_headers fth
                                            , fa_books               books
                                            , fa_deprn_summary       ds
                                            , fa_additions_b         ad
                                            , fa_categories_b        fcb1
                                            , fa_asset_history       fah
                                            , fa_category_books      fcb
                                            , gl_code_combinations   cc
                                            , gl_code_combinations   wipcost
                                            , gl_code_combinations   ccad
                                            , gl_code_combinations   ccexp
                                     WHERE
                                              1                      = 1
                                              AND fth.book_type_code = 'MT MEX CORP'
                                              AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                                                                  , 'TRANSFER' )
                                              AND fth.transaction_date_entered <=
                                              (
                                                     SELECT
                                                            end_date
                                                     FROM
                                                            gl_periods
                                                     WHERE
                                                            (
                                                                   (
                                                                          TRUNC(:P_date)
                                                                   )
                                                                   BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                                                            )
                                                            AND period_set_name IN ('METCO COA'
                                                                                  , 'GLOBAL COA')
                                              )
                                              AND books.asset_id               = fth.asset_id
                                              -- AND books.book_type_code         = 'MT MEX CORP'
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              AND books.date_ineffective IS NULL
                                              AND ds.asset_id                  = books.asset_id
                                              AND ds.book_type_code            = books.book_type_code
                                              AND ds.deprn_source_code         = 'DEPRN'
                                              AND ds.period_counter            =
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
                                                                                                         (
                                                                                                                (
                                                                                                                       TRUNC(:P_date)
                                                                                                                )
                                                                                                                BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                                                                                                         )
                                                                                                         -- AND book_type_code = 'MT MEX CORP'
                                                                                                         AND books.book_type_code         = 'MT MEX CORP'
                                                                                          )
                                                                                          , ds1.period_counter)
                                                            AND ds1.book_type_code = 'MT MEX CORP'
                                              )
                                              -- AND fth.book_type_code = 'MT MEX CORP'
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              -- AND ad.asset_type IN ( :p_asset )
                                              AND fth.asset_id                   = ad.asset_id
                                              AND fcb1.category_id               = ad.asset_category_id
                                              AND fah.asset_id                   = ad.asset_id
                                              -- AND fah.book_type_code             = 'MT MEX CORP'
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              AND fah.date_ineffective     IS NULL
                                              AND fcb.category_id                = fah.category_id
                                              -- AND fcb.book_type_code             = 'MT MEX CORP'
                                              AND books.book_type_code         = 'MT MEX CORP'
                                              AND fcb.asset_cost_account_ccid    = cc.code_combination_id
                                              AND fcb.wip_cost_account_ccid      = wipcost.code_combination_id
                                              AND fcb.deprn_expense_account_ccid = ccexp.code_combination_id
                                              AND fcb.reserve_account_ccid       = ccad.code_combination_id
                                              AND
                                              (
                                                       (
                                                                fth.transaction_type_code IN ('ADDITION'
                                                                                            ,'ADJUSTMENT'
                                                                                            ,'UNIT ADJUSTMENT'
                                                                                            ,'FULL RETIREMENT'
                                                                                            ,'PARTIAL RETIREMENT'
                                                                                            ,'REINSTATEMENT')
                                                                AND ad.asset_type = 'CAPITALIZED'
                                                       )
                                                       OR
                                                       (
                                                                fth.transaction_type_code IN ('CIP ADDITION'
                                                                                            ,'CIP ADJUSTMENT')
                                                                AND ad.asset_type = 'CIP'
                                                       )
                                              )
                                     ORDER BY
                                              fth.transaction_header_id
                            )
                            tab1
                   GROUP BY
                            tab1.REF
                          , tab1.asset_class
                          , tab1.asset_minor
                          , tab1.asset_number
                          , tab1.asset_id
                          , tab1.asset_type
                          , tab1.AD_ENTITY
                          , tab1.AD_Account
                          , tab1.AD_COST_CENTER
                          , tab1.AD_INTERCOMPANY
                          , tab1.cip_ENTITY
                          , tab1.cip_Account
                          , tab1.cip_COST_CENTER
                          , tab1.cip_INTERCOMPANY
                            -- , tab1.ad_gl
                          , tab1.exp_gl
                            -- , tab1.deprn_reserve
                          , tab1.deprn_reserve_add
                          , tab1.deprn_reserve_reinst
                          , tab1.deprn_reserve_ret
                          , tab1.deprn_reserve_par_ret
                          , tab1.ytd_deprn
                          , tab1.ledger_name
                          , tab1.Functional_currency
          )
       ) tab2
GROUP BY
          ledger_name
        ,
          (
                    CASE
                              WHEN tab2.asset_type = 'CIP'
                                        THEN tab2.cip_Account
                                        ELSE tab2.bs_Account
                    END
          )
        ,
          (
                    CASE
                              WHEN tab2.asset_type = 'CIP'
                                        THEN tab2.cip_ENTITY
                                        ELSE tab2.bs_ENTITY
                    END
          )
        ,
          (
                    CASE
                              WHEN tab2.asset_type = 'CIP'
                                        THEN tab2.cip_COST_CENTER
                                        ELSE tab2.bs_COST_CENTER
                    END
          )
        ,
          (
                    CASE
                              WHEN tab2.asset_type = 'CIP'
                                        THEN tab2.cip_INTERCOMPANY
                                        ELSE tab2.bs_INTERCOMPANY
                    END
          )
        , Functional_currency
ORDER BY
          1