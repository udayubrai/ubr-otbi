-- ============================================================
-- REPORT  : Bank Statements Banks (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_STATEMENT_HEADERS, CE_STMT_BALANCES
-- PARAMS  : :GC_FROM_DATE, :GC_TO_DATE, :P_BANK_ACCOUNT_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 111.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- This Query populates Close Balance for Bank Transactions
SELECT
        balance_amount CLOSE_BAL_BANK
from
        (
                SELECT
                        FIRST_VALUE(csb1.balance_amount) OVER (order by balance_date desc, csb1.creation_date desc) as balance_amount
                FROM
                        fusion.ce_stmt_balances csb1
                      , fusion.ce_statement_headers csh
                WHERE
                        csh.bank_account_id        = :p_bank_account_id
                AND     csh.statement_header_id    = csb1.statement_header_id
                AND     nvl(csh.intraday_flag,'N') <> 'Y'
                AND     trunc(csb1.balance_date) BETWEEN :gc_from_date AND :gc_to_date
                AND     csb1.balance_code = 'CLBD')
where
        rownum = 1