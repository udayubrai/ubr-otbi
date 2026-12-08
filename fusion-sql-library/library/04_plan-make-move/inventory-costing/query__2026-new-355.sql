-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : HZ_LOCATIONS, INV_ORGANIZATION_DEFINITIONS_V, XLE_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 355.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With TO_Address AS
     (
            SELECT
                   iop_to.location_id
                 , loc_to.address1                                      TO_addr1
                 , loc_to.address2                                      TO_addr2
                 , loc_to.city                                          TO_city
                 , loc_to.country                                       TO_country
                 , nvl(nvl(loc_to.province,loc_to.state),loc_to.county) TO_region
                 , loc_to.postal_code                                   TO_postal_code
                 , reg_TO.registered_name
            FROM
                 , XLE_REGISTRATIONS              reg_TO
                 , HZ_LOCATIONS                   loc_to
                 , inv_organization_definitions_v iop_to
            where  1                       =1
            AND    reg_to.location_id      = loc_to.location_id
            AND    iop_to.LEGAL_ENTITY     = reg_to.SOURCE_ID
            -- AND    iop_to.location_id      = wnd.ultimate_dropoff_location_id
            AND    reg_to.source_table     = 'XLE_ENTITY_PROFILES'
            AND    reg_to.identifying_flag = 'Y')