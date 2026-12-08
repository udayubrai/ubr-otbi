-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 983.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
          dheb.ATTRIBUTE_CHAR12 DEPARTMENT_NUMBER
          ,dheb.header_id
        FROM
          doo_headers_eff_b dheb
        WHERE
          1                   =1
        AND dheb.context_code = 'SN_NA_ADD_HDR_INFO'
		and dheb.ATTRIBUTE_CHAR12 is not null