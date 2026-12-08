-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, PO_NUM, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 268.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with  PO_NUM as
        (
                Select
                        T3.CUSTOMER_TRX_ID
                        , ( LISTAGG(T3.PO, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T3.CUSTOMER_TRX_ID,T3.PO)) PO_NUMBER
                FROM
                        (
                                Select DISTINCT
                                        RAL.CUSTOMER_TRX_ID
                                                , DECODE(RAL.INTERFACE_LINE_CONTEXT
                                                , 'Century' , RAL.INTERFACE_LINE_ATTRIBUTE3
                                                        , NULL) PO
                                FROM
                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                --WHERE
                                --RAL.CUSTOMER_TRX_ID = rct.customer_trx_id
                        )T3
                group by
                        T3.CUSTOMER_TRX_ID)
        ,sales_num as
        (
                Select
                        t2.CUSTOMER_TRX_ID
                        , (LISTAGG(T2.SALES_ORDER, ';') WITHIN GROUP (ORDER BY T2.CUSTOMER_TRX_ID,T2.SALES_ORDER)) Sales
                FROM
                        (
                                Select DISTINCT
                                        RAL.CUSTOMER_TRX_ID
                                        , RAL.SALES_ORDER
                                FROM
                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                WHERE
                                        1=1
                                -- RAL.CUSTOMER_TRX_ID = ct.customer_trx_id)
                        )T2
                group by
                        T2.CUSTOMER_TRX_ID)
SELECT
        RCT.CUSTOMER_TRX_ID
        , PO.PO_NUMBER
        , SO.SALES
		, PS.DUE_DATE
		, PS.TRX_DATE
FROM
        RA_CUSTOMER_TRX_ALL RCT
        , AR_PAYMENT_SCHEDULES_ALL PS
        , PO_NUM PO
        , SALES_NUM SO
WHERE
        RCT.CUSTOMER_TRX_ID = PO.CUSTOMER_TRX_ID(+)
AND     RCT.CUSTOMER_TRX_ID = SO.CUSTOMER_TRX_ID(+)
AND     PS.CUSTOMER_TRX_ID  = RCT.CUSTOMER_TRX_ID
AND     PS.CLASS           != 'PMT'