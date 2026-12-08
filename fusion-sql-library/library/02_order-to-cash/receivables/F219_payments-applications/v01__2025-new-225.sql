-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NAME, :P_CUST_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 225@2024-11-04_093602 (last saved 2025-07-28)
-- FAMILY  : F219 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: Combe Customer Statement 
PURPOSE: Combe Customer Statement
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    01/11/2024      K Shivani           INITIAL VERSION
**************************************************************************
*/
SELECT
  NULL                       AS custom_invoice
  , NULL                     AS vat_number
  , NULL                     AS bill_to_address
  , NULL                     AS bill_to_country_code
  , NULL                     AS bill_to_zip_code
  , NULL                     AS vat_reg_no
  , NULL                     AS ship_to_customer_name
  , NULL                     AS ship_to_address
  , NULL                     AS ship_to_country_code
  , NULL                     AS ship_to_zip_code
  , cust_acct.account_number AS corporate_customer_id
  , sysdate                  AS statement_date
  , PS.TRX_DATE              AS invoice_date
  , PS.TRX_NUMBER            AS invoice_number
  , PS.DUE_DATE              AS due_date
  , NULL                     AS item_type
  , NULL                     AS po
  , NULL                     AS discount
  , (ps.amount_due_original - nvl(
  (
    SELECT
      SUM (NVL (ara.amount_applied, 0))
    FROM
      ar_receivable_applications_all ara
    WHERE
      1                                 =1
    AND ara.applied_customer_trx_id     = ps.customer_trx_id
    AND ara.applied_payment_schedule_id = ps.payment_schedule_id
    AND (
        (
          ara.REVERSAL_GL_DATE is Null)
      OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
    AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + nvl(
  (
    SELECT
      SUM (NVL (ara.amount_applied, 0))
    FROM
      ar_receivable_applications_all ara
    WHERE
      1                         =1
    AND ara.customer_trx_id     = ps.customer_trx_id
    AND ara.payment_schedule_id = ps.payment_schedule_id
    AND (
        (
          ara.REVERSAL_GL_DATE is Null)
      OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
    AND TRUNC (ara.gl_date)          <= :P_AS_OF_DATE ),0) + NVL(
  (
    SELECT
      sum(nvl(aaa.amount,0))
    FROM
      ar_adjustments_all aaa
    WHERE
      aaa.payment_schedule_id = ps.payment_schedule_id
    AND aaa.postable          = 'Y'
    AND aaa.gl_date           <= :P_AS_OF_DATE ),0) ) AS balance-- is this AR invoice amount or Amt due remain
  , PS.INVOICE_CURRENCY_CODE                          AS currency
  , fub.bu_name
  , party.party_name
  -- , NULL AS item_count
  -- , NULL AS usd_amount
  -- , NULL AS future_due
  -- , NULL AS days_past_due_0_30
  -- , NULL AS days_past_due_31_60
  -- , NULL AS days_past_due_1_90
  -- , NULL AS over_90_days
  -- , NULL AS past_due
  -- , NULL AS total_due
FROM
  ar_payment_schedules_all ps
  , ra_cust_trx_types_all rct
  , hz_cust_accounts cust_acct
  , hz_cust_acct_sites_all hcas
  , hz_cust_site_uses_all hcsu
  , hz_parties party
  , hz_party_sites partysite
  , hz_locations location
  , fun_all_business_units_v fub
WHERE
  1                         =1
AND ps.gl_date              <=(:P_AS_OF_DATE) --- need as per GL date or Trx Date
AND ps.class                != 'PMT'
AND ps.cust_trx_type_seq_id = rct.cust_trx_type_seq_id
AND ps.customer_id          = cust_acct.cust_account_id
AND hcas.cust_account_id    = hcas.cust_account_id
AND cust_acct.party_id      = party.party_id
AND partysite.party_id      = party.party_id
AND fub.bu_id               = ps.org_id
AND hcas.party_site_id      = partysite.party_site_id
AND ps.customer_site_use_id = hcsu.site_use_id
AND hcas.cust_acct_site_id  = hcsu.cust_acct_site_id
AND partysite.location_id   = location.location_id
AND hcas.status             = 'A'
AND (
    (
      fub.bu_name ) IN (:P_BU_NAME)
  OR COALESCE (:P_BU_NAME,NULL) IS NULL )
AND (
    (
      cust_acct.account_number ) IN (:P_CUST_NUMBER)
  OR COALESCE (:P_CUST_NUMBER,NULL) IS NULL )
AND (
    (
      party.party_name ) IN (:P_CUST_NAME)
  OR COALESCE (:P_CUST_NAME,NULL) IS NULL )
  ORDER BY cust_acct.account_number,PS.TRX_DATE, PS.TRX_NUMBER  