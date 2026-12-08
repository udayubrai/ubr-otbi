-- ============================================================
-- REPORT  : Employees Suppliers (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, PER_LOCATION_DETAILS_F_TL, PER_LOCATION_DETAILS_F_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : ship to.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T1225845.C384517743   as c1
      , T1225845.C149525280 as c2
      , T1225845.C204078633 as c3
    from
      (
        SELECT
          V108724225.BU_NAME1                 AS C384517743
          , V516969652.LOCATION_NAME          AS C149525280
          , V105343605.LOCATION_NAME          AS C204078633
          , V516969652.LANGUAGE               AS C414115408
          , V105343605.LANGUAGE               AS C175576091
          , V108724225.BU_ID2                 AS PKA_BillToBuBusinessUnitId0
          , V516969652.LOCATION_DETAILS_ID61  AS PKA_LocationDetailsId0
          , V516969652.EFFECTIVE_START_DATE69 AS PKA_EffectiveStartDate0
          , V516969652.EFFECTIVE_END_DATE77   AS PKA_EffectiveEndDate0
          , V105343605.LOCATION_DETAILS_ID61  AS PKA_LocationDetailsId1
          , V105343605.EFFECTIVE_START_DATE69 AS PKA_EffectiveStartDate1
          , V105343605.EFFECTIVE_END_DATE77   AS PKA_EffectiveEndDate1
        FROM
          (
            SELECT
              SupplierSiteAssignments.ASSIGNMENT_ID
              , SupplierSiteAssignments.BILL_TO_LOCATION_ID
              , SupplierSiteAssignments.SHIP_TO_LOCATION_ID
              , BillToBu.BU_ID   AS BU_ID2
              , BillToBu.BU_NAME AS BU_NAME1
            FROM
              POZ_SITE_ASSIGNMENTS_ALL_M SupplierSiteAssignments
              , FUN_ALL_BUSINESS_UNITS_V BillToBu
            WHERE
              SupplierSiteAssignments.BILL_TO_BU_ID = BillToBu.BU_ID(+)) V108724225
          , (
            SELECT
              LocationDetailsTranslationPEO.LOCATION_DETAILS_ID    AS LOCATION_DETAILS_ID61
              , LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE69
              , LocationDetailsTranslationPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE77
              , LocationDetailsTranslationPEO.LANGUAGE
              , LocationDetailsTranslationPEO.LOCATION_NAME
              , LocationDetailsPEO.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
              , LocationDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
              , LocationDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
              , LocationDetailsPEO.LOCATION_ID
            FROM
              PER_LOCATION_DETAILS_F_VL LocationDetailsPEO
              , PER_LOCATION_DETAILS_F_TL LocationDetailsTranslationPEO
            WHERE
              LocationDetailsPEO.LOCATION_DETAILS_ID    = LocationDetailsTranslationPEO.LOCATION_DETAILS_ID
            AND LocationDetailsPEO.EFFECTIVE_START_DATE = LocationDetailsTranslationPEO.EFFECTIVE_START_DATE
            AND LocationDetailsPEO.EFFECTIVE_END_DATE   = LocationDetailsTranslationPEO.EFFECTIVE_END_DATE
            AND (
                DATE'2024-03-11' BETWEEN LocationDetailsPEO.EFFECTIVE_START_DATE AND LocationDetailsPEO.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-03-11' BETWEEN LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AND LocationDetailsTranslationPEO.EFFECTIVE_END_DATE)) V516969652
          , (
            SELECT
              LocationDetailsTranslationPEO.LOCATION_DETAILS_ID    AS LOCATION_DETAILS_ID61
              , LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE69
              , LocationDetailsTranslationPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE77
              , LocationDetailsTranslationPEO.LANGUAGE
              , LocationDetailsTranslationPEO.LOCATION_NAME
              , LocationDetailsPEO.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
              , LocationDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
              , LocationDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
              , LocationDetailsPEO.LOCATION_ID
            FROM
              PER_LOCATION_DETAILS_F_VL LocationDetailsPEO
              , PER_LOCATION_DETAILS_F_TL LocationDetailsTranslationPEO
            WHERE
              LocationDetailsPEO.LOCATION_DETAILS_ID    = LocationDetailsTranslationPEO.LOCATION_DETAILS_ID
            AND LocationDetailsPEO.EFFECTIVE_START_DATE = LocationDetailsTranslationPEO.EFFECTIVE_START_DATE
            AND LocationDetailsPEO.EFFECTIVE_END_DATE   = LocationDetailsTranslationPEO.EFFECTIVE_END_DATE
            AND (
                DATE'2024-03-11' BETWEEN LocationDetailsPEO.EFFECTIVE_START_DATE AND LocationDetailsPEO.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-03-11' BETWEEN LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AND LocationDetailsTranslationPEO.EFFECTIVE_END_DATE)) V105343605
        WHERE
          (
            V108724225.BILL_TO_LOCATION_ID   = V516969652.LOCATION_ID(+)
          AND V108724225.SHIP_TO_LOCATION_ID = V105343605.LOCATION_ID(+))
        AND (
            (
              (
                (
                  V516969652.LANGUAGE = 'US' ) )
            OR (
                (
                  V516969652.LANGUAGE IS NULL ) ) )
          AND (
              (
                (
                  V105343605.LANGUAGE = 'US' ) )
            OR (
                (
                  V105343605.LANGUAGE IS NULL ) ) ) )) T1225845)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
      , D1.c3 as c4
    from
      SAWITH0 D1
    order by
      c3
      , c4
      , c2 ) D1
where
  rownum <= 75001