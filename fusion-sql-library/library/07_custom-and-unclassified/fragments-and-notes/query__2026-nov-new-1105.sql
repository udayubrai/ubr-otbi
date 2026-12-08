-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1105.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =====================================================================================
-- Purpose : Stamp a watermark on report output when running in a non-PRODUCTION
--           environment, so users don't act on data pulled from Dev/Test/UAT.
-- =====================================================================================
SELECT
SELECT
       CASE
       WHEN
         (
                SELECT
                       type
                FROM   fusion_setup.ask_application_clouds) != 'PRODUCTION'
       THEN
         '****This document is generated from a Development environment. DO NOT ACTION*****'
       ELSE
         NULL
       END Watermark
FROM DUAL



-- =====================================================================================
-- Purpose : Stamp a watermark on report output when running in a non-PRODUCTION
--           environment, so users don't act on data pulled from Dev/Test/UAT.
-- =====================================================================================
SELECT
       CASE
           WHEN env.environment_type IS NULL THEN
               '****Unable to determine environment type. Verify before use.*****'
           WHEN UPPER(env.environment_type) != 'PRODUCTION' THEN
               '****This document is generated from a Development environment. DO NOT ACTION*****'
           ELSE
               NULL
       END AS watermark
FROM (
       SELECT /*+ MATERIALIZE */
              MAX(type) AS environment_type   -- MAX(...) collapses to one row even if the source has >1 row
       FROM   fusion_setup.ask_application_clouds
     ) env
	 
	 WATERMARK