-- ============================================================
-- REPORT  : Payments Banks (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_CHECKS_ALL, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, IBY_PAYMENT_METHODS_TL, XLA_ACCOUNTING, XLA_AE_HEADERS, XLA_AE_LINES, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BU_NAME, :P_CASH_ACCT, :P_COMPANY_ACCT, :P_FIN_YEAR, :P_LE, :P_LIAB_ACCT, :P_PERIOD_NAME, :P_VENDOR_NAME, :P_VENDOR_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/Escrow Payments - CHE Report_Murali.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
***************************************************************************************************************************
ReportName/DataModelName:Escrow Payments - CHE Report FAIS/Escrow Payments - CHE DM FAIS
DataSetName: Main DS
Purpose: To fetch payments which are accounted with cash and liability natural accounts 
         from Oracle payables Module.
***************************************************************************************************************************
Change History:
***************************************************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               ----------------------------------------------------------------------------
** 1     30/10/26        FAIS                  Initial Version 1.0
** 2     30/10/26        Murali                1.Modified Query to handle multi-select
                                               2.Added LOVs for parameters
											   3.For DOCUMENT_NUMBER used AP_CHECKS_ALL.CHECK_NUMBER instead of 
											     CE_PAYMENT_DOCUMENTS.PAYMENT_DOCUMENT_NAME
											   4.For PAYMENT_STATUS used lookup 'CHECK STATE'
											   5.For PAYMENT_METHOD,TYPE used lookups to get status
											   6.For segment description used GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL
											     (GL_CODE_COMBINATIONS.CHART_OF_ACCOUNTS_ID,4,GL_CODE_COMBINATIONS.SEGMENT3)
-- *************************************************************************************************************************
*/


WITH PAYMENT_DATA AS
(
    SELECT
        BU.BU_NAME AS BUSINESS_UNIT,
        ACA.CHECK_ID,
        ACA.PAYMENT_ID,
        ACA.CHECK_NUMBER AS DOCUMENT_NUMBER,
        IPMT.PAYMENT_METHOD_NAME AS PAYMENT_METHOD,
        CHK_LKP.MEANING AS PAYMENT_STATUS,
        ACA.CHECK_DATE AS PAYMENT_DATE,
        ACA.VENDOR_NAME AS NAME,
        ACA.DESCRIPTION AS MEMO,
        CBA.BANK_ACCOUNT_NAME,
        PAY_TYPE_LKP.MEANING AS TYPE,
        ACA.CURRENCY_CODE

    FROM AP_CHECKS_ALL ACA

    JOIN FUN_FIN_BUSINESS_UNITS_V BU
        ON BU.BU_ID = ACA.ORG_ID

    LEFT JOIN FND_LOOKUP_VALUES_VL CHK_LKP
        ON CHK_LKP.LOOKUP_CODE = ACA.STATUS_LOOKUP_CODE
       AND CHK_LKP.LOOKUP_TYPE = 'CHECK STATE'

    LEFT JOIN CE_BANK_ACCT_USES_ALL CBAU
        ON ACA.CE_BANK_ACCT_USE_ID = CBAU.BANK_ACCT_USE_ID

    LEFT JOIN CE_BANK_ACCOUNTS CBA
        ON CBA.BANK_ACCOUNT_ID = CBAU.BANK_ACCOUNT_ID

    LEFT JOIN IBY_PAYMENT_METHODS_TL IPMT
        ON IPMT.PAYMENT_METHOD_CODE = ACA.PAYMENT_METHOD_CODE
       AND IPMT.LANGUAGE = 'US'

    LEFT JOIN FND_LOOKUP_VALUES PAY_TYPE_LKP
        ON PAY_TYPE_LKP.LOOKUP_CODE = ACA.PAYMENT_TYPE_FLAG
       AND PAY_TYPE_LKP.LOOKUP_TYPE = 'PAYMENT TYPE'
       AND PAY_TYPE_LKP.LANGUAGE = 'US'

    WHERE ACA.STATUS_LOOKUP_CODE <> 'VOIDED'

      AND BU.BU_NAME IN (:P_BU_NAME)

      AND (
            COALESCE(:P_VENDOR_NAME, NULL) IS NULL
            OR ACA.VENDOR_NAME IN (:P_VENDOR_NAME)
          )

      AND (
            COALESCE(:P_VENDOR_NUM, NULL) IS NULL
            OR ACA.VENDOR_ID IN (:P_VENDOR_NUM)
          )

      AND (
            COALESCE(:P_CASH_ACCT, NULL) IS NULL
            OR CBA.BANK_ACCOUNT_NAME IN (:P_CASH_ACCT)
          )
),

XLA_ACCOUNTING AS
(
    SELECT
        XTE.SOURCE_ID_INT_1 AS CHECK_ID,
        XAH.EVENT_ID AS ACCOUNTING_EVENT_ID,
        XAH.AE_HEADER_ID,
        XAH.PERIOD_NAME,
        XAH.APPLICATION_ID,
        XAL.AE_LINE_NUM,

        FLV.MEANING AS ACCOUNTING_CLASS_CODE,

        GCC.SEGMENT4 AS ACCOUNT_SEGMENT,

        GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL(
            GCC.CHART_OF_ACCOUNTS_ID,
            4,
            GCC.SEGMENT4
        ) AS ACCOUNT_DESCRIPTION,
		
		XEP.NAME LE_NAME,
		
		GCC.SEGMENT1||' - '||
        GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL(
            GCC.CHART_OF_ACCOUNTS_ID,
            1,
            GCC.SEGMENT1
        ) AS COMPANY_DESCRIPTION,

        NVL(XAL.ACCOUNTED_DR, 0)
          - NVL(XAL.ACCOUNTED_CR, 0) AS ACCOUNTED_AMOUNT

    FROM XLA_TRANSACTION_ENTITIES XTE

    JOIN XLA_AE_HEADERS XAH
        ON XAH.ENTITY_ID = XTE.ENTITY_ID
       AND XAH.APPLICATION_ID = XTE.APPLICATION_ID

    JOIN XLA_AE_LINES XAL
        ON XAL.AE_HEADER_ID = XAH.AE_HEADER_ID
       AND XAL.APPLICATION_ID = XAH.APPLICATION_ID
	
	JOIN   XLE_ENTITY_PROFILES XEP
      ON XEP.LEGAL_ENTITY_ID=XAH.LEGAL_ENTITY_ID	

    JOIN GL_CODE_COMBINATIONS GCC
        ON GCC.CODE_COMBINATION_ID = XAL.CODE_COMBINATION_ID

    LEFT JOIN FND_LOOKUP_VALUES_VL FLV
        ON FLV.LOOKUP_CODE = XAL.ACCOUNTING_CLASS_CODE
       AND FLV.LOOKUP_TYPE = 'XLA_ACCOUNTING_CLASS'

    WHERE XTE.APPLICATION_ID = 200
      AND XTE.ENTITY_CODE = 'AP_PAYMENTS'

      AND (
            COALESCE(:P_LIAB_ACCT,NULL )IS NULL
            OR GCC.SEGMENT4 IN (:P_LIAB_ACCT)
          )
	 AND (
            COALESCE(:P_COMPANY_ACCT,NULL) IS NULL
            OR GCC.SEGMENT1 IN (:P_COMPANY_ACCT)
          )	  
		  
	  AND (
            COALESCE(:P_LE,NULL )IS NULL
            OR XEP.NAME IN (:P_LE)
          )	  

      AND (
            COALESCE(:P_PERIOD_NAME, NULL) IS NULL
            OR XAH.PERIOD_NAME IN (:P_PERIOD_NAME)
          )

      AND (
            :P_FIN_YEAR IS NULL
            OR EXISTS
               (
                   SELECT 1
                   FROM GL_PERIODS GP
                   WHERE UPPER(GP.PERIOD_SET_NAME) = 'CORPORATE'
                     AND GP.PERIOD_NAME = XAH.PERIOD_NAME
                     AND GP.FISCAL_YEAR IN (:P_FIN_YEAR)
               )
          )
)

SELECT
    P.BUSINESS_UNIT,
    P.DOCUMENT_NUMBER,
    P.PAYMENT_METHOD,
    P.PAYMENT_STATUS,
    P.PAYMENT_DATE,
    X.PERIOD_NAME AS PERIOD,
    P.NAME,
    P.TYPE,
    P.CURRENCY_CODE,
    X.ACCOUNTING_CLASS_CODE AS ACCOUNT_TYPE,

    X.ACCOUNT_SEGMENT || ' - ' ||
    X.ACCOUNT_DESCRIPTION AS ACCOUNT,

    P.MEMO,
    X.ACCOUNTED_AMOUNT AS AMOUNT,
	X.LE_NAME,
	X.COMPANY_DESCRIPTION
	

FROM PAYMENT_DATA P

JOIN XLA_ACCOUNTING X
    ON X.CHECK_ID = P.CHECK_ID

ORDER BY
    P.DOCUMENT_NUMBER,
    P.PAYMENT_DATE,
    X.ACCOUNTING_CLASS_CODE,
    X.ACCOUNT_SEGMENT,
    X.AE_LINE_NUM