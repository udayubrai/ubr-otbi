-- ============================================================
-- REPORT  : Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, FUN_BU_PERF_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 627.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T288019.C107761150 as c3
                 , T288019.C213849011 as c4
                 , T288019.C531071903 as c5
                 , T288019.C206739914 as c6
                 , T288019.C27983425  as c7
            from   (
                          SELECT
                                 V105491975.TRX_DATE                     AS C107761150
                               , V105491975.RECEIPT_NUMBER               AS C213849011
                               , V105491975.AMOUNT                       AS C531071903
                               , V105491975.ACCTD_AMOUNT                 AS C206739914
                               , V105491975.ACCTD_FACTOR_DISCOUNT_AMOUNT AS C27983425
                               , V105491975.CASH_RECEIPT_HISTORY_ID      AS PKA_CashReceiptHistoryId0
                               , V105491975.RCT_CASH_RECEIPT_ID          AS PKA_ReceiptCashReceiptId0
                          FROM   (
                                        SELECT
                                               History.ACCTD_AMOUNT
                                             , History.ACCTD_FACTOR_DISCOUNT_AMOUNT
                                             , History.AMOUNT
                                             , History.CASH_RECEIPT_HISTORY_ID
                                             , History.TRX_DATE
                                             , Receipt.CASH_RECEIPT_ID AS RCT_CASH_RECEIPT_ID
                                             , Receipt.RECEIPT_NUMBER
                                        FROM   AR_CASH_RECEIPT_HISTORY_ALL History
                                             , AR_CASH_RECEIPTS_ALL        Receipt
                                             , FUN_BU_PERF_V               BusinessUnit
                                        WHERE  (
                                                 History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
                                                 AND History.ORG_ID      = BusinessUnit.BU_ID)
                                        AND    (
                                                 (
                                                   1=1))) V105491975
                          WHERE  (
                                   (
                                     (
                                       V105491975.RECEIPT_NUMBER = 'PROJ_6' ) ) )) T288019)
   , SAWITH1 AS
     (
              select
                       /*+ inline */
                       sum(D1.c5)                  as c1
                     , sum(D1.c6 + nvl(D1.c7 , 0)) as c2
                     , D1.c3                       as c3
                     , D1.c4                       as c4
              from     SAWITH0                     D1
              group by D1.c3
                     , D1.c4)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
from   (
                select
                         0       as c1
                       , D1.c3   as c2
                       , D1.c4   as c3
                       , D1.c2   as c4
                       , D1.c1   as c5
                from     SAWITH1 D1
                order by c3
                       , c2 ) D1
where  rownum <= 75001