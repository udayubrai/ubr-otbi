-- ============================================================
-- REPORT  : Projects (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 701.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    SELECT
      OrgUnitClassificationPEO.ORG_UNIT_CLASSIFICATION_ID
    , OrgUnitClassificationPEO.EFFECTIVE_START_DATE
    , OrgUnitClassificationPEO.EFFECTIVE_END_DATE
    , OrganizationUnitPEO.ORGANIZATION_ID                 AS UNIT_EO_ORGANIZATION_ID
    , OrganizationUnitPEO.EFFECTIVE_START_DATE            AS UNIT_EO_EFFECTIVE_START_DATE
    , OrganizationUnitPEO.EFFECTIVE_END_DATE              AS UNIT_EO_EFFECTIVE_END_DATE
    , OrganizationUnitTranslationPEO.ORGANIZATION_ID      AS UNIT_TLEO_ORGANIZATION_ID
    , OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE AS UNIT_TLEO_EFFECTIVE_START_DATE
    , OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE   AS UNIT_TLEO_EFFECTIVE_END_DATE
    , OrganizationUnitTranslationPEO.LANGUAGE
    , OrganizationUnitTranslationPEO.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F   OrganizationUnitPEO
    , HR_ORG_UNIT_CLASSIFICATIONS_F OrgUnitClassificationPEO
    , HR_ORGANIZATION_UNITS_F_TL    OrganizationUnitTranslationPEO
    WHERE
      (
        OrganizationUnitPEO.ORGANIZATION_ID          = OrgUnitClassificationPEO.ORGANIZATION_ID(+)
        AND OrganizationUnitPEO.ORGANIZATION_ID      = OrganizationUnitTranslationPEO.ORGANIZATION_ID(+)
        AND OrganizationUnitPEO.EFFECTIVE_START_DATE = OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+)
        AND OrganizationUnitPEO.EFFECTIVE_END_DATE   = OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
        AND
        (
          USERENV('LANG')
        )
        = OrganizationUnitTranslationPEO.LANGUAGE(+)
        AND
        (
          sysdate BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
        )
        AND
        (
          sysdate BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
        )
        AND
        (
          sysdate BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
        )
      )
      AND
      (
        (
          (
            OrgUnitClassificationPEO.CLASSIFICATION_CODE = 'PA_PROJECT_ORG'
          )
        )
      )