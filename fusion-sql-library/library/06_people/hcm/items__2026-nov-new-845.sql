-- ============================================================
-- REPORT  : Items (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : EGP_SYSTEM_ITEMS_B, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 845.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ORG_NAMES AS
     (
            SELECT
                   IOP.ORGANIZATION_ID
                 , HOUF.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE
                 , HOUF.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE
                 , HOUF.LANGUAGE             AS LANGUAGE
                 , HOUF.NAME                 AS NAME
                 , IOP.ORGANIZATION_CODE
                 , IOP.ORGANIZATION_CODE
                   ||' - '
                   ||HOUF.NAME                CODE_NAME
            FROM   INV_ORG_PARAMETERS         IOP
                 , HR_ORGANIZATION_UNITS_F_TL HOUF
            WHERE  IOP.ORGANIZATION_ID = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')     = HOUF.LANGUAGE(       +)
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+)
            AND    (
                     IOP.organization_code
                     ||' - '
                     ||HOUF.name IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL ) )
SELECT
         item_number
FROM     egp_system_items_b esiv
       , ORG_NAMES          iop
WHERE    iop.CODE_NAME        = (:p_org_name)
AND      esiv.organization_id = iop.organization_id
group by item_number
order by 1