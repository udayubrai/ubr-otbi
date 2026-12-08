-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 314.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        -- rct_cm.trx_number Credit_memo_number
        -- , rct_cm.trx_date Credit_memo_date
        -- , rct.trx_number Invoice_number
        -- , rct.trx_date Invoice_date
		-- , EXTRACT(YEAR FROM rct.trx_date) Invoice_year
		*
FROM
        ra_customer_trx_all rct_CM
        -- , ra_customer_trx_all rct
where
        1=1
AND     rct_CM.trx_class IN ('DM')
-- and     rct_cm.PREVIOUS_CUSTOMER_TRX_ID = rct.CUSTOMER_TRX_ID