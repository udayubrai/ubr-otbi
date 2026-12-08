-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, HZ_CUST_SITE_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 804.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
       FFVL.DESCRIPTION  AS DISPLAY_VALUE,   -- shown to user
       FFVL.FLEX_VALUE   AS RETURN_VALUE      -- passed as parameter
FROM
       HZ_CUST_SITE_USES_ALL HCSUA,
       FND_FLEX_VALUE_SETS FFVS,
       FND_FLEX_VALUES_VL FFVL
WHERE
       HCSUA.ATTRIBUTE16 IN ('DT', 'NA')
AND    FFVS.FLEX_VALUE_SET_NAME = 'SALES_CHANNEL'
AND    FFVL.FLEX_VALUE_SET_ID = FFVS.FLEX_VALUE_SET_ID
AND    FFVL.FLEX_VALUE = HCSUA.ATTRIBUTE16
ORDER BY
       FFVL.DESCRIPTION ASC
	   
	   
	   SELECT DISTINCT
       TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2) || ' - ' ||
           NVL(FFVL.DESCRIPTION, 'Not Assigned')  AS DISPLAY_VALUE,
       TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2)            AS RETURN_VALUE
FROM
       HZ_CUST_SITE_USES_ALL  HCSUA,
       FND_FLEX_VALUE_SETS    FFVS,
       FND_FLEX_VALUES_VL     FFVL
WHERE
       HCSUA.ATTRIBUTE_NUMBER2 IS NOT NULL
	  AND  HCSUA.ATTRIBUTE16 IN ('DT', 'NA')
AND    FFVS.FLEX_VALUE_SET_NAME      = 'CORPORATE_CUSTOMER'
AND    FFVL.FLEX_VALUE_SET_ID        = FFVS.FLEX_VALUE_SET_ID
AND    FFVL.FLEX_VALUE               = TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2)
ORDER BY
       DISPLAY_VALUE ASC