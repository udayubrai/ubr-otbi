-- ============================================================
-- REPORT  : Invoices (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, FND_CURRENCIES_B, FUN_BU_PERF_V, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_LOOKUPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 467.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
        T3791687.C502695300   as c3
      , T3791687.C441856931 as c4
      , T3791687.C311905569 as c5
      , T3791687.C471940374 as c6
      , T3791687.C286960595 as c7
    from
      (
        SELECT
          V453273660.INVOICE_NUM              AS C502695300
          , V382875220.MEANING                AS C441856931
          , V220341495.CURRENCY_CODE          AS C311905569
          , V144241035.UNROUNDED_ACCOUNTED_DR AS C471940374
          , V144241035.UNROUNDED_ACCOUNTED_CR AS C286960595
          , V453273660.INVOICE_ID2            AS PKA_InvoiceHeaderInvoiceId0
          , V144241035.AE_HEADER_ID           AS PKA_AeHeaderId0
          , V144241035.REF_AE_HEADER_ID       AS PKA_RefAeHeaderId0
          , V144241035.TEMP_LINE_NUM          AS PKA_TempLineNum0
          , V382875220.LOOKUP_TYPE            AS PKA_LookupType0
          , V382875220.LOOKUP_CODE            AS PKA_LookupCode0
        FROM
          (
            SELECT
              InvoiceDistribution.INVOICE_DISTRIBUTION_ID
              , InvoiceHeader.INVOICE_CURRENCY_CODE
              , InvoiceHeader.INVOICE_ID AS INVOICE_ID2
              , InvoiceHeader.INVOICE_NUM
              , ('AP_INV_DIST') AS SOURCEDISTRIBUTIONTYPE
            FROM
              AP_INVOICE_DISTRIBUTIONS_ALL InvoiceDistribution
              , AP_INVOICE_LINES_ALL InvoiceLine
              , AP_INVOICES_ALL InvoiceHeader
              , FUN_BU_PERF_V BusinessUnit
            WHERE
           
                InvoiceDistribution.INVOICE_ID            = InvoiceLine.INVOICE_ID
              AND InvoiceDistribution.INVOICE_LINE_NUMBER = InvoiceLine.LINE_NUMBER
              AND InvoiceLine.INVOICE_ID                  = InvoiceHeader.INVOICE_ID
              AND InvoiceDistribution.ORG_ID              = BusinessUnit.BU_ID) V453273660
          , (
            SELECT
              CurrenciesBPEO.CURRENCY_CODE
              , CurrenciesBPEO.DIGITAL_CURRENCY_CODE
            FROM
              FND_CURRENCIES_B CurrenciesBPEO) V220341495
          , (
            SELECT
              /*+ qb_name(SubledgerJournalDistributionPVO) */
              Xladistlink.AE_HEADER_ID
              , Xladistlink.REF_AE_HEADER_ID
              , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
              , Xladistlink.SOURCE_DISTRIBUTION_TYPE
              , Xladistlink.TEMP_LINE_NUM
              , Xladistlink.UNROUNDED_ACCOUNTED_CR
              , Xladistlink.UNROUNDED_ACCOUNTED_DR
              , Xlalines.ACCOUNTING_CLASS_CODE
            FROM
              XLA_DISTRIBUTION_LINKS Xladistlink
              , XLA_AE_LINES Xlalines
            WHERE
              (
                Xladistlink.AE_HEADER_ID     = Xlalines.AE_HEADER_ID
              AND Xladistlink.AE_LINE_NUM    = Xlalines.AE_LINE_NUM
              AND Xladistlink.APPLICATION_ID = Xlalines.APPLICATION_ID)
            AND (
                (
                  (
                    Xlalines.CODE_COMBINATION_ID <> -1 ) ) )) V144241035
          , (
            SELECT
              LookupPEO.LOOKUP_CODE
              , LookupPEO.LOOKUP_TYPE
              , LookupPEO.MEANING
            FROM
              XLA_LOOKUPS LookupPEO
            WHERE
              (
                (
                  LookupPEO.LOOKUP_TYPE = 'XLA_ACCOUNTING_CLASS' ) ) ) V382875220
        WHERE
          V453273660.INVOICE_CURRENCY_CODE     = V220341495.CURRENCY_CODE
        AND V453273660.INVOICE_DISTRIBUTION_ID = V144241035.SOURCE_DISTRIBUTION_ID_NUM_1(+)
        AND V453273660.SOURCEDISTRIBUTIONTYPE  = V144241035.SOURCE_DISTRIBUTION_TYPE(    +)
        AND V144241035.ACCOUNTING_CLASS_CODE   = V382875220.LOOKUP_CODE(                 +)) T3791687)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      sum(D1.c6)   as c1
      , sum(D1.c7) as c2
      , D1.c3      as c3
      , D1.c4      as c4
      , D1.c5      as c5
    from
      SAWITH0 D1
    group by
      D1.c3
      , D1.c4
      , D1.c5)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
from
  (
    select
      0       as c1
      , D1.c3 as c2
      , D1.c4 as c3
      , D1.c5 as c4
      , D1.c2 as c5
      , D1.c1 as c6
    from
      SAWITH1 D1
    order by
      c2
      , c3
      , c4 ) D1
where
  rownum <= 75001