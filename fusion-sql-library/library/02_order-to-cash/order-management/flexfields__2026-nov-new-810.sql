-- ============================================================
-- REPORT  : Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, EGO_ITEM_EFF_B, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 810.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                EIE.ATTRIBUTE_CHAR2   AS DISPLAY_VALUE
FROM            EGO_ITEM_EFF_B        EIE
              , DOO_FULFILL_LINES_ALL DFLA
WHERE           EIE.CONTEXT_CODE = 'Planning Attributes'
AND             EIE.ATTRIBUTE_CHAR2 IS NOT NULL
AND             EIE.INVENTORY_ITEM_ID= DFLA.INVENTORY_ITEM_ID
AND             DFLA.STATUS_CODE     = 'CLOSED'
ORDER BY        EIE.ATTRIBUTE_CHAR2 ASC
--------
SELECT DISTINCT
                FFVL.FLEX_VALUE
                ||' - '
                ||FFVL.DESCRIPTION    AS DISPLAY_VALUE
              , FFVL.FLEX_VALUE       AS RETURN_VALUE
FROM            FND_FLEX_VALUE_SETS   FFVS
              , FND_FLEX_VALUES_VL    FFVL
              , EGO_ITEM_EFF_B        EIE
              , DOO_FULFILL_LINES_ALL DFLA
WHERE           FFVL.FLEX_VALUE_SET_ID = FFVS.FLEX_VALUE_SET_ID
AND             FFVL.FLEX_VALUE        = EIE.ATTRIBUTE_CHAR4
AND             EIE.CONTEXT_CODE       = 'Sales Attributes'
AND             EIE.INVENTORY_ITEM_ID  = DFLA.INVENTORY_ITEM_ID
AND             DFLA.STATUS_CODE       = 'CLOSED'
AND             EIE.ATTRIBUTE_CHAR4 IS NOT NULL
ORDER BY FFVL.FLEX_VALUE