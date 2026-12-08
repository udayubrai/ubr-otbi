-- ============================================================
-- REPORT  : Adjustments Bank Statements (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADJUSTMENTS, FA_ASSET_HISTORY, FA_BOOKS, FA_CATEGORIES_B, FA_CATEGORY_BOOKS, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, GL_CODE_COMBINATIONS, GL_PERIODS
-- PARAMS  : :P_ASSET, :P_BOOK, :P_FROM_PERIOD, :P_PERIOD, :P_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 643.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Header
****************************************************************************************
Report Name: FFA001-Cohu-Asset Movement Schedule
Changes:
_____________________________________________________________
Ver. Date          DESCRIPTION          by                        Ticket#       Requester
_____________________________________________________________
1.0                    Creation of report     Stefan Kassovic CR284176 Franz Keller
2.0 20-Jan-21  Incorrect Amount      Stefan kassovic  SR715765  Alberto Bisson
_____________________________________________________________
-- CR717649 21 Jan 2022 KFPANG
***************************************************************************************
*/
SELECT
  tab2.asset_class
, tab2.asset_minor
, tab2.asset_number
, tab2.asset_id
,
  (
    CASE
      WHEN tab2.asset_type = 'CIP'
        THEN tab2.cip_gl
        ELSE tab2.bs_gl
    END
  )
  bs_gl
, tab2.ad_gl
, tab2.exp_gl
, SUM(beg_bal)                                  beg_bal1
, SUM(end_adds)  - SUM(beg_adds)                 adds1
,                - SUM(end_rets) + SUM(beg_rets) rets1
, SUM(end_adjs)  - SUM(beg_adjs)                 ADJS1
, SUM(end_reins) - SUM(beg_reins)                REINS1
, SUM(end_bal)                                   end_bal1
, SUM(BEG_DEPRN_RESERVE)                         beg_dep_res1
, nvl(
       (
         SELECT
           SUM
             (
               case
                 when DEBIT_CREDIT_FLAG = 'CR'
                   then -adjustment_amount
                   else adjustment_amount
               end
             )
         FROM
           fa_adjustments
         WHERE
           asset_id             = tab2.asset_id
           AND book_type_code   = :p_book
           AND source_type_code = 'DEPRECIATION'
           AND adjustment_type  = 'EXPENSE'
           AND period_counter_created BETWEEN
                                              (
                                                SELECT
                                                  MAX(period_counter)
                                                FROM
                                                  fa_deprn_periods
                                                WHERE
                                                  fiscal_year        = :p_year
                                                  AND period_num     = :p_from_period
                                                  AND book_type_code = :p_book
           )
           AND
           (
             SELECT
               MIN(period_counter)
             FROM
               fa_deprn_periods
             WHERE
               fiscal_year        = :p_year
               AND period_num     = :p_period
               AND book_type_code = :p_book
           )
      )
      , 0) deprn_adj
, nvl(
       (
         SELECT
           SUM(DEPRN_AMOUNT - DEPRN_ADJUSTMENT_AMOUNT)
         FROM
           fa_deprn_summary
         WHERE
           asset_id              = tab2.asset_id
           AND book_type_code    = :p_book
           AND deprn_source_code = 'DEPRN'
           AND period_counter BETWEEN
                                      (
                                        SELECT
                                          MAX(period_counter)
                                        FROM
                                          fa_deprn_periods
                                        WHERE
                                          fiscal_year        = :p_year
                                          AND period_num     = :p_from_period
                                          AND book_type_code = :p_book
           )
           AND
           (
             SELECT
               MIN(period_counter)
             FROM
               fa_deprn_periods
             WHERE
               fiscal_year        = :p_year
               AND period_num     = :p_period
               AND book_type_code = :p_book
           )
      )
      , 0)                                                     dep_res1_add
, - SUM(end_deprn_reserve_reinst - beg_deprn_reserve_reinst)   dep_res1_reinst
, - SUM(end_deprn_reserve_ret - beg_deprn_reserve_ret)         dep_res1_ret
, - SUM(end_deprn_reserve_par_ret - beg_deprn_reserve_par_ret) dep_res1_par_ret
, SUM(end_deprn_reserve)                                       end_dep_res1
, SUM(beg_ytd_deprn)                                           beg_ytd_deprn1
, SUM(end_ytd_deprn)                                           end_ytd_deprn1
, SUM(beg_bal - beg_deprn_reserve)                             beg_nbv
, SUM(end_bal - end_deprn_reserve)                             end_nbv
FROM
  (
  (
    SELECT
      tab1.REF
    , tab1.asset_class
    , tab1.asset_minor
    , tab1.asset_number
    , tab1.asset_id
    , tab1.asset_type
    , tab1.bs_gl
    , tab1.cip_gl
    , tab1.ad_gl
    , tab1.exp_gl
    , tab1.deprn_reserve                                                    beg_deprn_reserve
    , 0                                                                     end_deprn_reserve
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
        , cc.segment2      bs_gl
        , wipcost.segment2 cip_gl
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
              AND fb1.book_type_code           = :p_book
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
              AND fb1.book_type_code           = :p_book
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
              AND fb1.book_type_code           = :p_book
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
                    AND fb1.book_type_code           = :p_book
                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                    AND fth.date_effective           <
                    (
                      select
                        period_open_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
                        AND fb1.book_type_code           = :p_book
                        AND fb1.transaction_header_id_in = fth.transaction_header_id
                        AND fth.date_effective           <
                        (
                          select
                            period_open_date
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE  = :P_BOOK
                            AND fiscal_year = :p_year
                            AND period_num  = :p_from_period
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
                        AND fb1.book_type_code            = :p_book
                        AND fb1.transaction_header_id_out = fth.transaction_header_id
                        AND fth.date_effective            <
                        (
                          select
                            period_open_date
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE  = :P_BOOK
                            AND fiscal_year = :p_year
                            AND period_num  = :p_from_period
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
                    AND fb1.book_type_code           = :p_book
                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                    AND fth.date_effective           <
                    (
                      select
                        period_open_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
                    AND fb1.book_type_code            = :p_book
                    AND fb1.transaction_header_id_out = fth.transaction_header_id
                    AND fth.date_effective            <
                    (
                      select
                        period_open_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
                       BOOK_TYPE_CODE  = :P_BOOK
                       AND fiscal_year = :p_year
                       AND period_num  = :p_from_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_from_period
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
          AND fth.book_type_code = :p_book
          AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                              , 'TRANSFER' )
          AND fth.transaction_date_entered <
          /*( select period_open_date
          from FA_DEPRN_PERIODS
          where
          BOOK_TYPE_CODE = :P_BOOK
          AND fiscal_year = :p_year
          AND period_num = :p_from_period )
          */
          (
            SELECT
              start_date
            FROM
              gl_periods
            WHERE
              period_year         = :p_year
              AND period_num      = :p_from_period
              AND period_set_name = 'COHU GLOBAL CAL'
          )
          AND books.asset_id               = fth.asset_id
          AND books.book_type_code         = :p_book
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
                                                 fiscal_year        = :p_year
                                                 AND period_num     = :p_from_period
                                                 AND book_type_code = :p_book
                                            )
                                            , ds1.period_counter)
              AND ds1.book_type_code = :p_book
          )
          AND fth.book_type_code = :p_book
          AND fth.asset_id       = ad.asset_id
          AND fcb1.category_id   = ad.asset_category_id
          AND fah.asset_id       = ad.asset_id
          AND ad.asset_type IN ( :p_asset )
          AND fah.book_type_code             = :p_book
          AND fah.date_ineffective     IS NULL
          AND fcb.category_id                = fah.category_id
          AND fcb.book_type_code             = :p_book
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
    , tab1.bs_gl
    , tab1.cip_gl
    , tab1.ad_gl
    , tab1.exp_gl
    , tab1.deprn_reserve
    , tab1.deprn_reserve_add
    , tab1.deprn_reserve_reinst
    , tab1.deprn_reserve_ret
    , tab1.deprn_reserve_par_ret
    , tab1.ytd_deprn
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
    , tab1.bs_gl
    , tab1.cip_gl
    , tab1.ad_gl
    , tab1.exp_gl
    , 0                                                                     beg_deprn_reserve
    , tab1.deprn_reserve                                                    end_deprn_reserve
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
        , cc.segment2      bs_gl
        , wipcost.segment2 cip_gl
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
              AND fb1.book_type_code           = :p_book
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
              AND fb1.book_type_code           = :p_book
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
              AND fb1.book_type_code           = :p_book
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
                    AND fb1.book_type_code           = :p_book
                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                    AND fth.date_effective          <=
                    (
                      select
                        period_close_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
                        AND fb1.book_type_code           = :p_book
                        AND fb1.transaction_header_id_in = fth.transaction_header_id
                        AND fth.date_effective          <=
                        (
                          select
                            period_close_date
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE  = :P_BOOK
                            AND fiscal_year = :p_year
                            AND period_num  = :p_period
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
                        AND fb1.book_type_code            = :p_book
                        AND fb1.transaction_header_id_out = fth.transaction_header_id
                        AND fth.date_effective           <=
                        (
                          select
                            period_close_date
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE  = :P_BOOK
                            AND fiscal_year = :p_year
                            AND period_num  = :p_period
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
                    AND fb1.book_type_code           = :p_book
                    AND fb1.transaction_header_id_in = fth.transaction_header_id
                    AND fth.date_effective          <=
                    (
                      select
                        period_close_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
                    AND fb1.book_type_code            = :p_book
                    AND fb1.transaction_header_id_out = fth.transaction_header_id
                    AND fth.date_effective           <=
                    (
                      select
                        period_close_date
                      from
                        FA_DEPRN_PERIODS
                      where
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
                       BOOK_TYPE_CODE  = :P_BOOK
                       AND fiscal_year = :p_year
                       AND period_num  = :p_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
                        BOOK_TYPE_CODE  = :P_BOOK
                        AND fiscal_year = :p_year
                        AND period_num  = :p_period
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
          AND fth.book_type_code = :p_book
          AND fth.transaction_type_code NOT IN ( 'TRANSFER IN'
                                              , 'TRANSFER' )
          AND fth.transaction_date_entered <=
          /*( select period_close_date
          from FA_DEPRN_PERIODS
          where
          BOOK_TYPE_CODE = :P_BOOK
          AND fiscal_year = :p_year
          AND period_num = :p_period )
          */
          (
            SELECT
              end_date
            FROM
              gl_periods
            WHERE
              period_year         = :p_year
              AND period_num      = :p_period
              AND period_set_name = 'COHU GLOBAL CAL'
          )
          AND books.asset_id               = fth.asset_id
          AND books.book_type_code         = :p_book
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
                                                 fiscal_year        = :p_year
                                                 AND period_num     = :p_period
                                                 AND book_type_code = :p_book
                                            )
                                            , ds1.period_counter)
              AND ds1.book_type_code = :p_book
          )
          AND fth.book_type_code = :p_book
          AND ad.asset_type IN ( :p_asset )
          AND fth.asset_id                   = ad.asset_id
          AND fcb1.category_id               = ad.asset_category_id
          AND fah.asset_id                   = ad.asset_id
          AND fah.book_type_code             = :p_book
          AND fah.date_ineffective     IS NULL
          AND fcb.category_id                = fah.category_id
          AND fcb.book_type_code             = :p_book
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
    , tab1.bs_gl
    , tab1.cip_gl
    , tab1.ad_gl
    , tab1.exp_gl
    , tab1.deprn_reserve
    , tab1.deprn_reserve_add
    , tab1.deprn_reserve_reinst
    , tab1.deprn_reserve_ret
    , tab1.deprn_reserve_par_ret
    , tab1.ytd_deprn
  )
  ) tab2
  --WHERE     tab2.asset_class = 'Hardware'
  --Where tab2.asset_number = :p_asset_number
  --Where tab2.asset_number = '300-4001164'
GROUP BY
  tab2.asset_class
, tab2.asset_minor
, tab2.asset_number
, tab2.asset_id
,
  (
    CASE
      WHEN tab2.asset_type = 'CIP'
        THEN tab2.cip_gl
        ELSE tab2.bs_gl
    END
  )
, tab2.ad_gl
, tab2.exp_gl
ORDER BY
  tab2.asset_class
, tab2.asset_number