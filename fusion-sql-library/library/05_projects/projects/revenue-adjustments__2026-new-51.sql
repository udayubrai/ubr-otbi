-- ============================================================
-- REPORT  : Revenue Adjustments (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : GL_CALENDARS, GL_DATE, GL_FISCAL_DAY_V, GL_LEDGERS, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, OKC_K_LINES_TL, PJB_REV_DISTRIBUTIONS, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 51.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
       select
         /*+ inline */
         T288753.C64190816    as c2
         , T288753.C263803607 as c3
         , T288753.C22205781  as c4
         , T288753.C113519124 as c5
         , T288753.C445091152 as c6
         , T288753.C411005510 as c7
         , T288753.C449324447 as c8
         , T288753.C348174004 as c9
         , T288753.C10378082  as c11
         , T288753.C15112441  as c12
         , T288753.C197594221 as c13
         , T288753.C75721789  as c14
         , T288753.C130160118 as c15
         , T288753.C105329137 as c16
       from (
           SELECT
             V518783208.FISCAL_PERIOD_NAME         AS C64190816
             , V144270398.FISCAL_PERIOD_END_DATE   AS C263803607
             , V144270398.FISCAL_PERIOD_START_DATE AS C22205781
             , V305625050.CONTRACT_NUMBER          AS C113519124
             , V305625050.ITEM_NAME                AS C445091152
             , V225332622.PROJECT_ID               AS C411005510
             , V225332622.NAME                     AS C449324447
             , V305625050.LinePEOID                AS C348174004
             , V225332622.SEGMENT2                 AS C10378082
             , V144634978.LEDGER_CURR_REVENUE_AMT  AS C15112441
             , V518783208.FISCAL_YEAR_NUMBER       AS C197594221
             , V518783208.CALENDAR_ID              AS C75721789
             , V518783208.FISCAL_QUARTER_NUMBER    AS C130160118
             , V518783208.FISCAL_PERIOD_NUMBER     AS C105329137
             , V17715999.AE_HEADER_ID              AS C405246974
             , V17715999.REF_AE_HEADER_ID          AS C362521208
             , V17715999.TEMP_LINE_NUM             AS C263126436
             , V305625050.LinePEOVERSION_TYPE      AS C79176076
             , V305625050.HdrPEOVERSION_TYPE       AS C140852035
             , V305625050.TEMPLATE_YN              AS C198190796
             , V144634978.REV_DISTRIBUTION_ID      AS PKA_RevDistributionId0
             , V305625050.LinePEOMAJOR_VERSION     AS PKA_ContractLineBasePEOMajorV0
             , V305625050.HdrPEOID                 AS PKA_ContractHeaderBasePEOId0
             , V305625050.HdrPEOMAJOR_VERSION      AS PKA_ContractHeaderBasePEOMajo0
             , V305625050.LineTLPEOID1             AS PKA_ContractLineTranslationPE0
             , V305625050.LineTLPEOMAJOR_VERSION   AS PKA_ContractLineTranslationPE1
             , V305625050.LineTLPEOLANGUAGE        AS PKA_ContractLineTranslationPE2
             , V225332622.PROJECT_ID3              AS PKA_ProjectTranslationPEOProj0
             , V225332622.LANGUAGE                 AS PKA_ProjectTranslationPEOLang0
             , V518783208.REPORT_DATE              AS PKA_ReportDate0
             , V518783208.FISCAL_PERIOD_SET_NAME   AS PKA_FiscalPeriodSetName0
             , V518783208.FISCAL_PERIOD_TYPE       AS PKA_FiscalPeriodType0
             , V518783208.PERIOD_SET_ID            AS PKA_GlCalendarsPeriodSetId0
             , V518783208.PERIOD_TYPE_ID           AS PKA_GlCalendarsPeriodTypeId0
             , V144270398.REPORT_DATE              AS PKA_ReportDate1
             , V144270398.FISCAL_PERIOD_SET_NAME   AS PKA_FiscalPeriodSetName1
             , V144270398.FISCAL_PERIOD_TYPE       AS PKA_FiscalPeriodType1
             , V144270398.FISCAL_PERIOD_NUMBER     AS PKA_FiscalPeriodNumber0
             , V144270398.FISCAL_YEAR_NUMBER       AS PKA_FiscalYearNumber0
           FROM (
               SELECT
                 /*+ qb_name(RevenueDistPVO) */
                 RevenueDistributionPEO.CONTRACT_LINE_ID
                 , RevenueDistributionPEO.GL_DATE
                 , RevenueDistributionPEO.LEDGER_CURR_REVENUE_AMT
                 , RevenueDistributionPEO.LEDGER_ID
                 , RevenueDistributionPEO.REV_DISTRIBUTION_ID
                 , RevenueDistributionPEO.TRANSACTION_PROJECT_ID
                 , ('N')   AS ADJUSTMENT_PERIOD_FLAG
                 , (10036) AS SOURCE_APPL_ID
                 , (
                   Case
                   when
                     bill_transaction_type_code = 'EVT'
                   then
                     'Revenue - Event Revenue'
                   when
                     bill_transaction_type_code = 'EI'
                   then
                     'Revenue - Expenditure Revenue'
                   end)                   AS REVENUE_DIST_TYPE
               FROM PJB_REV_DISTRIBUTIONS RevenueDistributionPEO
               WHERE 1=1
						   
						   ) V144634978
             , (
               SELECT
                 ContractHeaderBasePEO.ID              AS HdrPEOID
                 , ContractHeaderBasePEO.MAJOR_VERSION AS HdrPEOMAJOR_VERSION
                 , ContractHeaderBasePEO.VERSION_TYPE  AS HdrPEOVERSION_TYPE
                 , ContractHeaderBasePEO.CONTRACT_NUMBER
                 , ContractHeaderBasePEO.TEMPLATE_YN
                 , ContractLineBasePEO.ID            AS LinePEOID
                 , ContractLineBasePEO.MAJOR_VERSION AS LinePEOMAJOR_VERSION
                 , ContractLineBasePEO.VERSION_TYPE  AS LinePEOVERSION_TYPE
                 , ContractLineTranslationPEO.ID     AS LineTLPEOID1
                 , ContractLineTranslationPEO.ITEM_NAME
                 , ContractLineTranslationPEO.LANGUAGE      AS LineTLPEOLANGUAGE
                 , ContractLineTranslationPEO.MAJOR_VERSION AS LineTLPEOMAJOR_VERSION
               FROM OKC_K_LINES_B                           ContractLineBasePEO
                 , OKC_K_HEADERS_ALL_B                      ContractHeaderBasePEO
                 , OKC_K_LINES_TL                           ContractLineTranslationPEO
               WHERE (
                   ContractLineBasePEO.MAJOR_VERSION     = ContractHeaderBasePEO.MAJOR_VERSION
                   AND ContractLineBasePEO.DNZ_CHR_ID    = ContractHeaderBasePEO.ID
                   AND ContractLineBasePEO.ID            = ContractLineTranslationPEO.ID
                   AND ContractLineBasePEO.MAJOR_VERSION = ContractLineTranslationPEO.MAJOR_VERSION
                   AND (
                     USERENV('LANG')) = ContractLineTranslationPEO.LANGUAGE)
               AND (
                   (
                     (
                       ContractLineBasePEO.JTOT_OBJECT1_CODE = 'USER_FREE_FORM_PROJECT_BASED' ) )
                   OR (
                     (
                       ContractLineBasePEO.JTOT_OBJECT1_CODE = 'USER_ITEM_PROJECT_BASED' ) ) )) V305625050
             , (
               SELECT
                 ProjectBasePEO.PROJECT_ID
                 , ProjectBasePEO.SEGMENT1 AS SEGMENT2
                 , ProjectTranslationPEO.LANGUAGE
                 , ProjectTranslationPEO.NAME
                 , ProjectTranslationPEO.PROJECT_ID AS PROJECT_ID3
               FROM PJF_PROJECTS_ALL_B              ProjectBasePEO
                 , PJF_PROJECTS_ALL_TL              ProjectTranslationPEO
               WHERE ProjectBasePEO.PROJECT_ID = ProjectTranslationPEO.PROJECT_ID
               AND (
                   USERENV('LANG')) = ProjectTranslationPEO.LANGUAGE) V225332622
             , (
               SELECT
                 /*+ qb_name(FiscalDayPVO) */
                 FiscalDay.ADJUSTMENT_PERIOD_FLAG
                 , FiscalDay.FISCAL_PERIOD_NAME
                 , FiscalDay.FISCAL_PERIOD_NUMBER
                 , FiscalDay.FISCAL_PERIOD_SET_NAME
                 , FiscalDay.FISCAL_PERIOD_TYPE
                 , FiscalDay.FISCAL_QUARTER_NUMBER
                 , FiscalDay.FISCAL_YEAR_NUMBER
                 , FiscalDay.REPORT_DATE
                 , Ledger.LEDGER_ID
                 , GlCalendars.CALENDAR_ID
                 , GlCalendars.PERIOD_SET_ID
                 , GlCalendars.PERIOD_TYPE_ID
               FROM GL_FISCAL_DAY_V FiscalDay
                 , GL_LEDGERS       Ledger
                 , GL_CALENDARS     GlCalendars
               WHERE FiscalDay.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
               AND FiscalDay.FISCAL_PERIOD_TYPE       = Ledger.ACCOUNTED_PERIOD_TYPE
               AND FiscalDay.FISCAL_PERIOD_SET_NAME   = GlCalendars.PERIOD_SET_NAME
               AND FiscalDay.FISCAL_PERIOD_TYPE       = GlCalendars.PERIOD_TYPE) V518783208
             , (
               SELECT
                 /*+ qb_name(SubledgrJrnlDistPVO) */
                 Xladistlink.AE_HEADER_ID
                 , Xladistlink.APPLICATION_ID AS XD_APPLICATION_ID
                 , Xladistlink.REF_AE_HEADER_ID
                 , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
                 , Xladistlink.SOURCE_DISTRIBUTION_TYPE
                 , Xladistlink.TEMP_LINE_NUM
                 , Xlalines.ACCOUNTING_DATE
                 , Xlalines.LEDGER_ID
                 , ('N')                   AS ADJUSTMENT_PERIOD_FLAG
               FROM XLA_DISTRIBUTION_LINKS Xladistlink
                 , XLA_AE_LINES            Xlalines
               WHERE (
                   Xladistlink.AE_HEADER_ID       = Xlalines.AE_HEADER_ID
                   AND Xladistlink.AE_LINE_NUM    = Xlalines.AE_LINE_NUM
                   AND Xladistlink.APPLICATION_ID = Xlalines.APPLICATION_ID)
               AND (
                   (
                     (
                       Xlalines.CODE_COMBINATION_ID <> -1 ) ) )) V17715999
             , (
               SELECT
                 /*+ qb_name(FiscalDayPVO) */
                 FiscalDay.ADJUSTMENT_PERIOD_FLAG
                 , FiscalDay.FISCAL_PERIOD_END_DATE
                 , FiscalDay.FISCAL_PERIOD_NUMBER
                 , FiscalDay.FISCAL_PERIOD_SET_NAME
                 , FiscalDay.FISCAL_PERIOD_START_DATE
                 , FiscalDay.FISCAL_PERIOD_TYPE
                 , FiscalDay.FISCAL_YEAR_NUMBER
                 , FiscalDay.REPORT_DATE
                 , Ledger.LEDGER_ID
               FROM GL_FISCAL_DAY_V FiscalDay
                 , GL_LEDGERS       Ledger
               WHERE FiscalDay.FISCAL_PERIOD_SET_NAME = Ledger.PERIOD_SET_NAME
               AND FiscalDay.FISCAL_PERIOD_TYPE       = Ledger.ACCOUNTED_PERIOD_TYPE) V144270398
           WHERE (
               V144634978.CONTRACT_LINE_ID           = V305625050.LinePEOID
               AND V144634978.TRANSACTION_PROJECT_ID = V225332622.PROJECT_ID(+)
               AND V144634978.GL_DATE                = V518783208.REPORT_DATE
               AND V144634978.ADJUSTMENT_PERIOD_FLAG = V518783208.ADJUSTMENT_PERIOD_FLAG
               AND V144634978.LEDGER_ID              = V518783208.LEDGER_ID
               AND V144634978.SOURCE_APPL_ID         = V17715999.XD_APPLICATION_ID(           +)
               AND V144634978.REV_DISTRIBUTION_ID    = V17715999.SOURCE_DISTRIBUTION_ID_NUM_1(+)
               AND V144634978.REVENUE_DIST_TYPE      = V17715999.SOURCE_DISTRIBUTION_TYPE(    +)
               AND V17715999.ACCOUNTING_DATE         = V144270398.REPORT_DATE(                +)
               AND V17715999.ADJUSTMENT_PERIOD_FLAG  = V144270398.ADJUSTMENT_PERIOD_FLAG(     +)
               AND V17715999.LEDGER_ID               = V144270398.LEDGER_ID(                  +))
           AND (
               (
                 (
                   V518783208.FISCAL_PERIOD_NAME = 'Jan-25' ) )
               AND (
                 (
                   V225332622.NAME = 'Aero AMS Sup' ) )
               AND (
                 (
                   (
                     V305625050.LinePEOVERSION_TYPE = 'C' ) )
                 OR (
                   (
                     V305625050.LinePEOVERSION_TYPE IS NULL ) ) )
               AND (
                 (
                   (
                     V305625050.HdrPEOVERSION_TYPE = 'C' ) )
                 OR (
                   (
                     V305625050.HdrPEOVERSION_TYPE IS NULL ) ) )
               AND (
                 (
                   (
                     V305625050.TEMPLATE_YN = 'N' ) )
                 OR (
                   (
                     V305625050.TEMPLATE_YN IS NULL ) ) ) )) T288753)
     , SAWITH1 AS
     (
       select
         /*+ inline */
         sum(D1.c12)                                                   as c1
         , D1.c2                                                       as c2
         , D1.c3                                                       as c3
         , D1.c4                                                       as c4
         , D1.c5                                                       as c5
         , D1.c6                                                       as c6
         , D1.c7                                                       as c7
         , D1.c8                                                       as c8
         , D1.c9                                                       as c9
         , D1.c13 * 10000 + D1.c14 * 100000000 + D1.c15 * 100 + D1.c16 as c10
         , D1.c11                                                      as c11
       from SAWITH0                                                    D1
       group by D1.c13 * 10000 + D1.c14 * 100000000 + D1.c15 * 100 + D1.c16
         , D1.c2
         , D1.c3
         , D1.c4
         , D1.c5
         , D1.c6
         , D1.c7
         , D1.c8
         , D1.c9
         , D1.c11)
select
  D1.c1    as c1
  , D1.c2  as c2
  , D1.c3  as c3
  , D1.c4  as c4
  , D1.c5  as c5
  , D1.c6  as c6
  , D1.c7  as c7
  , D1.c8  as c8
  , D1.c9  as c9
  , D1.c10 as c10
  , D1.c11 as c11
from (
    select
      0          as c1
      , D1.c2    as c2
      , D1.c3    as c3
      , D1.c4    as c4
      , D1.c5    as c5
      , D1.c6    as c6
      , D1.c7    as c7
      , D1.c8    as c8
      , D1.c9    as c9
      , D1.c10   as c10
      , D1.c1    as c11
    from SAWITH1 D1
    order by c6
      , c9
      , c5
      , c8
      , c7
      , c10
      , c3
      , c4 ) D1
where rownum <= 75001