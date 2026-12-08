-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, FND_SEGMENT_ATTRIBUTE_VALUES, GL_CODE_COMBINATIONS, HR_ALL_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_PAID, PAY_LE, PAY_LE_RAW, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_PII, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_AP_LEGAL_ENTITY_NAME, :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_PAYMENT_FROM_DATE, :P_SUPPLIER_PAYMENT_TO_DATE, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 13.sql (last saved 2026-11-25)
-- FAMILY  : F247 (master)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName: AP 1099 Vendor Report/AP 1099 Vendor DM
DataSetName: Main DS
Purpose: To get 1099 supplier payment details (Rents Box 1, Other Income Box 3,
Nonemployee Compensation Box 7, Box 10) for invoices paid within the given
payment date range
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     23/10/26        FAIS                  Initial Version 1.0
** 2     28/10/26                              Converted to non-ANSI (+) joins
** 3     12/11/26                              Added Box 10, address/email/state changes
** 4     18/11/26                              LEGAL_ENTITY from payment CASH line company segment
** 5     18/11/26                              Performance: payment date range drives every CTE
** 6     20/11/26                              Box amounts now come from the paid amount on
**                                             AP_INVOICE_PAYMENTS_ALL; added XEP_AP.NAME
**                                             to GROUP BY (AP_LE)
** 7     20/11/26                              No proportional split: the full paid amount of
**                                             the invoice goes to the box whose 1099 type is
**                                             on the invoice distributions (flag only)
*/
WITH chk_scope AS
     (
       -- Driver: payments in the date range, with the amount paid per invoice per payment
       SELECT
                /*+ MATERIALIZE */
                AIPA.INVOICE_ID
              , AIPA.CHECK_ID
              , SUM(NVL(AIPA.PAYMENT_BASE_AMOUNT, AIPA.AMOUNT)) AS PAID_AMT
              , ACA.LEGAL_ENTITY_ID
       FROM     AP_CHECKS_ALL           ACA
              , AP_INVOICE_PAYMENTS_ALL AIPA
       WHERE    AIPA.CHECK_ID                   = ACA.CHECK_ID
       AND      NVL(AIPA.REVERSAL_FLAG,'N')     = 'N'
       AND      NVL(ACA.STATUS_LOOKUP_CODE,'X') <> 'VOIDED'
       AND      ACA.CHECK_DATE BETWEEN NVL(:P_SUPPLIER_PAYMENT_FROM_DATE, DATE '1900-01-01') AND NVL(:P_SUPPLIER_PAYMENT_TO_DATE, DATE '4712-12-31')
       GROUP BY AIPA.INVOICE_ID
              , AIPA.CHECK_ID
              , ACA.LEGAL_ENTITY_ID )
   , bsv_vs AS
     (
       -- Value set attached to the Balancing (Company) segment of the GL chart of accounts
       SELECT
              FIFS.ID_FLEX_NUM AS CHART_OF_ACCOUNTS_ID
            , FIFS.FLEX_VALUE_SET_ID
       FROM   FND_ID_FLEX_SEGMENTS         FIFS
            , FND_SEGMENT_ATTRIBUTE_VALUES FSAV
       WHERE  FIFS.APPLICATION_ID          = FSAV.APPLICATION_ID
       AND    FIFS.ID_FLEX_CODE            = FSAV.ID_FLEX_CODE
       AND    FIFS.ID_FLEX_NUM             = FSAV.ID_FLEX_NUM
       AND    FIFS.APPLICATION_COLUMN_NAME = FSAV.APPLICATION_COLUMN_NAME
       AND    FIFS.APPLICATION_ID          = 101
       AND    FIFS.ID_FLEX_CODE            = 'GL#'
       AND    FIFS.ENABLED_FLAG            = 'Y'
       AND    FSAV.SEGMENT_ATTRIBUTE_TYPE  = 'GL_BALANCING'
       AND    FSAV.ATTRIBUTE_VALUE         = 'Y' )
   , pay_le_raw AS
     (
       -- One CASH accounting line per payment, only for payments in scope
       SELECT
              CHECK_ID
            , LE_COMPANY
            , CHART_OF_ACCOUNTS_ID
       FROM   (
                     SELECT
                            XTE.SOURCE_ID_INT_1      AS CHECK_ID
                          , GCC.SEGMENT1             AS LE_COMPANY
                          , GCC.CHART_OF_ACCOUNTS_ID AS CHART_OF_ACCOUNTS_ID
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY XTE.SOURCE_ID_INT_1
                                                ORDER BY XAH.EVENT_ID
                                                , XAL.AE_LINE_NUM
                                              )
                                                     AS RN
                     FROM   XLA_TRANSACTION_ENTITIES XTE
                          , XLA_AE_HEADERS           XAH
                          , XLA_AE_LINES             XAL
                          , GL_CODE_COMBINATIONS     GCC
                     WHERE  XTE.APPLICATION_ID = 200
                     AND    XTE.ENTITY_CODE    = 'AP_PAYMENTS'
                     AND    XTE.SOURCE_ID_INT_1 IN
                            (
                                   SELECT
                                          CS.CHECK_ID
                                   FROM   chk_scope CS )
                     AND    XAH.APPLICATION_ID        = XTE.APPLICATION_ID
                     AND    XAH.ENTITY_ID             = XTE.ENTITY_ID
                     AND    XAL.APPLICATION_ID        = XAH.APPLICATION_ID
                     AND    XAL.AE_HEADER_ID          = XAH.AE_HEADER_ID
                     AND    XAL.ACCOUNTING_CLASS_CODE = 'CASH'
                     AND    GCC.CODE_COMBINATION_ID   = XAL.CODE_COMBINATION_ID )
       WHERE  RN = 1 )
   , pay_le AS
     (
            SELECT
                   PLR.CHECK_ID
                 , PLR.LE_COMPANY
                 , FFV.DESCRIPTION AS LE_DESC
            FROM   pay_le_raw      PLR
                 , bsv_vs
                 , FND_FLEX_VALUES_VL FFV
            WHERE  bsv_vs.CHART_OF_ACCOUNTS_ID = PLR.CHART_OF_ACCOUNTS_ID
            AND    FFV.FLEX_VALUE_SET_ID (+)   = bsv_vs.FLEX_VALUE_SET_ID
            AND    FFV.FLEX_VALUE (       +)   = PLR.LE_COMPANY )
   , inv_paid AS
     (
       -- Paid amount per invoice and legal entity (payments with different companies stay separate)
       SELECT
                /*+ MATERIALIZE */
                CS.INVOICE_ID
              , PL.LE_COMPANY
              , PL.LE_DESC
              , SUM(CS.PAID_AMT) AS PAID_AMT
              , CS.LEGAL_ENTITY_ID
       FROM     chk_scope CS
              , pay_le    PL
       WHERE    CS.CHECK_ID = PL.CHECK_ID (+)
       GROUP BY CS.INVOICE_ID
              , PL.LE_COMPANY
              , PL.LE_DESC
              , CS.LEGAL_ENTITY_ID )
   , dist_agg AS
     (
       -- Which 1099 box(es) the invoice belongs to (1/0 flags; amounts come from the payment)
       SELECT
                AID.INVOICE_ID
              , MAX(
                  CASE
                  WHEN
                    AID.TYPE_1099 = 'MISC1'
                  THEN
                    1
                  ELSE
                    0
                  END) AS RENTS_BOX1
              , MAX(
                  CASE
                  WHEN
                    AID.TYPE_1099 = 'MISC3'
                  THEN
                    1
                  ELSE
                    0
                  END) AS OTHER_INCOME_BOX3
              , MAX(
                  CASE
                  WHEN
                    AID.TYPE_1099 = 'MISC7'
                  THEN
                    1
                  ELSE
                    0
                  END) AS NONEMPLOYEE_COMP_BOX7
              , MAX(
                  CASE
                  WHEN
                    AID.TYPE_1099 = 'MISC10'
                  THEN
                    1
                  ELSE
                    0
                  END)                       AS BOX10
       FROM     AP_INVOICE_DISTRIBUTIONS_ALL AID
       WHERE    AID.TYPE_1099 IN ('MISC1'
                                , 'MISC3'
                                , 'MISC7'
                                , 'MISC10')
       AND      AID.INVOICE_ID IN
                (
                       SELECT
                              IP.INVOICE_ID
                       FROM   inv_paid IP )
       GROUP BY AID.INVOICE_ID )
   , scope_vendor AS
     (
                     SELECT DISTINCT
                                     AIA.VENDOR_ID
                     FROM            AP_INVOICES_ALL AIA
                                   , inv_paid        IP
                     WHERE           AIA.INVOICE_ID = IP.INVOICE_ID )
   , sup_contact AS
     (
            SELECT
                   VENDOR_ID
                 , PERSON_FIRST_NAME
                 , PERSON_LAST_NAME
                 , EMAIL_ADDRESS
            FROM   (
                          SELECT
                                 SSC.VENDOR_ID
                               , ASC_V.PERSON_FIRST_NAME
                               , ASC_V.PERSON_LAST_NAME
                               , ASC_V.EMAIL_ADDRESS
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY SSC.VENDOR_ID
                                                     ORDER BY ASC_V.PER_PARTY_ID
                                                   )
                                 AS RN
                          FROM   (
                                                 SELECT DISTINCT
                                                                 VENDOR_ID
                                                               , SUPP_PARTY_ID
                                                               , PERSON_PARTY_ID
                                                 FROM            POZ_SUPP_SITES_CONTACTS_V
                                                 WHERE           PERSON_PARTY_ID IS NOT NULL
                                                 AND             VENDOR_ID IN
                                                                 (
                                                                        SELECT
                                                                               SV.VENDOR_ID
                                                                        FROM   scope_vendor SV ) ) SSC
                               , POZ_ALL_SUPPLIER_CONTACTS_V                                       ASC_V
                               , POZ_SUPPLIER_CONTACTS                                             SAC
                          WHERE  SSC.SUPP_PARTY_ID   = ASC_V.SUP_PARTY_ID
                          AND    SSC.PERSON_PARTY_ID = ASC_V.PER_PARTY_ID
                          AND    ASC_V.PER_PARTY_ID  = SAC.PER_PARTY_ID (+)
                          AND    SAC.INACTIVE_DATE (                     +) IS NULL )
            WHERE  RN = 1 )
SELECT
         *
FROM     (
                  SELECT
                           HRO.NAME AS BUSINESS_UNIT
                           -- , inv_paid.LE_DESC            AS LEGAL_ENTITY
                         , XEP.NAME                       AS LEGAL_ENTITY
                         , XEP.LEGAL_ENTITY_IDENTIFIER    AS LEGAL_ENTITY_IDENTIFIER
                         , XEP_AP.NAME                    AS AP_LE
                         , XEP_AP.LEGAL_ENTITY_IDENTIFIER AS AP_LE_IDENTIFIER
                         , POZ.SEGMENT1                   AS SUPPLIER_NUMBER
                         , POZ.VENDOR_NAME                AS SUPPLIER_NAME
                         , POZ.VENDOR_TYPE_LOOKUP_CODE    AS SUPPLIER_TYPE
                         , POZ.TYPE_1099                  AS TYPE_1099
                         , HZ_PARTIES.PARTY_NAME          AS PARTY_NAME
                         , PSP.INCOME_TAX_ID              AS TAX_ID
                         , SC.PERSON_FIRST_NAME
                           ||' '
                           ||SC.PERSON_LAST_NAME             AS PERSON_FIRST_NAME
                         , SC.PERSON_LAST_NAME               AS PERSON_LAST_NAME
                         , POZ.TAX_REPORTING_NAME            AS TAX_REPORTING_NAME
                         , POZ.ORGANIZATION_TYPE_LOOKUP_CODE AS ORGANIZATION_TYPE
                         , HZ_PARTY_SITES.PARTY_SITE_NAME    AS Vendor_Billing_Address1
                         , POZ.vendor_name_alt               AS Vendor_Company_Name
                         , SC.EMAIL_ADDRESS                  AS EMAIL_ADDRESS
                         , SUM(
                             CASE
                             WHEN
                               dist_agg.RENTS_BOX1 = 1
                             THEN
                               inv_paid.PAID_AMT
                             ELSE
                               0
                             END) AS RENTS_BOX1
                         , SUM(
                             CASE
                             WHEN
                               dist_agg.OTHER_INCOME_BOX3 = 1
                             THEN
                               inv_paid.PAID_AMT
                             ELSE
                               0
                             END) AS OTHER_INCOME_BOX3
                         , SUM(
                             CASE
                             WHEN
                               dist_agg.NONEMPLOYEE_COMP_BOX7 = 1
                             THEN
                               inv_paid.PAID_AMT
                             ELSE
                               0
                             END) AS NONEMPLOYEE_COMP_BOX7
                         , SUM(
                             CASE
                             WHEN
                               dist_agg.BOX10 = 1
                             THEN
                               inv_paid.PAID_AMT
                             ELSE
                               0
                             END) AS BOX10
                         , LTRIM( NVL2(TRIM(HZ_LOCATIONS.ADDRESS1), ', '
                           ||TRIM(HZ_LOCATIONS.ADDRESS1), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.ADDRESS2), ', '
                           ||TRIM(HZ_LOCATIONS.ADDRESS2), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.ADDRESS3), ', '
                           ||TRIM(HZ_LOCATIONS.ADDRESS3), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.ADDRESS4), ', '
                           ||TRIM(HZ_LOCATIONS.ADDRESS4), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.CITY), ', '
                           ||TRIM(HZ_LOCATIONS.CITY), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.STATE), ', '
                           ||TRIM(HZ_LOCATIONS.STATE), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.PROVINCE), ', '
                           ||TRIM(HZ_LOCATIONS.PROVINCE), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.COUNTY), ', '
                           ||TRIM(HZ_LOCATIONS.COUNTY), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.COUNTRY), ', '
                           ||TRIM(HZ_LOCATIONS.COUNTRY), NULL)
                           ||NVL2(TRIM(HZ_LOCATIONS.POSTAL_CODE), ', '
                           ||TRIM(HZ_LOCATIONS.POSTAL_CODE), NULL) , ', ') AS MAIN_ADDRESS
                  FROM     inv_paid
                         , AP_INVOICES_ALL AIA
                         , dist_agg
                         , POZ_SUPPLIERS_V     POZ
                         , sup_contact         SC
                         , XLE_ENTITY_PROFILES XEP
                         , XLE_ENTITY_PROFILES XEP_AP
                         , HZ_PARTIES
                         , POZ_SUPPLIER_SITES_ALL_M PSSA
                         , HZ_PARTY_SITES
                         , HZ_LOCATIONS
                         , HR_ALL_ORGANIZATION_UNITS HRO
                         , POZ_SUPPLIERS_PII         PSP
                  WHERE    inv_paid.INVOICE_ID = AIA.INVOICE_ID
                  AND      AIA.INVOICE_ID      = dist_agg.INVOICE_ID
                  AND      AIA.VENDOR_ID       = POZ.VENDOR_ID
                  AND      POZ.VENDOR_ID       = SC.VENDOR_ID (+)
                           -- AND    inv_paid.LE_DESC           = XEP.NAME (+)
                  AND      inv_paid.LEGAL_ENTITY_ID   = XEP.LEGAL_ENTITY_ID(          +)
                  AND      AIA.LEGAL_ENTITY_ID        = XEP_AP.LEGAL_ENTITY_ID (      +)
                  AND      POZ.PARTY_ID               = HZ_PARTIES.PARTY_ID (         +)
                  AND      AIA.VENDOR_SITE_ID         = PSSA.VENDOR_SITE_ID (         +)
                  AND      PSSA.PARTY_SITE_ID         = HZ_PARTY_SITES.PARTY_SITE_ID (+)
                  AND      HZ_PARTY_SITES.LOCATION_ID = HZ_LOCATIONS.LOCATION_ID (    +)
                  AND      AIA.ORG_ID                 = HRO.ORGANIZATION_ID (         +)
                  AND      POZ.VENDOR_ID              = PSP.VENDOR_ID (               +)
                  AND      TRUNC(SYSDATE) BETWEEN HRO.EFFECTIVE_START_DATE (          +) AND HRO.EFFECTIVE_END_DATE (+)
                  AND      AIA.CANCELLED_DATE IS NULL
                  AND      (
                             HRO.ORGANIZATION_ID IN (:P_BUSINESS_UNIT_NAME)
                             OR COALESCE(:P_BUSINESS_UNIT_NAME,NULL) IS NULL )
                  AND      (
                             XEP.LEGAL_ENTITY_ID IN (:P_LEGAL_ENTITY_NAME)
                             OR COALESCE(:P_LEGAL_ENTITY_NAME,NULL) IS NULL )
                  AND      (
                             XEP_AP.LEGAL_ENTITY_ID IN (:P_AP_LEGAL_ENTITY_NAME)
                             OR COALESCE(:P_AP_LEGAL_ENTITY_NAME,NULL) IS NULL )
                  AND      (
                             POZ.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE)
                             OR COALESCE(:P_SUPPLIER_TYPE,NULL) IS NULL )
                  AND      (
                             POZ.VENDOR_NAME IN (:P_SUPPLIER_NAME)
                             OR COALESCE(:P_SUPPLIER_NAME,NULL) IS NULL )
                  AND      (
                             POZ.SEGMENT1 IN (:P_SUPPLIER_NUMBER)
                             OR COALESCE(:P_SUPPLIER_NUMBER,NULL) IS NULL )
                  GROUP BY HRO.NAME
                           -- , inv_paid.LE_DESC
                         , XEP.NAME
                         , XEP.LEGAL_ENTITY_IDENTIFIER
                         , XEP_AP.NAME
						 , XEP_AP.LEGAL_ENTITY_IDENTIFIER
                         , POZ.SEGMENT1
                         , POZ.VENDOR_NAME
                         , POZ.VENDOR_TYPE_LOOKUP_CODE
                         , POZ.TYPE_1099
                         , HZ_PARTIES.PARTY_NAME
                         , SC.PERSON_FIRST_NAME
                         , SC.PERSON_LAST_NAME
                         , POZ.TAX_REPORTING_NAME
                         , POZ.ORGANIZATION_TYPE_LOOKUP_CODE
                         , HZ_LOCATIONS.ADDRESS1
                         , HZ_LOCATIONS.ADDRESS2
                         , HZ_LOCATIONS.ADDRESS3
                         , HZ_LOCATIONS.ADDRESS4
                         , HZ_LOCATIONS.CITY
                         , HZ_LOCATIONS.COUNTY
                         , HZ_LOCATIONS.PROVINCE
                         , HZ_LOCATIONS.STATE
                         , HZ_LOCATIONS.COUNTRY
                         , HZ_LOCATIONS.POSTAL_CODE
                         , SC.EMAIL_ADDRESS
                         , POZ.vendor_name_alt
                         , PSP.INCOME_TAX_ID
                         , HZ_PARTY_SITES.PARTY_SITE_NAME )
WHERE    1=1
AND      (
           BOX10                    != 0
           OR NONEMPLOYEE_COMP_BOX7 != 0
           OR OTHER_INCOME_BOX3     != 0
           OR RENTS_BOX1            != 0 )
ORDER BY SUPPLIER_NUMBER