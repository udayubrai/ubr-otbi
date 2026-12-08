-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : POZ_DF_SCORING_CRITERIA, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 258.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T5552905.C217455915 as c2
                 , T5552905.C323161287 as c3
            from
                   (
                          SELECT
                                 V368774317.EMAIL_ADDRESS  AS C217455915
                               , V448314251.SEGMENT1       AS C323161287
                               , V368774317.PARTY_SITE_ID  AS C235363076
                               , V327536137.CRITERION_ID   AS C229190129
                               , V42215890.SUPP_PARTY_ID   AS C271792894
                               , V42215890.VENDOR_ID       AS C117622387
                               , V42215890.VENDOR_SITE_ID  AS C411544560
                               , V42215890.PERSON_PARTY_ID AS C52941634
                               , V42215890.PRC_BU_ID       AS C273469138
                               , V42215890.PARTY_SITE_ID   AS C90956994
                               , V448314251.VENDOR_ID557   AS PKA_VendorId0
                          FROM
                                 (
                                        SELECT
                                               SupplierFactLessFact.SUPP_PARTY_ID
                                             , SupplierFactLessFact.VENDOR_ID
                                             , SupplierFactLessFact.VENDOR_SITE_ID
                                             , SupplierFactLessFact.PERSON_PARTY_ID
                                             , SupplierFactLessFact.PRC_BU_ID
                                             , SupplierFactLessFact.PARTY_SITE_ID
                                             , SupplierFactLessFact.CARRIER_ID
                                        FROM
                                               POZ_SUPP_SITES_CONTACTS_V SupplierFactLessFact
                                 )
                                 V42215890
                               , (
                                        SELECT
                                               Supplier.SEGMENT1
                                             , Supplier.VENDOR_ID AS VENDOR_ID557
                                        FROM
                                               POZ_SUPPLIERS Supplier
                                 )
                                 V448314251
                               , (
                                        SELECT
                                               DataFoxScoringCriteriaPEO.CRITERION_ID
                                             , DataFoxScoringCriteriaPEO.VENDOR_ID
                                        FROM
                                               poz_df_scoring_criteria DataFoxScoringCriteriaPEO
                                 )
                                 V327536137
                               , (
                                        SELECT
                                               SupplierAddress.PARTY_SITE_ID
                                             , SupplierAddress.EMAIL_ADDRESS
                                        FROM
                                               POZ_SUPPLIER_ADDRESS_V SupplierAddress
                                 )
                                 V368774317
                          WHERE
                                 (
                                        V42215890.VENDOR_ID         = V448314251.VENDOR_ID557
                                        AND V448314251.VENDOR_ID557 = V327536137.VENDOR_ID(+)
                                        AND V42215890.PARTY_SITE_ID = V368774317.PARTY_SITE_ID(+)
                                 )
                                 AND
                                 (
                                        (
                                               (
                                                      V448314251.SEGMENT1 = '11837'
                                               )
                                        )
                                 )
                   )
                   T5552905
     )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
from
       (
                select distinct
                         0     as c1
                       , D1.c2 as c2
                       , D1.c3 as c3
                from
                         SAWITH0 D1
                order by
                         c3
                       , c2
       )
       D1
where
       rownum <= 75001