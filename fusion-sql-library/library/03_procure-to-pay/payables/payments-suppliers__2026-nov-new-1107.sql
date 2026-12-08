-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TERMS_TL, GL_LEGAL_ENTITIES_BSVS, IBY_EXT_PARTY_PMT_MTHDS, IBY_PMT_INSTR_USES_ALL, PER_PERSON_NAMES_F, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_LEGAL_ENTITY_ID, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1107.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================================
Report Name   : AP TRADE | NEW VENDORS YTD: Results
Purpose       : List Suppliers created over a user-defined date range, by Legal
Entity/Business Unit, with approval status, for Audit purposes.
========================================================================================
Change History:
Ver   Date           Author        Description
--   --------       -------        -------------------------------
1    09/21/26        Uday        Initial Version 1.0
1    09/29/26        Uday        Added All the possible comments and description.
======================================================================================== */
WITH
-- ===== CTE: supplier_base =====
-- Purpose: Core supplier header attributes (Name, Creation Date, Legal/Alternate Name,
--          Subsidiary DFF used later to derive Legal Entity). Filtered to Prospective
--          and Spend Authorized suppliers per report assumptions, and restricted to the
--          user-supplied creation date range / supplier name / supplier number.
--          PARALLEL hint applied since POZ_SUPPLIERS is a large base table.
supplier_base AS
(
       SELECT
              /*+ PARALLEL(s,4) */
              s.vendor_id
            , s.vendor_name
            , s.segment1 AS supplier_number
            , s.creation_date
            , s.vendor_name_alt AS legal_name
            , s.vendor_type_lookup_code
            , s.attribute_category
            ,                                            -- carries "External Reference" marker per spec
              to_char(s.attribute7) AS subsidiary_id_dff -- Subsidiary ID DFF (Company Segment Value)
       FROM   poz_suppliers_v       s
       WHERE  s.creation_date >= NVL(:p_supplier_creation_from_date, s.creation_date) -- Param: Supplier Creation From Date (optional)
       AND    s.creation_date < NVL(:p_supplier_creation_to_date, (SYSDATE+1))        -- Param: Supplier Creation To Date (default = System Date)
       AND    (
                :p_supplier_name IS NULL
                OR UPPER(s.vendor_name) IN UPPER(:p_supplier_name)) -- Param: Supplier Name (default ALL)
       AND    (
                :p_supplier_number IS NULL
                OR s.segment1 IN (:p_supplier_number)) -- Param: Supplier Number (default ALL)
       -- AND    s.vendor_type_lookup_code IN ('PROSPECTIVE'
       -- , 'SPEND_AUTHORIZED') -- Assumption: Prospective + Spend Authorized suppliers only
),
-- ===== CTE: supplier_site_data =====
-- Purpose: Supplier Site level attributes needed for Payment Terms and Business Unit
--          filtering. One supplier can have multiple sites; report is driven from the
--          site level so BU parameter can filter correctly.
supplier_site_data AS
(
       SELECT
              /*+ PARALLEL(ss,4) */
              ss.vendor_id
            , ss.vendor_site_id
              -- , ss.PRC_BU_ID AS business_unit_id
            , -- Business Unit (procurement BU) on the site
              ss.terms_id              AS payment_term_id
       FROM   poz_supplier_sites_all_m ss
       WHERE  1                     =1
       AND    ss.effective_end_date > (sysdate+1) -- current/effective site row only
       -- AND    (
       -- :p_business_unit_id IS NULL
       -- OR ss.PRC_BU_ID IN (:p_business_unit_id)
       -- ) -- Param: Business Unit (default ALL)
),
-- ===== CTE: payment_terms_data =====
-- Purpose: Translate Payment Term ID on the supplier site to the display Term Name.
--          Renamed on report from "Terms" to "Payment Terms" per business requirement.
payment_terms_data AS
(
       SELECT
              att.term_id
            , att.name    AS payment_term_name
       FROM   ap_terms_tl att
       WHERE  att.language = USERENV('LANG') -- current session language row only
),
-- ===== CTE: payment_method_data =====
-- Purpose: Derive the Payment Method assigned to the supplier's payment instrument use,
--          renamed on report from "JPM Payment Method" to "Payment Method" per business
--          requirement. Joined at supplier+site level via IBY payment instrument uses.
payment_method_data AS
(
       SELECT
              /*+ PARALLEL(piu,4) */
              piu.ext_pmt_party_id
            , piu.instrument_type
            , piu.instrument_id
            , ppm.payment_method_code
       FROM   iby_pmt_instr_uses_all  piu
            , iby_ext_party_pmt_mthds ppm
       WHERE  piu.instrument_type      = 'BANKACCOUNT'        -- restrict to bank account payment instrument uses
       AND    ppm.ext_pmt_party_id (+) = piu.ext_pmt_party_id -- outer join: payment method may not be set up yet
       AND    ppm.payment_function (+) = 'PAYABLES_DISB'      -- payables disbursement payment method function
),
-- ===== CTE: legal_entity_derivation =====
-- Purpose: Derive Legal Entity Name (PRIMARY SUBSIDIARY) from the Subsidiary ID DFF
--          captured on the Supplier profile. Business rule: Subsidiary ID DFF value =
--          Company (Balancing) Segment Value, which is then mapped to a Legal Entity
--          via the "Assign Balancing Segment Values to Legal Entities" setup
--          (GL_LEDGER_NORM_SEG_VALS -> XLE_ENTITY_PROFILES).
legal_entity_derivation AS
(
       SELECT
              /*+ MATERIALIZE */
              to_char(nsv.flex_segment_value) AS company_segment_value
            , xep.legal_entity_id
            , xep.name               AS legal_entity_name
       FROM   gl_legal_entities_bsvs nsv
            , xle_entity_profiles    xep
       WHERE  xep.legal_entity_id = nsv.legal_entity_id -- outer join: segment value may not yet be assigned to an LE
       AND    (
                :p_legal_entity_id IS NULL
                OR xep.legal_entity_id IN (:p_legal_entity_id) ) -- Param: Business Unit (default ALL)
       -- AND  nsv.segment_type = 'BALANCING'                               -- only balancing (company) segment assignments
),
-- ===== CTE: supplier_approval_status =====
-- Purpose: Most recent Approval Status per supplier from the Supplier approval workflow
--          history. MAX(history_id/creation_date) used to pick the latest action per
--          supplier, since a supplier can have multiple approval history rows.
supplier_approval_status AS
(
       SELECT
              /*+ PARALLEL(pah,4) */
              pah.vendor_id
            , pah.action_code AS approval_status
            , pah.CREATED_BY  AS approval_created_by
            , -- Who-column username on the row
              pah.performer_id
            , pah.performer_type
            , pah.approval_history_id
            , pah.CREATION_DATE AS approval_creation_date
            , ROW_NUMBER() OVER
                                (
                                  PARTITION BY pah.vendor_id
                                  ORDER BY pah.creation_date DESC
                                  , pah.approval_history_id DESC
                                )
              AS rn
            , ROW_NUMBER() OVER
                                (
                                  PARTITION BY pah.vendor_id
                                  ORDER BY
                                    CASE
                                    WHEN
                                      pah.action_code = 'APPROVE'
                                    THEN
                                      0
                                    ELSE
                                      1
                                    END
                                  , pah.creation_date DESC
                                  , pah.approval_history_id DESC
                                )
                                   AS approve_rn
       FROM   POZ_APPROVAL_HISTORY pah )
-- ===== CTE: approver_name_data =====
-- Purpose: Resolve the internal approver's display name from PER_PERSON_NAMES_F,
--          using the PERSON_ID captured on the latest APPROVE-action row.
--          Only PERSON performer type is resolvable here; SUPP_USER/ANONYMOUS
--          approvers (supplier-side actions) have no internal person record.
,
approver_name_data AS
(
       SELECT
              /*+ PARALLEL(ppnf,4) */
              ppnf.person_id
            , ppnf.display_name
       FROM   per_person_names_f ppnf
       WHERE  ppnf.name_type = 'GLOBAL'
       AND    TRUNC(SYSDATE) BETWEEN ppnf.effective_start_date AND ppnf.effective_end_date -- current name row only
),
-- ===== CTE: approval_status_latest =====
-- Purpose: Collapse supplier_approval_status to a single (latest) row per supplier,
--          and derive "Maximum of Formula (Text)" as Created By / Approved By name.
approval_status_latest AS
(
       SELECT
              sas.vendor_id
            , sas.approval_status
            , sas.approval_created_by
            , apv.performer_id         AS approver_person_id
            , apv.performer_type       AS approver_performer_type
            , apv.APPROVAL_CREATED_BY  AS approve_row_created_by
       FROM   SUPPLIER_APPROVAL_STATUS sas
            , supplier_approval_status apv
       WHERE  sas.rn         = 1 -- latest row overall -> Approval Status
       AND    apv.vendor_id  = sas.vendor_id
       AND    apv.approve_rn = 1 -- latest APPROVE-action row -> Approver
)
-- ===== MAIN SELECT =====
-- Purpose: Joining all CTEs to produce final report output, sorted by Supplier Creation
--          Date per report Grouping/Total requirement.
SELECT
         sb.vendor_name          AS "Name"
       , sb.creation_date        AS "Date Created"
       , sb.legal_name           AS "Legal Name"
       , ptd.payment_term_name   AS "Payment Terms"
       , pmd.payment_method_code AS "Payment Method"
       , led.legal_entity_name   AS "PRIMARY SUBSIDIARY"
       , NULL                    AS "Service Description"
       , -- OPEN ISSUE #1: source field not yet confirmed by business (see Assumptions)
         NVL(and_.display_name, asl.approve_row_created_by) AS "Maximum of Formula (Text)"
       , asl.approval_status                                AS "Approval Status"
         ---
FROM     supplier_base           sb
       , supplier_site_data      ssd
       , payment_terms_data      ptd
       , payment_method_data     pmd
       , legal_entity_derivation led
       , approval_status_latest  asl
       , approver_name_data      and_
         -----
WHERE    1                      =1
AND      sb.vendor_id           = ssd.vendor_id (            +)-- supplier -> supplier site (outer: site may not exist yet for new vendor)
AND      ssd.payment_term_id    = ptd.term_id (              +)-- site payment term -> term name (outer: term may be blank)
AND      sb.vendor_id           = pmd.ext_pmt_party_id (     +)-- supplier -> payment method via IBY (outer: bank/method not yet set up)
AND      sb.subsidiary_id_dff   = led.company_segment_value (+)-- Subsidiary ID DFF -> Company Segment Value -> Legal Entity (outer: DFF may be blank)
AND      sb.vendor_id           = asl.vendor_id (            +)-- supplier -> latest approval status (outer: approval history may not exist yet)
AND      asl.approver_person_id = and_.person_id (           +)-- approver PERSON_ID -> display name (outer: performer may not be an internal person)
         -- AND led.legal_entity_name is not null
ORDER BY sb.vendor_name
       , sb.creation_date