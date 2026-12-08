-- ============================================================
-- REPORT  : Query (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HZ_PARTIES, PJF_PROJECT_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 333.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
(
  SELECT
    PPP.PROJECT_ID
  , PPP.PROJECT_PARTY_ID
  , PPP.RESOURCE_SOURCE_ID
  , HZ.PARTY_NAME
  , HZ.PARTY_ID
  FROM
    PJF_PROJECT_PARTIES PPP
  , HZ_PARTIES          HZ
  WHERE
    PPP.RESOURCE_SOURCE_ID     = HZ.PARTY_ID
    AND PPP.PROJECT_PARTY_TYPE = 'CO'
)