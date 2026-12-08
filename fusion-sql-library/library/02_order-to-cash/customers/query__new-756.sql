-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 756.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2224767.C310524679 as c1
    , T2224767.C302668183 as c2
    , T2224767.C421708757 as c3
    from
      (
        SELECT
          V390585951.PARTY_NAME            AS C310524679
        , V162538279.ORIG_SYSTEM_REFERENCE AS C302668183
        , V162538279.ORIG_SYSTEM_NAME      AS C421708757
        , V390585951.PARTY_ID              AS PKA_PartyId0
        , V162538279.ORIG_SYSTEM_REF_ID    AS PKA_OrigSystemRefId0
        , V162538279.ORIG_SYSTEM_ID        AS PKA_OrigSystemOrigSystemId0
        FROM
          (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
            , CustomerPartyPEO.PARTY_NAME
            , ('HZ_PARTIES') AS TABLE_NAME
            FROM
              HZ_PARTIES CustomerPartyPEO
          )
          V390585951
        , (
            SELECT
              OriginalSystemReference.ORIG_SYSTEM_REF_ID
            , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
            , OriginalSystemReference.OWNER_TABLE_ID
            , OriginalSystemReference.OWNER_TABLE_NAME
            , OrigSystem.ORIG_SYSTEM_ID
            , OrigSystem.ORIG_SYSTEM_NAME
            FROM
              HZ_ORIG_SYS_REFERENCES OriginalSystemReference
            , HZ_ORIG_SYSTEMS_VL     OrigSystem
            WHERE
              OriginalSystemReference.ORIG_SYSTEM = OrigSystem.ORIG_SYSTEM(+)
          )
          V162538279
        WHERE
          (
            V390585951.PARTY_ID       = V162538279.OWNER_TABLE_ID(+)
            AND V390585951.TABLE_NAME = V162538279.OWNER_TABLE_NAME(+)
          )
          AND
          (
            (
              (
                V162538279.ORIG_SYSTEM_REFERENCE = '9913291'
              )
            )
          )
      )
      T2224767
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
from
  (
    select distinct
      0     as c1
    , D1.c1 as c2
    , D1.c2 as c3
    , D1.c3 as c4
    from
      SAWITH0 D1
    order by
      c3
    , c2
    , c4
  )
  D1
where
  rownum <= 75001