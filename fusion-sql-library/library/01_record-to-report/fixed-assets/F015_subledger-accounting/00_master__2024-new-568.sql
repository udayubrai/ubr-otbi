-- ============================================================
-- REPORT  : Subledger Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_ASSET_INVOICES, FA_BOOKS, FA_CONVENTION_TYPES, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_MC_BOOKS, FA_MC_DEPRN_SUMMARY, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGERS, XLA_AE_HEADERS, XLA_AE_LINES
-- PARAMS  : :ASSET_NUMBER_FROM, :ASSET_NUMBER_TO, :P_ASSET_BOOK_TYPE, :P_PERIOD_NAME, :P_RETIRED_FLAG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 568.sql (last saved 2026-11-13)
-- FAMILY  : F015 (master)
-- TAGS    : subledger, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT t2.*,
       CASE
         WHEN depreciation_01 != 'null' THEN
          (nvl(depreciation_01,
               0) + nvl(depreciation_02,
                         0) + nvl(depreciation_03,
                                   0) + nvl(depreciation_04,
                                             0) + nvl(depreciation_05,
                                                       0) + nvl(depreciation_06,
                                                                 0) + nvl(depreciation_07,
                                                                           0) +
          nvl(depreciation_08,
               0) + nvl(depreciation_09,
                         0) + nvl(depreciation_10,
                                   0) + nvl(depreciation_11,
                                             0) + nvl(depreciation_12,
                                                       0))
         ELSE
          0
       END AS ytd_depreciation,
       CASE
         WHEN witten_off_01 != 'null' THEN
          (nvl(witten_off_01,
               0) + nvl(witten_off_02,
                         0) + nvl(witten_off_03,
                                   0) + nvl(witten_off_04,
                                             0) + nvl(witten_off_05,
                                                       0) + nvl(witten_off_06,
                                                                 0) + nvl(witten_off_07,
                                                                           0) +
          nvl(witten_off_08,
               0) + nvl(witten_off_09,
                         0) + nvl(witten_off_10,
                                   0) + nvl(witten_off_11,
                                             0) + nvl(witten_off_12,
                                                       0))
         ELSE
          0
       END AS ytd_witten_off
  FROM (SELECT t.*,
               t.life_in_months - t.depreciated_months AS remain_months,
               t.current_cost - net_book_value_a AS net_book_value,
               --所需期间当年各月份判断
               /*Balance Begin------------------------------------------*/
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 1 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.ENTERED_CR,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     XLA_AE_LINES     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.ACCOUNTING_DATE,
                                             'YYYY-MM') <= t.fiscal_year || '-01'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-01'),
                                       0))
               END AS balance_01,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 2 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-02'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-02'),
                                       0))
               END AS balance_02,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 3 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-03'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-03'),
                                       0))
               END AS balance_03,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 4 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-04'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-04'),
                                       0))
               END AS balance_04,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 5 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-05'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-05'),
                                       0))
               END AS balance_05,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 6 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-06'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-06'),
                                       0))
               END AS balance_06,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 7 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-07'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-07'),
                                       0))
               END AS balance_07,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 8 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-08'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-08'),
                                       0))
               END AS balance_08,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 9 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-09'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-09'),
                                       0))
               END AS balance_09,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 10 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-10'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-10'),
                                       0))
               END AS balance_10,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 11 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-11'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-11'),
                                       0))
               END AS balance_11,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 12 THEN
                  NULL
                 ELSE
                  to_char(nvl((SELECT SUM(nvl(xal.entered_cr,
                                             0)) - SUM(nvl(xal.entered_dr,
                                                           0))
                                FROM fa_deprn_summary fads,
                                     xla_ae_headers   xah,
                                     xla_ae_lines     xal
                               WHERE fads.asset_id = t.asset_id
                                 AND fads.book_type_code = t.book_type_code
                                 AND xah.ae_header_id = xal.ae_header_id
                                 AND fads.event_id = xah.event_id
                                 AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                 AND to_char(xal.accounting_date,
                                             'YYYY-MM') <= t.fiscal_year || '-12'),
                              0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                      0)) - SUM(nvl(xal.entered_dr,
                                                                    0))
                                         FROM fa_transaction_headers fth,
                                              xla_ae_headers         xah,
                                              xla_ae_lines           xal
                                        WHERE fth.event_id = xah.event_id
                                          AND xah.ae_header_id = xal.ae_header_id
                                          AND fth.asset_id = t.asset_id
                                          AND fth.book_type_code = t.book_type_code
                                          AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                          AND to_char(xal.accounting_date,
                                                      'YYYY-MM') <= t.fiscal_year || '-12'),
                                       0))
               END AS balance_12,
               /*Balance End------------------------------------------*/
               /*Depreciation Begin------------------------------------------*/
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 1 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-01') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-01') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-01') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-01') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-01') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-01') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_01,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 2 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-02') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-02') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-02') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-02') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-02') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-02') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_02,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 3 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-03') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-03') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-03') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-03') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-03') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-03') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_03,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 4 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-04') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-04') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-04') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-04') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-04') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-04') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_04,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 5 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-05') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-05') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-05') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-05') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-05') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-05') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_05,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 6 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-06') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-06') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-06') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-06') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-06') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-06') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_06,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 7 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-07') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-07') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-07') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-07') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-07') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-07') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_07,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 8 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-08') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-08') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-08') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-08') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-08') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-08') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_08,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 9 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-09') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-09') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-09') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-09') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-09') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-09') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_09,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 10 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-10') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-10') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-10') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-10') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-10') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-10') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_10,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 11 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-11') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-11') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-11') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-11') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-11') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-11') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_11,
               CASE
                 WHEN depreciation = 'null' THEN
                  'null'
                 WHEN t.period_num < 12 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(depreciation,
                                           t.fiscal_year || '-12') > 0 THEN
                                 to_number(substr(substr(depreciation || '/',
                                                         instr(depreciation || '/',
                                                               t.fiscal_year || '-12') + 8),
                                                  1,
                                                  instr(substr(depreciation || '/',
                                                               instr(depreciation || '/',
                                                                     t.fiscal_year || '-12') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(depreciation_txn,
                                                    t.fiscal_year || '-12') > 0 THEN
                                          to_number(substr(substr(depreciation_txn || '/',
                                                                  instr(depreciation_txn || '/',
                                                                        t.fiscal_year || '-12') + 8),
                                                           1,
                                                           instr(substr(depreciation_txn || '/',
                                                                        instr(depreciation_txn || '/',
                                                                              t.fiscal_year || '-12') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS depreciation_12,
               /*Depreciation End------------------------------------------*/
               /*Witten-off Begin------------------------------------------*/
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 1 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-01') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-01') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-01') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-01') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-01') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-01') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_01,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 2 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-02') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-02') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-02') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-02') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-02') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-02') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_02,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 3 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-03') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-03') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-03') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-03') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-03') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-03') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_03,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 4 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-04') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-04') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-04') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-04') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-04') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-04') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_04,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 5 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-05') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-05') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-05') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-05') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-05') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-05') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_05,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 6 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-06') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-06') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-06') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-06') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-06') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-06') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_06,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 7 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-07') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-07') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-07') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-07') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-07') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-07') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_07,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 8 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-08') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-08') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-08') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-08') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-08') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-08') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_08,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 9 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-09') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-09') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-09') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-09') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-09') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-09') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_09,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 10 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-10') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-10') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-10') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-10') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-10') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-10') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_10,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 11 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-11') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-11') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-11') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-11') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-11') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-11') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_11,
               CASE
                 WHEN witten_off = 'null' THEN
                  'null'
                 WHEN t.period_num < 12 THEN
                  NULL
                 ELSE
                  to_char(nvl(CASE
                                WHEN instr(witten_off,
                                           t.fiscal_year || '-12') > 0 THEN
                                 to_number(substr(substr(witten_off || '/',
                                                         instr(witten_off || '/',
                                                               t.fiscal_year || '-12') + 8),
                                                  1,
                                                  instr(substr(witten_off || '/',
                                                               instr(witten_off || '/',
                                                                     t.fiscal_year || '-12') + 8),
                                                        '/') - 1))
                              END,
                              0) + nvl(CASE
                                         WHEN instr(witten_off_txn,
                                                    t.fiscal_year || '-12') > 0 THEN
                                          to_number(substr(substr(witten_off_txn || '/',
                                                                  instr(witten_off_txn || '/',
                                                                        t.fiscal_year || '-12') + 8),
                                                           1,
                                                           instr(substr(witten_off_txn || '/',
                                                                        instr(witten_off_txn || '/',
                                                                              t.fiscal_year || '-12') + 8),
                                                                 '/') - 1))
                                       END,
                                       0))
               END AS witten_off_12
        /*Witten-off End------------------------------------------*/
          FROM (SELECT fa.asset_id,
                       fa.asset_number,
                       fa.asset_type,
                       fa.serial_number,
                       fa.tag_number,
                       fa.description,
                       fa.attribute_category_code AS attribute_category_code,
                       fa.attribute_category_code AS attribute_category_code_display,
                       fa.asset_key_ccid,
                       fa.manufacturer_name,
                       fa.model_number,
                       fdh.units_assigned,
                       (fl.segment1 || '-' || fl.segment2 || '-' || fl.segment3 || '-' || fl.segment4) AS location,
                       fb.book_type_code,
                       (SELECT fai.po_number
                          FROM fa_asset_invoices fai
                         WHERE fai.asset_id = fa.asset_id
                           AND rownum = 1) po_number,
                       (SELECT fai.vendor_name
                          FROM fa_asset_invoices fai
                         WHERE fai.asset_id = fa.asset_id
                           AND rownum = 1) vendor_name,
                       gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' ||
                       gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12 AS dep_expense_acct,
                       ((SELECT decode(gcc.segment2,
                                       0,
                                       '',
                                       ffvv.description) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment2
                            AND rownum = 1) || '.' || (SELECT decode(gcc.segment3,
                                                                      0,
                                                                      '',
                                                                      ffvv.description) AS description2
                                                          FROM fnd_flex_value_sets ffvs,
                                                               fnd_flex_values_vl  ffvv
                                                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                                                           AND ffvv.enabled_flag = 'Y'
                                                           AND ffvv.flex_value = gcc.segment3
                                                           AND rownum = 1) || '.' ||
                       (SELECT (CASE
                                  WHEN ffvv.description = 'Default' THEN
                                   ''
                                  ELSE
                                   ffvv.description
                                END) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment4
                            AND rownum = 1) || '.' || (SELECT (CASE
                                                                 WHEN ffvv.description = 'Default' THEN
                                                                  ''
                                                                 ELSE
                                                                  ffvv.description
                                                               END) AS description2
                                                          FROM fnd_flex_value_sets ffvs,
                                                               fnd_flex_values_vl  ffvv
                                                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                                                           AND ffvv.enabled_flag = 'Y'
                                                           AND ffvv.flex_value = gcc.segment5
                                                           AND rownum = 1) || '.' ||
                       (SELECT (CASE
                                  WHEN ffvv.description = 'Default' THEN
                                   ''
                                  ELSE
                                   ffvv.description
                                END) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment6
                            AND rownum = 1) || '.' || (SELECT (CASE
                                                                 WHEN ffvv.description = 'Default' THEN
                                                                  ''
                                                                 ELSE
                                                                  ffvv.description
                                                               END) description2
                                                          FROM fnd_flex_value_sets ffvs,
                                                               fnd_flex_values_vl  ffvv
                                                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                                                           AND ffvv.enabled_flag = 'Y'
                                                           AND ffvv.flex_value = gcc.segment7
                                                           AND rownum = 1) || '.' ||
                       (SELECT (CASE
                                  WHEN ffvv.description = 'Default' THEN
                                   ''
                                  ELSE
                                   ffvv.description
                                END) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment8
                            AND rownum = 1) || '.' || (SELECT (CASE
                                                                 WHEN ffvv.description = 'Default' THEN
                                                                  ''
                                                                 ELSE
                                                                  ffvv.description
                                                               END) AS description2
                                                          FROM fnd_flex_value_sets ffvs,
                                                               fnd_flex_values_vl  ffvv
                                                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                                                           AND ffvv.enabled_flag = 'Y'
                                                           AND ffvv.flex_value = gcc.segment9
                                                           AND rownum = 1) || '.' ||
                       (SELECT (CASE
                                  WHEN ffvv.description = 'Default' THEN
                                   ''
                                  ELSE
                                   ffvv.description
                                END) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment10
                            AND rownum = 1) || '.' || (SELECT (CASE
                                                                 WHEN ffvv.description = 'Default' THEN
                                                                  ''
                                                                 ELSE
                                                                  ffvv.description
                                                               END) AS description2
                                                          FROM fnd_flex_value_sets ffvs,
                                                               fnd_flex_values_vl  ffvv
                                                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                                                           AND ffvv.enabled_flag = 'Y'
                                                           AND ffvv.flex_value = gcc.segment11
                                                           AND rownum = 1) || '.' ||
                       (SELECT (CASE
                                  WHEN ffvv.description = 'Default' THEN
                                   ''
                                  ELSE
                                   ffvv.description
                                END) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                fnd_flex_values_vl  ffvv
                          WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                            AND ffvv.enabled_flag = 'Y'
                            AND ffvv.flex_value = gcc.segment12
                            AND rownum = 1)) dep_expense_acct_desc,
                       mth.method_code,
                       mth.life_in_months,
                       fct.prorate_convention_code,
                       to_char(fb.date_placed_in_service,
                               'yyyy-MM-dd') AS date_placed_in_service,
                       
                       nvl(fbm.original_cost,
                           fb.original_cost) AS original_cost,
                       --是否为当前期间，是则取最新记录的cost
                       CASE
                         WHEN (SELECT COUNT(*)
                                 FROM fa_deprn_periods dp
                                WHERE dp.book_type_code = fb.book_type_code
                                  AND dp.period_name = :p_period_name
                                  AND dp.period_close_date IS NULL) = 1 THEN
                          (SELECT cost
                             FROM (SELECT fmb.cost
                                     FROM fa_books fmb
                                    WHERE fmb.asset_id = fa.asset_id
                                      AND fmb.book_type_code = fb.book_type_code
                                    ORDER BY fmb.transaction_header_id_in DESC)
                            WHERE rownum = 1)
                         ELSE
                          CASE
                            WHEN (SELECT COUNT(*) --是否同一天，同一天按事务ID排序取最大
                                    FROM (SELECT DISTINCT trunc(fmb.date_effective)
                                            FROM fa_books fmb
                                           WHERE fmb.asset_id = fa.asset_id
                                             AND fmb.book_type_code = fb.book_type_code
                                             AND fmb.date_effective <= (SELECT nvl(dp.period_close_date,
                                                                                   dp.calendar_period_close_date + 7)
                                                                          FROM fa_deprn_periods dp
                                                                         WHERE dp.book_type_code = fb.book_type_code
                                                                           AND dp.period_name = :p_period_name)
                                          
                                          )) = 1 THEN
                             (SELECT cost
                                FROM (SELECT fmb.cost
                                        FROM fa_books fmb
                                       WHERE fmb.asset_id = fa.asset_id
                                         AND fmb.book_type_code = fb.book_type_code
                                         AND fmb.date_effective <= (SELECT nvl(dp.period_close_date,
                                                                               dp.calendar_period_close_date + 7)
                                                                      FROM fa_deprn_periods dp
                                                                     WHERE dp.book_type_code = fb.book_type_code
                                                                       AND dp.period_name = :p_period_name)
                                       ORDER BY fmb.transaction_header_id_in DESC)
                               WHERE rownum = 1)
                            ELSE
                             (SELECT cost -- Task#27884 Update by @person For 修改取值逻辑，根据参数期间取值
                                FROM (SELECT fmb.cost
                                        FROM fa_books fmb
                                       WHERE fmb.asset_id = fa.asset_id
                                         AND fmb.book_type_code = fb.book_type_code
                                         AND fmb.date_effective <= (SELECT nvl(dp.period_close_date,
                                                                               dp.calendar_period_close_date + 7)
                                                                      FROM fa_deprn_periods dp
                                                                     WHERE dp.book_type_code = fb.book_type_code
                                                                       AND dp.period_name = :p_period_name)
                                       ORDER BY fmb.date_effective           DESC,
                                                fmb.transaction_header_id_in DESC)
                               WHERE rownum = 1)
                          END
                       END AS current_cost,
                       nvl(fbm.salvage_value,
                           fb.salvage_value) AS salvage_value,
                       nvl(fbm.percent_salvage_value,
                           fb.percent_salvage_value) AS percent_salvage_value,
                       to_char(fb.prorate_date,
                               'yyyy-mm-dd') AS prorate_date,
                       (CASE
                         WHEN fdsm.ytd_deprn IS NOT NULL
                              AND fdsm.ytd_deprn != '0' THEN
                          fdsm.ytd_deprn
                         WHEN fdsm.ytd_deprn IS NOT NULL
                              AND fdsm.ytd_deprn = '0' THEN
                          round(fds.ytd_deprn * (SELECT r.conversion_rate
                                                   FROM gl_daily_rates r,
                                                        gl_ledgers     gl
                                                  WHERE gl.ledger_id = fdsm.set_of_books_id
                                                    AND r.from_currency = 'CNY'
                                                    AND r.to_currency = gl.currency_code
                                                    AND r.conversion_type = 'Corporate'
                                                    AND trunc(r.conversion_date) = trunc(fbm.date_placed_in_service)),
                                2)
                         ELSE
                         --fds.ytd_deprn Task#27674 跨年折旧取值修改 @person 20220414
                         --如果当前期间为空，就取当年最新的YTD：比如4月份没有折旧，就取3月份的YTD。如果是去年就已经不做折旧，那当前区间的YTD就是0
                          nvl((SELECT fbs.ytd_deprn
                                FROM fa_deprn_summary fbs
                               WHERE fbs.asset_id = fa.asset_id
                                 AND fbs.book_type_code = fb.book_type_code
                                 AND fbs.period_counter = (SELECT dp.period_counter
                                                             FROM fa_deprn_periods dp
                                                            WHERE dp.book_type_code = fb.book_type_code
                                                              AND dp.period_name = :p_period_name)),
                              nvl((SELECT ytd_deprn
                                    FROM (SELECT fbs.ytd_deprn
                                            FROM fa_deprn_summary fbs
                                           WHERE fbs.asset_id = fa.asset_id
                                             AND fbs.book_type_code = fb.book_type_code
                                             AND EXISTS (SELECT 1
                                                    FROM fa_deprn_periods dp
                                                   WHERE dp.book_type_code = fb.book_type_code
                                                     AND dp.period_counter = fbs.period_counter
                                                     AND dp.fiscal_year = substr(:p_period_name,
                                                                                 instr(:p_period_name,
                                                                                       '-') + 1,
                                                                                 4))
                                          
                                           ORDER BY fbs.period_counter DESC)
                                   WHERE rownum = 1),
                                  0))
                       END) ytd_deprn,
                       (CASE
                         WHEN fdsm.deprn_reserve IS NOT NULL
                              AND fdsm.deprn_reserve != '0' THEN
                          fdsm.deprn_reserve
                         WHEN fdsm.deprn_reserve IS NOT NULL
                              AND fdsm.deprn_reserve = '0' THEN
                          round(fds.deprn_reserve * (SELECT r.conversion_rate
                                                       FROM gl_daily_rates r,
                                                            gl_ledgers     gl
                                                      WHERE gl.ledger_id = fdsm.set_of_books_id
                                                        AND r.from_currency = 'CNY'
                                                        AND r.to_currency = gl.currency_code
                                                        AND r.conversion_type = 'Corporate'
                                                        AND trunc(r.conversion_date) = trunc(fbm.date_placed_in_service)),
                                2)
                         ELSE
                          fds.deprn_reserve
                       END) deprn_reserve,
                       nvl(fdsm.impairment_reserve,
                           fds.impairment_reserve) impairment_reserve,
                       (SELECT nvl(fdsm1.deprn_amount,
                                   fds1.deprn_amount)
                          FROM fa_deprn_summary    fds1,
                               fa_mc_deprn_summary fdsm1
                         WHERE fdsm1.asset_id(+) = fds1.asset_id
                           AND fdsm1.book_type_code(+) = fds1.book_type_code
                           AND fds1.book_type_code = fds.book_type_code
                           AND fds1.asset_id = fds.asset_id
                           AND (fds1.deprn_run_date = (SELECT MAX(fds2.deprn_run_date)
                                                         FROM fa_deprn_summary fds2
                                                        WHERE fds2.book_type_code = fds1.book_type_code
                                                          AND fds2.asset_id = fds1.asset_id
                                                          AND fds2.deprn_run_date <= nvl(fdp.period_close_date,
                                                                                         SYSDATE)) OR fds1.deprn_run_date IS NULL)
                           AND (fdsm1.deprn_run_date = (SELECT MAX(fds3.deprn_run_date)
                                                          FROM fa_mc_deprn_summary fds3
                                                         WHERE fds3.book_type_code = fdsm1.book_type_code
                                                           AND fds3.asset_id = fdsm1.asset_id
                                                           AND fds3.deprn_run_date <= nvl(fdp.period_close_date,
                                                                                          SYSDATE)) OR fdsm1.deprn_run_date IS NULL)
                           AND EXISTS (SELECT 1
                                  FROM fa_deprn_periods fdp1
                                 WHERE fdp1.period_counter = fds1.period_counter
                                   AND fdp1.period_name = :p_period_name)
                           AND rownum = 1) deprn_amount,
                       fds.deprn_source_code,
                       (CASE
                         WHEN nvl(fbm.cost,
                                  fb.cost) = 0 THEN
                          (SELECT date_retired ----ITSD-88759 @person 20230809 Update for 全部报废后恢复再报废，存在两条全部报废记录导致返回多行
                             FROM (SELECT to_char(far.date_retired,
                                                  'yyyy-MM-dd') AS date_retired
                                     FROM fa_retirements         far,
                                          fa_transaction_headers fth
                                    WHERE fa.asset_id = far.asset_id
                                      AND fa.asset_id = fth.asset_id
                                      AND fth.transaction_header_id = far.transaction_header_id_in
                                      AND fb.book_type_code = fth.book_type_code
                                      AND fth.transaction_type_code = 'FULL RETIREMENT'
                                    ORDER BY fth.creation_date DESC)
                            WHERE rownum = 1)
                         ELSE
                          NULL
                       END) AS date_retired,
                       (CASE
                         WHEN
                         --far.date_retired IS NULL
                          (SELECT MAX(far.date_retired) AS date_retired
                             FROM fa_retirements         far,
                                  fa_transaction_headers fth
                            WHERE fa.asset_id = far.asset_id
                              AND fa.asset_id = fth.asset_id
                              AND fth.transaction_header_id = far.transaction_header_id_in
                              AND fb.book_type_code = fth.book_type_code
                              AND fth.transaction_type_code = 'FULL RETIREMENT') IS NULL
                          OR nvl(fbm.cost,
                                 fb.cost) != 0 THEN
                          'N'
                         ELSE
                          'Y'
                       END) retired_flag, --ITSD-85587 @ciro 20230823Include Completely Retirement Assets为N时，包含部分报废的资产，只排除Full retired资产。
                       --ITSD-93691 @ciro 20230828有的资产会完全报废多次，导致sql报错，更新 取最近一次full retired日期
                       /*CASE
                         WHEN (SELECT COUNT(1)
                                 FROM fa_transaction_headers fth
                                WHERE fth.asset_id = fa.asset_id
                                  AND fth.transaction_type_code IN ('PARTIAL RETIREMENT',
                                                                    'FULL RETIREMENT')
                                  AND fth.book_type_code = fb.book_type_code
                                  AND trunc(fth.transaction_date_entered,
                                            'MM') <= trunc(fdp.calendar_period_open_date,
                                                           'MM')) > 0 THEN
                          'Y'
                         ELSE
                          'N'
                       END AS retired_flag,*/ --ITSD-57234 @person 20230322 Update For 更新逻辑为：当为Y时，显示存在报废的记录；当为N时，反之。
                       (CASE
                         WHEN nvl(fbm.cost,
                                  fb.cost) = 0 THEN
                          (SELECT cost_retired --ITSD-88759 @person 20230809 Update for 全部报废后恢复再报废，存在两条全部报废记录导致返回多行
                             FROM (SELECT far.cost_retired
                                     FROM fa_retirements         far,
                                          fa_transaction_headers fth
                                    WHERE fa.asset_id = far.asset_id
                                      AND fa.asset_id = fth.asset_id
                                      AND fth.transaction_header_id = far.transaction_header_id_in
                                      AND fb.book_type_code = fth.book_type_code
                                      AND fth.transaction_type_code = 'FULL RETIREMENT'
                                    ORDER BY fth.creation_date DESC)
                            WHERE rownum = 1)
                         ELSE
                          NULL
                       END) AS cost_retired,
                       fa.attribute3 AS department_in_use,
                       (SELECT ffvv.description
                          FROM fnd_flex_value_sets ffvs,
                               fnd_flex_values_vl  ffvv
                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                           AND ffvv.enabled_flag = 'Y'
                           AND ffvs.flex_value_set_name = 'CostCenter SN_JP_Ledger' --'CUX_FA_Department'
                           AND ffvv.flex_value = fa.attribute3) AS department_in_use_desc,
                       nvl(fdsm.deprn_reserve,
                           nvl(fdsm.deprn_reserve,
                               fds.deprn_reserve)) - fds.impairment_reserve AS net_book_value_a,
                       fdp.period_name,
                       CASE
                         WHEN fct.prorate_convention_code = 'SN Current' THEN
                         /*least(months_between(fdp.calendar_period_close_date,
                                        last_day(fb.date_placed_in_service)) + 1,
                         mth.life_in_months)*/
                         /*ITSD-76184 @Jinbao 20230621 Update for
                         检查FA的transactions记录，如果有full retirement这个type， 就计算full retire的effective period与date in service月之间的月份数+1，
                         用这个数字与目前的两个月份数（所选期间到date in service期间之间的月份数+1，life month）三者作比较选择更小的数字。
                         如果没有full retirement, 则只用目前的逻辑在两个月份数作比较选择更小的数字。*/
                          CASE
                            WHEN (SELECT COUNT(1)
                                    FROM fa_transaction_headers fth
                                   WHERE fth.asset_id = fa.asset_id
                                     AND fth.transaction_type_code = 'FULL RETIREMENT'
                                     AND fth.book_type_code = fb.book_type_code
                                     AND trunc(fth.transaction_date_entered,
                                               'MM') <= trunc(fdp.calendar_period_open_date,
                                                              'MM')) > 0 THEN
                             least((SELECT depreciated_months --ITSD-88759 @person 20230809 Update for 全部报废后恢复再报废，存在两条全部报废记录导致返回多行
                                     FROM (SELECT months_between(last_day(fth.transaction_date_entered),
                                                                 last_day(fb.date_placed_in_service)) + 1 AS depreciated_months
                                             FROM fa_transaction_headers fth
                                            WHERE fth.asset_id = fa.asset_id
                                              AND fth.transaction_type_code = 'FULL RETIREMENT'
                                              AND fth.book_type_code = fb.book_type_code
                                              AND trunc(fth.transaction_date_entered,
                                                        'MM') <= trunc(fdp.calendar_period_open_date,
                                                                       'MM')
                                            ORDER BY fth.creation_date DESC)
                                    WHERE rownum = 1),
                                   (SELECT months_between(last_day(fdp.calendar_period_open_date),
                                                          last_day(fb.date_placed_in_service)) + 1
                                      FROM fa_deprn_periods fdp
                                     WHERE fdp.book_type_code = :p_asset_book_type
                                       AND fdp.period_name = :p_period_name),
                                   mth.life_in_months)
                            ELSE
                             least(months_between(fdp.calendar_period_close_date,
                                                  last_day(fb.date_placed_in_service)) + 1,
                                   mth.life_in_months)
                          END
                         WHEN fct.prorate_convention_code = 'SN Next' THEN
                         /*ITSD-76184 @Jinbao 20230621 Update for
                         检查FA的transactions记录，如果有full retirement这个type， 就计算full retire的effective period与date in service月之间的月份数，
                         用这个数字与目前的两个月份数（所选期间到date in service期间之间的月份数，life month）三者作比较选择更小的数字。
                         如果没有full retirement, 则只用目前的逻辑在两个月份数作比较选择更小的数字。*/
                          CASE
                            WHEN (SELECT COUNT(1)
                                    FROM fa_transaction_headers fth
                                   WHERE fth.asset_id = fa.asset_id
                                     AND fth.transaction_type_code = 'FULL RETIREMENT'
                                     AND fth.book_type_code = fb.book_type_code
                                     AND trunc(fth.transaction_date_entered,
                                               'MM') <= trunc(fdp.calendar_period_open_date,
                                                              'MM')) > 0 THEN
                             least((SELECT depreciated_months --ITSD-88759 @person 20230809 Update for 全部报废后恢复再报废，存在两条全部报废记录导致返回多行
                                     FROM (SELECT months_between(last_day(fth.transaction_date_entered),
                                                                 last_day(fb.date_placed_in_service)) AS depreciated_months
                                             FROM fa_transaction_headers fth
                                            WHERE fth.asset_id = fa.asset_id
                                              AND fth.transaction_type_code = 'FULL RETIREMENT'
                                              AND fth.book_type_code = fb.book_type_code
                                              AND trunc(fth.transaction_date_entered,
                                                        'MM') <= trunc(fdp.calendar_period_open_date,
                                                                       'MM')
                                            ORDER BY fth.creation_date DESC)
                                    WHERE rownum = 1),
                                   (SELECT months_between(last_day(fdp.calendar_period_open_date),
                                                          last_day(fb.date_placed_in_service))
                                      FROM fa_deprn_periods fdp
                                     WHERE fdp.book_type_code = :p_asset_book_type
                                       AND fdp.period_name = :p_period_name),
                                   mth.life_in_months)
                            ELSE
                             least(months_between(fdp.calendar_period_close_date,
                                                  last_day(fb.date_placed_in_service)),
                                   mth.life_in_months)
                          END
                       END AS depreciated_months,
                       /*----------------------------------------------------------------------*/
                       fdp.fiscal_year,
                       fdp.period_num,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0)) - SUM(nvl(xal.entered_dr,
                                                         0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') <= fdp.calendar_period_open_date),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0)) - SUM(nvl(xal.entered_dr,
                                                                   0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND trunc(xal.accounting_date,
                                                   'MM') <= fdp.calendar_period_open_date --截止于参数期间之前（包含当前参数月份）
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'),
                                      0)) AS end_bal,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0)) - SUM(nvl(xal.entered_dr,
                                                         0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND xal.accounting_date < trunc(fdp.calendar_period_open_date,
                                                               'YYYY')),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0)) - SUM(nvl(xal.entered_dr,
                                                                   0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_date < trunc(fdp.calendar_period_open_date,
                                                                         'YYYY') --截止于参数期间年度的上一年度的最后一个月
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'),
                                      0)) AS ytd_beg_bal,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               /*AND trunc(xal.accounting_date,
                                         'MM') >= trunc(fb.date_placed_in_service,
                                                        'MM')*/
                               AND trunc(xal.accounting_date,
                                         'MM') <= trunc(fdp.calendar_period_open_date,
                                                        'MM')),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         /*AND trunc(xal.accounting_date,
                                                   'MM') >= trunc(fb.date_placed_in_service,
                                                                  'MM')*/
                                         AND trunc(xal.accounting_date,
                                                   'MM') <= trunc(fdp.calendar_period_open_date,
                                                                  'MM')),
                                      0)) AS all_depreciation_expense,
                       (nvl((SELECT SUM(nvl(xal.entered_dr,
                                           0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               /*AND trunc(xal.accounting_date,
                                         'MM') >= trunc(fb.date_placed_in_service,
                                                        'MM')*/
                               AND trunc(xal.accounting_date,
                                         'MM') <= trunc(fdp.calendar_period_open_date,
                                                        'MM')),
                            0) + nvl((SELECT SUM(nvl(xal.entered_dr,
                                                     0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         /*AND trunc(xal.accounting_date,
                                                   'MM') >= trunc(fb.date_placed_in_service,
                                                                  'MM')*/
                                         AND trunc(xal.accounting_date,
                                                   'MM') <= trunc(fdp.calendar_period_open_date,
                                                                  'MM')),
                                      0)) AS all_witten_off,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0)) - SUM(nvl(xal.entered_dr,
                                                         0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') < fdp.calendar_period_open_date),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0)) - SUM(nvl(xal.entered_dr,
                                                                   0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND trunc(xal.accounting_date,
                                                   'MM') < fdp.calendar_period_open_date --截止于参数期间之前（不包含当前参数月份）
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'),
                                      0)) AS ptd_beg_bal,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') = trunc(fdp.calendar_period_open_date,
                                                       'MM')),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND trunc(xal.accounting_date,
                                                   'MM') = trunc(fdp.calendar_period_open_date,
                                                                 'MM')),
                                      0)) AS ptd_depreciation,
                       (nvl((SELECT SUM(nvl(xal.entered_dr,
                                           0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') = trunc(fdp.calendar_period_open_date,
                                                       'MM')),
                            0) + nvl((SELECT SUM(nvl(xal.entered_dr,
                                                     0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND trunc(xal.accounting_date,
                                                   'MM') = trunc(fdp.calendar_period_open_date,
                                                                 'MM')),
                                      0)) AS ptd_witten_off,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0)) - SUM(nvl(xal.entered_dr,
                                                         0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') <= fdp.calendar_period_open_date),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0)) - SUM(nvl(xal.entered_dr,
                                                                   0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND trunc(xal.accounting_date,
                                                   'MM') <= fdp.calendar_period_open_date --截止于参数期间之前（包含当前参数月份）
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'),
                                      0)) AS ptd_end_bal,
                       (nvl((SELECT SUM(nvl(xal.entered_cr,
                                           0)) - SUM(nvl(xal.entered_dr,
                                                         0))
                              FROM fa_deprn_summary fads,
                                   xla_ae_headers   xah,
                                   xla_ae_lines     xal
                             WHERE fads.asset_id = fa.asset_id
                               AND fads.book_type_code = fb.book_type_code
                               AND xah.ae_header_id = xal.ae_header_id
                               AND fads.event_id = xah.event_id
                               AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                               AND trunc(xal.accounting_date,
                                         'MM') <= fdp.calendar_period_open_date),
                            0) + nvl((SELECT SUM(nvl(xal.entered_cr,
                                                     0)) - SUM(nvl(xal.entered_dr,
                                                                   0))
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND trunc(xal.accounting_date,
                                                   'MM') <= fdp.calendar_period_open_date --截止于参数期间之前（包含当前参数月份）
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'),
                                      0)) AS ytd_end_bal,
                       CASE
                         WHEN to_char(fb.date_placed_in_service,
                                      'YYYY-MM') > to_char(fdp.calendar_period_open_date,
                                                           'YYYY-MM') THEN
                          'null'
                         ELSE
                          nvl((SELECT listagg(txn_date || ':' || cost,
                                             '/') within GROUP(ORDER BY txn_date)
                                FROM (SELECT SUM(nvl(xal.entered_cr,
                                                     0)) AS cost,
                                             to_char(xal.accounting_date,
                                                     'YYYY-MM') AS txn_date
                                        FROM fa_deprn_summary fads,
                                             xla_ae_headers   xah,
                                             xla_ae_lines     xal
                                       WHERE fads.asset_id = fa.asset_id
                                         AND fads.book_type_code = fb.book_type_code
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fads.event_id = xah.event_id
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND to_char(xal.accounting_date,
                                                     'YYYY') = fdp.fiscal_year
                                       GROUP BY to_char(xal.accounting_date,
                                                        'YYYY-MM'))),
                              '1900-01:0')
                       END AS depreciation,
                       CASE
                         WHEN to_char(fb.date_placed_in_service,
                                      'YYYY-MM') > to_char(fdp.calendar_period_open_date,
                                                           'YYYY-MM') THEN
                          'null'
                         ELSE
                          nvl((SELECT listagg(txn_date || ':' || cost,
                                             '/') within GROUP(ORDER BY txn_date)
                                FROM (SELECT SUM(nvl(xal.entered_cr,
                                                     0)) AS cost,
                                             to_char(xal.accounting_date,
                                                     'YYYY-MM') AS txn_date
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND to_char(xal.accounting_date,
                                                     'YYYY') = fdp.fiscal_year
                                       GROUP BY to_char(xal.accounting_date,
                                                        'YYYY-MM'))),
                              '1900-01:0')
                       END AS depreciation_txn,
                       CASE
                         WHEN to_char(fb.date_placed_in_service,
                                      'YYYY-MM') > to_char(fdp.calendar_period_open_date,
                                                           'YYYY-MM') THEN
                          'null'
                         ELSE
                          nvl((SELECT listagg(txn_date || ':' || cost,
                                             '/') within GROUP(ORDER BY txn_date)
                                FROM (SELECT SUM(nvl(xal.entered_dr,
                                                     0)) AS cost,
                                             to_char(xal.accounting_date,
                                                     'YYYY-MM') AS txn_date
                                        FROM fa_deprn_summary fads,
                                             xla_ae_headers   xah,
                                             xla_ae_lines     xal
                                       WHERE fads.asset_id = fa.asset_id
                                         AND fads.book_type_code = fb.book_type_code
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fads.event_id = xah.event_id
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND to_char(xal.accounting_date,
                                                     'YYYY') = fdp.fiscal_year
                                       GROUP BY to_char(xal.accounting_date,
                                                        'YYYY-MM'))),
                              '1900-01:0')
                       END AS witten_off,
                       CASE
                         WHEN to_char(fb.date_placed_in_service,
                                      'YYYY-MM') > to_char(fdp.calendar_period_open_date,
                                                           'YYYY-MM') THEN
                          'null'
                         ELSE
                          nvl((SELECT listagg(txn_date || ':' || cost,
                                             '/') within GROUP(ORDER BY txn_date)
                                FROM (SELECT SUM(nvl(xal.entered_dr,
                                                     0)) AS cost,
                                             to_char(xal.accounting_date,
                                                     'YYYY-MM') AS txn_date
                                        FROM fa_transaction_headers fth,
                                             xla_ae_headers         xah,
                                             xla_ae_lines           xal
                                       WHERE fth.event_id = xah.event_id
                                         AND xah.ae_header_id = xal.ae_header_id
                                         AND fth.asset_id = fa.asset_id
                                         AND fth.book_type_code = fb.book_type_code
                                         AND xal.accounting_class_code = 'DEPRECIATION_RESERVE'
                                         AND to_char(xal.accounting_date,
                                                     'YYYY') = fdp.fiscal_year
                                       GROUP BY to_char(xal.accounting_date,
                                                        'YYYY-MM'))),
                              '1900-01:0')
                       END AS witten_off_txn
                  FROM fa_deprn_summary        fds,
                       fa_books                fb,
                       fa_additions_vl         fa,
                       fa_distribution_history fdh,
                       fa_locations            fl,
                       gl_code_combinations    gcc,
                       fa_methods              mth,
                       fa_convention_types     fct,
                       fa_deprn_periods        fdp,
                       fa_mc_deprn_summary     fdsm,
                       fa_mc_books             fbm
                 WHERE fds.book_type_code(+) = fb.book_type_code
                   AND fds.asset_id(+) = fa.asset_id
                   AND (fds.deprn_run_date = (SELECT MAX(fds1.deprn_run_date)
                                                FROM fa_deprn_summary fds1
                                               WHERE fds1.book_type_code = fds.book_type_code
                                                 AND fds1.asset_id = fds.asset_id
                                                 AND fds1.deprn_run_date <= nvl(fdp.period_close_date,
                                                                                SYSDATE)) OR fds.deprn_run_date IS NULL)
                   AND fb.asset_id = fa.asset_id
                   AND fa.asset_id = fdh.asset_id
                   AND fdh.book_type_code = fb.book_type_code
                   AND fdh.location_id = fl.location_id
                   AND fb.date_ineffective IS NULL
                   AND fdh.date_ineffective IS NULL
                   AND fdh.code_combination_id = gcc.code_combination_id(+)
                   AND fb.method_id = mth.method_id
                   AND fb.convention_type_id = fct.convention_type_id
                   AND fdh.book_type_code = fdp.book_type_code
                   AND (fdh.book_type_code = (:p_asset_book_type) OR (:p_asset_book_type) IS NULL)
                   AND (fdp.period_name = (:p_period_name) OR :p_period_name IS NULL)
                   AND fdsm.book_type_code(+) = fds.book_type_code
                   AND fdsm.asset_id(+) = fds.asset_id
                   AND (fdsm.deprn_run_date = (SELECT MAX(fds2.deprn_run_date)
                                                 FROM fa_mc_deprn_summary fds2
                                                WHERE fds2.book_type_code = fdsm.book_type_code
                                                  AND fds2.asset_id = fdsm.asset_id
                                                  AND fds2.deprn_run_date <= nvl(fdp.period_close_date,
                                                                                 SYSDATE)) OR fdsm.deprn_run_date IS NULL)
                   AND fbm.asset_id(+) = fb.asset_id
                   AND fbm.book_type_code(+) = fb.book_type_code
                   AND fbm.date_ineffective IS NULL
                
                ) t,
               --param           
               (SELECT CASE
                         WHEN (:asset_number_from) IS NULL THEN
                          (SELECT MIN(asset_number)
                             FROM fa_additions_vl)
                         ELSE
                          :asset_number_from
                       END number_from
                  FROM dual) asset_number_from,
               (SELECT CASE
                         WHEN (:asset_number_to) IS NULL THEN
                          (SELECT MAX(asset_number)
                             FROM fa_additions_vl)
                         ELSE
                          :asset_number_to
                       END number_to
                  FROM dual) asset_number_to
         WHERE asset_number >= (asset_number_from.number_from)
           AND asset_number <= (asset_number_to.number_to)) t2
 WHERE ((:p_retired_flag = 'Y' AND t2.retired_flag IN ('Y',
                                                       'N')) OR (:p_retired_flag = 'N' AND t2.retired_flag = 'N'))
 ORDER BY t2.asset_number