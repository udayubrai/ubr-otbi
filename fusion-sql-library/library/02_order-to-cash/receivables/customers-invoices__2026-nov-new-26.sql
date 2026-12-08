-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_EVENTS, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT, :P_CUST_NAME, :P_CUSTOMER_ACCOUNT_NUMBER, :P_CUSTOMER_NUMBER, :P_LEGAL_ENTITY, :P_TRX_FROM_DATE, :P_TRX_NUMBER, :P_TRX_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 26.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ============================================================================
Report  : Escrow Open AR - Internal ID
Source  : FDD 9_CIH - Escrow Open AR - Internal ID - Report Specification Document
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author           Description
** --   --------       -------           -------------------------------
** 1    17/11/26        Uday           Initial Version 1.0
** 2    25/11/26        Uday           FDD alignment: added Invoice Internal ID, converted
**                                     ANSI joins to non-ANSI (+) joins, removed dead code,
**                                     standardised multi-select parameter handling
** 3    25/11/26        Uday           FDD Section H (Report Fields) / Section I (Parameters):
**                                     added Legal Entity, Revenue combination segments, Customer
**                                     Account Number, Transaction Source / Type, Memo, Accounting
**                                     Status, Deal ID (Attribute 11), Paid Status, Created By;
**                                     added parameters Legal Entity, Customer Account Number,
**                                     Transaction Number, Transaction From / To Date;
**                                     payment schedule and SLA status moved to per-transaction
**                                     inline views to prevent duplicate rows / double counting
-- **************************************************************************
Grain: one row per AR transaction (invoice) x Revenue account combination x GL accounting
period x party identifying address, for open Platform-context transactions,
accounted or unaccounted.
============================================================================ */
SELECT
         FUN_FIN_BUSINESS_UNITS_V.BU_NAME AS BUSINESS_UNIT
       , -- H: Business Unit
         XLE_ENTITY_PROFILES.NAME AS LEGAL_ENTITY
       , -- H: Legal Entity (RCTA.LEGAL_ENTITY_ID)
         GL_CODE_COMBINATIONS.SEGMENT1 AS COMPANY_SEGMENT
       , -- H: Company segment of Revenue combination (ASSUMED SEGMENT1)
         GL_CODE_COMBINATIONS.SEGMENT2 AS LOCATION_SEGMENT
       , -- H: Location segment of Revenue combination (ASSUMED SEGMENT2)
         GL_CODE_COMBINATIONS.SEGMENT3 AS DEPARTMENT
       , -- H: Department segment of Revenue combination (ASSUMED SEGMENT3)
         GL_CODE_COMBINATIONS.SEGMENT4 AS ACCOUNT_NUMBER
       , -- H: Account of Revenue combination (ASSUMED SEGMENT4)
         HZ_PARTIES.PARTY_NUMBER AS CUSTOMER_NUMBER
       , -- H: Customer Number
         HZ_PARTIES.PARTY_NAME AS CUSTOMER_NAME
       , -- H: Customer Name
         HZ_CUST_ACCOUNTS.ACCOUNT_NUMBER AS CUSTOMER_ACCOUNT_NUMBER
       , -- H: Customer Account Number
         RA_BATCH_SOURCES_ALL.NAME AS TRANSACTION_SOURCE
       , -- H: Transaction Source
         RA_CUST_TRX_TYPES_ALL.NAME AS TRANSACTION_TYPE
       , -- H: Transaction Type
         RA_CUSTOMER_TRX_ALL.TRX_NUMBER AS TRANSACTION_NUMBER
       , -- H: Transaction Number
         RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID AS INVOICE_INTERNAL_ID
       , -- Mapping: Invoice Internal ID
         RA_CUSTOMER_TRX_ALL.TRX_DATE AS TRANSACTION_DATE
       , -- H: Transaction Date (MM/DD/YYYY applied in BIP layout)
         RA_CUSTOMER_TRX_ALL.COMMENTS AS MEMO
       , -- H: Memo = Transaction Header Description
         GL_PERIODS.PERIOD_NAME AS PERIOD_NAME
       , -- H: Period based on Accounting Date (GL_DATE)
         NVL(XLA_STAT.ACCOUNTING_STATUS, 'Unaccounted') AS ACCOUNTING_STATUS
       , -- H: Accounting Status (SLA event status)
         RA_CUSTOMER_TRX_ALL.ATTRIBUTE5 AS COMPASS_DEAL_ID
       , -- H: Group ID = Attribute 5 (Platform)
         RA_CUSTOMER_TRX_ALL.ATTRIBUTE6
         ||' - '
         ||RA_CUSTOMER_TRX_ALL.ATTRIBUTE7 AS LISTING_ID
       , -- H: Listing Address - City State Zip (Attributes 6, 7)
         HZ_LOCATIONS.ADDRESS1
         ||' '
         ||HZ_LOCATIONS.ADDRESS2
         ||' '
         ||HZ_LOCATIONS.CITY
         ||' '
         ||HZ_LOCATIONS.STATE
         ||' '
         ||HZ_LOCATIONS.POSTAL_CODE AS ADDRESS
       , -- Mapping: Address (party identifying address)
         RA_CUSTOMER_TRX_ALL.ATTRIBUTE11 AS DEAL_ID
       , -- H: Transaction ID DFF = Attribute 11 (Platform)
         SUM(RA_CUSTOMER_TRX_LINES_ALL.EXTENDED_AMOUNT) AS AMOUNT
       , -- H: Amount (two decimals in BIP layout)
         APS_SUM.PAID_STATUS AS PAID_STATUS
       , -- H: Paid Status (see inline view APS_SUM)
         RA_CUSTOMER_TRX_ALL.CREATION_DATE AS DATE_CREATED
       , -- H: Date Created
         RA_CUSTOMER_TRX_ALL.CREATED_BY AS CREATED_BY -- H: Created By
FROM     FUN_FIN_BUSINESS_UNITS_V
       , RA_CUSTOMER_TRX_ALL
       , XLE_ENTITY_PROFILES
       , RA_BATCH_SOURCES_ALL
       , RA_CUST_TRX_TYPES_ALL
       , HZ_CUST_ACCOUNTS
       , HZ_PARTIES
       , RA_CUSTOMER_TRX_LINES_ALL
       , RA_CUST_TRX_LINE_GL_DIST_ALL
       , GL_CODE_COMBINATIONS
       , GL_PERIODS
       , HZ_PARTY_SITES
       , HZ_LOCATIONS
       ,
         -- Payment status per transaction. One row per invoice, so multiple installments
         -- no longer duplicate lines or inflate SUM(EXTENDED_AMOUNT).
         -- Replaces the AR_PAYMENT_SCHEDULES_ALL.STATUS = 'OP' filter (HAVING keeps invoices with an open schedule).
         (
                  SELECT
                           PS.CUSTOMER_TRX_ID AS CUSTOMER_TRX_ID
                         ,
                           CASE
                           WHEN
                             SUM(PS.AMOUNT_DUE_REMAINING) = 0
                           THEN
                             'Paid'
                           WHEN
                             SUM(PS.AMOUNT_DUE_REMAINING) = SUM(PS.AMOUNT_DUE_ORIGINAL)
                           THEN
                             'Unpaid'
                           ELSE
                             'Partially Paid'
                           END AS PAID_STATUS
                  FROM     AR_PAYMENT_SCHEDULES_ALL PS
                  GROUP BY PS.CUSTOMER_TRX_ID
                  HAVING   SUM(
                             CASE
                             WHEN
                               PS.STATUS = 'OP'
                             THEN
                               1
                             ELSE
                               0
                             END) > 0 ) APS_SUM
       ,
         -- Accounting status per transaction from SLA events (Receivables application id 222).
         -- Any unprocessed / incomplete event = Unaccounted; otherwise Accounted if a processed event exists.
         (
                  SELECT
                           XTE.SOURCE_ID_INT_1 AS CUSTOMER_TRX_ID
                         ,
                           CASE
                           WHEN
                             SUM(
                               CASE
                               WHEN
                                 XE.EVENT_STATUS_CODE IN ('U'
                                                        , 'I')
                               THEN
                                 1
                               ELSE
                                 0
                               END) > 0
                           THEN
                             'Unaccounted'
                           WHEN
                             SUM(
                               CASE
                               WHEN
                                 XE.EVENT_STATUS_CODE = 'P'
                               THEN
                                 1
                               ELSE
                                 0
                               END) > 0
                           THEN
                             'Accounted'
                           ELSE
                             'Unaccounted'
                           END AS ACCOUNTING_STATUS
                  FROM     XLA_TRANSACTION_ENTITIES XTE
                         , XLA_EVENTS XE
                  WHERE    XTE.APPLICATION_ID = 222
                  AND      XTE.ENTITY_CODE = 'TRANSACTIONS'
                  AND      XE.APPLICATION_ID = XTE.APPLICATION_ID
                  AND      XE.ENTITY_ID = XTE.ENTITY_ID
                  GROUP BY XTE.SOURCE_ID_INT_1 ) XLA_STAT
WHERE
         -- ---------------------------------------------------------------------
         -- Joins
         -- Inner joins: transaction, lines, GL distribution, payment schedule (the WHERE filters
         -- already forced these to inner joins in the original ANSI query).
         -- Outer joins (+): reference / descriptive data that must not drop a transaction.
         -- ---------------------------------------------------------------------
         RA_CUSTOMER_TRX_ALL.ORG_ID = FUN_FIN_BUSINESS_UNITS_V.BU_ID
AND      XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID (+) = RA_CUSTOMER_TRX_ALL.LEGAL_ENTITY_ID
AND      RA_BATCH_SOURCES_ALL.BATCH_SOURCE_SEQ_ID (+) = RA_CUSTOMER_TRX_ALL.BATCH_SOURCE_SEQ_ID
-- AND      RA_BATCH_SOURCES_ALL.ORG_ID (+) = RA_CUSTOMER_TRX_ALL.ORG_ID
AND      RA_CUST_TRX_TYPES_ALL.CUST_TRX_TYPE_SEQ_ID (+) = RA_CUSTOMER_TRX_ALL.CUST_TRX_TYPE_SEQ_ID
-- AND      RA_CUST_TRX_TYPES_ALL.ORG_ID (+) = RA_CUSTOMER_TRX_ALL.ORG_ID
AND      HZ_CUST_ACCOUNTS.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
AND      HZ_PARTIES.PARTY_ID (+) = HZ_CUST_ACCOUNTS.PARTY_ID
AND      RA_CUSTOMER_TRX_LINES_ALL.CUSTOMER_TRX_ID = RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.CUSTOMER_TRX_LINE_ID = RA_CUSTOMER_TRX_LINES_ALL.CUSTOMER_TRX_LINE_ID
AND      GL_CODE_COMBINATIONS.CODE_COMBINATION_ID (+) = RA_CUST_TRX_LINE_GL_DIST_ALL.CODE_COMBINATION_ID
AND      APS_SUM.CUSTOMER_TRX_ID = RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
AND      XLA_STAT.CUSTOMER_TRX_ID (+) = RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
         -- Period: GL_DATE between period start and end (BETWEEN split so (+) applies to each column)
AND      UPPER(GL_PERIODS.PERIOD_SET_NAME (+)) = 'CORPORATE'
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE >= GL_PERIODS.START_DATE (+)
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE <= GL_PERIODS.END_DATE (+)
AND      HZ_PARTY_SITES.PARTY_ID (+) = HZ_PARTIES.PARTY_ID
AND      HZ_PARTY_SITES.IDENTIFYING_ADDRESS_FLAG (+) = 'Y'
AND      HZ_LOCATIONS.LOCATION_ID (+) = HZ_PARTY_SITES.LOCATION_ID
         -- ---------------------------------------------------------------------
         -- Fixed filters
         -- ---------------------------------------------------------------------
         -- Revenue combination segments (H) come from the REV distribution. This also stops
         -- the line amount repeating once per distribution account class (REC/UNEARN/UNBILL etc.).
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.ACCOUNT_CLASS = 'REV'
         -- GL_DATE must exist to derive the accounting period; no accounted/unaccounted filter (FDD)
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE IS NOT NULL
         -- Compass Deal ID, Listing ID and Deal ID DFFs sit under Platform context
AND      RA_CUSTOMER_TRX_ALL.ATTRIBUTE_CATEGORY = 'Platform'
         -- ---------------------------------------------------------------------
         -- Parameters (FDD Section I)
         -- ---------------------------------------------------------------------
         -- 1  Business Unit (mandatory)
AND      FUN_FIN_BUSINESS_UNITS_V.BU_ID IN (:P_BUSINESS_UNIT)
         -- 2  Legal Entity
AND      (
           COALESCE(:P_LEGAL_ENTITY, NULL) IS NULL
           OR RA_CUSTOMER_TRX_ALL.LEGAL_ENTITY_ID IN (:P_LEGAL_ENTITY))
         -- 3  Customer Number
AND      (
           COALESCE(:P_CUSTOMER_NUMBER, NULL) IS NULL
           OR HZ_PARTIES.PARTY_NUMBER IN (:P_CUSTOMER_NUMBER))
         -- 4  Customer Name
AND      (
           COALESCE(:P_CUST_NAME, NULL) IS NULL
           OR HZ_PARTIES.PARTY_NAME IN (:P_CUST_NAME))
         -- 5  Customer Account Number
AND      (
           COALESCE(:P_CUSTOMER_ACCOUNT_NUMBER, NULL) IS NULL
           OR HZ_CUST_ACCOUNTS.ACCOUNT_NUMBER IN (:P_CUSTOMER_ACCOUNT_NUMBER))
         -- 6  Transaction Number
AND      (
           COALESCE(:P_TRX_NUMBER, NULL) IS NULL
           OR RA_CUSTOMER_TRX_ALL.TRX_NUMBER IN (:P_TRX_NUMBER))
         -- 7 / 8  Transaction From / To Date
AND      (
           :P_TRX_FROM_DATE IS NULL
           OR RA_CUSTOMER_TRX_ALL.TRX_DATE >= :P_TRX_FROM_DATE)
AND      (
           :P_TRX_TO_DATE IS NULL
           OR RA_CUSTOMER_TRX_ALL.TRX_DATE <= :P_TRX_TO_DATE)
         -- Existing parameters retained from Technical Components (Parameter LOV Mapping)
-- AND      (
           -- COALESCE(:P_FIN_YEAR, NULL) IS NULL
           -- OR GL_PERIODS.FISCAL_YEAR IN (:P_FIN_YEAR))
-- AND      (
           -- COALESCE(:P_ACCOUNTING_PERIOD, NULL) IS NULL
           -- OR GL_PERIODS.PERIOD_NAME IN (:P_ACCOUNTING_PERIOD))
-- AND      (
           -- COALESCE(:P_COMPASS_DEAL_ID, NULL) IS NULL
           -- OR RA_CUSTOMER_TRX_ALL.ATTRIBUTE5 IN (:P_COMPASS_DEAL_ID))
         -- 9 / 10 / 11  Environment, Run By, Run Date are report header values set in the BIP layout, not SQL filters
GROUP BY FUN_FIN_BUSINESS_UNITS_V.BU_NAME
       , XLE_ENTITY_PROFILES.NAME
       , GL_CODE_COMBINATIONS.SEGMENT1
       , GL_CODE_COMBINATIONS.SEGMENT2
       , GL_CODE_COMBINATIONS.SEGMENT3
       , GL_CODE_COMBINATIONS.SEGMENT4
       , HZ_PARTIES.PARTY_NUMBER
       , HZ_PARTIES.PARTY_NAME
       , HZ_CUST_ACCOUNTS.ACCOUNT_NUMBER
       , RA_BATCH_SOURCES_ALL.NAME
       , RA_CUST_TRX_TYPES_ALL.NAME
       , RA_CUSTOMER_TRX_ALL.TRX_NUMBER
       , RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
       , RA_CUSTOMER_TRX_ALL.TRX_DATE
       , RA_CUSTOMER_TRX_ALL.COMMENTS
       , GL_PERIODS.PERIOD_NAME
       , NVL(XLA_STAT.ACCOUNTING_STATUS, 'Unaccounted')
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE5
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE6
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE7
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE11
       , HZ_LOCATIONS.ADDRESS1
       , HZ_LOCATIONS.ADDRESS2
       , HZ_LOCATIONS.CITY
       , HZ_LOCATIONS.STATE
       , HZ_LOCATIONS.POSTAL_CODE
       , APS_SUM.PAID_STATUS
       , RA_CUSTOMER_TRX_ALL.CREATION_DATE
       , RA_CUSTOMER_TRX_ALL.CREATED_BY
         -- FDD: sort by Invoice (Transaction) Date; Transaction Number as tie-breaker
ORDER BY RA_CUSTOMER_TRX_ALL.TRX_DATE
       ,
    RA_CUSTOMER_TRX_ALL.TRX_NUMBER