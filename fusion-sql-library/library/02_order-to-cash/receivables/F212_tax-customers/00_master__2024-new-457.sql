-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_BU_PERF_V, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 457.sql (last saved 2025-07-28)
-- FAMILY  : F212 (master)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289163.C92195958    as c3
      , T289163.C480708916 as c4
      , T289163.C39336874  as c5
    from
      (
        SELECT
          V202750511.TAX_CLASSIFICATION_CODE AS C92195958
          , V202750511.LINE_TYPE223          AS C480708916
          , V202750511.EXTENDED_AMOUNT1      AS C39336874
          , V202750511.CUSTOMER_TRX_LINE_ID  AS PKA_CustomerTrxLineId0
        FROM
          (
            SELECT
              TransactionLine.CUSTOMER_TRX_LINE_ID
              , (NVL(TransactionLine.GROSS_EXTENDED_AMOUNT,TransactionLine.EXTENDED_AMOUNT)) AS EXTENDED_AMOUNT1
              , TransactionLine.EXTENDED_AMOUNT
              , TransactionLine.GROSS_EXTENDED_AMOUNT
              , TransactionLine.LINE_TYPE AS LINE_TYPE223
              , TransactionLine.TAX_CLASSIFICATION_CODE
            FROM
              RA_CUSTOMER_TRX_LINES_ALL TransactionLine
              , RA_CUSTOMER_TRX_ALL TransactionHeader
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                TransactionLine.CUSTOMER_TRX_ID = TransactionHeader.CUSTOMER_TRX_ID
              AND TransactionLine.ORG_ID        = BusinessUnit.BU_ID)
            AND (
                (
                  (
                    (
                      UPPER(TransactionHeader.TRX_CLASS) <> UPPER('BR') ) ) )
              AND (
                  (
                    1=1)) )) V202750511) T289163)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      D1.c3        as c1
      , D1.c4      as c2
      , sum(D1.c5) as c3
    from
      SAWITH0 D1
    group by
      D1.c3
      , D1.c4)
      , SAWITH2 AS
  (
    select
      /*+ inline */
      sum(
        case
        when
          D1.c2 = 'TAX'
        then
          D1.c3
        else
          0
        end ) as c1
      , sum(
        case
        when
          D1.c2 = 'LINE'
        then
          D1.c3
        else
          0
        end ) as c2
      , D1.c1 as c3
    from
      SAWITH1 D1
    group by
      D1.c1)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
from
  (
    select
      0       as c1
      , D1.c3 as c2
      , D1.c2 as c3
      , D1.c1 as c4
    from
      SAWITH2 D1
    order by
      c2 ) D1
where
  rownum <= 75001