-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_DISTRIBUTIONS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, AR_TRANSACTION_HISTORY_ALL, GL_CODE_COMBINATIONS, HR_ORGANIZATION_INFORMATION, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_V, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 521.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--IFI AGING BY TRX NO-- CORRECT 100%
SELECT   RPAD ('a', 50, '-') "Customer Name", 0 "Cust ID",
         RPAD ('a', 30, '-') "Customer No",
          0 PAYMENT_SCHED_ID,
          NULL TRX_NUMBER,
         RPAD ('a', 32, '-') "Class", SYSDATE "Due Date", 0 Balance,
         0 DAYS_PAST_DUE, 0 AMOUNT_ADJUSTED, 0 AMOUNT_APPLIED,
         0 AMOUNT_CREDITED, SYSDATE GL_DATE, --'x' data_converted,
         0 PS_EXCHANGE_RATE,
         RPAD ('a', 32, '-') "Transaction Type",
         ' ' "Charge Account"
    FROM DUAL
   WHERE 1 = 2
UNION ALL
SELECT   SUBSTRB (PARTY.PARTY_NAME, 1, 50) SHORT_CUST_NAME,
         CUST_ACCT.CUST_ACCOUNT_ID CUST_ID, CUST_ACCT.ACCOUNT_NUMBER CUST_NO,
         PS.PAYMENT_SCHEDULE_ID PAYMENT_SCHED_ID,PS.TRX_NUMBER, PS.CLASS CLASS,
         PS.DUE_DATE DUE_DATE, PS.AMT_DUE_REMAINING,
         CEIL (TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') - PS.DUE_DATE) DAYS_PAST_DUE,
         PS.AMOUNT_ADJUSTED AMOUNT_ADJUSTED, PS.AMOUNT_APPLIED AMOUNT_APPLIED,
         PS.AMOUNT_CREDITED AMOUNT_CREDITED, PS.GL_DATE GL_DATE,
         NVL (PS.EXCHANGE_RATE, 1) PS_EXCHANGE_RATE,
         ARPT_SQL_FUNC_UTIL.GET_ORG_TRX_TYPE_DETAILS
                                           (PS.CUST_TRX_TYPE_ID,
                                            PS.ORG_ID
                                           ) INVOICE_TYPE,
         (SELECT  (SELECT SEGMENT1||'-'||SEGMENT2||'-'||SEGMENT3||'-'||SEGMENT4||'-'||SEGMENT5||'-'||SEGMENT6 AC
                        FROM   GL_CODE_COMBINATIONS
                        WHERE  CODE_COMBINATION_ID = X.CODE_COMBINATION_ID) ACCOUNT_NO 
             FROM RA_CUST_TRX_LINE_GL_DIST_V X , RA_CUSTOMER_TRX_ALL T
            WHERE (X.CUSTOMER_TRX_ID = PS.CUSTOMER_TRX_ID)
              --AND (customer_trx_line_id = 6583781)
              AND  X.CUSTOMER_TRX_ID = T.CUSTOMER_TRX_ID
              AND  T.ORG_ID = 7302
              AND (ACCOUNT_SET_FLAG = 'N')
              AND X.AL_CLASS_MEANING = 'Receivable')
    FROM (SELECT   A.CUSTOMER_ID, A.CUSTOMER_SITE_USE_ID, A.CUSTOMER_TRX_ID,
                   A.PAYMENT_SCHEDULE_ID, A.CLASS,
                   SUM (A.PRIMARY_SALESREP_ID) PRIMARY_SALESREP_ID,
                   A.DUE_DATE, SUM (A.AMOUNT_DUE_REMAINING) AMT_DUE_REMAINING,
                   A.TRX_NUMBER, A.AMOUNT_ADJUSTED, A.AMOUNT_APPLIED,
                   A.AMOUNT_CREDITED, A.AMOUNT_ADJUSTED_PENDING, A.GL_DATE,
                   A.CUST_TRX_TYPE_ID, A.ORG_ID, A.INVOICE_CURRENCY_CODE,
                   A.EXCHANGE_RATE
              FROM (SELECT   PS.CUSTOMER_ID, PS.CUSTOMER_SITE_USE_ID,
                             PS.CUSTOMER_TRX_ID, PS.PAYMENT_SCHEDULE_ID,
                             PS.CLASS, 0 PRIMARY_SALESREP_ID, PS.DUE_DATE,
                               NVL
                                  (SUM (ADJ.AMOUNT),
                                   0
                                  )
                             * (-1) AMOUNT_DUE_REMAINING,
                             PS.TRX_NUMBER, PS.AMOUNT_ADJUSTED,
                             PS.AMOUNT_APPLIED, PS.AMOUNT_CREDITED,
                             PS.AMOUNT_ADJUSTED_PENDING, PS.GL_DATE,
                             PS.CUST_TRX_TYPE_ID, PS.ORG_ID,
                             PS.INVOICE_CURRENCY_CODE,
                             NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
                        FROM AR_PAYMENT_SCHEDULES_ALL PS,
                             AR_ADJUSTMENTS_ALL ADJ,
                             HZ_CUST_ACCOUNTS CUST_ACCT
                       WHERE PS.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND PS.CUSTOMER_ID > 0
                         AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND PS.ORG_ID = 7302   /* Bug fix 5523532 */
                         AND ADJ.PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                         AND ADJ.STATUS = 'A'
                         AND ADJ.GL_DATE > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND CUST_ACCT.ACCOUNT_NUMBER =CUST_ACCT.ACCOUNT_NUMBER--:P_CUSTOMER_NUMBER
                         AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
                         AND (EXISTS (
                                 SELECT /*+ push_subq */
                                        1
                                   FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                  WHERE PS.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                    AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                    AND ORG_INFO.ORG_INFORMATION3 =
                                                                   TO_CHAR (1))
                             )
                         AND (EXISTS (
                                 SELECT /*+ push_subq */
                                        1
                                   FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                  WHERE ADJ.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                    AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                    AND ORG_INFO.ORG_INFORMATION3 =
                                                                   TO_CHAR (1))
                             )
                    GROUP BY PS.CUSTOMER_ID,
                             PS.CUSTOMER_SITE_USE_ID,
                             PS.CUSTOMER_TRX_ID,
                             PS.CLASS,
                             PS.DUE_DATE,
                             PS.TRX_NUMBER,
                             PS.AMOUNT_ADJUSTED,
                             PS.AMOUNT_APPLIED,
                             PS.AMOUNT_CREDITED,
                             PS.AMOUNT_ADJUSTED_PENDING,
                             PS.GL_DATE,
                             PS.CUST_TRX_TYPE_ID,
                             PS.ORG_ID,
                             PS.INVOICE_CURRENCY_CODE,
                             NVL (PS.EXCHANGE_RATE, 1),
                             PS.PAYMENT_SCHEDULE_ID
                    UNION ALL
                    SELECT   /*+ INDEX(ps AR_PAYMENT_SCHEDULES_U1) */
                             PS.CUSTOMER_ID, PS.CUSTOMER_SITE_USE_ID,
                             PS.CUSTOMER_TRX_ID, PS.PAYMENT_SCHEDULE_ID,
                             PS.CLASS, 0 PRIMARY_SALESREP_ID, PS.DUE_DATE,
                             NVL
                                (SUM
                                    (  DECODE
                                          (NULL,
                                           'Y', (  DECODE
                                                      (PS.CLASS,
                                                       'CM', DECODE
                                                          (APP.APPLICATION_TYPE,
                                                           'CM', APP.ACCTD_AMOUNT_APPLIED_FROM,
                                                           APP.ACCTD_AMOUNT_APPLIED_TO
                                                          ),
                                                       APP.ACCTD_AMOUNT_APPLIED_TO
                                                      )
                                                 + NVL
                                                      (APP.ACCTD_EARNED_DISCOUNT_TAKEN,
                                                       0
                                                      )
                                                 + NVL
                                                      (APP.ACCTD_UNEARNED_DISCOUNT_TAKEN,
                                                       0
                                                      )
                                            ),
                                           (  APP.AMOUNT_APPLIED
                                            + NVL (APP.EARNED_DISCOUNT_TAKEN,
                                                   0
                                                  )
                                            + NVL
                                                 (APP.UNEARNED_DISCOUNT_TAKEN,
                                                  0
                                                 )
                                           )
                                          )
                                     * DECODE (PS.CLASS,
                                               'CM', DECODE
                                                        (APP.APPLICATION_TYPE,
                                                         'CM', -1,
                                                         1
                                                        ),
                                               1
                                              )
                                    ),
                                 0
                                ) AMOUNT_DUE_REMAINING_INV,
                                                         /* Bug Fix 3846352 */
                             PS.TRX_NUMBER, PS.AMOUNT_ADJUSTED,
                             PS.AMOUNT_APPLIED, PS.AMOUNT_CREDITED,
                             PS.AMOUNT_ADJUSTED_PENDING,
                             PS.GL_DATE GL_DATE_INV, PS.CUST_TRX_TYPE_ID,
                             PS.ORG_ID, PS.INVOICE_CURRENCY_CODE,
                             NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
                        FROM AR_PAYMENT_SCHEDULES_ALL PS,
                             AR_RECEIVABLE_APPLICATIONS_ALL APP,
                             HZ_CUST_ACCOUNTS CUST_ACCT
                       WHERE PS.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND PS.CUSTOMER_ID > 0
                         AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND PS.ORG_ID = 7302
                         AND (   APP.APPLIED_PAYMENT_SCHEDULE_ID =
                                                        PS.PAYMENT_SCHEDULE_ID
                              OR APP.PAYMENT_SCHEDULE_ID =
                                                        PS.PAYMENT_SCHEDULE_ID
                             )
                         AND APP.STATUS IN ('APP', 'ACTIVITY')
                         AND NVL (APP.CONFIRMED_FLAG, 'Y') = 'Y'
                         AND APP.GL_DATE > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                         AND CUST_ACCT.ACCOUNT_NUMBER =CUST_ACCT.ACCOUNT_NUMBER--:P_CUSTOMER_NUMBER
                         AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
                         AND (EXISTS (
                                 SELECT /*+ push_subq */
                                        1
                                   FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                  WHERE PS.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                    AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                    AND ORG_INFO.ORG_INFORMATION3 =
                                                                   TO_CHAR (1))
                             )
                         AND (EXISTS (
                                 SELECT /*+ push_subq */
                                        1
                                   FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                  WHERE APP.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                    AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                    AND ORG_INFO.ORG_INFORMATION3 =
                                                                   TO_CHAR (1))
                             )
                    GROUP BY PS.CUSTOMER_ID,
                             PS.CUSTOMER_SITE_USE_ID,
                             PS.CUSTOMER_TRX_ID,
                             PS.CLASS,
                             PS.DUE_DATE,
                             PS.TRX_NUMBER,
                             PS.AMOUNT_ADJUSTED,
                             PS.AMOUNT_APPLIED,
                             PS.AMOUNT_CREDITED,
                             PS.AMOUNT_ADJUSTED_PENDING,
                             PS.GL_DATE,
                             PS.CUST_TRX_TYPE_ID,
                             PS.ORG_ID,
                             PS.INVOICE_CURRENCY_CODE,
                             NVL (PS.EXCHANGE_RATE, 1),
                             PS.PAYMENT_SCHEDULE_ID
                    UNION ALL
                    SELECT PS.CUSTOMER_ID, PS.CUSTOMER_SITE_USE_ID,
                           PS.CUSTOMER_TRX_ID, PS.PAYMENT_SCHEDULE_ID,
                           PS.CLASS CLASS_INV,
                           NVL (CT.PRIMARY_SALESREP_ID,
                                -3
                               ) PRIMARY_SALESREP_ID,
                           PS.DUE_DATE DUE_DATE_INV,
                           PS.AMOUNT_DUE_REMAINING AMT_DUE_REMAINING_INV,
                           PS.TRX_NUMBER, PS.AMOUNT_ADJUSTED,
                           PS.AMOUNT_APPLIED, PS.AMOUNT_CREDITED,
                           PS.AMOUNT_ADJUSTED_PENDING, PS.GL_DATE,
                           PS.CUST_TRX_TYPE_ID, PS.ORG_ID,
                           PS.INVOICE_CURRENCY_CODE,
                           NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
                      FROM AR_PAYMENT_SCHEDULES_ALL PS,
                           RA_CUSTOMER_TRX_ALL CT,
                           HZ_CUST_ACCOUNTS CUST_ACCT
                     WHERE PS.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
--     and ps.customer_id > 0
                       AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                       AND PS.ORG_ID = 7302
                       AND PS.CUSTOMER_TRX_ID = CT.CUSTOMER_TRX_ID
                       AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER--:P_CUSTOMER_NUMBER
                       AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
                       AND (EXISTS (
                               SELECT /*+ push_subq */
                                      1
                                 FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                WHERE PS.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                  AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                  AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
                           )
                       AND (EXISTS (
                               SELECT /*+ push_subq */
                                      1
                                 FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                                WHERE CT.ORG_ID = ORG_INFO.ORGANIZATION_ID
                                  AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                                  AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
                           )) A
          GROUP BY A.CUSTOMER_ID,
                   A.CUSTOMER_SITE_USE_ID,
                   A.CUSTOMER_TRX_ID,
                   A.PAYMENT_SCHEDULE_ID,
                   A.CLASS,
                   A.DUE_DATE,
                   A.TRX_NUMBER,
                   A.AMOUNT_ADJUSTED,
                   A.AMOUNT_APPLIED,
                   A.AMOUNT_CREDITED,
                   A.AMOUNT_ADJUSTED_PENDING,
                   A.GL_DATE,
                   A.CUST_TRX_TYPE_ID,
                   A.ORG_ID,
                   A.INVOICE_CURRENCY_CODE,
                   A.EXCHANGE_RATE) PS,
         AR_DISPUTE_HISTORY DH,
         RA_CUST_TRX_LINE_GL_DIST_ALL GLD,
         GL_CODE_COMBINATIONS C,
         HZ_CUST_ACCOUNTS CUST_ACCT,
         HZ_PARTIES PARTY
   WHERE PS.PAYMENT_SCHEDULE_ID = DH.PAYMENT_SCHEDULE_ID(+)
     AND TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') >= NVL (DH.START_DATE(+), TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy'))
     AND TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') < NVL (DH.END_DATE(+), TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') + 1)
     AND GLD.ACCOUNT_CLASS = 'REC'
     AND GLD.LATEST_REC_FLAG = 'Y'
     AND GLD.CODE_COMBINATION_ID = C.CODE_COMBINATION_ID
     AND CUST_ACCT.PARTY_ID = PARTY.PARTY_ID
     AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER--:P_CUSTOMER_NUMBER
     AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
     AND PS.CUSTOMER_TRX_ID = GLD.CUSTOMER_TRX_ID
     AND (EXISTS (
             SELECT /*+ push_subq */
                    1
               FROM HR_ORGANIZATION_INFORMATION ORG_INFO
              WHERE GLD.ORG_ID = ORG_INFO.ORGANIZATION_ID
                AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
         )
UNION ALL
SELECT   SUBSTRB (PARTY.PARTY_NAME, 1, 50) SHORT_CUST_NAME,
         NVL (CUST_ACCT.CUST_ACCOUNT_ID, -999) CUST_ID,
         CUST_ACCT.ACCOUNT_NUMBER CUST_NO, PS.PAYMENT_SCHEDULE_ID,PS.TRX_NUMBER, APP.CLASS,
         PS.DUE_DATE,
         NVL (-SUM (AMOUNT), 0),
         CEIL (TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') - PS.DUE_DATE), PS.AMOUNT_ADJUSTED,
         PS.AMOUNT_APPLIED, PS.AMOUNT_CREDITED, PS.GL_DATE,
         NVL (PS.EXCHANGE_RATE, 1), NULL L_LP_PAYMENT_MEANING--INITCAP (:L_LP_PAYMENT_MEANING)
         ,APP.SEGMENTS ACC_NO
    FROM AR_PAYMENT_SCHEDULES_ALL PS,
         HZ_CUST_ACCOUNTS CUST_ACCT,
         HZ_PARTIES PARTY,
         (SELECT C.SEGMENT1 SEGMENT1,C.SEGMENT1||'-'|| C.SEGMENT2|| '-'|| C.SEGMENT3||'-'||C.SEGMENT4||'-'|| C.SEGMENT5|| '-'|| C.SEGMENT6
                  SEGMENTS,
                 C.CODE_COMBINATION_ID CODE_COMBINATION_ID,
                 PS.PAYMENT_SCHEDULE_ID PAYMENT_SCHEDULE_ID,
                 DECODE (APP.APPLIED_PAYMENT_SCHEDULE_ID,
                         -4, 'CLAIM',
                         PS.CLASS
                        ) CLASS,
                 APP.ACCTD_AMOUNT_APPLIED_FROM ACCTD_AMOUNT,
                 APP.AMOUNT_APPLIED AMOUNT, APP.STATUS STATUS
            FROM AR_RECEIVABLE_APPLICATIONS_ALL APP,
                 GL_CODE_COMBINATIONS C,
                 AR_PAYMENT_SCHEDULES_ALL PS
           WHERE APP.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
             AND PS.CASH_RECEIPT_ID = APP.CASH_RECEIPT_ID
             AND APP.CODE_COMBINATION_ID = C.CODE_COMBINATION_ID
             AND APP.STATUS IN ('ACC', 'UNAPP', 'UNID', 'OTHER ACC')
             AND NVL (APP.CONFIRMED_FLAG, 'Y') = 'Y'
             AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
             AND PS.ORG_ID = 7302
             AND (   (    APP.REVERSAL_GL_DATE IS NOT NULL
                      AND PS.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                     )
                  OR APP.REVERSAL_GL_DATE IS NULL
                 )
             AND NVL (PS.RECEIPT_CONFIRMED_FLAG, 'Y') = 'Y'
             AND (EXISTS (
                     SELECT /*+ push_subq */
                            1
                       FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                      WHERE PS.ORG_ID = ORG_INFO.ORGANIZATION_ID
                        AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                        AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
                 )
             AND (EXISTS (
                     SELECT /*+ push_subq */
                            1
                       FROM HR_ORGANIZATION_INFORMATION ORG_INFO
                      WHERE APP.ORG_ID = ORG_INFO.ORGANIZATION_ID
                        AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                        AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
                 )) APP
   WHERE PS.PAYMENT_SCHEDULE_ID = APP.PAYMENT_SCHEDULE_ID
     AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID(+)
     AND CUST_ACCT.PARTY_ID = PARTY.PARTY_ID(+)
     AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER--:P_CUSTOMER_NUMBER
GROUP BY PARTY.PARTY_NAME,
         CUST_ACCT.ACCOUNT_NUMBER,
         CUST_ACCT.CUST_ACCOUNT_ID,
         PS.PAYMENT_SCHEDULE_ID,
         PS.TRX_NUMBER,
         PS.DUE_DATE,
         PS.AMOUNT_ADJUSTED,
         PS.AMOUNT_APPLIED,
         PS.AMOUNT_CREDITED,
         PS.GL_DATE,
         PS.AMOUNT_IN_DISPUTE,
         PS.AMOUNT_ADJUSTED_PENDING,
         PS.INVOICE_CURRENCY_CODE,
         PS.EXCHANGE_RATE,
         APP.CLASS,
         APP.CODE_COMBINATION_ID,
         APP.SEGMENT1,
         DECODE (APP.STATUS,
                 'UNID', 'UNID',
                 'OTHER ACC', 'OTHER ACC',
                 'UNAPP'
                ),
         APP.SEGMENTS
UNION ALL
SELECT   SUBSTRB (PARTY.PARTY_NAME, 1, 50) SHORT_CUST_NAME,
         NVL (CUST_ACCT.CUST_ACCOUNT_ID, -999) CUST_ID,
         CUST_ACCT.ACCOUNT_NUMBER CUST_NO,
         PS.PAYMENT_SCHEDULE_ID PAYMENT_SCHED_ID,PS.TRX_NUMBER,
         PS.CLASS CLASS, PS.DUE_DATE DUE_DATE,
         PS.AMOUNT_DUE_REMAINING AMT_DUE_REMAINING,
         CEIL (TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy') - PS.DUE_DATE) DAYS_PAST_DUE,
         PS.AMOUNT_ADJUSTED AMOUNT_ADJUSTED, PS.AMOUNT_APPLIED AMOUNT_APPLIED,
         PS.AMOUNT_CREDITED AMOUNT_CREDITED, PS.GL_DATE GL_DATE,
         NVL (PS.EXCHANGE_RATE, 1) PS_EXCHANGE_RATE,
         CTT.NAME INVOICE_TYPE,
         C.SEGMENT1||'-'||C.SEGMENT2||'-'||C.SEGMENT3||'-'||C.SEGMENT4||'-'||C.SEGMENT5||'-'||C.SEGMENT6 ACCOUNT_NO 
    FROM RA_CUST_TRX_TYPES_ALL CTT,
         HZ_CUST_ACCOUNTS CUST_ACCT,
         HZ_PARTIES PARTY,
         AR_PAYMENT_SCHEDULES_ALL PS,
         AR_TRANSACTION_HISTORY_ALL TH,
         AR_DISTRIBUTIONS_ALL DIST,
         GL_CODE_COMBINATIONS C
   WHERE PS.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
     AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
     AND PS.CLASS = 'BR'
     AND PS.CUST_TRX_TYPE_ID = CTT.CUST_TRX_TYPE_ID
     AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
     AND PS.ORG_ID = 7302
     AND CUST_ACCT.PARTY_ID = PARTY.PARTY_ID
     AND TH.TRANSACTION_HISTORY_ID =
            (SELECT MAX (TRANSACTION_HISTORY_ID)
               FROM AR_TRANSACTION_HISTORY_ALL TH2,
                    AR_DISTRIBUTIONS_ALL DIST2
              WHERE TH2.TRANSACTION_HISTORY_ID = DIST2.SOURCE_ID
                AND DIST2.SOURCE_TABLE = 'TH'
                AND TH2.GL_DATE <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
                AND DIST2.AMOUNT_DR IS NOT NULL
                AND TH2.CUSTOMER_TRX_ID = PS.CUSTOMER_TRX_ID)
     AND TH.TRANSACTION_HISTORY_ID = DIST.SOURCE_ID
     AND DIST.SOURCE_TABLE = 'TH'
     AND DIST.AMOUNT_DR IS NOT NULL
     AND DIST.SOURCE_TABLE_SECONDARY IS NULL
     AND DIST.CODE_COMBINATION_ID = C.CODE_COMBINATION_ID
     AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER --:P_CUSTOMER_NUMBER
     AND PS.CUSTOMER_ID = CUST_ACCT.CUST_ACCOUNT_ID
     AND PS.CUSTOMER_TRX_ID = TH.CUSTOMER_TRX_ID
     AND (EXISTS (
             SELECT /*+ push_subq */
                    1
               FROM HR_ORGANIZATION_INFORMATION ORG_INFO
              WHERE PS.ORG_ID = ORG_INFO.ORGANIZATION_ID
                AND ORG_INFO.ORG_INFORMATION_CONTEXT =
                                                  'Operating Unit Information'
                AND ORG_INFO.ORG_INFORMATION3 = TO_CHAR (1))
         )
