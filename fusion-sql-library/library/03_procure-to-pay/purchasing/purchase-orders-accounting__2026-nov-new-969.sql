-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 969.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         pll.FROM_HEADER_ID                                                        AS BpaHeaderId
       , pll.FROM_LINE_ID                                                          AS AS BpaLineId
       , LISTAGG(distinct pih.SEGMENT1, ', ') WITHIN GROUP (ORDER BY pih.SEGMENT1) AS IncompletePONumbers
       , LISTAGG( distinct NVL(pih.DOCUMENT_STATUS,'')
         ||': '
         ||NVL( pih.NOTE_TO_VENDOR,'') , ' | ' ) WITHIN GROUP (ORDER BY pih.SEGMENT1) AS PoAgreementErrors
         ---------
         -- pll.*
FROM     PO_LINE_LOCATIONS_ALL pll
       , PO_HEADERS_ALL        pih
WHERE    pih.PO_HEADER_ID = pll.PO_HEADER_ID
AND      pll.FROM_HEADER_ID IS NOT NULL
AND      pih.DOCUMENT_STATUS  = 'INCOMPLETE'
AND      pih.TYPE_LOOKUP_CODE = 'STANDARD'
         -- AND    pll.FROM_HEADER_ID   = 1011
         -- AND      pih.PRC_BU_ID = :P_ORG_ID
GROUP BY pll.FROM_HEADER_ID
       , pll.FROM_LINE_ID