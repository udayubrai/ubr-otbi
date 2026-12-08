-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, FND_TERRITORIES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 694.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_NUMBER5 Total_Rate_Per
      , e.category_code
      , e.LAST_UPDATE_DATE
      , e.ATTRIBUTE_CHAR1 Source
      , e.ATTRIBUTE_CHAR2 Destination
      , FTV.territory_short_name Source_country_EFF
    FROM
      EGO_ITEM_EFF_B e
      , fnd_territories_vl FTV
    WHERE
      1=1
    AND UPPER(e.context_code) IN ( 'TARIFF' )
    AND implementation_date IS NOT NULL
    AND acd_type = 'PROD'
    AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
    AND territory_code=E.ATTRIBUTE_CHAR1