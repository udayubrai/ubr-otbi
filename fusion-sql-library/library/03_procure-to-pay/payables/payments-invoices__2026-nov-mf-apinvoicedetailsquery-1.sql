-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_HOLDS_ALL, AP_INV_APRVL_HIST_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_LOOKUP_VALUES, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS_TL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, GL_DAILY_RATES, HR_ALL_ORGANIZATION_UNITS, HZ_PARTIES, PER_PERSON_NAMES_F, PER_USERS, PO_HEADERS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, XLA_AE_HEADERS, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :P_ACCOUNT, :P_APPROVER, :P_BRAND, :P_COMPANY, :P_GL_FROM_DATE, :P_GL_TO_DATE, :P_INVOICE_FROM_DATE, :P_INVOICE_TO_DATE, :P_PAID_STATUS, :P_VENDORNAME, :P_VENDORNUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/MF-APInvoiceDetailsQuery_1.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    CREATION_DATE,
    SOURCE,
    SUPPLIER_NAME,
    SUPPLIER_NUMBER,
    VENDOR_SITE_CODE,
    LE_NAME,
    INVOICE_NUM,
    INVOICE_AMOUNT,
    INVOICE_TYPE,
    NULL           INVOICE_DESCRIPTION,-- NEW
    INVOICE_DATE,
    PAYMENT_TERM,
    NULL           TERMS_DATE, -- NEW
    HOLDS,
    INVOICE_STATUS VALIDATION_STATUS,
    APPROVAL_STATUS,
    PERIOD,
    APPROVER,
    ACCOUNTING_STATUS,
    PAID_STATUS,
    PAYMENT_DATE,
    PAYMENT_NUMBER,
    NULL           PAYMENT_AMOUNT, -- NEW
    INVOICE_LINE_NUMBER,
    LINE_AMOUNT,
    INV_LINE_DESC,
    DISTRIBUTION_LINE_NUMBER,
    NULL           DISTRIBUTION_AMOUNT, -- NEW
    NULL           ACCOUTING_DATE, -- NEW
    NULL           DISTRIBUTION_DESC, -- NEW
    INV_DIST_SEG1  COMPANY_DETAILS,
    INV_DIST_SEG2  ACCOUNT_DETAILS,
    INV_DIST_SEG3  BRAND_DETAILS
FROM
    (
        SELECT --DISTINCT
            BU.NAME                                                                             BU_NAME,
            XLE.NAME                                                                            LE_NAME,
            HZ.PARTY_NAME                                                                       SUPPLIER_NAME,
            PS.SEGMENT1                                                                         SUPPLIER_NUMBER,
            PSS.VENDOR_SITE_CODE,
            AIA.INVOICE_NUM,
            ALC.DISPLAYED_FIELD                                                                 INVOICE_TYPE,
            TO_CHAR(AIA.INVOICE_DATE, 'MM/DD/YYYY')                                             INVOICE_DATE,
            AIA.DOC_SEQUENCE_VALUE                                                              VOUCHER_NUM,
            AIA.DESCRIPTION,
            ALV.MEANING                                                                         APPROVAL_STATUS,
            DECODE(AIA.PAYMENT_STATUS_FLAG, 'Y', 'PAID', 'N', 'UNPAID',
                   'P', 'PARTIALLY PAID')                                                       PAID_STATUS,
            DECODE((
                SELECT
                    1
                FROM
                    AP_HOLDS_ALL AHA
                WHERE
                        AHA.INVOICE_ID = AIA.INVOICE_ID
                    AND AHA.RELEASE_LOOKUP_CODE IS NULL
                    AND ROWNUM < 2
            ), 1, 'Y', 'N')                                                                     HOLDS,
            AIA.INVOICE_CURRENCY_CODE,
            TO_CHAR(AIA.CREATION_DATE, 'MM/DD/YYYY')                                            CREATION_DATE,
            AIA.CREATED_BY,
            (
                SELECT
                    DTL.FILE_NAME
                FROM
                    FND_ATTACHED_DOCUMENTS FAD,
                    FND_DOCUMENTS_TL       DTL
                WHERE
                        1 = 1
                    AND FAD.DOCUMENT_ID = DTL.DOCUMENT_ID
                    AND TO_CHAR(AIA.INVOICE_ID) = FAD.PK1_VALUE
                    AND ROWNUM = 1
            )                                                                                   ATTACHEMNTS,
            AIA.SOURCE,
            ( AIA.INVOICE_NUM
              || '.'
              || AILA.LINE_NUMBER )                                                               INVOICE_LINE_NUMBER ----ISSUE#7569
              ,
            GCC.SEGMENT1                                                                        INV_DIST_SEG1,
            GCC.SEGMENT2                                                                        INV_DIST_SEG2,
            GCC.SEGMENT3                                                                        INV_DIST_SEG3,
            GCC.SEGMENT4                                                                        INV_DIST_SEG4,
            GCC.SEGMENT5                                                                        INV_DIST_SEG5,
            GCC.SEGMENT6                                                                        INV_DIST_SEG6,
            GCC.SEGMENT7                                                                        INV_DIST_SEG7,
            GCC.SEGMENT8                                                                        INV_DIST_SEG8,
            GCC.SEGMENT9                                                                        INV_DIST_SEG9,
            ( GCC.SEGMENT1
              || '.'
              || GCC.SEGMENT2
              || '.'
              || GCC.SEGMENT3
              || '.'
              || GCC.SEGMENT4
              || '.'
              || GCC.SEGMENT5
              || '.'
              || GCC.SEGMENT6 )                                                                   AS GL_ACCOUNT,
            AIA.TAXATION_COUNTRY,
            AIA.EXCHANGE_RATE                                                                   CONVERSION_RATE,
            CASE
                WHEN AIA.INVOICE_CURRENCY_CODE = 'USD' THEN
                    AIA.INVOICE_AMOUNT
                ELSE
                    ROUND((AIA.INVOICE_AMOUNT * NVL((
                        SELECT
                            GDR.CONVERSION_RATE
                        FROM
                            GL_DAILY_RATES GDR
                        WHERE
                                GDR.FROM_CURRENCY = AIA.INVOICE_CURRENCY_CODE
                            AND GDR.TO_CURRENCY = 'USD'
                            AND GDR.CONVERSION_TYPE = 'CORPORATE'
                            AND GDR.CONVERSION_DATE = AIA.INVOICE_DATE
                    ), 1)),
                          2)
            END                                                                                 AS "INVOICE_AMT_USD",
            TO_CHAR(APSA.DUE_DATE, 'MM/DD/YYYY')                                                DUE_DATE,
            (
                SELECT
                    LISTAGG(TO_CHAR(ACA2.CHECK_DATE, 'MM/DD/YYYY'),
                            ',')
                FROM
                    AP_INVOICE_PAYMENTS_ALL PMT2,
                    AP_CHECKS_ALL           ACA2
                WHERE
                        PMT2.INVOICE_ID = PMT.INVOICE_ID
                    AND ACA2.CHECK_ID = PMT2.CHECK_ID
                    AND ACA2.STATUS_LOOKUP_CODE != 'VOIDED'
            )                                                                                   PAYMENT_DATE, --ISSUE#7569
            (
                SELECT
                    DECODE(WF.APPROVER_ID,
                           'ORA_WORKFLOW SYSTEM',
                           'WORKFLOW SYSTEM',
                           (
                        SELECT
                            PPN.DISPLAY_NAME
                        FROM
                            PER_PERSON_NAMES_F PPN,
                            PER_USERS          PU
                        WHERE
                                PPN.PERSON_ID = PU.PERSON_ID
                            AND SYSDATE BETWEEN NVL(PPN.EFFECTIVE_START_DATE, SYSDATE) AND NVL(PPN.EFFECTIVE_END_DATE, SYSDATE)
                            AND SYSDATE BETWEEN NVL(PU.START_DATE, SYSDATE) AND NVL(PU.END_DATE, SYSDATE)
                            AND PPN.NAME_TYPE = 'GLOBAL'
                            AND PPN.DISPLAY_NAME = NVL(:P_APPROVER, PPN.DISPLAY_NAME) --ADDED AS PART OF ISSUE#7569
                            AND UPPER(PU.USERNAME) = UPPER(WF.APPROVER_ID)
                    )) APPROVER
                FROM
                    AP_INV_APRVL_HIST_ALL WF
                WHERE
                        AIA.INVOICE_ID = WF.INVOICE_ID
                    AND WF.HISTORY_TYPE = 'DOCUMENTAPPROVAL'
                    AND ( WF.RESPONSE = 'ORA_ASSIGNED TO'
                          OR WF.RESPONSE = 'MANUALLY APPROVED' )
                    AND ( APPROVAL_STEP IS NULL
                          OR APPROVAL_STEP != 'SERIAL' )
                ORDER BY
                    ACTION_DATE ASC,
                    APPROVAL_HISTORY_ID DESC,
                    WF.CREATION_DATE ASC,
                    WF.LAST_UPDATE_DATE DESC,
                    WF.OBJECT_VERSION_NUMBER DESC
                FETCH FIRST 1 ROW ONLY
            )                                                                                   APPROVER,
            (
                SELECT
                    MEANING
                FROM
                    AP_INV_APRVL_HIST_ALL WF,
                    FND_LOOKUP_VALUES     FLV
                WHERE
                        AIA.INVOICE_ID = WF.INVOICE_ID
                    AND WF.HISTORY_TYPE = 'DOCUMENTAPPROVAL'
                    AND LOOKUP_TYPE = 'AP_WFAPPROVAL_STATUS'
                    AND ENABLED_FLAG = 'Y'
                    AND SYSDATE BETWEEN NVL(START_DATE_ACTIVE, SYSDATE) AND NVL(END_DATE_ACTIVE, SYSDATE)
                    AND LANGUAGE = 'US'
                    AND LOOKUP_CODE = WF.RESPONSE
                ORDER BY
                    WF.CREATION_DATE DESC,
                    WF.LAST_UPDATE_DATE DESC,
                    WF.OBJECT_VERSION_NUMBER DESC
                FETCH FIRST 1 ROWS ONLY
            )                                                                                   ACTION,
            (
                SELECT
                    NAME
                FROM
                    AP_TERMS_TL ATT
                WHERE
                        ATT.TERM_ID = AIA.TERMS_ID
                    AND LANGUAGE = 'US'
            )                                                                                   PAYMENT_TERM,
            (
                SELECT
                    TO_CHAR(
                        MIN(CREATION_DATE),
                        'MM/DD/YYYY'
                    ) WF_INITIATED_DATE
                FROM
                    AP_INV_APRVL_HIST_ALL AIAHA_IN
                WHERE
                    RESPONSE IN ( 'INITIATED' )
                    AND AIAHA_IN.INVOICE_ID = AIA.INVOICE_ID
            )                                                                                   WORKFLOW_INITIATED_DATE,
            CASE
                WHEN AIA.WFAPPROVAL_STATUS IN ( 'MANUALLY APPROVED', 'WFAPPROVED' ) THEN
                    (
                        SELECT
                            TO_CHAR(
                                MAX(WF.CREATION_DATE),
                                'MM/DD/YYYY'
                            )
                        FROM
                            AP_INV_APRVL_HIST_ALL WF
                        WHERE
                                AIA.INVOICE_ID = WF.INVOICE_ID
                            AND WF.HISTORY_TYPE = 'DOCUMENTAPPROVAL'
                            AND WF.RESPONSE IN ( 'APPROVED', 'ORA_AUTO APPROVED', 'MANUALLY APPROVED' )
                    )
                ELSE
                    NULL
            END                                                                                 AS APPR_DT,
            TO_CHAR(AILA.DEF_ACCTG_START_DATE, 'MM/DD/YYYY')                                    MPA_START,
            TO_CHAR(AILA.DEF_ACCTG_END_DATE, 'MM/DD/YYYY')                                      MPA_END,
            ( GCC2.SEGMENT1
              || '.'
              || GCC2.SEGMENT2
              || '.'
              || GCC2.SEGMENT3
              || '.'
              || GCC2.SEGMENT4
              || '.'
              || GCC2.SEGMENT5
              || '.'
              || GCC2.SEGMENT6 )                                                                  AS "MPA ACCRUAL ACCOUNT",
            AIA.INVOICE_ID,
            ( AIA.INVOICE_NUM
              || '.'
              || AILA.LINE_NUMBER
              || '.'
              || AIDA.DISTRIBUTION_LINE_NUMBER )                                                  DISTRIBUTION_LINE_NUMBER, ----ISSUE#7569
            PS.VENDOR_TYPE_LOOKUP_CODE                                                          SUPPLIER_TYPE,
            TO_CHAR(AIDA.ACCOUNTING_DATE, 'MM/DD/YYYY')                                         INVOICE_ACCOUNTING_DATE,
            AILA.DESCRIPTION                                                                    INV_LINE_DESC,
            AILA.LINE_TYPE_LOOKUP_CODE                                                          INV_LINE_TYPE,
            AIA.INVOICE_AMOUNT,
            AIDA.AMOUNT                                                                         DISTRIBUTION_AMOUNT,
            (
                CASE
                    WHEN AIA.INVOICE_CURRENCY_CODE = 'USD' THEN
                        AIDA.AMOUNT
                    ELSE
                        ROUND((AIDA.AMOUNT * NVL((
                            SELECT
                                GDR.CONVERSION_RATE
                            FROM
                                GL_DAILY_RATES GDR
                            WHERE
                                    GDR.FROM_CURRENCY = AIA.INVOICE_CURRENCY_CODE
                                AND GDR.TO_CURRENCY = 'USD'
                                AND GDR.CONVERSION_TYPE = 'CORPORATE'
                                AND GDR.CONVERSION_DATE = PMT.ACCOUNTING_DATE
                        ), 1)),
                              2)
                END
            )                                                                                   AS DISTRIBUTION_AMOUNT_USD,
            (
                SELECT
                    SUM(PMT2.AMOUNT)
                FROM
                    AP_INVOICE_PAYMENTS_ALL PMT2,
                    AP_CHECKS_ALL           ACA2
                WHERE
                        PMT2.INVOICE_ID = PMT.INVOICE_ID
                    AND ( PMT2.REVERSAL_FLAG = 'N'
                          OR PMT2.REVERSAL_FLAG IS NULL )
                    AND ACA2.CHECK_ID = PMT2.CHECK_ID
                    AND ACA2.STATUS_LOOKUP_CODE != 'VOIDED'
            )                                                                                   PMT_AMOUNT,--ISSUE#7569 
            (
                SELECT
                    LISTAGG(ACA2.CHECK_NUMBER, ',')
                FROM
                    AP_INVOICE_PAYMENTS_ALL PMT2,
                    AP_CHECKS_ALL           ACA2
                WHERE
                        PMT2.INVOICE_ID = PMT.INVOICE_ID
                    AND ( PMT2.REVERSAL_FLAG = 'N'
                          OR PMT2.REVERSAL_FLAG IS NULL )
                    AND ACA2.CHECK_ID = PMT2.CHECK_ID
                    AND ACA2.STATUS_LOOKUP_CODE != 'VOIDED'
            )                                                                                   PAYMENT_NUMBER,--ISSUE#7569 
            NVL(AIDA.INVOICE_DISTRIBUTION_ID, AIA.INVOICE_ID)                                   INVOICE_DISTRIBUTION_ID,
            AILA.PERIOD_NAME                                                                    PERIOD,
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'COMPANY MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = NVL(:P_COMPANY, GCC.SEGMENT1)--ADDED AS PART OF ISSUE#7569
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "COMPANY_DESCRIPTION",
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'ACCOUNT MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = NVL(:P_ACCOUNT, GCC.SEGMENT2)--ADDED AS PART OF ISSUE#7569
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "ACCOUNT DESCRIPTION",
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'BRAND MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = NVL(:P_BRAND, GCC.SEGMENT3)--ADDED AS PART OF ISSUE#7569
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "BRAND DESC",
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'INTERCOMPANY MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = GCC.SEGMENT4
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "INTERCO_DESC",
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'FUTUREUSE MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = GCC.SEGMENT5
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "FUTURE1 DESC",
            (
                SELECT
                    FFVL.DESCRIPTION
                FROM
                    FND_FLEX_VALUE_SETS FFVS,
                    FND_FLEX_VALUES     FFV,
                    FND_FLEX_VALUES_TL  FFVL
                WHERE
                        FFVS.FLEX_VALUE_SET_NAME = 'FUTUREUSE2 MODA'
                    AND FFVS.FLEX_VALUE_SET_ID = FFV.FLEX_VALUE_SET_ID
                    AND FFV.FLEX_VALUE_ID = FFVL.FLEX_VALUE_ID
                    AND FFV.FLEX_VALUE = GCC.SEGMENT6
                    AND FFVL.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   "FUTURE2 DESC",
            POL.LINE_NUM                                                                        PO_LINE_NUM,
            DECODE(
                AP_INVOICES_UTILITY_PKG.GET_APPROVAL_STATUS(AIA.INVOICE_ID, AIA.INVOICE_AMOUNT, AIA.PAYMENT_STATUS_FLAG, AIA.INVOICE_TYPE_LOOKUP_CODE
                ),
                'FULL',
                'FULLY APPLIED',
                'NEVER APPROVED',
                'NEVER VALIDATED',
                'NEEDS REAPPROVAL',
                'NEEDS REVALIDATION',
                'CANCELLED',
                'CANCELLED',
                'UNPAID',
                'UNPAID',
                'AVAILABLE',
                'AVAILABLE',
                'UNAPPROVED',
                'UNVALIDATED',
                'APPROVED',
                'VALIDATED',
                'PERMANENT',
                'PERMANENT PREPAYMENT',
                NULL
            )                                                                                   INVOICE_STATUS,
            POH.SEGMENT1                                                                        PO_NUMBER,
            TO_CHAR(GJH.DEFAULT_EFFECTIVE_DATE, 'MM/DD/YYYY')                                   GL_POSTED_DATE,
            NULL                                                                                PREPAYMENT_STATUS,
            NULL                                                                                PREPAYMENT_TYPE,
            NULL                                                                                APPLIED_PREPAYMENT,
            NULL                                                                                INVOICE_GROUP,
            AP_INVOICES_UTILITY_PKG.GET_ACCOUNTING_STATUS(AIA.INVOICE_ID)                       ACCOUNTING_STATUS,
            AIA.PAY_GROUP_LOOKUP_CODE                                                           PAY_GROUP,
            AIA.DOC_CATEGORY_CODE                                                               DOCUMENT_CATEGORY,
            AIA.DOC_SEQUENCE_VALUE                                                              VOUCHER_NUMBER,
            AIA.FUNDS_STATUS                                                                    FUND_STATUS,
            NULL                                                                                ASIGNEE,
            AIA.ROUTING_ATTRIBUTE1                                                              ROUTING_ATTRIBUTE1,
            AIA.ROUTING_ATTRIBUTE2                                                              ROUTING_ATTRIBUTE2,
            AIA.ROUTING_ATTRIBUTE3                                                              ROUTING_ATTRIBUTE3,
            AIA.ROUTING_ATTRIBUTE4                                                              ROUTING_ATTRIBUTE4,
            AIA.ROUTING_ATTRIBUTE4                                                              ROUTING_ATTRIBUTE5,
            NULL                                                                                DETAILS,
            ESI.ITEM_NUMBER,
            ESI.DESCRIPTION                                                                     ITEM_DESCRIPTION,
            POL.LINE_NUM                                                                        PO_LINE_NUMBER,
            PLLA.SHIPMENT_NUM                                                                   PO_SCHEDULE_NUMBER,
            BUY.DISPLAY_NAME                                                                    BUYER,
            AIA.GL_DATE,
            (
                SELECT
                    MEANING
                FROM
                    FND_LOOKUP_VALUES
                WHERE
                        LOOKUP_TYPE = 'IBY_PURPOSE_CODE'
                    AND LOOKUP_CODE = AIA.PAYMENT_REASON_CODE
                    AND ENABLED_FLAG = 'Y'
            )                                                                                   PAYMENT_REASON_CODE,
            IPM.PAYMENT_METHOD_NAME,
            IBA.BANK_ACCOUNT_NAME,
            IBA.BANK_ACCOUNT_NUM,
            AIA.LAST_UPDATED_BY,
            LOC.LOCATION_NAME,
            ( AIA.INVOICE_AMOUNT - NVL(AIA.AMOUNT_PAID, 0) )                                    AMOUNT_UNPAID,
            PAPF.PERSON_NUMBER                                                                  EMPLOYEE_NUMBER,
            PANF.FULL_NAME                                                                      EMP_NAME,
            AIA.INVOICE_RECEIVED_DATE,
            AIA.EARLIEST_SETTLEMENT_DATE                                                        SETTLEMENT_DATE,
            NVL(AIA.INVOICE_AMOUNT, 0) - ( AP_INVOICES_PKG.GET_PREPAID_AMOUNT(AIA.INVOICE_ID) ) PREPAY_AVAI_AMOUNT,
            AILA.AMOUNT                                                                         LINE_AMOUNT
        FROM
            AP_INVOICES_ALL AIA,
            AP_INVOICE_LINES_ALL         AILA,
            AP_INVOICE_DISTRIBUTIONS_ALL AIDA,
            AP_PAYMENT_SCHEDULES_ALL     APSA,
            XLE_FIRSTPARTY_INFORMATION_V XLE,
            PO_LINES_ALL                 POL,
            PO_HEADERS_ALL               POH,
            HR_ALL_ORGANIZATION_UNITS    BU,
            POZ_SUPPLIERS                PS,
            POZ_SUPPLIER_SITES_V         PSS,
            HZ_PARTIES                   HZ,
            GL_CODE_COMBINATIONS         GCC,
            GL_CODE_COMBINATIONS         GCC2,
            AP_LOOKUP_CODES              ALC,
            AP_LOOKUP_VALUES             ALV,
            (
                SELECT
                    AIPA.INVOICE_ID,
                    ACA.CHECK_DATE   PAYMENT_DATE,
                    AIPA.AMOUNT      AMOUNT,
                    AIPA.PAYMENT_NUM,
                    AIPA.ACCOUNTING_DATE,
                    AIPA.PERIOD_NAME,
                    AIPA.POSTED_FLAG,
                    ACA.PAYMENT_METHOD_CODE,
                    ACA.CREATION_DATE,
                    ACA.CHECK_NUMBER PAYMENT_NUMBER
                FROM
                    AP_INVOICE_PAYMENTS_ALL AIPA,
                    AP_CHECKS_ALL           ACA
                WHERE
                    ACA.CHECK_ID(+) = AIPA.CHECK_ID
                    AND ACA.STATUS_LOOKUP_CODE(+) != 'VOIDED'
                    AND ( AIPA.REVERSAL_FLAG = 'N'
                      OR AIPA.REVERSAL_FLAG IS NULL )
            )                            PMT,
            XLA_TRANSACTION_ENTITIES     XTE,
            XLA_AE_HEADERS               XAH,
            XLA_AE_LINES                 XAL,
            GL_IMPORT_REFERENCES         GIR,
            GL_JE_LINES                  GJL,
            GL_JE_HEADERS                GJH,
            PO_LINE_LOCATIONS_ALL        PLLA,
            EGP_SYSTEM_ITEMS_VL          ESI,
            PO_BUYERS_VAL_V              BUY,
            IBY_PAYMENT_METHODS_TL       IPM,
            IBY_EXT_BANK_ACCOUNTS        IBA,
            HR_LOCATIONS_ALL             LOC,
            PER_USERS                    PUS,
            PER_ALL_PEOPLE_F             PAPF,
            PER_PERSON_NAMES_F_V         PANF
        WHERE
            AIA.INVOICE_ID = AILA.INVOICE_ID
            AND AIA.INVOICE_ID = AIDA.INVOICE_ID
            AND AILA.INVOICE_ID = AIDA.INVOICE_ID
            AND AILA.LINE_NUMBER = AIDA.INVOICE_LINE_NUMBER
            AND AIDA.REVERSAL_FLAG = 'N'
            AND AIA.INVOICE_ID = APSA.INVOICE_ID(+)
            AND AIA.LEGAL_ENTITY_ID = XLE.LEGAL_ENTITY_ID
            AND AILA.PO_HEADER_ID = POL.PO_HEADER_ID(+)
            AND AILA.PO_LINE_ID = POL.PO_LINE_ID(+)
            AND POL.PO_HEADER_ID = POH.PO_HEADER_ID(+)
            AND AIA.ORG_ID = BU.ORGANIZATION_ID
            AND AIA.VENDOR_ID = PS.VENDOR_ID
            AND PS.SEGMENT1 IN NVL(:P_VENDORNUM, PS.SEGMENT1)
            AND AIA.VENDOR_ID = PSS.VENDOR_ID
            AND AIA.VENDOR_SITE_ID = PSS.VENDOR_SITE_ID
            AND HZ.PARTY_ID = PS.PARTY_ID
            AND HZ.PARTY_NAME IN NVL(:P_VENDORNAME, HZ.PARTY_NAME)
            AND AIDA.DIST_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID(+)
            AND GCC.SEGMENT1(+) = NVL(:P_COMPANY, GCC.SEGMENT1)
            AND GCC.SEGMENT2(+) = NVL(:P_ACCOUNT, GCC.SEGMENT2)
            AND GCC.SEGMENT3(+) = NVL(:P_BRAND, GCC.SEGMENT3)
            AND AILA.DEF_ACCTG_ACCRUAL_CCID = GCC2.CODE_COMBINATION_ID(+)
            AND AIA.INVOICE_TYPE_LOOKUP_CODE = ALC.LOOKUP_CODE
            AND ALC.LOOKUP_TYPE = 'INVOICE TYPE'
            AND AIA.WFAPPROVAL_STATUS = ALV.LOOKUP_CODE(+)
            AND ALV.LOOKUP_TYPE(+) = 'AP_WFAPPROVAL_STATUS'
            AND ALV.ENABLED_FLAG(+) = 'Y'
            AND AIA.INVOICE_ID = PMT.INVOICE_ID(+)
            AND AIDA.POSTED_FLAG = 'Y'
            AND AIA.INVOICE_ID = XTE.SOURCE_ID_INT_1(+)
            AND XTE.APPLICATION_ID(+) = '200'
            AND XTE.ENTITY_ID = XAH.ENTITY_ID(+)
            AND XTE.APPLICATION_ID = '200'
            AND XAH.AE_HEADER_ID = XAL.AE_HEADER_ID(+)
            AND XAH.APPLICATION_ID = XAL.APPLICATION_ID(+)
            AND AILA.LINE_NUMBER = XAL.AE_LINE_NUM(+)
            AND GIR.GL_SL_LINK_TABLE(+) = XAL.GL_SL_LINK_TABLE
            AND GIR.GL_SL_LINK_ID(+) = XAL.GL_SL_LINK_ID
            AND GIR.JE_HEADER_ID = GJL.JE_HEADER_ID(+)
            AND GIR.JE_LINE_NUM = GJL.JE_LINE_NUM(+)
            AND GJL.STATUS(+) = 'P'
            AND GJH.JE_HEADER_ID(+) = GJL.JE_HEADER_ID
            AND GJH.JE_SOURCE(+) = 'PAYABLES'
            AND GJH.JE_CATEGORY(+) = 'PURCHASE INVOICES'
            AND POL.PO_LINE_ID = PLLA.PO_LINE_ID(+)
            AND PLLA.SHIP_TO_ORGANIZATION_ID = ESI.ORGANIZATION_ID(+)
            AND POL.ITEM_ID = ESI.INVENTORY_ITEM_ID(+)
            AND POH.AGENT_ID = BUY.PERSON_ID(+)
            AND APSA.PAYMENT_METHOD_CODE = IPM.PAYMENT_METHOD_CODE(+)
            AND APSA.EXTERNAL_BANK_ACCOUNT_ID = IBA.EXT_BANK_ACCOUNT_ID(+)
            AND AILA.SHIP_TO_LOCATION_ID = LOC.LOCATION_ID(+)
            AND AIA.CREATED_BY = PUS.USERNAME(+)
            AND PUS.ACTIVE_FLAG(+) = 'Y'
            AND SYSDATE BETWEEN PUS.START_DATE(+) AND NVL(PUS.END_DATE(+), SYSDATE + 1)
            AND PUS.PERSON_ID = PAPF.PERSON_ID(+)
            AND SYSDATE BETWEEN PAPF.EFFECTIVE_START_DATE(+) AND NVL(PAPF.EFFECTIVE_END_DATE(+), SYSDATE + 1)
            AND PAPF.PERSON_ID = PANF.PERSON_ID(+)
            AND SYSDATE BETWEEN PANF.EFFECTIVE_START_DATE(+) AND NVL(PANF.EFFECTIVE_END_DATE(+), SYSDATE + 1)
            AND AIA.PAYMENT_STATUS_FLAG IN NVL(:P_PAID_STATUS, AIA.PAYMENT_STATUS_FLAG)
            AND TRUNC(AIA.INVOICE_DATE) BETWEEN NVL(:P_INVOICE_FROM_DATE, TO_DATE('01-01-1900', 'MM-DD-YYYY')) AND NVL(:P_INVOICE_TO_DATE, TO_DATE('12-31-4712', 'MM-DD-YYYY'))
            AND TRUNC(AIA.GL_DATE) BETWEEN NVL(:P_GL_FROM_DATE, TO_DATE('01-01-1900', 'MM-DD-YYYY')) AND NVL(:P_GL_TO_DATE, TO_DATE('12-31-4712', 'MM-DD-YYYY'))
            AND XAH.LAST_UPDATE_DATE(+) = (
                SELECT
                    MAX(LAST_UPDATE_DATE)
                FROM
                    XLA_AE_HEADERS
                WHERE
                    ENTITY_ID = XAH.ENTITY_ID
            )
        UNION ALL
        SELECT
            BU.NAME                                                                             BU_NAME,
            NULL                                                                                LE_NAME,
            HZ.PARTY_NAME                                                                       SUPPLIER_NAME,
            PS.SEGMENT1                                                                         SUPPLIER_NUMBER,
            PSS.VENDOR_SITE_CODE,
            AIA.INVOICE_NUM,
            ALC.DISPLAYED_FIELD                                                                 INVOICE_TYPE,
            TO_CHAR(AIA.INVOICE_DATE, 'MM/DD/YYYY')                                             INVOICE_DATE,
            AIA.DOC_SEQUENCE_VALUE                                                              VOUCHER_NUM,
            AIA.DESCRIPTION,
            ALV.MEANING                                                                         APPROVAL_STATUS,
            DECODE(AIA.PAYMENT_STATUS_FLAG, 'Y', 'PAID', 'N', 'UNPAID',
                   'P', 'PARTIALLY PAID')                                                       PAID_STATUS,
            DECODE((
                SELECT
                    1
                FROM
                    AP_HOLDS_ALL AHA
                WHERE
                        AHA.INVOICE_ID = AIA.INVOICE_ID
                    AND AHA.RELEASE_LOOKUP_CODE IS NULL
                    AND ROWNUM < 2
            ), 1, 'Y', 'N')                                                                     HOLDS,
            AIA.INVOICE_CURRENCY_CODE,
            TO_CHAR(AIA.CREATION_DATE, 'MM/DD/YYYY')                                            CREATION_DATE,
            AIA.CREATED_BY,
            (
                SELECT
                    DTL.FILE_NAME
                FROM
                    FND_ATTACHED_DOCUMENTS FAD,
                    FND_DOCUMENTS_TL       DTL
                WHERE
                        1 = 1
                    AND FAD.DOCUMENT_ID = DTL.DOCUMENT_ID
                    AND TO_CHAR(AIA.INVOICE_ID) = FAD.PK1_VALUE
                    AND ROWNUM = 1
            )                                                                                   ATTACHEMNTS,
            AIA.SOURCE,
            ( AIA.INVOICE_NUM
              || '.'
              || AILA.LINE_NUMBER )                                                               INVOICE_LINE_NUMBER,
            GCC.SEGMENT1                                                                        INV_DIST_SEG1,
            GCC.SEGMENT2                                                                        INV_DIST_SEG2,
            GCC.SEGMENT3                                                                        INV_DIST_SEG3,
            GCC.SEGMENT4                                                                        INV_DIST_SEG4,
            GCC.SEGMENT5                                                                        INV_DIST_SEG5,
            GCC.SEGMENT6                                                                        INV_DIST_SEG6,
            GCC.SEGMENT7                                                                        INV_DIST_SEG7,
            GCC.SEGMENT8                                                                        INV_DIST_SEG8,
            GCC.SEGMENT9                                                                        INV_DIST_SEG9,
            ( GCC.SEGMENT1
              || '.'
              || GCC.SEGMENT2
              || '.'
              || GCC.SEGMENT3
              || '.'
              || GCC.SEGMENT4
              || '.'
              || GCC.SEGMENT5
              || '.'
              || GCC.SEGMENT6 )                                                                   AS GL_ACCOUNT,
            AIA.TAXATION_COUNTRY,
            AIA.EXCHANGE_RATE                                                                   CONVERSION_RATE,
            CASE
                WHEN AIA.INVOICE_CURRENCY_CODE = 'USD' THEN
                    AIA.INVOICE_AMOUNT
                ELSE
                    ROUND((AIA.INVOICE_AMOUNT * NVL((
                        SELECT
                            GDR.CONVERSION_RATE
                        FROM
                            GL_DAILY_RATES GDR
                        WHERE
                                GDR.FROM_CURRENCY = AIA.INVOICE_CURRENCY_CODE
                            AND GDR.TO_CURRENCY = 'USD'
                            AND GDR.CONVERSION_TYPE = 'CORPORATE'
                            AND GDR.CONVERSION_DATE = AIA.INVOICE_DATE
                        ), 1)),
                          2)
            END                                                                                 AS "INVOICE_AMT_USD",
            TO_CHAR(APSA.DUE_DATE, 'MM/DD/YYYY')                                                DUE_DATE,
            (
                SELECT
                    LISTAGG(TO_CHAR(ACA2.CHECK_DATE, 'MM/DD/YYYY'),
                            ',')
                FROM
                    AP_INVOICE_PAYMENTS_ALL PMT2,
                    AP_CHECKS_ALL           ACA2
                WHERE
                        PMT2.INVOICE_ID = AIA.INVOICE_ID
                    AND ACA2.CHECK_ID = PMT2.CHECK_ID
                    AND ( PMT2.REVERSAL_FLAG = 'N'
                          OR PMT2.REVERSAL_FLAG IS NULL )
                    AND ACA2.STATUS_LOOKUP_CODE != 'VOIDED'
                GROUP BY
                    PMT2.INVOICE_ID
            )                                                                                   PAYMENT_DATE,
            (
                SELECT
                    LISTAGG(ACA2.CHECK_NUMBER,
                            ',')
                FROM
                    AP_INVOICE_PAYMENTS_ALL PMT2,
                    AP_CHECKS_ALL           ACA2
                WHERE
                        PMT2.INVOICE_ID = AIA.INVOICE_ID
                    AND ACA2.CHECK_ID = PMT2.CHECK_ID
                    AND ( PMT2.REVERSAL_FLAG = 'N'
                          OR PMT2.REVERSAL_FLAG IS NULL )
                    AND ACA2.STATUS_LOOKUP_CODE != 'VOIDED'
                GROUP BY
                    PMT2.INVOICE_ID
            )                                                                                   PAYMENT_NUMBER,
            PMT.PERIOD_NAME                                                                     PERIOD,
            AIA.PAYMENT_STATUS_FLAG,
            AIA.INVOICE_AMOUNT,
            NVL(AIA.AMOUNT_PAID, 0)                                                             AMOUNT_PAID,
            AP_INVOICES_PKG.GET_POSTING_STATUS(AIA.INVOICE_ID)                                  POSTING_STATUS,
            PSS.VENDOR_SITE_ID,
            NULL                                                                                RECEIPT_NUM,
            AILA.ACCOUNTING_DATE,
            AIDA.DISTRIBUTION_LINE_NUMBER,
            AILA.DESCRIPTION                                                                    INV_LINE_DESC,
            AIDA.DESCRIPTION                                                                    DISTRIBUTION_DESC,
            (
                SELECT
                    PTV.NAME
                FROM
                    AP_TERMS_TL PTV
                WHERE
                        PTV.TERM_ID = AIA.TERMS_ID
                    AND PTV.LANGUAGE = 'US'
                    AND ROWNUM = 1
            )                                                                                   PAYMENT_TERM,
            NULL                                                                                PAYMENT_DATE_OLD,
            NULL                                                                                PAYMENT_NUMBER_OLD,
            (
                SELECT
                    MEANING
                FROM
                    AP_LOOKUP_VALUES
                WHERE
                        LOOKUP_TYPE = 'NLS TRANSLATION'
                    AND VIEW_APPLICATION_ID = 200
                    AND LOOKUP_CODE = AIA.VALIDATION_REQUEST_ID
            )                                                                                   REQUEST_ID,
            (
                SELECT
                    MEANING
                FROM
                    AP_LOOKUP_VALUES
                WHERE
                        LOOKUP_TYPE = 'NLS TRANSLATION'
                    AND VIEW_APPLICATION_ID = 200
                    AND LOOKUP_CODE = AIA.CANCELLED_DATE
            )                                                                                   CANCELLED_DATE,
            NULL                                                                                CANCELLED_BY,
            (
                SELECT
                    MEANING
                FROM
                    AP_LOOKUP_VALUES
                WHERE
                        LOOKUP_TYPE = 'INVOICE MATCH OPTION'
                    AND VIEW_APPLICATION_ID = 200
                    AND LOOKUP_CODE = AIA.MATCH_OPTION
            )                                                                                   MATCH_OPTION,
            (
                SELECT
                    PUSER.DESCRIPTION
                FROM
                    PER_USERS PUSER
                WHERE
                        PUSER.PERSON_ID = (
                        SELECT
                            APPR.APPROVER_ID
                        FROM
                            AP_INV_APRVL_HIST_ALL APPR
                        WHERE
                                APPR.INVOICE_ID = AIA.INVOICE_ID
                            AND APPR.ITERATION = (
                                SELECT
                                    MAX(ITERATION)
                                FROM
                                    AP_INV_APRVL_HIST_ALL
                                WHERE
                                    INVOICE_ID = AIA.INVOICE_ID
                            )
                            AND ROWNUM = 1
                    )
                    AND PUSER.ACTIVE_FLAG = 'Y'
                    AND SYSDATE BETWEEN PUSER.START_DATE AND NVL(PUSER.END_DATE, SYSDATE + 1)
            )                                                                                   APPROVER,
            (
                SELECT
                    ALM.MEANING
                FROM
                    AP_LOOKUP_VALUES ALM
                WHERE
                        ALM.LOOKUP_TYPE = 'INVOICE STATUS'
                    AND ALM.LOOKUP_CODE = (
                        CASE
                            WHEN AIA.VALIDATION_REQUEST_ID IS NOT NULL
                                 AND AP_INVOICES_UTILITY_PKG.GET_APPROVAL_STATUS(AIA.INVOICE_ID, AIA.INVOICE_AMOUNT, AIA.PAYMENT_STATUS_FLAG
                                 , AIA.INVOICE_TYPE_LOOKUP_CODE) <> 'NEVER APPROVED' THEN
                                AP_INVOICES_UTILITY_PKG.GET_APPROVAL_STATUS(AIA.INVOICE_ID, AIA.INVOICE_AMOUNT, AIA.PAYMENT_STATUS_FLAG,
                                AIA.INVOICE_TYPE_LOOKUP_CODE)
                            ELSE
                                CASE
                                    WHEN AIA.CANCELLED_DATE IS NOT NULL THEN
                                        'CANCELLED'
                                    ELSE
                                        DECODE(AP_INVOICES_PKG.GET_POSTING_STATUS(AIA.INVOICE_ID), 'D', 'UNPAID', AP_INVOICES_PKG.GET_POSTING_STATUS
                                        (AIA.INVOICE_ID))
                                END
                        END
                    )
            )                                                                                   INVOICE_STATUS,
            POH.SEGMENT1                                                                        PO_NUMBER,
            NULL                                                                                GL_POSTED_DATE,
            NULL                                                                                PREPAYMENT_STATUS,
            NULL                                                                                PREPAYMENT_TYPE,
            NULL                                                                                APPLIED_PREPAYMENT,
            NULL                                                                                INVOICE_GROUP,
            AP_INVOICES_UTILITY_PKG.GET_ACCOUNTING_STATUS(AIA.INVOICE_ID)                       ACCOUNTING_STATUS,
            AIA.PAY_GROUP_LOOKUP_CODE                                                           PAY_GROUP,
            AIA.DOC_CATEGORY_CODE                                                               DOCUMENT_CATEGORY,
            AIA.DOC_SEQUENCE_VALUE                                                              VOUCHER_NUMBER,
            AIA.FUNDS_STATUS                                                                    FUND_STATUS,
            NULL                                                                                ASIGNEE,
            AIA.ROUTING_ATTRIBUTE1                                                              ROUTING_ATTRIBUTE1,
            AIA.ROUTING_ATTRIBUTE2                                                              ROUTING_ATTRIBUTE2,
            AIA.ROUTING_ATTRIBUTE3                                                              ROUTING_ATTRIBUTE3,
            AIA.ROUTING_ATTRIBUTE4                                                              ROUTING_ATTRIBUTE4,
            AIA.ROUTING_ATTRIBUTE4                                                              ROUTING_ATTRIBUTE5,
            NULL                                                                                DETAILS,
            ESI.ITEM_NUMBER,
            ESI.DESCRIPTION                                                                     ITEM_DESCRIPTION,
            POL.LINE_NUM                                                                        PO_LINE_NUMBER,
            PLLA.SHIPMENT_NUM                                                                   PO_SCHEDULE_NUMBER,
            BUY.DISPLAY_NAME                                                                    BUYER,
            AIA.GL_DATE,
            (
                SELECT
                    MEANING
                FROM
                    FND_LOOKUP_VALUES
                WHERE
                        LOOKUP_TYPE = 'IBY_PURPOSE_CODE'
                    AND LOOKUP_CODE = AIA.PAYMENT_REASON_CODE
                    AND ENABLED_FLAG = 'Y'
            )                                                                                   PAYMENT_REASON_CODE,
            IPM.PAYMENT_METHOD_NAME,
            IBA.BANK_ACCOUNT_NAME,
            IBA.BANK_ACCOUNT_NUM,
            AIA.LAST_UPDATED_BY,
            LOC.LOCATION_NAME,
            ( AIA.INVOICE_AMOUNT - NVL(AIA.AMOUNT_PAID, 0) )                                    AMOUNT_UNPAID,
            PAPF.PERSON_NUMBER                                                                  EMPLOYEE_NUMBER,
            PANF.FULL_NAME                                                                      EMP_NAME,
            AIA.INVOICE_RECEIVED_DATE,
            AIA.EARLIEST_SETTLEMENT_DATE                                                        SETTLEMENT_DATE,
            NVL(AIA.INVOICE_AMOUNT, 0) - ( AP_INVOICES_PKG.GET_PREPAID_AMOUNT(AIA.INVOICE_ID) ) PREPAY_AVAI_AMOUNT,
            AILA.AMOUNT                                                                         LINE_AMOUNT
        FROM
            AP_INVOICES_ALL AIA,
            AP_INVOICE_LINES_ALL         AILA,
            AP_INVOICE_DISTRIBUTIONS_ALL AIDA,
            AP_PAYMENT_SCHEDULES_ALL     APSA,
            XLE_FIRSTPARTY_INFORMATION_V XLE,
            PO_LINES_ALL                 POL,
            PO_HEADERS_ALL               POH,
            HR_ALL_ORGANIZATION_UNITS    BU,
            POZ_SUPPLIERS                PS,
            POZ_SUPPLIER_SITES_V         PSS,
            HZ_PARTIES                   HZ,
            GL_CODE_COMBINATIONS         GCC,
            GL_CODE_COMBINATIONS         GCC2,
            AP_LOOKUP_CODES              ALC,
            AP_LOOKUP_VALUES             ALV,
            (
                SELECT
                    AIPA.INVOICE_ID,
                    ACA.CHECK_DATE   PAYMENT_DATE,
                    AIPA.AMOUNT      AMOUNT,
                    AIPA.PAYMENT_NUM,
                    AIPA.ACCOUNTING_DATE,
                    AIPA.PERIOD_NAME,
                    AIPA.POSTED_FLAG,
                    ACA.PAYMENT_METHOD_CODE,
                    ACA.CREATION_DATE,
                    ACA.CHECK_NUMBER PAYMENT_NUMBER
                FROM
                    AP_INVOICE_PAYMENTS_ALL AIPA,
                    AP_CHECKS_ALL           ACA
                WHERE
                    ACA.CHECK_ID(+) = AIPA.CHECK_ID
                    AND ACA.STATUS_LOOKUP_CODE(+) != 'VOIDED'
                    AND ( AIPA.REVERSAL_FLAG = 'N'
                      OR AIPA.REVERSAL_FLAG IS NULL )
            )                            PMT,
            PO_LINE_LOCATIONS_ALL        PLLA,
            EGP_SYSTEM_ITEMS_VL          ESI,
            PO_BUYERS_VAL_V              BUY,
            IBY_PAYMENT_METHODS_TL       IPM,
            IBY_EXT_BANK_ACCOUNTS        IBA,
            HR_LOCATIONS_ALL             LOC,
            PER_USERS                    PUS,
            PER_ALL_PEOPLE_F             PAPF,
            PER_PERSON_NAMES_F_V         PANF
        WHERE
            AIA.INVOICE_ID = AILA.INVOICE_ID
            AND AIA.INVOICE_ID = AIDA.INVOICE_ID
            AND AILA.INVOICE_ID = AIDA.INVOICE_ID
            AND AILA.LINE_NUMBER = AIDA.INVOICE_LINE_NUMBER
            AND AIDA.REVERSAL_FLAG = 'N'
            AND AIA.INVOICE_ID = APSA.INVOICE_ID(+)
            AND AIA.LEGAL_ENTITY_ID = XLE.LEGAL_ENTITY_ID
            AND AILA.PO_HEADER_ID = POL.PO_HEADER_ID(+)
            AND AILA.PO_LINE_ID = POL.PO_LINE_ID(+)
            AND POL.PO_HEADER_ID = POH.PO_HEADER_ID(+)
            AND AIA.ORG_ID = BU.ORGANIZATION_ID
            AND AIA.VENDOR_ID = PS.VENDOR_ID
            AND PS.SEGMENT1 IN NVL(:P_VENDORNUM, PS.SEGMENT1)
            AND AIA.VENDOR_ID = PSS.VENDOR_ID
            AND AIA.VENDOR_SITE_ID = PSS.VENDOR_SITE_ID
            AND HZ.PARTY_ID = PS.PARTY_ID
            AND HZ.PARTY_NAME IN NVL(:P_VENDORNAME, HZ.PARTY_NAME)
            AND AIDA.DIST_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID(+)
            AND GCC.SEGMENT1(+) = NVL(:P_COMPANY, GCC.SEGMENT1)
            AND GCC.SEGMENT2(+) = NVL(:P_ACCOUNT, GCC.SEGMENT2)
            AND GCC.SEGMENT3(+) = NVL(:P_BRAND, GCC.SEGMENT3)
            AND AILA.DEF_ACCTG_ACCRUAL_CCID = GCC2.CODE_COMBINATION_ID(+)
            AND AIA.INVOICE_TYPE_LOOKUP_CODE = ALC.LOOKUP_CODE
            AND ALC.LOOKUP_TYPE = 'INVOICE TYPE'
            AND AIA.WFAPPROVAL_STATUS = ALV.LOOKUP_CODE(+)
            AND ALV.LOOKUP_TYPE(+) = 'AP_WFAPPROVAL_STATUS'
            AND ALV.ENABLED_FLAG(+) = 'Y'
            AND AIA.INVOICE_ID = PMT.INVOICE_ID(+)
            AND POL.PO_LINE_ID = PLLA.PO_LINE_ID(+)
            AND PLLA.SHIP_TO_ORGANIZATION_ID = ESI.ORGANIZATION_ID(+)
            AND POL.ITEM_ID = ESI.INVENTORY_ITEM_ID(+)
            AND POH.AGENT_ID = BUY.PERSON_ID(+)
            AND APSA.PAYMENT_METHOD_CODE = IPM.PAYMENT_METHOD_CODE(+)
            AND APSA.EXTERNAL_BANK_ACCOUNT_ID = IBA.EXT_BANK_ACCOUNT_ID(+)
            AND AILA.SHIP_TO_LOCATION_ID = LOC.LOCATION_ID(+)
            AND AIA.CREATED_BY = PUS.USERNAME(+)
            AND PUS.ACTIVE_FLAG(+) = 'Y'
            AND SYSDATE BETWEEN PUS.START_DATE(+) AND NVL(PUS.END_DATE(+), SYSDATE + 1)
            AND PUS.PERSON_ID = PAPF.PERSON_ID(+)
            AND SYSDATE BETWEEN PAPF.EFFECTIVE_START_DATE(+) AND NVL(PAPF.EFFECTIVE_END_DATE(+), SYSDATE + 1)
            AND PAPF.PERSON_ID = PANF.PERSON_ID(+)
            AND SYSDATE BETWEEN PANF.EFFECTIVE_START_DATE(+) AND NVL(PANF.EFFECTIVE_END_DATE(+), SYSDATE + 1)
            AND AIA.PAYMENT_STATUS_FLAG IN NVL(:P_PAID_STATUS, AIA.PAYMENT_STATUS_FLAG)
            AND ( AIDA.POSTED_FLAG IS NULL
                  OR AIDA.POSTED_FLAG = 'N' )
            AND TRUNC(AIA.INVOICE_DATE) BETWEEN NVL(:P_INVOICE_FROM_DATE, TO_DATE('01-01-1900', 'MM-DD-YYYY')) AND NVL(:P_INVOICE_TO_DATE, TO_DATE('12-31-4712', 'MM-DD-YYYY'))
            AND TRUNC(AIA.GL_DATE) BETWEEN NVL(:P_GL_FROM_DATE, TO_DATE('01-01-1900', 'MM-DD-YYYY')) AND NVL(:P_GL_TO_DATE, TO_DATE('12-31-4712', 'MM-DD-YYYY'))
    )
ORDER BY
    INVOICE_DATE DESC,
    INVOICE_NUM,
    INVOICE_LINE_NUMBER,
    DISTRIBUTION_LINE_NUMBER