-- ============================================================
-- REPORT  : Customers Employees (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : FND_SETID_SETS_VL, HZ_CLASS_CATEGORY_CODES_V, HZ_CODE_ASSIGNMENTS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_PARTY_SITES, ZX_EXEMPTIONS, ZX_FC_TYPES_VL, ZX_REGIMES_VL, ZX_REPORT_CODES_ASSOC
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 604.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T2474405.C69081989  as c5
                 , T2474405.C42136419  as c8
                 , T2474405.C318910879 as c9
            from   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER    AS C69081989
                               , V131818700.PARTY_SITE_NAME   AS C42136419
                               , V131818700.PARTY_SITE_NUMBER AS C318910879
                               , V131818700.CUST_ACCT_ID      AS PKA_CustAccountId0
                               , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
                          FROM   (
                                        SELECT
                                               PartyTaxProfile.PARTY_TAX_PROFILE_ID
                                             , PartyTaxProfile.PARTY_ID
                                        FROM   ZX_PARTY_TAX_PROFILE PartyTaxProfile
                                        WHERE  (
                                                 (
                                                   PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY_SITE' ) ) ) V492603952
                               , (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.PARTY_SITE_NAME
                                             , PartySite.PARTY_SITE_NUMBER
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_PARTY_SITES             PartySite
                                        WHERE  (
                                                 (
                                                   CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                                   AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                                   AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +))
                                                 AND (
                                                   (
                                                     1=1)
                                                   AND (
                                                     1=1)))
                                        AND    (
                                                 (
                                                   1=1))) V131818700
                          WHERE  (
                                   V492603952.PARTY_ID(+) = V131818700.PARTY_SITE_ID)
                          AND    (
                                   (
                                     (
                                       V131818700.ACCOUNT_NUMBER = 'ZZ114644T2' ) ) )) T2474405)
   , SAWITH1 AS
     (
            select
                   /*+ inline */
                   T2474407.C69081989  as c5
                 , T2474407.C42136419  as c8
                 , T2474407.C318910879 as c9
            from   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER    AS C69081989
                               , V131818700.PARTY_SITE_NAME   AS C42136419
                               , V131818700.PARTY_SITE_NUMBER AS C318910879
                               , V131818700.CUST_ACCT_ID      AS PKA_CustAccountId0
                               , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
                          FROM   (
                                        SELECT
                                               PartyTaxProfile.PARTY_ID
                                             , PartyTaxProfile.PARTY_TAX_PROFILE_ID
                                        FROM   ZX_PARTY_TAX_PROFILE  PartyTaxProfile
                                             , ZX_REPORT_CODES_ASSOC TaxReportCodeAssoc
                                        WHERE  (
                                                 PartyTaxProfile.PARTY_TAX_PROFILE_ID = TaxReportCodeAssoc.ENTITY_ID(+))
                                        AND    (
                                                 (
                                                   (
                                                     PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY_SITE' )
                                                   AND (
                                                     TaxReportCodeAssoc.ENTITY_CODE = 'ZX_PARTY_TAX_PROFILE' ) ) )) V33220739
                               , (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.PARTY_SITE_NAME
                                             , PartySite.PARTY_SITE_NUMBER
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_PARTY_SITES             PartySite
                                        WHERE  (
                                                 (
                                                   CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                                   AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                                   AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +))
                                                 AND (
                                                   (
                                                     1=1)
                                                   AND (
                                                     1=1)))
                                        AND    (
                                                 (
                                                   1=1))) V131818700
                          WHERE  (
                                   V33220739.PARTY_ID(+) = V131818700.PARTY_SITE_ID)
                          AND    (
                                   (
                                     (
                                       V131818700.ACCOUNT_NUMBER = 'ZZ114644T2' ) ) )) T2474407)
   , SAWITH2 AS
     (
            select
                   /*+ inline */
                   T2474408.C69081989  as c5
                 , T2474408.C42136419  as c8
                 , T2474408.C318910879 as c9
            from   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER    AS C69081989
                               , V131818700.PARTY_SITE_NAME   AS C42136419
                               , V131818700.PARTY_SITE_NUMBER AS C318910879
                               , V131818700.CUST_ACCT_ID      AS PKA_CustAccountId0
                               , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
                          FROM   (
                                        SELECT
                                               PartyTaxProfile.PARTY_TAX_PROFILE_ID
                                             , PartyTaxProfile.PARTY_ID
                                        FROM   ZX_PARTY_TAX_PROFILE PartyTaxProfile
                                        WHERE  (
                                                 (
                                                   PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY_SITE' ) ) ) V384681634
                               , (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.PARTY_SITE_NAME
                                             , PartySite.PARTY_SITE_NUMBER
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_PARTY_SITES             PartySite
                                        WHERE  (
                                                 (
                                                   CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                                   AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                                   AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +))
                                                 AND (
                                                   (
                                                     1=1)
                                                   AND (
                                                     1=1)))
                                        AND    (
                                                 (
                                                   1=1))) V131818700
                          WHERE  (
                                   V384681634.PARTY_ID(+) = V131818700.PARTY_SITE_ID)
                          AND    (
                                   (
                                     (
                                       V131818700.ACCOUNT_NUMBER = 'ZZ114644T2' ) ) )) T2474408)
   , SAWITH3 AS
     (
            select
                   /*+ inline */
                   T2474409.C69081989  as c5
                 , T2474409.C42136419  as c8
                 , T2474409.C318910879 as c9
            from   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER    AS C69081989
                               , V131818700.PARTY_SITE_NAME   AS C42136419
                               , V131818700.PARTY_SITE_NUMBER AS C318910879
                               , V131818700.CUST_ACCT_ID      AS PKA_CustAccountId0
                               , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
                          FROM   (
                                        SELECT
                                               PartyTaxProfile.PARTY_ID
                                             , PartyTaxProfile.PARTY_TAX_PROFILE_ID
                                        FROM   ZX_PARTY_TAX_PROFILE      PartyTaxProfile
                                             , HZ_CODE_ASSIGNMENTS       CodeAssignment
                                             , HZ_CLASS_CATEGORY_CODES_V ClassCatCode
                                             , ZX_FC_TYPES_VL            FiscalClassType
                                        WHERE  (
                                                 PartyTaxProfile.PARTY_TAX_PROFILE_ID = CodeAssignment.OWNER_TABLE_ID(+)
                                                 AND CodeAssignment.CLASS_CATEGORY    = ClassCatCode.CLASS_CATEGORY(  +)
                                                 AND CodeAssignment.CLASS_CODE        = ClassCatCode.CLASS_CODE(      +)
                                                 AND ClassCatCode.CLASS_CATEGORY      = FiscalClassType.OWNER_ID_CHAR(+))
                                        AND    (
                                                 (
                                                   (
                                                     PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY_SITE' )
                                                   AND (
                                                     FiscalClassType.CLASSIFICATION_TYPE_CATEG_CODE = 'PARTY_FISCAL_CLASS' ) ) )) V304947551
                               , (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.PARTY_SITE_NAME
                                             , PartySite.PARTY_SITE_NUMBER
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_PARTY_SITES             PartySite
                                        WHERE  (
                                                 (
                                                   CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                                   AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                                   AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +))
                                                 AND (
                                                   (
                                                     1=1)
                                                   AND (
                                                     1=1)))
                                        AND    (
                                                 (
                                                   1=1))) V131818700
                          WHERE  (
                                   V304947551.PARTY_ID(+) = V131818700.PARTY_SITE_ID)
                          AND    (
                                   (
                                     (
                                       V131818700.ACCOUNT_NUMBER = 'ZZ114644T2' ) ) )) T2474409)
   , SAWITH4 AS
     (
       (
              select
                     ''      as c1
                   , ''      as c2
                   , ''      as c3
                   , ''      as c4
                   , D1.c5   as c5
                   , D1.c8   as c8
                   , D1.c9   as c9
              from   SAWITH0 D1
              
              union all
              
              select
                     T2474406.C192504554 as c1
                   , T2474406.C282840420 as c2
                   , T2474406.C43188956  as c3
                   , T2474406.C191642546 as c4
                   , T2474406.C69081989  as c5
                   , T2474406.C42136419  as c8
                   , T2474406.C318910879 as c9
              from   (
                            SELECT
                                   V426064334.TAX_REGIME_CODE           AS C192504554
                                 , V426064334.EXEMPT_CERTIFICATE_NUMBER AS C282840420
                                 , V426064334.TAX_REGIME_NAME           AS C43188956
                                 , V426064334.EXEMPTION_TYPE_CODE       AS C191642546
                                 , V131818700.ACCOUNT_NUMBER            AS C69081989
                                 , V131818700.PARTY_SITE_NAME           AS C42136419
                                 , V131818700.PARTY_SITE_NUMBER         AS C318910879
                                 , V426064334.TAX_EXEMPTION_ID          AS PKA_TaxExemptionId0
                                 , V426064334.TAX_REGIME_ID             AS PKA_TaxRegimeTaxRegimeId0
                                 , V131818700.CUST_ACCT_ID              AS PKA_CustAccountId0
                                 , V131818700.PARTY_SITE_ID             AS PKA_PartySitePartySiteId0
                            FROM   (
                                          SELECT
                                                 PartyTaxProfile.PARTY_TAX_PROFILE_ID
                                               , PartyTaxProfile.PARTY_ID
                                               , TaxExemption.EXEMPT_CERTIFICATE_NUMBER
                                               , TaxExemption.EXEMPTION_TYPE_CODE
                                               , TaxExemption.TAX_EXEMPTION_ID
                                               , TaxExemption.TAX_REGIME_CODE
                                               , TaxRegime.TAX_REGIME_ID
                                               , TaxRegime.TAX_REGIME_NAME
                                          FROM   ZX_PARTY_TAX_PROFILE PartyTaxProfile
                                               , ZX_EXEMPTIONS        TaxExemption
                                               , ZX_REGIMES_VL        TaxRegime
                                          WHERE  (
                                                   PartyTaxProfile.PARTY_TAX_PROFILE_ID = TaxExemption.PARTY_TAX_PROFILE_ID(+)
                                                   AND TaxExemption.TAX_REGIME_CODE     = TaxRegime.TAX_REGIME_CODE(        +))
                                          AND    (
                                                   (
                                                     (
                                                       PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY_SITE' ) ) )) V426064334
                                 , (
                                          SELECT
                                                 CustomerAccount.ACCOUNT_NUMBER
                                               , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                               , PartySite.PARTY_SITE_ID
                                               , PartySite.PARTY_SITE_NAME
                                               , PartySite.PARTY_SITE_NUMBER
                                               , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                          FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                               , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                               , FND_SETID_SETS_VL          SetIdSet
                                               , HZ_PARTY_SITES             PartySite
                                          WHERE  (
                                                   (
                                                     CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                                     AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                                     AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +))
                                                   AND (
                                                     (
                                                       1=1)
                                                     AND (
                                                       1=1)))
                                          AND    (
                                                   (
                                                     1=1))) V131818700
                            WHERE  (
                                     V426064334.PARTY_ID(+) = V131818700.PARTY_SITE_ID)
                            AND    (
                                     (
                                       (
                                         V131818700.ACCOUNT_NUMBER = 'ZZ114644T2' ) ) )) T2474406
              
              union all
              
              select
                     ''      as c1
                   , ''      as c2
                   , ''      as c3
                   , ''      as c4
                   , D1.c5   as c5
                   , D1.c8   as c8
                   , D1.c9   as c9
              from   SAWITH1 D1
              
              union all
              
              select
                     ''      as c1
                   , ''      as c2
                   , ''      as c3
                   , ''      as c4
                   , D1.c5   as c5
                   , D1.c8   as c8
                   , D1.c9   as c9
              from   SAWITH2 D1
              
              union all
              
              select
                     ''      as c1
                   , ''      as c2
                   , ''      as c3
                   , ''      as c4
                   , D1.c5   as c5
                   , D1.c8   as c8
                   , D1.c9   as c9
              from   SAWITH3 D1))
   , SAWITH5 AS
     (
            select
                   /*+ inline */
                   distinct D0.c5 as c2
                 , D0.c8          as c3
                 , D0.c9          as c4
                 , D0.c2          as c5
                 , D0.c4          as c6
                 , D0.c1          as c7
                 , D0.c3          as c8
            from   SAWITH4        D0)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
     , D1.c6 as c6
     , D1.c7 as c7
     , D1.c8 as c8
from   (
                select
                         0       as c1
                       , D1.c2   as c2
                       , D1.c3   as c3
                       , D1.c4   as c4
                       , D1.c5   as c5
                       , D1.c6   as c6
                       , D1.c7   as c7
                       , D1.c8   as c8
                from     SAWITH5 D1
                order by c2
                       , c3
                       , c4
                       , c7 ) D1
where  rownum <= 75001