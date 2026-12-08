-- ============================================================
-- REPORT  : Suppliers Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CONTACT_POINTS, POZ_SUPPLIER_CONTACTS_V, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_PERIOD_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1084.sql (last saved 2026-11-25)
-- FAMILY  : F250 (variant)
-- TAGS    : suppliers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================================
REPORT NAME     : Open AP Bills Credits Results (CIH)
PURPOSE         : List all Open and Unapplied Credit Memo / Debit Memo invoices from
Oracle Payables, grouped by Business Unit and Legal Entity, excluding invoices that are fully paid.
=======================================================================================
Change History:
Ver   Date           Author        Description
--   --------       -------        -------------------------------
1    09/21/26        Uday        Initial Version 1.0
======================================================================================== */
WITH bu_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   BU.BU_ID                 AS BUSINESS_UNIT_ID
                 , BU.BU_NAME               AS BUSINESS_UNIT_NAME
            FROM   FUN_ALL_BUSINESS_UNITS_V BU
            WHERE  1=1
            AND    (
                     BU.BU_NAME IN (:p_business_unit_name)
                     OR COALESCE(:p_business_unit_name, NULL) IS NULL ) )
   , le_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   xep.legal_entity_id AS legal_entity_id
                 , xep.name            AS legal_entity_name
            FROM   xle_entity_profiles xep
            WHERE  (
                     xep.name = :p_legal_entity_name
                     OR COALESCE(:p_legal_entity_name, NULL) IS NULL ) )
   , supplier_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   ps.vendor_id               AS vendor_id
                 , ps.VENDOR_NAME             AS supplier_name
                 , ps.segment1                AS supplier_number
                 , ps.vendor_type_lookup_code AS supplier_category_code
                 , flv_cat.meaning            AS supplier_category
                 , ps.federal_reportable_flag AS supplier_federal_reportable_flag
            FROM   poz_suppliers_v            ps
                   -- , hz_parties hp
                 , fnd_lookup_values_vl flv_cat
            WHERE  1                       =1                  -- supplier -> party (name)
            AND    flv_cat.lookup_type (+) = 'POZ_VENDOR_TYPE' -- supplier type meaning lookup
            AND    flv_cat.lookup_code (+) = ps.vendor_type_lookup_code
            AND    (
                     ps.VENDOR_NAME = :p_supplier_name
                     OR COALESCE(:p_supplier_name, NULL) IS NULL )
            AND    (
                     ps.segment1 = :p_supplier_number
                     OR COALESCE(:p_supplier_name, NULL) IS NULL ) )
   , supplier_email_data AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       psc.vendor_id                                                             AS vendor_id
                     , MIN(hcp.email_address) KEEP (DENSE_RANK FIRST ORDER BY psc.creation_date) AS supplier_email
                       -------
              FROM     POZ_SUPPLIER_CONTACTS_V psc
                     , hz_contact_points       hcp
              WHERE    hcp.owner_table_name   = 'HZ_PARTIES'
              AND      hcp.contact_point_type = 'EMAIL'
              AND      hcp.owner_table_id (+) = psc.per_party_id -- contact's party -> email contact point
              GROUP BY psc.vendor_id )
   , period_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   gp.period_name
                 , gp.period_set_name
            FROM   gl_periods gp
            WHERE  gp.period_name NOT LIKE 'Adj%'
            and    PERIOD_SET_NAME    ='CORPORATE'
            and    (
                     gp.period_name IN :p_period_name
                     OR COALESCE(:p_supplier_name, NULL) IS NULL ) )
   , invoice_header_data AS
     (
            SELECT
                   /*+ PARALLEL(aia, 4) */
                   aia.invoice_id
                 , aia.invoice_num
                 , aia.invoice_date
                 , aia.invoice_type_lookup_code
                   -- , aia.validation_status
                 , aia.description AS invoice_description
                 , aia.invoice_amount
                 , NVL(aia.amount_paid, 0)                        AS amount_paid
                 , (aia.invoice_amount - NVL(aia.amount_paid, 0)) AS amount_remaining
                 , aia.creation_date
                 , aia.created_by
                 , aia.org_id AS business_unit_id
                 , aia.legal_entity_id
                 , aia.vendor_id
                 , aia.accts_pay_code_combination_id AS liability_ccid
                 , DECODE( AP_INVOICES_UTILITY_PKG.GET_APPROVAL_STATUS(AIA.INVOICE_ID, AIA.INVOICE_AMOUNT, AIA.PAYMENT_STATUS_FLAG, AIA.INVOICE_TYPE_LOOKUP_CODE )
                         , 'FULL'            , 'FULLY APPLIED'
                         , 'NEVER APPROVED'  , 'NEVER VALIDATED'
                         , 'NEEDS REAPPROVAL', 'NEEDS REVALIDATION'
                         , 'CANCELLED'       , 'CANCELLED'
                         , 'UNPAID'          , 'UNPAID'
                         , 'AVAILABLE'       , 'AVAILABLE'
                         , 'UNAPPROVED'      , 'UNVALIDATED'
                         , 'APPROVED'        , 'VALIDATED'
                         , 'PERMANENT'       , 'PERMANENT PREPAYMENT'
                         , NULL )  validation_status
            FROM   ap_invoices_all aia
            WHERE  aia.invoice_type_lookup_code IN ('CREDIT'
                                                  , 'DEBIT') -- Credit Memo / Debit Memo only per AP-01
            AND    NVL(aia.payment_status_flag, 'N') <> 'Y'  -- exclude fully paid invoices per AP-02
     )
   , invoice_period_data AS
     (
              SELECT
                       /*+ MATERIALIZE PARALLEL(ail, 4) */
                       ail.invoice_id
                     , MIN(ail.period_name) KEEP (DENSE_RANK FIRST ORDER BY ail.line_number) AS period_name
              FROM     ap_invoice_lines_all                                                  ail
              GROUP BY ail.invoice_id )
   , liability_account_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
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
                 , gcc.segment3         AS natural_account_segment
            FROM   gl_code_combinations gcc )
   , invoice_type_lov_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   flv.lookup_code
                 , flv.meaning
            FROM   fnd_lookup_values_vl flv
            WHERE  flv.lookup_type = 'INVOICE TYPE' )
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
       , liability_account_data                         lad
       , invoice_type_lov_data                          itl
WHERE    ihd.business_unit_id         = bud.business_unit_id
AND      ihd.legal_entity_id          = led.legal_entity_id
AND      ihd.vendor_id                = sd.vendor_id
AND      ihd.vendor_id                = sed.vendor_id (          +)
AND      ihd.invoice_id               = ipd.invoice_id (         +)
AND      ihd.liability_ccid           = lad.code_combination_id (+)
AND      ihd.invoice_type_lookup_code = itl.lookup_code (        +)
AND      EXISTS
         ( -- restrict to periods matching :p_period_name
           SELECT
                  1
           FROM   period_data pd
           WHERE  pd.period_name = ipd.period_name )
ORDER BY led.legal_entity_name
       , bud.business_unit_name
       , ihd.creation_date
       , ihd.invoice_num
	   
	   ----Open AP Bills Credits Results Report