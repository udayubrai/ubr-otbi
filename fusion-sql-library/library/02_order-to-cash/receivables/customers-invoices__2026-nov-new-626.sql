-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_BU_PERF_V, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 626.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T289138.C64203304  as c3
                 , T289138.C525092876 as c4
                 , T289138.C9590699   as c5
                 , T289138.C402304897 as c6
            from   (
                          SELECT
                                 V35416688.TRX_NUMBER               AS C64203304
                               , V35416688.ACCOUNT_CLASS            AS C525092876
                               , V35416688.AMOUNT                   AS C9590699
                               , V35416688.ACCTD_AMOUNT             AS C402304897
                               , V35416688.LATEST_REC_FLAG          AS C149936038
                               , V35416688.CUST_TRX_LINE_GL_DIST_ID AS C64596933
                               , V35416688.CUSTOMER_TRX_ID2         AS PKA_TransactionHeaderDistCust0
                          FROM   (
                                        SELECT
                                               TransactionLineDistribution.ACCOUNT_CLASS
                                             , TransactionLineDistribution.ACCTD_AMOUNT
                                             , TransactionLineDistribution.AMOUNT
                                             , TransactionLineDistribution.CUST_TRX_LINE_GL_DIST_ID
                                             , TransactionLineDistribution.LATEST_REC_FLAG
                                             , TransactionHeaderDist.CUSTOMER_TRX_ID AS CUSTOMER_TRX_ID2
                                             , TransactionHeaderDist.TRX_NUMBER
                                        FROM   RA_CUST_TRX_LINE_GL_DIST_ALL TransactionLineDistribution
                                             , RA_CUSTOMER_TRX_ALL          TransactionHeaderDist
                                             , FUN_BU_PERF_V                BusinessUnit
                                        WHERE  (
                                                 TransactionLineDistribution.CUSTOMER_TRX_ID = TransactionHeaderDist.CUSTOMER_TRX_ID
                                                 AND TransactionLineDistribution.ORG_ID      = BusinessUnit.BU_ID)
                                        AND    (
                                                 (
                                                   (
                                                     (
                                                       UPPER(TransactionHeaderDist.TRX_CLASS) <> UPPER('BR') ) ) )
                                                 AND (
                                                   (
                                                     1=1)) )) V35416688
                          WHERE  (
                                   (
                                     (
                                       V35416688.TRX_NUMBER = '3000145' ) )
                                   AND (
                                     NOT (
                                       (
                                         V35416688.CUST_TRX_LINE_GL_DIST_ID IS NULL ) ) ) )) T289138
            where  (
                     nvl(T289138.C149936038 , 'Y') = 'Y' ) )
   , SAWITH1 AS
     (
              select
                       /*+ inline */
                       D1.c3      as c1
                     , D1.c4      as c2
                     , sum(D1.c5) as c3
                     , sum(D1.c6) as c4
              from     SAWITH0    D1
              group by D1.c3
                     , D1.c4)
   , SAWITH2 AS
     (
              select
                       /*+ inline */
                       sum(
                         case
                         when
                           D1.c2 = 'REC'
                         then
                           D1.c3
                         else
                           0
                         end ) as c1
                     , sum(
                         case
                         when
                           D1.c2 = 'REC'
                         then
                           D1.c4
                         else
                           0
                         end ) as c2
                     , D1.c1   as c3
              from     SAWITH1 D1
              group by D1.c1)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
from   (
                select
                         0       as c1
                       , D1.c3   as c2
                       , D1.c2   as c3
                       , D1.c1   as c4
                from     SAWITH2 D1
                order by c2 ) D1
where  rownum <= 75001