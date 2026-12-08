-- ============================================================
-- REPORT  : Query (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS
-- PARAMS  : :P_TRX_CL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 282.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT                        DISTINCT
        AR.MEANING TRX_CLASS
FROM
        AR_LOOKUPS AR
WHERE
        AR.LOOKUP_TYPE = 'INV/CM'
AND     LOOKUP_CODE in ('INV'
                       ,'CM'
                       , 'DM'
                       , 'PMT')
and     (:P_TRX_CL) is not null
order by
        1

union ALL

SELECT
        'ALL'
FROM
        DUAL
WHERE
        1=1
and     (:P_TRX_CL) is null
order by
        1