-- ============================================================
-- REPORT  : Customers Invoices (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : FUN_BU_PERF_V, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_LOOKUPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 700.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   distinct T289138.C64203304 as c2
                 , T289138.C420307255 as c3
            from   (
                          SELECT
                                 V35416688.TRX_NUMBER AS C64203304
                               , V458876709.MEANING AS C420307255
                               , V35416688.CUST_TRX_LINE_GL_DIST_ID AS C64596933
                               , V35416688.LATEST_REC_FLAG AS C149936038
                               , V17715999.AE_HEADER_ID AS C405246974
                               , V17715999.REF_AE_HEADER_ID AS C362521208
                               , V17715999.TEMP_LINE_NUM AS C263126436
                               , V458876709.LOOKUP_TYPE AS PKA_LookupType0
                               , V458876709.LOOKUP_CODE AS PKA_LookupCode0
                               , V35416688.CUSTOMER_TRX_ID2 AS PKA_TransactionHeaderDistCust0
                          FROM   (
                                        SELECT
                                               /*+ qb_name(SubledgrJrnlDistPVO) */
                                               Xladistlink.AE_HEADER_ID
                                             , Xladistlink.REF_AE_HEADER_ID
                                             , Xladistlink.SOURCE_DISTRIBUTION_ID_NUM_1
                                             , Xladistlink.SOURCE_DISTRIBUTION_TYPE
                                             , Xladistlink.TEMP_LINE_NUM
                                             , Xlahdr.ACCOUNTING_ENTRY_STATUS_CODE
                                        FROM   XLA_DISTRIBUTION_LINKS Xladistlink
                                             , XLA_AE_LINES Xlalines
                                             , XLA_AE_HEADERS Xlahdr
                                        WHERE  (
                                                 Xladistlink.AE_HEADER_ID = Xlalines.AE_HEADER_ID
                                                 AND Xladistlink.AE_LINE_NUM = Xlalines.AE_LINE_NUM
                                                 AND Xladistlink.APPLICATION_ID = Xlalines.APPLICATION_ID
                                                 AND Xlalines.AE_HEADER_ID = Xlahdr.AE_HEADER_ID)
                                        AND    (
                                                 (
                                                   (
                                                     Xlalines.CODE_COMBINATION_ID <> -1 ) ) )) V17715999
                               , (
                                        SELECT
                                               LookupPEO.LOOKUP_CODE
                                             , LookupPEO.LOOKUP_TYPE
                                             , LookupPEO.MEANING
                                        FROM   XLA_LOOKUPS LookupPEO
                                        WHERE  (
                                                 (
                                                   LookupPEO.LOOKUP_TYPE = 'XLA_ACCOUNTING_ENTRY_STATUS' ) ) ) V458876709
                               , (
                                        SELECT
                                               ('RA_CUST_TRX_LINE_GL_DIST_ALL') AS SourceDistributionType
                                             , TransactionLineDistribution.CUST_TRX_LINE_GL_DIST_ID
                                             , TransactionLineDistribution.LATEST_REC_FLAG
                                             , TransactionHeaderDist.CUSTOMER_TRX_ID AS CUSTOMER_TRX_ID2
                                             , TransactionHeaderDist.TRX_NUMBER
                                        FROM   RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
                                             , RA_CUSTOMER_TRX_ALL TransactionHeaderDist
                                             , FUN_BU_PERF_V BusinessUnit
                                        WHERE  (
                                                 TransactionLineDistribution.CUSTOMER_TRX_ID = TransactionHeaderDist.CUSTOMER_TRX_ID
                                                 AND TransactionLineDistribution.ORG_ID = BusinessUnit.BU_ID)
                                        AND    (
                                                 (
                                                   (
                                                     (
                                                       UPPER(TransactionHeaderDist.TRX_CLASS) <> UPPER('BR') ) ) )
                                                 AND (
                                                   (
                                                     1=1)) )) V35416688
                          WHERE  (
                                   V17715999.ACCOUNTING_ENTRY_STATUS_CODE = V458876709.LOOKUP_CODE(+)
                                   AND V17715999.SOURCE_DISTRIBUTION_ID_NUM_1(+) = V35416688.CUST_TRX_LINE_GL_DIST_ID
                                   AND V17715999.SOURCE_DISTRIBUTION_TYPE(+) = V35416688.SourceDistributionType)
                          AND    (
                                   (
                                     (
                                       V35416688.TRX_NUMBER = '1000026' ) )
                                   AND (
                                     NOT (
                                       (
                                         V35416688.CUST_TRX_LINE_GL_DIST_ID IS NULL ) ) ) )) T289138
            where  (
                     nvl(T289138.C149936038 , 'Y') = 'Y' ) )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
from   (
                select
                         0 as c1
                       , D1.c2 as c2
                       , D1.c3 as c3
                from     SAWITH0 D1
                order by c2
                       , c3 ) D1
where  rownum <= 75001