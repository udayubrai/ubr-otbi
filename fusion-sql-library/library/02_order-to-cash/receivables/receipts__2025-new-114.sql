-- ============================================================
-- REPORT  : Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, FUN_BU_PERF_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 114@2024-09-30_190341 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      distinct T289141.C323954783 as c2
      , T289141.C279046507        as c3
      , T289141.C113046315        as c4
    from
      (
        SELECT
          V164358532.TRX_DATE                  AS C323954783
          , V164358532.RECEIPT_NUMBER          AS C279046507
          , V164358532.STATUS                  AS C113046315
          , V164358532.CASH_RECEIPT_HISTORY_ID AS PKA_CashReceiptHistoryId0
          , V164358532.RCT_CASH_RECEIPT_ID     AS PKA_ReceiptCashReceiptId0
        FROM
          (
            SELECT
              History.CASH_RECEIPT_HISTORY_ID
              , History.STATUS
              , History.TRX_DATE
              , Receipt.CASH_RECEIPT_ID AS RCT_CASH_RECEIPT_ID
              , Receipt.RECEIPT_NUMBER
            FROM
              AR_CASH_RECEIPT_HISTORY_ALL History
              , AR_CASH_RECEIPTS_ALL Receipt
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                History.CASH_RECEIPT_ID = Receipt.CASH_RECEIPT_ID
              AND History.ORG_ID        = BusinessUnit.BU_ID)
            AND (
                (
                  1=1))) V164358532) T289141)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      T289142.C389230568   as c1
      , T289142.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING               AS C389230568
          , V72673585.LOOKUP_CODE         AS C164164071
          , V72673585.LANGUAGE            AS C343259318
          , V72673585.LOOKUP_TYPE         AS C417433804
          , V72673585.VIEW_APPLICATION_ID AS C456636657
          , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'RECEIPT_CREATION_STATUS' ) )
          AND (
              (
                V72673585.VIEW_APPLICATION_ID = 222 ) )
          AND (
              (
                V72673585.SET_ID = 0 ) )
          AND (
              (
                V72673585.LANGUAGE = 'US' ) ) )) T289142)
  , SAWITH2 AS
  (
    select
      /*+ inline */
      D2.c1   as c1
      , D1.c4 as c2
      , D1.c2 as c3
      , D1.c3 as c4
    from
      SAWITH0 D1
    left outer join
      SAWITH1 D2
    On
      D1.c4 = D2.c2)
  , SAWITH3 AS
  (
    select
      /*+ inline */
      distinct nvl(D901.c1 , D901.c2) as c1
      , D901.c3                       as c2
      , D901.c4                       as c3
      , D901.c2                       as c4
    from
      SAWITH2 D901)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
from
  (
    select
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
      , D1.c3 as c4
      , D1.c4 as c5
    from
      SAWITH3 D1
    order by
      c4
      , c3
      , c2
      , c5 ) D1
where
  rownum <= 75001