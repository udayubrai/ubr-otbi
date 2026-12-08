-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_DAILY_CONVERSION_TYPES, GL_DAILY_RATES
-- PARAMS  : :P_CURRENCY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 219@2024-10-29_202245 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT to_number(round(gdr.conversion_rate,3))                 -------Added on 27OCT24
															FROM
																  gl_daily_rates            gdr
																, gl_daily_conversion_types gdt
															WHERE  1  = 1
															  AND gdr.from_currency       = 'SAR'
															  AND gdr.to_currency         = :p_currency
															  AND gdt.user_conversion_type= 'Corporate'
															  and gdr.conversion_type     =gdt.conversion_type(+)
															  AND trunc(conversion_date)  = Trunc(sysdate)