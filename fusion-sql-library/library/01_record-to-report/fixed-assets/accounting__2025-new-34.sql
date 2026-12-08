-- ============================================================
-- REPORT  : Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_LOCATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 34@2024-11-18_195739 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T1636841.C168203169 as c1
    from
      (
        SELECT
          V501923715.CONCAT_VALUES AS C168203169
          , V501923715.s_g_0       AS PKA_s_g_00
          , V501923715.s_g_1       AS PKA_s_g_10
        FROM
          (
            SELECT
              /*+ qb_name(LocationBIVO) */
              BIFlexfieldEO.LOCATION_ID                 AS s_g_0
                , BIFlexfieldEO.STRUCTURE_INSTANCE_NUMBER AS s_g_1
                , (decode(BIFlexfieldEO.STRUCTURE_INSTANCE_NUMBER
                ,7002,BIFlexfieldEO.SEGMENT1||'-'||BIFlexfieldEO.SEGMENT2||'-'||BIFlexfieldEO.SEGMENT3||'-'||BIFlexfieldEO.SEGMENT4||'-'||BIFlexfieldEO.SEGMENT5
                  ,null)) AS CONCAT_VALUES
              , BIFlexfieldEO.SEGMENT1
              ,BIFlexfieldEO.SEGMENT2
              ,BIFlexfieldEO.SEGMENT3
              ,BIFlexfieldEO.SEGMENT4
              ,BIFlexfieldEO.SEGMENT5
            FROM
              FA_LOCATIONS BIFlexfieldEO) V501923715) T1636841)
select
  D1.c1   as c1
  , D1.c2 as c2
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
    from
      SAWITH0 D1
    order by
      c2 ) D1
where
  rownum <= 75001