-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 758.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289096.C359046800   as c1
      , T289096.C406671630 as c2
    from
      (
        SELECT
          ((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',V292640615.CHART_OF_ACCOUNTS_ID,NULL,V292640615.CODE_COMBINATION_ID,'ALL','Y','FULL_DESCRIPTION'))) AS C359046800
          , ((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',V292640615.CHART_OF_ACCOUNTS_ID,NULL,V292640615.CODE_COMBINATION_ID,'ALL','Y','VALUE')))          AS C406671630
          , V292640615.CHART_OF_ACCOUNTS_ID                                                                                                                                                  AS BDep_CodeCombinationChartOfAc0
          , V292640615.CODE_COMBINATION_ID                                                                                                                                                   AS BDep_CodeCombinationId0
        FROM
          GL_CODE_COMBINATIONS V292640615) T289096)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH0 D1
    order by
      c3
      , c2 ) D1
where
  rownum <= 75001