-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CE_EXTERNAL_TRANSACTIONS, CE_STATEMENT_LINES, FND_LOOKUP_VALUES_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, GL_PERIODS, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F, PER_USERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_COMPANY_SEGMENT, :P_FIN_YEAR, :P_LEDGER, :P_NATURAL_ACCOUNT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 9.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*************************************************************************************************************************************************
ReportName/DataModelName:HQ Deposit Journal Entries (PR) Report /HQ Deposit Journal Entries (PR) DM
DataSetName: Main DS
Purpose: To get Natural Account Journals entered directly in Oracle General Ledger and
from Journals created with Source of Cash Management
*************************************************************************************************************************************************
Change History:
*************************************************************************************************************************************************
** Ver   Date            Author              Description
** --    --------        -------             -------------------------------------------
** 1     23/10/26        Fais                Initial Version 1.0
** 2     27/10/26        Murali              1.Converted to non-ANSI (+) joins
**                                           2.Join condition fixed for   CREATOR_SUBMITTER
**                                           3.Modified the Query parameters to handle Multi-Select
**                                           4.Added table FND_LOOKUP_VALUES_VL to get batch status from lookup 'JE_BATCH_APPROVAL_STATUS'
**                                           5.Added tables GL_IMPORT_REFERENCES ,CE_EXTERNAL_TRANSACTIONS and its joins
6.Adeed journal Source 'Manual' and Outer joins
*/
SELECT
         GL_JE_SOURCES_B.JE_SOURCE_KEY AS JOURNAL_SOURCE
       ,
         --  XLA_AE_HEADERS.JE_CATEGORY_NAME AS JOURNAL_CATEGORY,
         -- GJC.JE_CATEGORY_NAME                    AS JOURNAL_CATEGORY
         GJC.USER_JE_CATEGORY_NAME               AS JOURNAL_CATEGORY
       , CE_EXTERNAL_TRANSACTIONS.TRANSACTION_ID AS EXTERNAL_ID
       , GL_JE_HEADERS.NAME                      AS JOURNAL
       , GL_JE_HEADERS.PERIOD_NAME               AS PERIOD
       ,
         CASE
         WHEN
           GL_JE_BATCHES.JE_SOURCE                        = 'Cash Management'
           AND XLA_DISTRIBUTION_LINKS.ROUNDING_CLASS_CODE = 'CASH'
         THEN
           CE_STATEMENT_LINES.ADDENDA_TXT
         ELSE
           GL_JE_LINES.DESCRIPTION
         END AS MEMO_MAIN
       ,
         CASE
         WHEN
           GL_JE_BATCHES.JE_SOURCE = 'Cash Management'
         THEN
           GL_JE_BATCHES.DESCRIPTION
         ELSE
           ' '
         END AS INTERNAL_NOTE_COMPASS
       ,
         CASE
         WHEN
           GL_JE_BATCHES.JE_SOURCE <> 'Cash Management'
         THEN
           TO_CHAR(GL_JE_BATCHES.APPROVER_EMPLOYEE_ID)
         ELSE
           NULL
         END         AS JE_APPROVAL_TYPE
       , FLV.MEANING STATUS
       ,--GL_JE_BATCHES.STATUS
         GL_JE_BATCHES.CREATION_DATE AS DATE_ENTERED_STATUS
       ,
         -- PER_ALL_PEOPLE_F_APPROVER.PERSON_NUMBER || ' - ' || PER_ALL_PEOPLE_F_APPROVER.PRIMARY_NID_NUMBER AS APPROVERS,
         --PER_ALL_PEOPLE_F_APPROVER.PERSON_NUMBER  APPROVER_NUMBER,
         PER_ALL_PEOPLE_F_APPROVER.PERSON_NUMBER
         ||' - '
         ||APPROVER_NAME.DISPLAY_NAME AS APPROVER_NAME
       ,
         -- PER_ALL_PEOPLE_F_CREATOR.PERSON_NUMBER  || ' - ' || PER_ALL_PEOPLE_F_CREATOR.PRIMARY_NID_NUMBER  AS CREATOR_SUBMITTER,
         --  CREATER_PERSON.PERSON_NUMBER CREATOR_SUBMITTER_NUMBER,
         CREATER_PERSON.PERSON_NUMBER
         ||' - '
         ||CREATER_NAME.DISPLAY_NAME                                         AS CREATOR_SUBMITTER_NAME
       , XLA_AE_LINES.ACCOUNTING_DATE                                        AS TRAN_DATE
       , NVL(GL_JE_LINES.ACCOUNTED_DR, 0) - NVL(GL_JE_LINES.ACCOUNTED_CR, 0) AS AMOUNT
       , GL_JE_BATCHES.NAME                                                  BATCH_NAME
       , GL_CODE_COMBINATIONS.SEGMENT4
         ||' - '
         ||GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL(GL_CODE_COMBINATIONS.CHART_OF_ACCOUNTS_ID,4,GL_CODE_COMBINATIONS.SEGMENT4) NATURAL_ACCT_DESC
       , GL_CODE_COMBINATIONS.SEGMENT1
         ||' - '
         ||GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL(GL_CODE_COMBINATIONS.CHART_OF_ACCOUNTS_ID,1,GL_CODE_COMBINATIONS.SEGMENT1) COMPANY_ACCT_DESC
       , EXT_ID_FLV.MEANING                                                                                                 EXT_ID_STATUS
FROM     GL_JE_LINES
       , GL_JE_HEADERS
       , GL_JE_BATCHES
       , GL_JE_SOURCES_B
       , GL_CODE_COMBINATIONS
       , GL_LEDGERS
       , GL_PERIODS
       , XLA_DISTRIBUTION_LINKS
       , XLA_AE_HEADERS
       , XLA_AE_LINES
       , CE_STATEMENT_LINES
       , CE_EXTERNAL_TRANSACTIONS
       , GL_IMPORT_REFERENCES
       , PER_ALL_PEOPLE_F     PER_ALL_PEOPLE_F_APPROVER
       , PER_ALL_PEOPLE_F     CREATER_PERSON
       , PER_USERS            CREATER_USER
       , PER_PERSON_NAMES_F   CREATER_NAME
       , PER_PERSON_NAMES_F   APPROVER_NAME
       , FND_LOOKUP_VALUES_VL FLV
       , FND_LOOKUP_VALUES_VL EXT_ID_FLV
       , GL_JE_CATEGORIES     GJC
         -- , GL_JE_CATEGORIES_B   GJCB
         -- , GL_JE_CATEGORIES_TL  GJC
WHERE
         --------------------------------------------------
         -- GL JOURNAL JOINS (MANDATORY)
         --------------------------------------------------
         GL_JE_HEADERS.JE_HEADER_ID         =GL_JE_LINES.JE_HEADER_ID
AND      GL_JE_BATCHES.JE_BATCH_ID          = GL_JE_HEADERS.JE_BATCH_ID
AND      GL_JE_SOURCES_B.JE_SOURCE_NAME (+) =GL_JE_HEADERS.JE_SOURCE
         --------------------------------------------------
         -- OPTIONAL GL JOINS
         --------------------------------------------------
AND      GL_CODE_COMBINATIONS.CODE_COMBINATION_ID (+) = GL_JE_LINES.CODE_COMBINATION_ID
AND      GL_LEDGERS.LEDGER_ID (                    +) = GL_JE_HEADERS.LEDGER_ID
AND      GL_PERIODS.PERIOD_NAME (                  +) = GL_JE_HEADERS.PERIOD_NAME
AND      GL_PERIODS.PERIOD_SET_NAME (              +) = GL_LEDGERS.PERIOD_SET_NAME
         --------------------------------------------------
         -- OPTIONAL GL IMPORT REFERENCES
         --------------------------------------------------
AND      GL_IMPORT_REFERENCES.JE_HEADER_ID (+) = GL_JE_LINES.JE_HEADER_ID
AND      GL_IMPORT_REFERENCES.JE_LINE_NUM ( +) = GL_JE_LINES.JE_LINE_NUM
         --------------------------------------------------
         -- OPTIONAL SLA LINES
         --------------------------------------------------
AND      XLA_AE_LINES.GL_SL_LINK_ID (   +) = GL_IMPORT_REFERENCES.GL_SL_LINK_ID
AND      XLA_AE_LINES.GL_SL_LINK_TABLE (+) = GL_IMPORT_REFERENCES.GL_SL_LINK_TABLE
         --------------------------------------------------
         -- OPTIONAL SLA DISTRIBUTION LINKS
         --------------------------------------------------
AND      XLA_DISTRIBUTION_LINKS.AE_HEADER_ID (  +) = XLA_AE_LINES.AE_HEADER_ID
AND      XLA_DISTRIBUTION_LINKS.AE_LINE_NUM (   +) = XLA_AE_LINES.AE_LINE_NUM
AND      XLA_DISTRIBUTION_LINKS.APPLICATION_ID (+) =XLA_AE_LINES.APPLICATION_ID
         --------------------------------------------------
         -- OPTIONAL SLA HEADERS
         --------------------------------------------------
AND      XLA_AE_HEADERS.AE_HEADER_ID (  +) = XLA_DISTRIBUTION_LINKS.AE_HEADER_ID
AND      XLA_AE_HEADERS.APPLICATION_ID (+) = XLA_DISTRIBUTION_LINKS.APPLICATION_ID
         --------------------------------------------------
         -- OPTIONAL CASH MANAGEMENT JOINS
         --------------------------------------------------
AND      CE_EXTERNAL_TRANSACTIONS.TRANSACTION_ID (+) = XLA_DISTRIBUTION_LINKS.SOURCE_DISTRIBUTION_ID_NUM_1
AND      CE_STATEMENT_LINES.STATEMENT_LINE_ID (   +) = CE_EXTERNAL_TRANSACTIONS.STATEMENT_LINE_ID
         --------------------------------------------------
         -- OPTIONAL APPROVAL STATUS LOOKUP
         --------------------------------------------------
AND      FLV.LOOKUP_TYPE (+) = 'JE_BATCH_APPROVAL_STATUS'
AND      FLV.LOOKUP_CODE (+) = GL_JE_BATCHES.APPROVAL_STATUS_CODE
         --------------------------------------------------
         -- OPTIONAL EXTERNAL TRANSACTION STATUS
         --------------------------------------------------
AND      EXT_ID_FLV.LOOKUP_TYPE (+) = 'CE_EXT_STATUS'
AND      EXT_ID_FLV.LOOKUP_CODE (+) = CE_EXTERNAL_TRANSACTIONS.STATUS
         --------------------------------------------------
         -- OPTIONAL APPROVER DETAILS
         --------------------------------------------------
AND      PER_ALL_PEOPLE_F_APPROVER.PERSON_ID (                                  +) = GL_JE_BATCHES.APPROVER_EMPLOYEE_ID
AND      APPROVER_NAME.PERSON_ID (                                              +) = PER_ALL_PEOPLE_F_APPROVER.PERSON_ID
AND      APPROVER_NAME.NAME_TYPE (                                              +) = 'GLOBAL'
AND      TRUNC(SYSDATE) BETWEEN PER_ALL_PEOPLE_F_APPROVER.EFFECTIVE_START_DATE (+) AND PER_ALL_PEOPLE_F_APPROVER.EFFECTIVE_END_DATE (+)
AND      TRUNC(SYSDATE) BETWEEN APPROVER_NAME.EFFECTIVE_START_DATE (            +) AND APPROVER_NAME.EFFECTIVE_END_DATE (+)
AND      GL_JE_HEADERS.JE_CATEGORY = GJC.JE_CATEGORY_NAME
         -- AND      GL_JE_HEADERS.JE_CATEGORY = GJCB.JE_CATEGORY_NAME
         -- AND      GJCB.JE_CATEGORY_NAME     = GJC.JE_CATEGORY_NAME
         -- AND      GJC.LANGUAGE              = 'US'
         --------------------------------------------------
         -- OPTIONAL CREATOR DETAILS
         --------------------------------------------------
AND      CREATER_USER.USERNAME (                                     +) = GL_JE_BATCHES.CREATED_BY
AND      CREATER_PERSON.PERSON_ID (                                  +) = CREATER_USER.PERSON_ID
AND      CREATER_NAME.PERSON_ID (                                    +) = CREATER_PERSON.PERSON_ID
AND      CREATER_NAME.NAME_TYPE (                                    +) = 'GLOBAL'
AND      TRUNC(SYSDATE) BETWEEN CREATER_PERSON.EFFECTIVE_START_DATE (+) AND CREATER_PERSON.EFFECTIVE_END_DATE (+)
AND      TRUNC(SYSDATE) BETWEEN CREATER_NAME.EFFECTIVE_START_DATE (  +) AND CREATER_NAME.EFFECTIVE_END_DATE (+)
         --------------------------------------------------
         -- FILTERS
         --------------------------------------------------
-- AND      GL_JE_SOURCES_B.JE_SOURCE_NAME IN ('General Ledger'
                                          -- , 'Cash Management'
                                          -- , 'Manual')
										  
	AND      GL_JE_SOURCES_B.JE_SOURCE_NAME NOT IN('Assets','Expenses','Payables','Purchasing','Receipt Accounting','Receivables')									  
AND      (
           COALESCE(:P_ACCOUNTING_PERIOD, NULL) IS NULL
           OR GL_JE_HEADERS.PERIOD_NAME IN (:P_ACCOUNTING_PERIOD))
AND      (
           COALESCE(:P_FIN_YEAR, NULL) IS NULL
           OR GL_PERIODS.fiscal_year IN (:P_FIN_YEAR))
AND      GL_LEDGERS.NAME IN (:P_LEDGER)
AND      (
           COALESCE(:P_NATURAL_ACCOUNT, NULL) IS NULL
           OR GL_CODE_COMBINATIONS.SEGMENT4 IN (:P_NATURAL_ACCOUNT))
AND      (
           COALESCE(:P_COMPANY_SEGMENT, NULL) IS NULL
           OR GL_CODE_COMBINATIONS.SEGMENT1 IN (:P_COMPANY_SEGMENT))
ORDER BY GL_CODE_COMBINATIONS.SEGMENT4
       , XLA_AE_LINES.ACCOUNTING_DATE
       , GL_JE_HEADERS.PERIOD_NAME
       ,
    GL_JE_HEADERS.NAME