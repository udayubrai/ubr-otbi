-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 489.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T288632.C100363242 as c1
            from   (
                          SELECT
                                 V65725318.NAME4                 AS C100363242
                               , V65725318.ORGANIZATION_ID4      AS PKA_InvOrgNamePEOOrganization0
                               , V65725318.EFFECTIVE_START_DATE1 AS PKA_InvOrgNamePEOEffectiveSta0
                               , V65725318.EFFECTIVE_END_DATE1   AS PKA_InvOrgNamePEOEffectiveEnd0
                               , V65725318.LANGUAGE1             AS PKA_InvOrgNamePEOLanguage0
                          FROM   (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_ID
                                             , InvOrgNamePEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                             , InvOrgNamePEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                             , InvOrgNamePEO.LANGUAGE             AS LANGUAGE1
                                             , InvOrgNamePEO.NAME                 AS NAME4
                                             , InvOrgNamePEO.ORGANIZATION_ID      AS ORGANIZATION_ID4
                                        FROM   INV_ORG_PARAMETERS                 OrganizationParameterPEO
                                             , HR_ORGANIZATION_UNITS_F_TL         InvOrgNamePEO
                                        WHERE  (
                                                 OrganizationParameterPEO.ORGANIZATION_ID = InvOrgNamePEO.ORGANIZATION_ID(+)
                                                 AND (
                                                   USERENV('LANG')) = InvOrgNamePEO.LANGUAGE(+))
                                        AND    (
                                                 (
                                                   1=1))) V65725318) T288632)
select
       D1.c1 as c1
     , D1.c2 as c2
from   (
                       select distinct
                                       0       as c1
                                     , D1.c1   as c2
                       from            SAWITH0 D1
                       order by        c2 ) D1
where  rownum <= 75001