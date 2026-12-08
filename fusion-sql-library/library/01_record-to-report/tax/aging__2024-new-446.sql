-- ============================================================
-- REPORT  : Aging (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : FUN_BU_PERF_V, ZX_PARTY_TAX_PROFILE, ZX_TAXES_B, ZX_TAXES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 446.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T1932429.C220998754   as c1
      , T1932429.C515794870 as c2
    from
      (
        SELECT
          V292332980.PERIOD_NAME         AS C220998754
          , V292332980.TAX_FULL_NAME     AS C515794870
          , V292332980.TAX_BUCKET_ID     AS PKA_WithholdingBucketTaxBucke0
          , V292332980.TAXES_TL_LANGUAGE AS PKA_TaxesTLLanguage0
          , V292332980.TAXES_TL_TAX_ID   AS PKA_TaxesTLTaxId0
        FROM
          (
            SELECT
              WithholdingBucket.PERIOD_NAME
              , WithholdingBucket.TAX_BUCKET_ID
              , TaxesTL.TAX_FULL_NAME
              , TaxesTL.TAX_ID   AS TAXES_TL_TAX_ID
              , TaxesTL.LANGUAGE AS TAXES_TL_LANGUAGE
            FROM
              ZX_BUCKETS_F WithholdingBucket
              , ZX_TAXES_B Taxes
              , ZX_TAXES_TL TaxesTL
              , ZX_PARTY_TAX_PROFILE PartyTaxProfile
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                WithholdingBucket.TAX               = Taxes.TAX
              AND WithholdingBucket.TAX_REGIME_CODE = Taxes.TAX_REGIME_CODE
              AND Taxes.TAX_ID                      = TaxesTL.TAX_ID(+)
              AND (
                  userenv('LANG'))                             = TaxesTL.LANGUAGE(+)
              AND WithholdingBucket.FIRST_PARTY_TAX_PROFILE_ID = PartyTaxProfile.PARTY_TAX_PROFILE_ID
              AND PartyTaxProfile.PARTY_ID                     = BusinessUnit.BU_ID)
            AND (
                (
                  1=1))) V292332980) T1932429)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH0 D1
    order by
      c3
      , c2 ) D1
where
  rownum <= 75001