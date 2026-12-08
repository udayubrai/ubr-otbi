-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_LOCATIONS_ALL, HZ_GEOGRAPHIES, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 14.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        -- FndLookupValues.Meaning Party_Type
        xlep.NAME Party_Name    ,
        xlep.LEGAL_ENTITY_ID    ,
        xlep.PARTY_ID           ,
        NULL                                                         AS PARTY_SITE_NAME ,
        NVL (hrl.ADDRESS_LINE_1, '') || ' ' || NVL (POSTAL_CODE, '') AS ADDRESS         ,
        hrl.COUNTRY                                                  AS COUNTRY_CODE
        -- , FndLookupValues.LOOKUP_CODE Party_Type_Code
        ,
        hzg.geography_name TERRITORY_SHORT_NAME
FROM
        XLE_ENTITY_PROFILES xlep ,
        XLE_REGISTRATIONS reg    ,
        XLE_JURISDICTIONS_VL jur ,
        HR_LOCATIONS_ALL hrl
        -- , XLE_LOOKUPS FndLookupValues
        ,
        HZ_GEOGRAPHIES hzg
WHERE
        xlep.legal_entity_id               = reg.source_id
AND     reg.source_table                   = 'XLE_ENTITY_PROFILES'
AND     reg.jurisdiction_id                = jur.jurisdiction_id
AND     jur.identifying_flag               = 'Y'
AND     reg.location_id                    = hrl.location_id
AND     NVL (xlep.EFFECTIVE_FROM, SYSDATE) <= SYSDATE
AND     NVL (xlep.EFFECTIVE_TO, SYSDATE)   >= SYSDATE
AND     xlep.TRANSACTING_ENTITY_FLAG       = 'Y'
        -- AND FndLookupValues.LOOKUP_TYPE        = 'XLE_LEGAL_TYPE'
        -- AND FndLookupValues.LOOKUP_CODE        = 'LEGAL_ENTITY'
        -- AND hrl.COUNTRY                        = hzg.country_code
        -- AND hzg.geography_type                 = 'COUNTRY'
        -- AND hzg.geography_id                   = xlep.geography_id
        -- AND jur.geography_id                   = hzg.geography_id