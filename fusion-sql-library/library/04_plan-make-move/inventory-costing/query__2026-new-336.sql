-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_ORG_PARAMETERS, INV_ORG_PARAMETERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 336.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T4393918.C404503620 as c2
                 , T4393918.C514419084 as c3
                 , T4393918.C431267701 as c4
            from   (
                          SELECT
                                 V535636483.NAME1            AS C404503620
                               , V378971821.NAME1            AS C514419084
                               , V133866649.HEADER_NUMBER    AS C431267701
                               , V133866649.REQUESTED_QTY    AS C339331219
                               , V378971821.LEGAL_ENTITY_ID  AS C440857940
                               , V133866649.LINE_ID          AS PKA_TransferOrderLinePEOLineI0
                               , V133866649.HEADER_ID        AS PKA_TransferOrderHeaderPEOHea0
                               , V378971821.ORGANIZATION_ID  AS PKA_OrganizationId0
                               , V378971821.LEGAL_ENTITY_ID2 AS PKA_XleEntityProfilesLegalEnt0
                               , V535636483.LEGAL_ENTITY_ID2 AS PKA_XleEntityProfilesLegalEnt1
                          FROM   (
                                        SELECT
                                               TransferOrderLinePEO.HEADER_ID
                                             
                                             , TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID
                                             , TransferOrderLinePEO.LINE_ID
                                             , TransferOrderLinePEO.REQUESTED_QTY
                                             
                                        FROM   INV_TRANSFER_ORDER_LINES   TransferOrderLinePEO
                                             
                                             , INV_ORG_PARAMETERS_V       DestinationOrgParameterPEO
                                        WHERE  (
                                                 TransferOrderLinePEO.HEADER_ID                       = TransferOrderHeaderPEO.HEADER_ID(+)
                                                
                                                 AND TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID = DestinationOrgParameterPEO.ORGANIZATION_ID)
                                          ) V133866649
                               , (
                                        SELECT
                                               OrganizationParameterPEO.LEGAL_ENTITY_ID
                                             , OrganizationParameterPEO.ORGANIZATION_ID
                                             , XleEntityProfiles.LEGAL_ENTITY_ID AS LEGAL_ENTITY_ID2
                                             , XleEntityProfiles.NAME            AS NAME1
                                        FROM   INV_ORG_PARAMETERS                OrganizationParameterPEO
                                             , XLE_ENTITY_PROFILES               XleEntityProfiles
                                        WHERE  OrganizationParameterPEO.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID(+)) V378971821
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_ID
                                             , XleEntityProfiles.LEGAL_ENTITY_ID AS LEGAL_ENTITY_ID2
                                             , XleEntityProfiles.NAME            AS NAME1
                                        FROM   INV_ORG_PARAMETERS                OrganizationParameterPEO
                                             , XLE_ENTITY_PROFILES               XleEntityProfiles
                                        WHERE  OrganizationParameterPEO.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID(+)) V535636483
                          WHERE  (
                                   V133866649.SOURCE_ORGANIZATION_ID          = V378971821.ORGANIZATION_ID(+)
                                   AND V133866649.DESTINATION_ORGANIZATION_ID = V535636483.ORGANIZATION_ID(+))
                          AND    (
                                   (
                                     (
                                       V133866649.HEADER_NUMBER = '153135' ) ) )) T4393918)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
from   (
                       select distinct
                                       0       as c1
                                     , D1.c2   as c2
                                     , D1.c3   as c3
                                     , D1.c4   as c4
                       from            SAWITH0 D1
                       order by        c4
                                     , c2
                                     , c3 ) D1
where  rownum <= 75001