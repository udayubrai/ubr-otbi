-- ============================================================
-- REPORT  : Invoices (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FUN_BU_PERF_V, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/Bill to site number.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      distinct T289061.C443136633 as c2
      , T289061.C364048903        as c3
    from
      (
        SELECT
          V53877645.TRX_NUMBER           AS C443136633
          , V102674681.PARTY_SITE_NUMBER AS C364048903
          , V53877645.CUSTOMER_TRX_ID    AS C105514574
          , V102674681.PARTY_SITE_ID     AS PKA_PartySiteId0
        FROM
          (
            SELECT
              TransactionHeader.BILL_TO_SITE_USE_ID
              , TransactionHeader.CUSTOMER_TRX_ID
              , TransactionHeader.TRX_NUMBER
            FROM
              RA_CUSTOMER_TRX_ALL TransactionHeader
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                TransactionHeader.ORG_ID = BusinessUnit.BU_ID)
            AND (
                (
                  (
                    1=1))
              AND (
                  (
                    (
                      UPPER(TransactionHeader.TRX_CLASS) <> UPPER('BR') ) ) ) )) V53877645
          , (
            SELECT
              CustomerAccountSiteUsePEO.SITE_USE_ID
              , PartySitePEO.PARTY_SITE_ID
              , PartySitePEO.PARTY_SITE_NUMBER
              , LocationPEO.LOCATION_ID AS LOCATION_ID1
            FROM
              HZ_CUST_SITE_USES_ALL CustomerAccountSiteUsePEO
              , HZ_CUST_ACCT_SITES_ALL CustomerAccountSitePEO
              , HZ_PARTY_SITES PartySitePEO
              , HZ_LOCATIONS LocationPEO
            WHERE
              (
                CustomerAccountSiteUsePEO.CUST_ACCT_SITE_ID = CustomerAccountSitePEO.CUST_ACCT_SITE_ID
              AND CustomerAccountSitePEO.PARTY_SITE_ID      = PartySitePEO.PARTY_SITE_ID
              AND PartySitePEO.LOCATION_ID                  = LocationPEO.LOCATION_ID)
            AND (
                (
                  1=1)
              AND (
                  1=1))) V102674681
        WHERE
          V53877645.BILL_TO_SITE_USE_ID = V102674681.SITE_USE_ID(+)) T289061)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
    from
      SAWITH0 D1
    order by
      c3
      , c2 ) D1
where
  rownum <= 75001