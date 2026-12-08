-- ============================================================
-- REPORT  : Bank Statements (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_RETIREMENTS, FA_TRANSACTION_HEADERS
-- PARAMS  : :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 598.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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