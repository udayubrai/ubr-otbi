-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 887.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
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
         SUM (DEMAND_QUANTITY) DEMAND_QUANTITY
       , DEMAND_SOURCE_HEADER_NUMBER
       , inventory_item_id
       , organization_id
       , DEMAND_SOURCE_TYPE_NAME
FROM     inv_reservations_demand_v
WHERE    1                     = 1
AND      DEMAND_SOURCE_TYPE_ID = 2
and      organization_id       =
         (
                SELECT
                       organization_id
                FROM   ORG_NAMES )
and      DEMAND_SOURCE_HEADER_NUMBER='60020062'
GROUP BY DEMAND_SOURCE_HEADER_NUMBER
       , inventory_item_id
       , organization_id
       , DEMAND_SOURCE_TYPE_NAME