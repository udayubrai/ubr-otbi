-- ============================================================
-- REPORT  : Employees Customers (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : HZ_CLASS_CATEGORY_CODES_V, HZ_CODE_ASSIGNMENTS, HZ_PARTIES, ZX_FC_TYPES_VL, ZX_REGISTRATIONS, ZX_REPORT_CODES_ASSOC
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 515.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2469343.C160744894 as c2
    from
      (
        SELECT
          V390585951.PARTY_NUMBER AS C160744894
          , V390585951.PARTY_ID   AS PKA_PartyId0
        FROM
          (
            SELECT
              PartyTaxProfile.PARTY_TAX_PROFILE_ID
              , PartyTaxProfile.PARTY_ID
            FROM
              ZX_PARTY_TAX_PROFILE PartyTaxProfile
            WHERE
              (
                (
                  PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' ) ) ) V452382290
          , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
              , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO) V390585951
        WHERE
          (
            V452382290.PARTY_ID(+) = V390585951.PARTY_ID)
        AND (
            (
              (
                V390585951.PARTY_NUMBER = '410003' ) ) )) T2469343)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      T2469344.C160744894 as c2
    from
      (
        SELECT
          V390585951.PARTY_NUMBER AS C160744894
          , V390585951.PARTY_ID   AS PKA_PartyId0
        FROM
          (
            SELECT
              PartyTaxProfile.PARTY_TAX_PROFILE_ID
              , PartyTaxProfile.PARTY_ID
            FROM
              ZX_PARTY_TAX_PROFILE PartyTaxProfile
            WHERE
              (
                (
                  PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' ) ) ) V52195212
          , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
              , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO) V390585951
        WHERE
          (
            V52195212.PARTY_ID(+) = V390585951.PARTY_ID)
        AND (
            (
              (
                V390585951.PARTY_NUMBER = '410003' ) ) )) T2469344)
  , SAWITH2 AS
  (
    select
      /*+ inline */
      T2469346.C160744894 as c2
    from
      (
        SELECT
          V390585951.PARTY_NUMBER AS C160744894
          , V390585951.PARTY_ID   AS PKA_PartyId0
        FROM
          (
            SELECT
              PartyTaxProfile.PARTY_ID
              , PartyTaxProfile.PARTY_TAX_PROFILE_ID
            FROM
              ZX_PARTY_TAX_PROFILE PartyTaxProfile
              , HZ_CODE_ASSIGNMENTS CodeAssignment
              , HZ_CLASS_CATEGORY_CODES_V ClassCatCode
              , ZX_FC_TYPES_VL FiscalClassType
            WHERE
              (
                PartyTaxProfile.PARTY_TAX_PROFILE_ID = CodeAssignment.OWNER_TABLE_ID(+)
              AND CodeAssignment.CLASS_CATEGORY      = ClassCatCode.CLASS_CATEGORY(  +)
              AND CodeAssignment.CLASS_CODE          = ClassCatCode.CLASS_CODE(      +)
              AND ClassCatCode.CLASS_CATEGORY        = FiscalClassType.OWNER_ID_CHAR(+))
            AND (
                (
                  (
                    PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' )
                AND (
                    FiscalClassType.CLASSIFICATION_TYPE_CATEG_CODE = 'PARTY_FISCAL_CLASS' ) ) )) V8395872
          , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
              , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO) V390585951
        WHERE
          (
            V8395872.PARTY_ID(+) = V390585951.PARTY_ID)
        AND (
            (
              (
                V390585951.PARTY_NUMBER = '410003' ) ) )) T2469346)
  , SAWITH3 AS
  (
    select
      /*+ inline */
      T2469347.C160744894 as c2
    from
      (
        SELECT
          V390585951.PARTY_NUMBER AS C160744894
          , V390585951.PARTY_ID   AS PKA_PartyId0
        FROM
          (
            SELECT
              PartyTaxProfile.PARTY_ID
              , PartyTaxProfile.PARTY_TAX_PROFILE_ID
            FROM
              ZX_PARTY_TAX_PROFILE PartyTaxProfile
              , ZX_REPORT_CODES_ASSOC TaxReportCodeAssoc
            WHERE
              (
                PartyTaxProfile.PARTY_TAX_PROFILE_ID = TaxReportCodeAssoc.ENTITY_ID(+))
            AND (
                (
                  (
                    PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' )
                AND (
                    TaxReportCodeAssoc.ENTITY_CODE = 'ZX_PARTY_TAX_PROFILE' ) ) )) V255763157
          , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
              , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO) V390585951
        WHERE
          (
            V255763157.PARTY_ID(+) = V390585951.PARTY_ID)
        AND (
            (
              (
                V390585951.PARTY_NUMBER = '410003' ) ) )) T2469347)
  , SAWITH4 AS
  (
    (
      select
        ''      as c1
        , D1.c2 as c2
      from
        SAWITH0 D1
      
      union all
      
      select
        ''      as c1
        , D1.c2 as c2
      from
        SAWITH1 D1
      
      union all
      
      select
        T2469345.C166751152   as c1
        , T2469345.C160744894 as c2
      from
        (
          SELECT
            V234748288.REGISTRATION_NUMBER AS C166751152
            , V390585951.PARTY_NUMBER      AS C160744894
            , V234748288.REGISTRATION_ID   AS PKA_TaxRegistrationRegistrati0
            , V390585951.PARTY_ID          AS PKA_PartyId0
          FROM
            (
              SELECT
                PartyTaxProfile.PARTY_TAX_PROFILE_ID
                , PartyTaxProfile.PARTY_ID
                , TaxRegistration.REGISTRATION_ID
                , TaxRegistration.REGISTRATION_NUMBER
              FROM
                ZX_PARTY_TAX_PROFILE PartyTaxProfile
                , ZX_REGISTRATIONS TaxRegistration
              WHERE
                (
                  PartyTaxProfile.PARTY_TAX_PROFILE_ID = TaxRegistration.PARTY_TAX_PROFILE_ID(+))
              AND (
                  (
                    (
                      PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY' ) ) )) V234748288
            , (
              SELECT
                /*+ qb_name(CustomerPVO) */
                CustomerPartyPEO.PARTY_ID
                , CustomerPartyPEO.PARTY_NUMBER
              FROM
                HZ_PARTIES CustomerPartyPEO) V390585951
          WHERE
            (
              V234748288.PARTY_ID(+) = V390585951.PARTY_ID)
          AND (
              (
                (
                  V390585951.PARTY_NUMBER = '410003' ) ) )) T2469345
      
      union all
      
      select
        ''      as c1
        , D1.c2 as c2
      from
        SAWITH2 D1
      
      union all
      
      select
        ''      as c1
        , D1.c2 as c2
      from
        SAWITH3 D1))
  , SAWITH5 AS
  (
    select
      /*+ inline */
      distinct D0.c2 as c1
      , D0.c1        as c2
    from
      SAWITH4 D0)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH5 D1
    order by
      c3
      , c2 ) D1
where
  rownum <= 75001