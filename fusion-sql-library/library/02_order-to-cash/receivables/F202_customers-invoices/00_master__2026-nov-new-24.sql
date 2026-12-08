-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_BUSINESS_UNIT, :P_COMPASS_DEAL_ID, :P_CUST_NAME, :P_CUSTOMER_NUMBER, :P_FIN_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 24.sql (last saved 2026-11-25)
-- FAMILY  : F202 (master)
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
** 2    25/11/26        Uday           FDD alignment: added Invoice Internal ID
**                                     (RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID),
**                                     converted ANSI joins to non-ANSI (+) joins,
**                                     removed dead/commented code, standardised
**                                     multi-select parameter handling, added
**                                     deterministic sort (Invoice Date, Invoice Number)
-- **************************************************************************
Grain: one row per AR transaction (invoice) x GL accounting period x party
identifying address, for open (STATUS = 'OP') Platform-context
transactions, accounted or unaccounted.
============================================================================ */
SELECT
         FUN_FIN_BUSINESS_UNITS_V.BU_NAME AS BU_NAME
       , HZ_PARTIES.PARTY_NAME AS PARTY_NAME
       , HZ_PARTIES.PARTY_NUMBER AS PARTY_NUMBER
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE5 AS COMPASS_DEAL_ID
       ,
         -- FDD Target-to-Source Mapping: "Invoice Internal ID" column was missing in the query.
         -- CHANGE (v2): added, positioned after Compass Deal ID as per FDD mapping order.
         RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID AS INVOICE_INTERNAL_ID
       ,
         -- FDD: Listing ID = concatenation of Attribute 6 and 7 under Platform context.
         RA_CUSTOMER_TRX_ALL.ATTRIBUTE6
         ||' - '
         ||RA_CUSTOMER_TRX_ALL.ATTRIBUTE7 AS LISTING_ID
       , HZ_LOCATIONS.ADDRESS1
         ||' '
         ||HZ_LOCATIONS.ADDRESS2
         ||' '
         ||HZ_LOCATIONS.CITY
         ||' '
         ||HZ_LOCATIONS.STATE
         ||' '
         ||HZ_LOCATIONS.POSTAL_CODE AS ADDRESS
       ,
         -- FDD: Amount = SUM(RCTLA.EXTENDED_AMOUNT). Two-decimal display (XXX.xx) is a layout/format setting.
         SUM(RA_CUSTOMER_TRX_LINES_ALL.EXTENDED_AMOUNT) AS EXTENDED_AMOUNT
       , RA_CUSTOMER_TRX_ALL.TRX_NUMBER AS TRX_NUMBER
       ,
         -- FDD: Date format MM/DD/YYYY is applied in the BIP layout (Excel), not in SQL.
         RA_CUSTOMER_TRX_ALL.TRX_DATE AS TRX_DATE
       , GL_PERIODS.PERIOD_NAME AS PERIOD_NAME
       , RA_CUSTOMER_TRX_ALL.CREATION_DATE AS CREATION_DATE
FROM     FUN_FIN_BUSINESS_UNITS_V
       , RA_CUSTOMER_TRX_ALL
       , HZ_CUST_ACCOUNTS
       , HZ_PARTIES
       , RA_CUSTOMER_TRX_LINES_ALL
       , RA_CUST_TRX_LINE_GL_DIST_ALL
       , AR_PAYMENT_SCHEDULES_ALL
       , GL_PERIODS
       , HZ_PARTY_SITES
       , HZ_LOCATIONS
WHERE
        
         RA_CUSTOMER_TRX_ALL.ORG_ID = FUN_FIN_BUSINESS_UNITS_V.BU_ID
AND      HZ_CUST_ACCOUNTS.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
AND      HZ_PARTIES.PARTY_ID (+) = HZ_CUST_ACCOUNTS.PARTY_ID
AND      RA_CUSTOMER_TRX_LINES_ALL.CUSTOMER_TRX_ID = RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.CUSTOMER_TRX_LINE_ID = RA_CUSTOMER_TRX_LINES_ALL.CUSTOMER_TRX_LINE_ID
AND      AR_PAYMENT_SCHEDULES_ALL.CUSTOMER_TRX_ID = RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
         -- FDD: Period = GL_PERIODS.PERIOD_NAME where RCTLGD.GL_DATE BETWEEN GP.START_DATE AND GP.END_DATE
         -- BETWEEN rewritten as >= / <= so the (+) operator can be applied to each GL_PERIODS column.
AND      UPPER(GL_PERIODS.PERIOD_SET_NAME (+)) = 'CORPORATE'
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE >= GL_PERIODS.START_DATE (+)
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE <= GL_PERIODS.END_DATE (+)
AND      HZ_PARTY_SITES.PARTY_ID (+) = HZ_PARTIES.PARTY_ID
AND      HZ_PARTY_SITES.IDENTIFYING_ADDRESS_FLAG (+) = 'Y'
AND      HZ_LOCATIONS.LOCATION_ID (+) = HZ_PARTY_SITES.LOCATION_ID
         -- ---------------------------------------------------------------------
         -- Parameters
         -- ---------------------------------------------------------------------
         -- FDD: Business Unit is mandatory
AND      FUN_FIN_BUSINESS_UNITS_V.BU_ID IN (:P_BUSINESS_UNIT)
         -- Not listed in the FDD parameter LOV table; retained from existing build (fiscal year filter)
AND      (
           COALESCE(:P_FIN_YEAR, NULL) IS NULL
           OR GL_PERIODS.FISCAL_YEAR IN (:P_FIN_YEAR))
         -- FDD: Accounting Period (LOV = GL_PERIODS.PERIOD_NAME)
AND      (
           COALESCE(:P_ACCOUNTING_PERIOD, NULL) IS NULL
           OR GL_PERIODS.PERIOD_NAME IN (:P_ACCOUNTING_PERIOD))
         -- FDD: Compass Deal ID (LOV = RA_CUSTOMER_TRX_ALL.ATTRIBUTE5, Platform context)
AND      (
           COALESCE(:P_COMPASS_DEAL_ID, NULL) IS NULL
           OR RA_CUSTOMER_TRX_ALL.ATTRIBUTE5 IN (:P_COMPASS_DEAL_ID))
         -- FDD: Customer Name (LOV = HZ_PARTIES.PARTY_NAME)
         -- CHANGE (v2): removed commented-out :P_CUSTOMER_NAME line; standardised to the COALESCE pattern
AND      (
           COALESCE(:P_CUST_NAME, NULL) IS NULL
           OR HZ_PARTIES.PARTY_NAME IN (:P_CUST_NAME))
         -- FDD: Customer Number (LOV = HZ_PARTIES.PARTY_NUMBER)
AND      (
           COALESCE(:P_CUSTOMER_NUMBER, NULL) IS NULL
           OR HZ_PARTIES.PARTY_NUMBER IN (:P_CUSTOMER_NUMBER))
         -- ---------------------------------------------------------------------
         -- Fixed filters
         -- ---------------------------------------------------------------------
         -- FDD: Open AR transactions
AND      AR_PAYMENT_SCHEDULES_ALL.STATUS = 'OP'
         -- FDD: accounted or unaccounted transactions - no accounting-status filter; GL_DATE must exist to derive Period
AND      RA_CUST_TRX_LINE_GL_DIST_ALL.GL_DATE IS NOT NULL
         -- FDD: Compass Deal ID / Listing ID DFFs sit under Platform context
AND      RA_CUSTOMER_TRX_ALL.ATTRIBUTE_CATEGORY = 'Platform'
GROUP BY FUN_FIN_BUSINESS_UNITS_V.BU_NAME
       , HZ_PARTIES.PARTY_NAME
       , HZ_PARTIES.PARTY_NUMBER
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE5
       , RA_CUSTOMER_TRX_ALL.CUSTOMER_TRX_ID
       , -- CHANGE (v2): added with Invoice Internal ID
         RA_CUSTOMER_TRX_ALL.ATTRIBUTE6
       , RA_CUSTOMER_TRX_ALL.ATTRIBUTE7
       , RA_CUSTOMER_TRX_ALL.TRX_NUMBER
       , RA_CUSTOMER_TRX_ALL.TRX_DATE
       , GL_PERIODS.PERIOD_NAME
       , RA_CUSTOMER_TRX_ALL.CREATION_DATE
       , HZ_LOCATIONS.ADDRESS1
       , HZ_LOCATIONS.ADDRESS2
       , HZ_LOCATIONS.CITY
       , HZ_LOCATIONS.STATE
       , HZ_LOCATIONS.POSTAL_CODE
         -- FDD: sort by Invoice Date; TRX_NUMBER added as tie-breaker for a stable order
ORDER BY RA_CUSTOMER_TRX_ALL.TRX_DATE
       ,
    RA_CUSTOMER_TRX_ALL.TRX_NUMBER