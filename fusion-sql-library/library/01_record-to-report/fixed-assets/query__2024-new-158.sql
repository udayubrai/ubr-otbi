-- ============================================================
-- REPORT  : Query (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_BOOKS, FA_DEPRN_PERIODS, FA_TRANSACTION_HEADERS
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 158.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                        sum(cost)
                      FROM
                        fa_books fb1
						,fa_transaction_headers fth
						        , fa_additions_b         ad
						
                      WHERE
					  
                        fb1.asset_id                     = fth.asset_id
						AND fth.asset_id                   = ad.asset_id
                        AND fb1.book_type_code           = 'TIM CORP'
                        AND fb1.transaction_header_id_in = fth.transaction_header_id
                        AND fth.date_effective          <=
                        (
                          select
                            CALENDAR_PERIOD_CLOSE_DATE
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE = 'TIM CORP'
                            and (
                              (
                                TRUNC(:P_date)
                              )
                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                            )
							)
							and ad.asset_number='10021'
							
							
							SELECT
                        sum(cost)
                      FROM
                        fa_books fb1
						,fa_transaction_headers fth
						        , fa_additions_b         ad
						
                      WHERE
					  
                        fb1.asset_id                     = fth.asset_id
						AND fth.asset_id                   = ad.asset_id
                        AND fb1.book_type_code           = 'TIM CORP'
                        AND fb1.transaction_header_id_out = fth.transaction_header_id
                        AND fth.date_effective          <=
                        (
                          select
                            CALENDAR_PERIOD_CLOSE_DATE
                          from
                            FA_DEPRN_PERIODS
                          where
                            BOOK_TYPE_CODE = 'TIM CORP'
                            and (
                              (
                                TRUNC(:P_date)
                              )
                              BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE) AND TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE)
                            )
							)
							and ad.asset_number='10021'