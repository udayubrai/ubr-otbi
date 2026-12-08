-- ============================================================
-- REPORT  : Bank Statements Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_BOOKS, FA_CONVENTION_TYPES, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_MC_BOOKS, FA_MC_DEPRN_SUMMARY, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, GL_CODE_COMBINATIONS, POZ_SUPPLIERS_INT
-- PARAMS  : :ASSET_NUMBER_FROM, :ASSET_NUMBER_TO, :P_ASSET_BOOK_TYPE, :P_PERIOD_NAME, :P_RETIRED_FLAG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 567.sql (last saved 2025-07-28)
-- FAMILY  : F009 (variant)
-- TAGS    : bank-statements, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
  FROM (SELECT *
          FROM (SELECT fa.asset_number,
                       fa.asset_type,
                       --deleted by zkp 2021-10-25
                       /*fa.serial_number,
                       fa.tag_number,*/
                       --end deleted
                       fa.description,
                       fa.attribute_category_code,
                       --deleted by zkp 2021-10-25
                       /*fa.asset_key_ccid,
                       fa.manufacturer_name,
                       fa.model_number,*/
                       --end deleted
                       fdh.units_assigned,
                       /* DECODE(fl.segment1, NULL, '', '-' || fl.segment1) ||
                       DECODE(fl.segment2, NULL, '', '-' || fl.segment2) ||
                       DECODE(fl.segment3, NULL, '', '-' || fl.segment3) AS location,*/
                       (fl.segment1 || '-' || fl.segment2 || '-' ||
                       fl.segment3 || '-' || fl.segment4) AS location,
                       fb.book_type_code,
                       --modified by zkp 2021-10-25
                       /*(SELECT fai.po_number
                        FROM fa_asset_invoices fai
                       WHERE fai.asset_id = fa.asset_id
                         AND rownum = 1) po_number,*/
                       (SELECT listagg(fai.po_number, '/') within GROUP(ORDER BY fai.asset_id)
                          FROM (SELECT DISTINCT fai.po_number, fai.asset_id
                                  FROM fa_asset_invoices fai
                                 WHERE fai.asset_id = fa.asset_id) fai
                         GROUP BY fai.asset_id) po_number,
                       --end modified
                       --modified by zkp 2021-10-20
                       /*(SELECT fai.vendor_name
                        FROM fa_asset_invoices fai
                       WHERE fai.asset_id = fa.asset_id
                         AND rownum = 1) vendor_name,*/
                       (SELECT listagg(fai.vendor_name, '/') within GROUP(ORDER BY fai.asset_id)
                          FROM (SELECT DISTINCT posi.vendor_name, fai.asset_id
                                  FROM fa_asset_invoices fai,
                                       poz_suppliers_int posi
                                 WHERE fai.asset_id = fa.asset_id
                                   AND fai.po_vendor_id = posi.vendor_id) fai
                         GROUP BY fai.asset_id) vendor_name,
                       --end modified
                       --deleted by zkp 2021-10-25
                       /*gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' ||
                       gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12 AS dep_expense_acct,
                       ((SELECT decode(gcc.segment2,
                                       0,
                                       '',
                                       ffvv.description) AS description2
                           FROM fnd_flex_value_sets ffvs,
                                
								ffvv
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
                       (SELECT --decode(gcc.segment4, 0, '', ffvv.description) AS description2
                         --ffvv.description
                          (CASE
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
                            AND rownum = 1)) dep_expense_acct_desc,*/
                       --end deleted 
                       mth.method_code,
                       mth.life_in_months,
                       fct.prorate_convention_code,
                       to_char(fb.date_placed_in_service, 'YYYY-MM-DD') AS date_placed_in_service,
                       
                       nvl(fbm.original_cost, fb.original_cost) AS original_cost,
                       --modified by zkp 2021-11-03
                       (SELECT nvl(fbm.cost, fb.cost) +
                               nvl(SUM(decode(transaction_type_code,
                                              'REINSTATEMENT',
                                              -fr.cost_retired,
                                              fr.cost_retired)),
                                   0)
                          FROM fa_transaction_headers th, fa_retirements fr
                         WHERE fa.asset_id = th.asset_id
                           AND fb.book_type_code = th.book_type_code
                           AND th.transaction_type_code IN
                               ('FULL RETIREMENT',
                                'PARTIAL RETIREMENT',
                                'REINSTATEMENT')
                           AND th.transaction_header_id =
                               decode(transaction_type_code,
                                      'REINSTATEMENT',
                                      fr.transaction_header_id_out,
                                      fr.transaction_header_id_in)
                           AND trunc(th.transaction_date_entered, 'mm') >
                               to_date(:p_period_name,
                                       'Mon-yyyy',
                                       'nls_date_language = AMERICAN')) AS current_cost,
                       --end modified by zkp 2021-11-03    
                       nvl(fbm.salvage_value, fb.salvage_value) AS salvage_value,
                       nvl(fbm.percent_salvage_value,
                           fb.percent_salvage_value) AS percent_salvage_value,
                       to_char(fb.prorate_date, 'YYYY-MM-DD') AS prorate_date,
                       --modified by zkp 2021-10-20        
                       /*(SELECT (CASE
                         WHEN fab.date_placed_in_service > SYSDATE THEN
                          decode(sign((mth.life_in_months - floor(months_between(fdp.calendar_period_close_date,
                                                                                 fab.date_placed_in_service)) - 1)),
                                 1,
                                 (mth.life_in_months - floor(months_between(fdp.calendar_period_close_date,
                                                                            fab.date_placed_in_service)) - 1),
                                 0)
                         ELSE
                          decode(sign(mth.life_in_months - floor(months_between(fdp.calendar_period_close_date,
                                                                                fab.date_placed_in_service))),
                                 1,
                                 (mth.life_in_months - floor(months_between(fdp.calendar_period_close_date,
                                                                            fab.date_placed_in_service))),
                                 0)
                       END) AS life_from_prorate_date
                          FROM fa_books         fab,
                               fa_deprn_periods fdp,
                               fa_methods       mth
                         WHERE fab.book_type_code = fb.book_type_code
                           AND fdp.book_type_code = fab.book_type_code
                           AND fab.asset_id = fa.asset_id
                           AND fab.date_ineffective IS NULL
                           AND fab.method_id = mth.method_id
                           AND fdp.period_counter = (SELECT MAX(dp.period_counter)
                                                       FROM fa_deprn_periods dp
                                                      WHERE dp.book_type_code = fab.book_type_code)) AS remain_months,*/
                       (CASE
                         WHEN (months_between(to_date(:p_period_name,
                                                      'Mon-yyyy',
                                                      'nls_date_language = AMERICAN'),
                                              to_date(to_char(fb.prorate_date,
                                                              'Mon-yyyy'),
                                                      'Mon-yyyy')) + 1) >
                              mth.life_in_months THEN
                          mth.life_in_months
                         ELSE
                          (months_between(to_date(:p_period_name,
                                                  'Mon-yyyy',
                                                  'nls_date_language = AMERICAN'),
                                          to_date(to_char(fb.prorate_date,
                                                          'Mon-yyyy'),
                                                  'Mon-yyyy')) + 1)
                       END) AS depreciated_months,
                       
                       (mth.life_in_months - (CASE
                          WHEN (months_between(to_date(:p_period_name,
                                                       'Mon-yyyy',
                                                       'nls_date_language = AMERICAN'),
                                               to_date(to_char(fb.prorate_date,
                                                               'Mon-yyyy'),
                                                       'Mon-yyyy')) + 1) >
                               mth.life_in_months THEN
                           mth.life_in_months
                          ELSE
                           (months_between(to_date(:p_period_name,
                                                   'Mon-yyyy',
                                                   'nls_date_language = AMERICAN'),
                                           to_date(to_char(fb.prorate_date,
                                                           'Mon-yyyy'),
                                                   'Mon-yyyy')) + 1)
                        END)) AS remain_months,
                       --end modified
                        (CASE
                         WHEN fdsm.ytd_deprn IS NOT NULL AND
                              fdsm.ytd_deprn != '0' THEN
                          fdsm.ytd_deprn
                         WHEN fdsm.ytd_deprn IS NOT NULL AND
                              fdsm.ytd_deprn = '0' THEN
                          round(fds.ytd_deprn, 2)
                         ELSE
                          fds.ytd_deprn
                       END) ytd_deprn,
                       (CASE
                         WHEN fdsm.deprn_reserve IS NOT NULL AND
                              fdsm.deprn_reserve != '0' THEN
                          fdsm.deprn_reserve
                         WHEN fdsm.deprn_reserve IS NOT NULL AND
                              fdsm.deprn_reserve = '0' THEN
                          round(fds.deprn_reserve, 2)
                         ELSE
                          fds.deprn_reserve
                       END) deprn_reserve,
                       nvl(fdsm.impairment_reserve, fds.impairment_reserve) impairment_reserve,
                       /*                       nvl(fdsm.deprn_amount,
                       fds.deprn_amount) deprn_amount,*/
                       (SELECT nvl(fdsm1.deprn_amount, fds1.deprn_amount)
                          FROM fa_deprn_summary    fds1,
                               fa_mc_deprn_summary fdsm1
                         WHERE fdsm1.asset_id(+) = fds1.asset_id
                           AND fdsm1.book_type_code(+) = fds1.book_type_code
                           AND fds1.book_type_code = fds.book_type_code
                           AND fds1.asset_id = fds.asset_id
                           AND (fds1.deprn_run_date =
                                (SELECT MAX(fds2.deprn_run_date)
                                   FROM fa_deprn_summary fds2
                                  WHERE fds2.book_type_code =
                                        fds1.book_type_code
                                    AND fds2.asset_id = fds1.asset_id
                                    AND fds2.deprn_run_date <=
                                        nvl(fdp.period_close_date, SYSDATE)) OR
                                fds1.deprn_run_date IS NULL)
                           AND (fdsm1.deprn_run_date =
                                (SELECT MAX(fds3.deprn_run_date)
                                   FROM fa_mc_deprn_summary fds3
                                  WHERE fds3.book_type_code =
                                        fdsm1.book_type_code
                                    AND fds3.asset_id = fdsm1.asset_id
                                    AND fds3.deprn_run_date <=
                                        nvl(fdp.period_close_date, SYSDATE)) OR
                                fdsm1.deprn_run_date IS NULL)
                           AND EXISTS
                         (SELECT 1
                                  FROM fa_deprn_periods fdp1
                                 WHERE fdp1.period_counter =
                                       fds1.period_counter
                                   AND fdp1.period_name = :p_period_name)
                           AND rownum = 1) deprn_amount,
                       fds.deprn_source_code,
                       --modified by Twinkle 2021-10-14
                       /*(CASE
                         WHEN nvl(fbm.cost,
                                  fb.cost) = 0 THEN
                          to_char(far.date_retired,
                                  'yyyy-MM-dd')
                         ELSE
                          NULL
                       END) AS date_retired,
                       (CASE
                         WHEN far.date_retired IS NULL
                              OR nvl(fbm.cost,
                                     fb.cost) != 0 THEN
                          'N'
                         ELSE
                          'Y'
                       END) retired_flag,*/
                       
                       --modified by zkp 2021-11-04
                       /*(CASE
                         WHEN nvl(fbm.cost,
                                  fb.cost) = 0 THEN
                          (SELECT to_char(MAX(far.date_retired),
                                          'YYYY-MM-DD')
                             FROM fa_retirements far
                            WHERE fa.asset_id = far.asset_id
                              AND fb.book_type_code = far.book_type_code)
                         ELSE
                          NULL
                       END) AS date_retired,*/
                       (SELECT listagg(temp.date_retired, '/') within GROUP(ORDER BY temp.date_retired)
                          FROM (SELECT DISTINCT (CASE
                                                  WHEN transaction_type =
                                                       'FULL RETIREMENT' THEN
                                                   to_char(date_retired,
                                                           'YYYY-MM-DD')
                                                  ELSE
                                                   NULL
                                                END) date_retired
                                  FROM (SELECT th.transaction_header_id AS transaction_number,
                                               th.transaction_type_code AS transaction_type,
                                               fr.date_retired,
                                               (SELECT MAX(transaction_header_id)
                                                  FROM (SELECT transaction_header_id
                                                          FROM fa_transaction_headers
                                                         WHERE asset_id =
                                                               fa.asset_id
                                                           AND book_type_code =
                                                               fb.book_type_code
                                                           AND trunc(transaction_date_entered,
                                                                     'mm') <=
                                                               to_date(:p_period_name,
                                                                       'Mon-yyyy',
                                                                       'nls_date_language = AMERICAN')
                                                           AND transaction_type_code IN
                                                               ('FULL RETIREMENT',
                                                                'REINSTATEMENT'))) AS max_transaction_number
                                          FROM fa_transaction_headers th,
                                               fa_retirements         fr
                                         WHERE fr.asset_id = th.asset_id
                                           AND fr.book_type_code =
                                               th.book_type_code
                                           AND fa.asset_id = th.asset_id
                                           AND fb.book_type_code =
                                               th.book_type_code
                                           AND trunc(th.transaction_date_entered,
                                                     'mm') <=
                                               to_date(:p_period_name,
                                                       'Mon-yyyy',
                                                       'nls_date_language = AMERICAN')
                                           AND th.transaction_type_code IN
                                               ('FULL RETIREMENT',
                                                'REINSTATEMENT'))
                                 WHERE transaction_number =
                                       max_transaction_number) temp) AS date_retired,
                       --end modified by zkp 2021-11-04
                       --modified by zkp 2021-11-04
                       /*(CASE
                         WHEN \*far.date_retired IS NULL
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             OR*\
                          nvl(fbm.cost,
                              fb.cost) != 0 THEN
                          'N'
                         ELSE
                          'Y'
                       END) AS retired_flag,*/
                       (CASE
                         WHEN --current_cost = 0 --> 'N';current_cost != 0 --> 'Y'                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     OR*/
                          (SELECT nvl(fbm.cost, fb.cost) +
                                  nvl(SUM(decode(transaction_type_code,
                                                 'REINSTATEMENT',
                                                 -fr.cost_retired,
                                                 fr.cost_retired)),
                                      0)
                             FROM fa_transaction_headers th, fa_retirements fr
                            WHERE fa.asset_id = th.asset_id
                              AND fb.book_type_code = th.book_type_code
                              AND th.transaction_type_code IN
                                  ('FULL RETIREMENT',
                                   'PARTIAL RETIREMENT',
                                   'REINSTATEMENT')
                              AND th.transaction_header_id =
                                  decode(transaction_type_code,
                                         'REINSTATEMENT',
                                         fr.transaction_header_id_out,
                                         fr.transaction_header_id_in)
                              AND trunc(th.transaction_date_entered, 'mm') >
                                  to_date(:p_period_name,
                                          'Mon-yyyy',
                                          'nls_date_language = AMERICAN')) != 0 THEN
                          'N'
                         ELSE
                          'Y'
                       END) AS retired_flag,
                       --end modified by zkp 2021-11-04
                       /*(CASE
                         WHEN nvl(fbm.cost,
                                  fb.cost) = 0 THEN
                          far.cost_retired
                         ELSE
                          NULL
                       END) AS cost_retired,*/
                       --modified by zkp 2021-11-02
                       /*(SELECT SUM(decode(transaction_type_code,
                                        'REINSTATEMENT',
                                        -fr.cost_retired,
                                        fr.cost_retired))
                        FROM fa_transaction_headers th,
                             fa_retirements         fr
                       WHERE fa.asset_id = th.asset_id
                         AND fb.book_type_code = th.book_type_code
                         AND th.transaction_type_code IN ('FULL RETIREMENT',
                                                          'PARTIAL RETIREMENT',
                                                          'REINSTATEMENT')
                         AND th.transaction_header_id = decode(transaction_type_code,
                                                               'REINSTATEMENT',
                                                               fr.transaction_header_id_out,
                                                               fr.transaction_header_id_in)) AS cost_retired,*/
                       (SELECT SUM(decode(transaction_type_code,
                                          'REINSTATEMENT',
                                          -fr.cost_retired,
                                          fr.cost_retired))
                          FROM fa_transaction_headers th, fa_retirements fr
                         WHERE fa.asset_id = th.asset_id
                           AND fb.book_type_code = th.book_type_code
                           AND th.transaction_type_code IN
                               ('FULL RETIREMENT',
                                'PARTIAL RETIREMENT',
                                'REINSTATEMENT')
                           AND th.transaction_header_id =
                               decode(transaction_type_code,
                                      'REINSTATEMENT',
                                      fr.transaction_header_id_out,
                                      fr.transaction_header_id_in)
                           AND trunc(th.transaction_date_entered, 'mm') <=
                               to_date(:p_period_name,
                                       'Mon-yyyy',
                                       'nls_date_language = AMERICAN')) AS cost_retired,
                       --end modified by zkp 2021-11-02
                       --end modified
                       --deleted by zkp 2021-10-25
                       /*fa.attribute3 AS department_in_use,
                       (SELECT ffvv.description
                          FROM fnd_flex_value_sets ffvs,
                               fnd_flex_values_vl  ffvv
                         WHERE ffvv.flex_value_set_id = ffvs.flex_value_set_id
                           AND ffvv.enabled_flag = 'Y'
                           AND ffvs.flex_value_set_name = 'CostCenter SN_JP_Ledger' --'CUX_FA_Department'
                           AND ffvv.flex_value = fa.attribute3) AS department_in_use_desc,*/
                       --end deleted
                       --modified by zkp 2021-11-03
                       /*(nvl(fbm.cost,
                       fb.cost) - nvl(fdsm.deprn_reserve,
                                       nvl(fdsm.deprn_reserve,
                                           fds.deprn_reserve)) - fds.impairment_reserve) net_book_value,*/
                       ((SELECT nvl(fbm.cost, fb.cost) +
                                nvl(SUM(decode(transaction_type_code,
                                               'REINSTATEMENT',
                                               -fr.cost_retired,
                                               fr.cost_retired)),
                                    0)
                           FROM fa_transaction_headers th, fa_retirements fr
                          WHERE fa.asset_id = th.asset_id
                            AND fb.book_type_code = th.book_type_code
                            AND th.transaction_type_code IN
                                ('FULL RETIREMENT',
                                 'PARTIAL RETIREMENT',
                                 'REINSTATEMENT')
                            AND th.transaction_header_id =
                                decode(transaction_type_code,
                                       'REINSTATEMENT',
                                       fr.transaction_header_id_out,
                                       fr.transaction_header_id_in)
                            AND trunc(th.transaction_date_entered, 'mm') >
                                to_date(:p_period_name,
                                        'Mon-yyyy',
                                        'nls_date_language = AMERICAN')) -
                       nvl(fdsm.deprn_reserve,
                            nvl(fdsm.deprn_reserve, fds.deprn_reserve)) -
                       fds.impairment_reserve) net_book_value,
                       --end modified by zkp 2021-11-03
                       fdp.period_name
                  FROM fa_deprn_summary        fds,
                       fa_books                fb,
                       fa_additions_vl         fa,
                       fa_distribution_history fdh,
                       fa_locations            fl,
                       gl_code_combinations    gcc,
                       fa_methods              mth,
                       fa_convention_types     fct,
                       fa_deprn_periods        fdp,
                       --fa_retirements          far,
                       --added by Twinkle@2018-04-07
                       fa_mc_deprn_summary fdsm,
                       fa_mc_books         fbm
                --end added
                 WHERE fds.book_type_code(+) = fb.book_type_code
                   AND fds.asset_id(+) = fa.asset_id
                      --AND fds.deprn_source_code(+) = 'DEPRN'
                   AND (fds.deprn_run_date =
                        (SELECT MAX(fds1.deprn_run_date)
                           FROM fa_deprn_summary fds1
                          WHERE fds1.book_type_code = fds.book_type_code
                            AND fds1.asset_id = fds.asset_id
                               --AND fds1.deprn_source_code = 'DEPRN'
                            AND fds1.deprn_run_date <=
                                nvl(fdp.period_close_date, SYSDATE)) OR
                        fds.deprn_run_date IS NULL)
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
                      --AND fa.asset_id = far.asset_id(+)
                   AND (fdh.book_type_code = (:p_asset_book_type) OR
                        (:p_asset_book_type) IS NULL)
                   AND (fdp.period_name = (:p_period_name) OR
                        :p_period_name IS NULL)
                      --added by Twinkle@2018-04-07
                   AND fdsm.book_type_code(+) = fds.book_type_code
                   AND fdsm.asset_id(+) = fds.asset_id
                      --AND fdsm.deprn_source_code(+) = 'DEPRN'
                   AND (fdsm.deprn_run_date =
                        (SELECT MAX(fds2.deprn_run_date)
                           FROM fa_mc_deprn_summary fds2
                          WHERE fds2.book_type_code = fdsm.book_type_code
                            AND fds2.asset_id = fdsm.asset_id
                               --AND fds2.deprn_source_code = 'DEPRN'
                            AND fds2.deprn_run_date <=
                                nvl(fdp.period_close_date, SYSDATE)) OR
                        fdsm.deprn_run_date IS NULL)
                   AND fbm.asset_id(+) = fb.asset_id
                   AND fbm.book_type_code(+) = fb.book_type_code
                   AND fbm.date_ineffective IS NULL
                --end added
                /*and fb.book_type_code = 'SN_HK_IFRS'
                and fdp.period_name = 'Mar-2019'
                and fa.asset_number = '100041'*/
                
                ),
               --param           
               (SELECT CASE
                         WHEN (:asset_number_from) IS NULL THEN
                          (SELECT MIN(asset_number) FROM fa_additions_vl)
                         ELSE
                          :asset_number_from
                       END number_from
                  FROM dual) asset_number_from,
               (SELECT CASE
                         WHEN (:asset_number_to) IS NULL THEN
                          (SELECT MAX(asset_number) FROM fa_additions_vl)
                         ELSE
                          :asset_number_to
                       END number_to
                  FROM dual) asset_number_to
         WHERE asset_number >= (asset_number_from.number_from)
           AND asset_number <= (asset_number_to.number_to)) ab
 WHERE --(ab.retired_flag = (:p_retired_flag) OR (:p_retired_flag) is null)
 (CASE
   WHEN :p_retired_flag = 'Y' THEN
    'Y'
   ELSE
    ab.retired_flag
 END) = :p_retired_flag
 ORDER BY ab.attribute_category_code, ab.asset_number