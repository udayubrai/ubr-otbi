-- ============================================================
-- REPORT  : Revenue Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_MEMO_LINES_ALL_TL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_RULES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCOUNTING_PERIOD_, :P_ACCOUNTING_PERIOD_TO, :P_BUSINESS_UNIT, :P_CUSTOMER_NAME, :P_CUSTOMER_NUMBER, :P_NATURAL_ACCOUNT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/fais_generated_artifact_17.CIH - Revenue Deferral Accrual Search - Report Specification Document _2_.sql (last saved 2026-11-12)
-- FAMILY  : none (single query)
-- TAGS    : revenue, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH param AS
(
    SELECT :P_BUSINESS_UNIT AS P_BUSINESS_UNIT,
       :P_ACCOUNTING_PERIOD_ AS P_ACCOUNTING_PERIOD
FROM AS P_ACCOUNTING_PERIOD_FROM,
           :P_ACCOUNTING_PERIOD_TO   AS P_ACCOUNTING_PERIOD_TO,
           :P_NATURAL_ACCOUNT        AS P_NATURAL_ACCOUNT,
           :P_CUSTOMER_NAME          AS P_CUSTOMER_NAME,
           :P_CUSTOMER_NUMBER        AS P_CUSTOMER_NUMBER
    FROM DUAL
),
ps_agg AS
(
    SELECT CUSTOMER_TRX_ID,
           SUM(NVL(AMOUNT_DUE_ORIGINAL,0)) AS BEGIN_BAL,
           SUM(NVL(AMOUNT_DUE_REMAINING,0)) AS DUE_REMAINING,
           MAX(TRUNC(ACTUAL_DATE_CLOSED)) AS MAX_CLOSED_DATE
    FROM AR_PAYMENT_SCHEDULES_ALL
    GROUP BY CUSTOMER_TRX_ID
),
adj_agg AS
(
    SELECT CUSTOMER_TRX_ID,
           SUM(CASE WHEN STATUS = 'A' THEN NVL(ACCTD_AMOUNT,0) ELSE 0 END) AS ADJ_AMOUNT
    FROM AR_ADJUSTMENTS_ALL
    GROUP BY CUSTOMER_TRX_ID
),
gd_agg AS
(
    SELECT GD.CUSTOMER_TRX_ID,
           SUM(CASE WHEN GD.ACCOUNT_CLASS IN ('UNBILLED RECEIVABLE','UNEARNED REVENUE')
                    THEN NVL(GD.ACCTD_AMOUNT,0) ELSE 0 END) AS REV_AMOUNT
    FROM RA_CUST_TRX_LINE_GL_DIST_ALL GD
    WHERE GD.ACCOUNT_CLASS IN ('UNBILLED RECEIVABLE','UNEARNED REVENUE')
    GROUP BY GD.CUSTOMER_TRX_ID
),
app_agg AS
(
    SELECT ARA.APPLIED_CUSTOMER_TRX_ID AS CUSTOMER_TRX_ID,
           SUM(CASE WHEN ARA.APPLICATION_TYPE = 'CM'
                     AND ARA.STATUS = 'APP'
                    THEN NVL(ARA.AMOUNT_APPLIED,0) ELSE 0 END) AS CM_AMOUNT
    FROM AR_RECEIVABLE_APPLICATIONS_ALL ARA
    GROUP BY ARA.APPLIED_CUSTOMER_TRX_ID
)
SELECT
    CT.CUSTOMER_TRX_ID                                      AS INTERNAL_ID,
    TRUNC(CT.TRX_DATE)                                      AS DATE,
    P.PERIOD_NAME                                           AS PERIOD,
    XEP.NAME                                                AS SUBSIDIARY_NAME,
    BU.BU_NAME                                              AS BUSINESS_UNIT,
    HP.PARTY_NAME                                           AS CUSTOMER,
    HP.PARTY_NUMBER                                         AS CUSTOMER_NUMBER,
    HCA.ACCOUNT_NUMBER                                      AS CUSTOMER_ACCOUNT_NUMBER,
    CTT.NAME                                                AS SOURCE_DOCUMENT_TYPE,
    CT.TRX_NUMBER                                           AS SOURCE_DOCUMENT_NUMBER,
    ML.NAME                                                 AS ITEM,
    CT.COMMENTS                                             AS MEMO,
    GCC.SEGMENT4                                            AS ACCOUNT,
    GCC.SEGMENT2                                            AS LOCATION,
    GCC.SEGMENT3                                            AS DEPARTMENT,
    TRUNC(CT.CREATION_DATE)                                 AS DATE_CREATED,
    CT.CREATED_BY                                           AS CREATED_BY,
    DECODE(SIGN(NVL(PS.DUE_REMAINING,0)),0,'Paid Fully','InProgress') AS STATUS,
    PS.MAX_CLOSED_DATE                                      AS DATE_CLOSED,
    IR.NAME                                                 AS INVOICING_RULE,
    RR.NAME                                                 AS REVENUE_SCHEDULING_RULE,
    CTT.TYPE                                                AS TYPE,
    TRUNC(CTL.RULE_START_DATE)                              AS REVENUE_ELEMENT_START_DATE,
    TRUNC(CTL.RULE_END_DATE)                                AS REVENUE_ELEMENT_END_DATE,
    CTL.ACCOUNTING_RULE_DURATION                            AS NUMBER_OF_PERIODS,
    NVL(PS.BEGIN_BAL,0)                                     AS BEGINNING_BALANCE,
    NVL(APP.CM_AMOUNT,0)                                    AS NEW_TRANSACTIONS,
    NVL(ADJ.ADJ_AMOUNT,0)                                   AS ADJUSTMENTS,
    NVL(GD.REV_AMOUNT,0)                                    AS REVENUE,
    NVL(PS.BEGIN_BAL,0) - NVL(APP.CM_AMOUNT,0) - NVL(GD.REV_AMOUNT,0) AS ENDING_BALANCE
FROM
    RA_CUSTOMER_TRX_ALL            CT,
    RA_CUSTOMER_TRX_LINES_ALL      CTL,
    RA_CUST_TRX_TYPES_ALL          CTT,
    RA_RULES                       IR,
    RA_RULES                       RR,
    HZ_CUST_ACCOUNTS               HCA,
    HZ_PARTIES                     HP,
    FUN_FIN_BUSINESS_UNITS_V       BU,
    GL_CODE_COMBINATIONS           GCC,
    GL_PERIODS                     P,
    XLE_ENTITY_PROFILES            XEP,
    AR_MEMO_LINES_ALL_TL           ML,
    ps_agg                         PS,
    adj_agg                        ADJ,
    gd_agg                         GD,
    app_agg                        APP,
    param                          PRM
WHERE
    CTL.CUSTOMER_TRX_ID          (+) = CT.CUSTOMER_TRX_ID
AND CTT.CUST_TRX_TYPE_SEQ_ID     (+) = CT.CUST_TRX_TYPE_SEQ_ID
AND IR.RULE_ID                   (+) = CT.INVOICING_RULE_ID
AND RR.RULE_ID                   (+) = CTL.ACCOUNTING_RULE_ID
AND HCA.CUST_ACCOUNT_ID          (+) = CT.BILL_TO_CUSTOMER_ID
AND HP.PARTY_ID                  (+) = HCA.PARTY_ID
AND BU.BU_ID                     (+) = CT.ORG_ID
AND GCC.CODE_COMBINATION_ID      (+) = CTL.CODE_COMBINATION_ID
AND P.PERIOD_SET_NAME            (+) = 'Accounting'
AND P.START_DATE                 (+) <= CT.TRX_DATE
AND P.END_DATE                   (+) >= CT.TRX_DATE
AND XEP.LEGAL_ENTITY_ID          (+) = CT.LEGAL_ENTITY_ID
AND ML.MEMO_LINE_SEQ_ID          (+) = CTL.MEMO_LINE_SEQ_ID
AND ML.LANGUAGE                  (+) = USERENV('LANG')
AND PS.CUSTOMER_TRX_ID           (+) = CT.CUSTOMER_TRX_ID
AND ADJ.CUSTOMER_TRX_ID          (+) = CT.CUSTOMER_TRX_ID
AND GD.CUSTOMER_TRX_ID           (+) = CT.CUSTOMER_TRX_ID
AND APP.CUSTOMER_TRX_ID          (+) = CT.CUSTOMER_TRX_ID
AND CT.INVOICING_RULE_ID              IS NOT NULL
AND CTL.ACCOUNTING_RULE_ID            IS NOT NULL
AND CT.COMPLETE_FLAG                  = 'Y'
AND BU.BU_NAME = PRM.P_BUSINESS_UNIT
AND (PRM.P_ACCOUNTING_PERIOD_FROM IS NULL OR TRUNC(CT.TRX_DATE) >= TO_DATE(PRM.P_ACCOUNTING_PERIOD_FROM,'MM/DD/YYYY'))
AND (PRM.P_ACCOUNTING_PERIOD_TO   IS NULL OR TRUNC(CT.TRX_DATE) <= TO_DATE(PRM.P_ACCOUNTING_PERIOD_TO,'MM/DD/YYYY'))
AND (PRM.P_NATURAL_ACCOUNT       IS NULL OR GCC.SEGMENT4 = PRM.P_NATURAL_ACCOUNT)
AND (PRM.P_CUSTOMER_NAME         IS NULL OR HP.PARTY_NAME = PRM.P_CUSTOMER_NAME)
AND (PRM.P_CUSTOMER_NUMBER       IS NULL OR HP.PARTY_NUMBER = PRM.P_CUSTOMER_NUMBER)
GROUP BY
    CT.CUSTOMER_TRX_ID,
    TRUNC(CT.TRX_DATE),
    P.PERIOD_NAME,
    XEP.NAME,
    BU.BU_NAME,
    HP.PARTY_NAME,
    HP.PARTY_NUMBER,
    HCA.ACCOUNT_NUMBER,
    CTT.NAME,
    CT.TRX_NUMBER,
    ML.NAME,
    CT.COMMENTS,
    GCC.SEGMENT4,
    GCC.SEGMENT2,
    GCC.SEGMENT3,
    TRUNC(CT.CREATION_DATE),
    CT.CREATED_BY,
    IR.NAME,
    RR.NAME,
    CTT.TYPE,
    TRUNC(CTL.RULE_START_DATE),
    TRUNC(CTL.RULE_END_DATE),
    CTL.ACCOUNTING_RULE_DURATION,
    PS.BEGIN_BAL,
    PS.DUE_REMAINING,
    PS.MAX_CLOSED_DATE,
    APP.CM_AMOUNT,
    ADJ.ADJ_AMOUNT,
    GD.REV_AMOUNT
ORDER BY
    TRUNC(CT.TRX_DATE),
    BU.BU_NAME
FETCH FIRST 100 ROWS ONLY