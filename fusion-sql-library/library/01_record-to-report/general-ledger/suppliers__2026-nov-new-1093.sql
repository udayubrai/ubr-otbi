-- ============================================================
-- REPORT  : Suppliers (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_LEGAL_ENTITIES_BSVS, POZ_SUPPLIERS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_FROM_DATE, :P_LE_ID, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1093.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Audit AP Trade New Vendors Report/Audit AP Trade New Vendors DM
DataSetName: VENDORS_DS
Purpose: This Report lists Count of Suppliers created by Legal Entities over a date range of suppliers
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    21/09/26        Anil                Initial Version 1.0
-- **************************************************************************
*/
SELECT
         xep.name legal_entity_name
       ,
         --glb.flex_segment_value                     company_segment_value,
         COUNT(ps.vendor_id)    supplier_count
FROM     poz_suppliers          ps
       , gl_legal_entities_bsvs glb
       , xle_entity_profiles    xep
WHERE    glb.flex_segment_value = ps.attribute7
AND      xep.legal_entity_id    = glb.legal_entity_id
AND      ps.attribute7 IS NOT NULL
AND      (
           glb.end_date IS NULL
           OR glb.end_date >= SYSDATE)
AND      ps.creation_date >= :P_FROM_DATE
AND      ps.creation_date <= :P_TO_DATE
AND      (
           xep.legal_entity_id IN (:P_LE_ID)
           OR COALESCE(:P_LE_ID,NULL) IS NULL)
GROUP BY xep.name
--,glb.flex_segment_value

UNION

SELECT
         'NA' legal_entity_name
       ,
         --glb.flex_segment_value   company_segment_value,
         COUNT(ps.vendor_id) upplier_count
FROM     poz_suppliers       ps
WHERE    1                = 1
AND      ps.creation_date >= :P_FROM_DATE
AND      ps.creation_date <= :P_TO_DATE
AND      NOT EXISTS
         (
                SELECT
                       1
                FROM   gl_legal_entities_bsvs glb
                     , xle_entity_profiles    xep
                WHERE  glb.flex_segment_value = NVL(ps.attribute7,-1)
                AND    xep.legal_entity_id    = glb.legal_entity_id
                AND    (
                         glb.end_date IS NULL
                         OR glb.end_date >= SYSDATE))
GROUP BY 'NA'