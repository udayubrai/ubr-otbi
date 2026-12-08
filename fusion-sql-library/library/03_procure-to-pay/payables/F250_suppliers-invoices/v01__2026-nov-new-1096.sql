-- ============================================================
-- REPORT  : Suppliers Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CONTACT_POINTS, POZ_SUPPLIER_CONTACTS_V, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_PERIOD_NAME, :P_PERIOD_SET_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1096.sql (last saved 2026-11-25)
-- FAMILY  : F250 (variant)
-- TAGS    : suppliers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================================
REPORT NAME     : Open AP Bills Credits Results (CIH)
PURPOSE         : List all Open and Unapplied Credit Memo / Debit Memo invoices from
Oracle Payables, grouped by Business Unit and Legal Entity,
excluding invoices that are fully paid.
DATA MODEL      : Oracle Fusion 26C (validate every view/column in your pod before release)
BIND PARAMETERS : :p_business_unit_name  (multi-select, optional)
:p_legal_entity_name   (single, optional)
:p_supplier_name       (single, optional)
:p_supplier_number     (single, optional)
:p_period_name         (multi-select, optional)
:p_period_set_name     (single, optional - defaults to CORPORATE)
=======================================================================================
Change History:
Ver   Date           Author        Description
--    --------       -------       -------------------------------
1     09/21/26       Uday          Initial Version 1.0
1.1   09/30/26       Uday          Provided all the necessary comments
======================================================================================== */
WITH
-- ===== CTE: bu_data =====
-- Purpose : Business Units selected by the user (all BUs when parameter is empty).
-- Used 2x : as a filter inside invoice_header_data AND as a join in the main SELECT,
--           hence MATERIALIZE.
bu_data AS
(
       SELECT
              /*+ MATERIALIZE */
              bu.bu_id                 AS business_unit_id
            , bu.bu_name               AS business_unit_name
       FROM   fun_all_business_units_v bu
       WHERE  1 = 1
       AND    (
                bu.bu_name IN (:p_business_unit_name)
                OR COALESCE(:p_business_unit_name, NULL) IS NULL ) -- empty parameter = all BUs
)
-- ===== CTE: le_data =====
-- Purpose : Legal Entities selected by the user (all LEs when parameter is empty).
-- Used 2x : filter in invoice_header_data + join in main SELECT, hence MATERIALIZE.
,
le_data AS
(
       SELECT
              /*+ MATERIALIZE */
              xep.legal_entity_id AS legal_entity_id
            , xep.name            AS legal_entity_name
       FROM   xle_entity_profiles xep
       WHERE  (
                xep.name IN (:p_legal_entity_name)
                OR COALESCE(:p_legal_entity_name, NULL) IS NULL ) -- empty parameter = all LEs
)
-- ===== CTE: supplier_data =====
-- Purpose : Supplier master data + supplier category meaning, filtered by name / number.
-- Used 2x : filter in invoice_header_data + join in main SELECT, hence MATERIALIZE.
,
supplier_data AS
(
       SELECT
              /*+ MATERIALIZE */
              ps.vendor_id               AS vendor_id
            , ps.vendor_name             AS supplier_name
            , ps.segment1                AS supplier_number
            , ps.vendor_type_lookup_code AS supplier_category_code
            , flv_cat.meaning            AS supplier_category
            , ps.federal_reportable_flag AS supplier_federal_reportable_flag
       FROM   poz_suppliers_v            ps
            , fnd_lookup_values_vl       flv_cat
       WHERE  1 = 1
              -- Supplier type code -> meaning (outer join: supplier may have no category)
       AND    flv_cat.lookup_type ( +) = 'POZ_VENDOR_TYPE'
       AND    flv_cat.lookup_code ( +) = ps.vendor_type_lookup_code
       AND    flv_cat.enabled_flag (+) = 'Y'
       AND    (
                ps.vendor_name IN (:p_supplier_name)
                OR COALESCE(:p_supplier_name, NULL) IS NULL )
       AND    (
                ps.segment1 IN (:p_supplier_number)
                OR COALESCE(:p_supplier_number, NULL) IS NULL ) )
-- ===== CTE: period_data =====
-- Purpose : Valid GL periods for the selected calendar, excluding adjusting periods.
-- Used 1x : joined in main SELECT (small table, no MATERIALIZE needed).
,
period_data AS
(
       SELECT
              gp.period_name
            , gp.period_set_name
       FROM   gl_periods gp
       WHERE  gp.period_name NOT LIKE 'Adj%'                            -- ignore adjusting periods
       AND    gp.period_set_name = NVL(:p_period_set_name, 'CORPORATE') -- calendar; default CORPORATE
       AND    (
                gp.period_name IN (:p_period_name)
                OR COALESCE(:p_period_name, NULL) IS NULL ) -- empty parameter = all periods
)
-- ===== CTE: invoice_header_data =====
-- Purpose : Open Credit / Debit memos only. THIS IS THE DRIVING CTE - all filters that
--           reduce ap_invoices_all are applied HERE (filter-first strategy).
-- Used 3x : main SELECT + liability_account_data + invoice_period_data + supplier_email_data,
--           hence MATERIALIZE (result set is small after the filters).
,
invoice_header_data AS
(
       SELECT
              /*+ MATERIALIZE PARALLEL(aia, 4) */
              aia.invoice_id
            , aia.invoice_num
            , aia.invoice_date
            , aia.invoice_type_lookup_code
            , aia.description AS invoice_description
            , aia.invoice_amount
            , aia.payment_status_flag -- kept raw; status derived in main SELECT
            , NVL(aia.amount_paid, 0)                        AS amount_paid
            , (aia.invoice_amount - NVL(aia.amount_paid, 0)) AS amount_remaining
            , aia.creation_date
            , aia.created_by
            , aia.org_id AS business_unit_id
            , aia.legal_entity_id
            , aia.vendor_id
            , aia.accts_pay_code_combination_id AS liability_ccid
            , DECODE( AP_INVOICES_UTILITY_PKG.GET_APPROVAL_STATUS(aia.invoice_id, aia.invoice_amount , aia.payment_status_flag, aia.invoice_type_lookup_code)
                    , 'FULL'            , 'FULLY APPLIED'
                    , 'NEVER APPROVED'  , 'NEVER VALIDATED'
                    , 'NEEDS REAPPROVAL', 'NEEDS REVALIDATION'
                    , 'CANCELLED'       , 'CANCELLED'
                    , 'UNPAID'          , 'UNPAID'
                    , 'AVAILABLE'       , 'AVAILABLE'
                    , 'UNAPPROVED'      , 'UNVALIDATED'
                    , 'APPROVED'        , 'VALIDATED'
                    , 'PERMANENT'       , 'PERMANENT PREPAYMENT'
                    , NULL )  AS validation_status
       FROM   ap_invoices_all aia
       WHERE  aia.invoice_type_lookup_code IN ('CREDIT'
                                             , 'DEBIT') -- Credit Memo / Debit Memo only per AP-01
       AND    NVL(aia.payment_status_flag, 'N') <> 'Y'  -- exclude fully paid invoices per AP-02
              -- Filter-first: restrict to selected BU / LE / Supplier BEFORE any other CTE reads invoices
       AND    aia.org_id IN
              (
                     SELECT
                            bud.business_unit_id
                     FROM   bu_data bud)
       AND    aia.legal_entity_id IN
              (
                     SELECT
                            led.legal_entity_id
                     FROM   le_data led)
       AND    aia.vendor_id IN
              (
                     SELECT
                            sd.vendor_id
                     FROM   supplier_data sd) )
-- ===== CTE: supplier_email_data =====
-- Purpose : One email address per supplier (primary email first, then oldest contact).
,
supplier_email_data AS
(
         SELECT
                  psc.vendor_id                                                                                              AS vendor_id
                , MIN(hcp.email_address) KEEP (DENSE_RANK FIRST ORDER BY NVL(hcp.primary_flag, 'N') DESC, psc.creation_date) AS supplier_email
         FROM     poz_supplier_contacts_v                                                                                    psc
                , hz_contact_points                                                                                          hcp
         WHERE    1 = 1
                  -- Supplier contact (driver) -> its party's email contact point.
                  -- ALL filters on hcp carry (+); otherwise Oracle turns the outer join into an inner join.
         AND      hcp.owner_table_id (    +) = psc.per_party_id
         AND      hcp.owner_table_name (  +) = 'HZ_PARTIES'
         AND      hcp.contact_point_type (+) = 'EMAIL'
         AND      hcp.status (            +) = 'A' -- active contact points only
                  -- Filter-first: only suppliers that actually have open invoices
         AND      psc.vendor_id IN
                  (
                         SELECT
                                ihd.vendor_id
                         FROM   invoice_header_data ihd)
         GROUP BY psc.vendor_id )
-- ===== CTE: invoice_period_data =====
-- Purpose : Accounting period of each invoice = period of its first line.
-- Filter-first: lines read ONLY for open invoices (original scanned all of ap_invoice_lines_all).
,
invoice_period_data AS
(
         SELECT
                  /*+ PARALLEL(ail, 4) */
                  ail.invoice_id
                , MIN(ail.period_name) KEEP (DENSE_RANK FIRST ORDER BY ail.line_number) AS period_name
         FROM     ap_invoice_lines_all                                                  ail
         WHERE    ail.invoice_id IN
                  (
                         SELECT
                                ihd.invoice_id
                         FROM   invoice_header_data ihd)
         GROUP BY ail.invoice_id )
-- ===== CTE: liability_account_data =====
-- Purpose : Liability account string for the open invoices only.
-- Filter-first: original materialized the WHOLE gl_code_combinations table (millions of rows).
,
liability_account_data AS
(
       SELECT
              gcc.code_combination_id
            , gcc.segment1
              ||'-'
              ||gcc.segment2
              ||'-'
              ||gcc.segment3
              ||'-'
              ||gcc.segment4
              ||'-'
              ||gcc.segment5
              ||'-'
              ||gcc.segment6       AS account_combination
            , gcc.segment3         AS natural_account_segment -- ASSUMPTION: segment3 = natural account
       FROM   gl_code_combinations gcc
       WHERE  gcc.code_combination_id IN
              (
                     SELECT
                            ihd.liability_ccid
                     FROM   invoice_header_data ihd) )
-- ===== CTE: invoice_type_lov_data =====
-- Purpose : Invoice type code -> meaning (tiny lookup, no MATERIALIZE needed).
,
invoice_type_lov_data AS
(
       SELECT
              flv.lookup_code
            , flv.meaning
       FROM   fnd_lookup_values_vl flv
       WHERE  flv.lookup_type  = 'INVOICE TYPE'
       AND    flv.enabled_flag = 'Y' )
-- ===== MAIN SELECT =====
-- Only joins CTEs. Inner joins = mandatory relationships; (+) = optional relationships.
SELECT
         ipd.period_name                                AS period
       , ihd.invoice_num                                AS document_number
       , ihd.validation_status                          AS validation_status
       , TO_CHAR(ihd.invoice_date, 'MM/DD/YYYY')        AS invoice_date
       , sd.supplier_name                               AS supplier_name
       , sd.supplier_number                             AS supplier_number
       , NVL(itl.meaning, ihd.invoice_type_lookup_code) AS type
       , lad.account_combination                        AS account
       , ihd.invoice_description                        AS memo_main
       , ihd.invoice_amount                             AS amount
       , ihd.amount_remaining                           AS amount_remaining
       , led.legal_entity_name                          AS legal_entity
       , bud.business_unit_name                         AS business_unit
       , sd.supplier_category                           AS category
       , sd.supplier_federal_reportable_flag            AS supplier_federal_reportable
       , sed.supplier_email                             AS email
       , TO_CHAR(ihd.creation_date, 'MM/DD/YYYY')       AS date_created
       , ihd.created_by                                 AS created_by
FROM     invoice_header_data                            ihd
       , bu_data                                        bud
       , le_data                                        led
       , supplier_data                                  sd
       , supplier_email_data                            sed
       , invoice_period_data                            ipd
       , period_data                                    pd
       , liability_account_data                         lad
       , invoice_type_lov_data                          itl
WHERE    1                            = 1
AND      ihd.business_unit_id         = bud.business_unit_id        -- invoice -> Business Unit (mandatory)
AND      ihd.legal_entity_id          = led.legal_entity_id         -- invoice -> Legal Entity (mandatory)
AND      ihd.vendor_id                = sd.vendor_id                -- invoice -> Supplier (mandatory)
AND      ihd.vendor_id                = sed.vendor_id (+)           -- supplier may have no email
AND      ihd.invoice_id               = ipd.invoice_id              -- invoice -> period; INNER because period filter below is mandatory
AND      ipd.period_name              = pd.period_name              -- keep only selected periods (replaces EXISTS sub-query)
AND      ihd.liability_ccid           = lad.code_combination_id (+) -- liability account may be missing
AND      ihd.invoice_type_lookup_code = itl.lookup_code (        +) -- fall back to raw code if no meaning
ORDER BY led.legal_entity_name
       , bud.business_unit_name
       , ihd.creation_date
       , ihd.invoice_num