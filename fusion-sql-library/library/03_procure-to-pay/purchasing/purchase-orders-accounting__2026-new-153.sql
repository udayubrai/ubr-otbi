-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HR_ORGANIZATION_V, PO_HEADERS_ALL, PO_HEADERS_DRAFT_ALL, XLE_ENTITY_PROFILES
-- PARAMS  : :PARAM_CO_NUM, :PARAM_DOC_NUM, :PARAM_HEADER_ID, :PARAM_IS_DOC_STATUS_DRAFT_FLAG, :PARAM_SOLD_TO_LE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 153.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
 COALESCE (TO_NUMBER(:param_header_id), (SELECT PO_HEADER_ID FROM PO_HEADERS_DRAFT_ALL Header, XLE_ENTITY_PROFILES SoldToLe WHERE Header.SOLDTO_LE_ID = SoldToLe.LEGAL_ENTITY_ID and Header.SEGMENT1 = :param_doc_num and SoldToLe.NAME = :param_sold_to_le)) as DocNum,
NVL (:param_co_num,0) as CoNum,
:param_is_doc_status_draft_flag as DraftFlag,
decode (:param_is_doc_status_draft_flag,'Y','DRAFT',null) watermark,
(
        SELECT
            procurementbu.name
        FROM
            po_headers_all header,
            hr_organization_v    procurementbu
        WHERE
            ( header.prc_bu_id = procurementbu.organization_id (+)
              AND trunc(sysdate) BETWEEN procurementbu.effective_start_date (+) AND procurementbu.effective_end_date (+)
              AND procurementbu.classification_code (+) = 'FUN_BUSINESS_UNIT'
			  AND header.po_header_id = :param_header_id
			  )
    ) procurementbuname,
CASE
        WHEN (
            SELECT
                procurementbu.name
            FROM
                po_headers_all    header, hr_organization_v procurementbu
            WHERE
                ( header.prc_bu_id = procurementbu.organization_id (+)
                  AND trunc(sysdate) BETWEEN procurementbu.effective_start_date (+) AND procurementbu.effective_end_date (+)
                  AND procurementbu.classification_code (+) = 'FUN_BUSINESS_UNIT'
                  AND header.po_header_id = :param_header_id )
        ) IN ( 'AU Government Solutions', 'GB Government Solutions' ) THEN
            'Y'
        ELSE
            'N'
    END                                                         buflag
FROM DUAL
where 'Y' = :param_is_doc_status_draft_flag