-- ============================================================
-- REPORT  : Customers (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : DOO_ORDER_ADDRESSES, FND_TERRITORIES_VL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, ZX_PARTY_TAX_PROFILE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 496.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                     HP_SHIP.PARTY_NAME AS SHIP_CUSTOMER_NAME
                   , HL_SHIP.ADDRESS1 AS SHIP_ADDRESS1
                   , HL_SHIP.ADDRESS2 AS SHIP_ADDRESS2
                   , HL_SHIP.COUNTRY AS SHIP_COUNTRY
                   , HL_SHIP.COUNTY AS SHIP_COUNTY
                   , NVL2(TRIM(HL_SHIP.CITY),
                     CONCAT(TRIM(HL_SHIP.CITY),', '),TRIM(HL_SHIP.CITY))
                     ||NVL2(TRIM(HL_SHIP.STATE),TRIM(HL_SHIP.STATE)
                     ||', '
                     ||TRIM(HL_SHIP.POSTAL_CODE),TRIM(HL_SHIP.STATE)
                     ||TRIM(HL_SHIP.POSTAL_CODE)) SHIP_CITY_STATE_ZIP
                   , DOA_SHIP.HEADER_ID
                   , FTB.TERRITORY_SHORT_NAME SHIP_COUNTRY_NAME
                   , HP_SHIP.jgzz_fiscal_code REP_REGISTRATION_NUMBER
				   , HPS_SHIP.party_site_name
              FROM   DOO_ORDER_ADDRESSES DOA_SHIP
                   , HZ_PARTIES HP_SHIP
                   , HZ_LOCATIONS HL_SHIP
                   , HZ_PARTY_SITES HPS_SHIP
                   , FND_TERRITORIES_VL FTB
                   , zx_party_tax_profile zptp
              WHERE  1=1
              AND    HPS_SHIP.PARTY_ID = HP_SHIP.PARTY_ID
              AND    HL_SHIP.LOCATION_ID (+) = HPS_SHIP.LOCATION_ID
              AND    DOA_SHIP.PARTY_ID = HP_SHIP.PARTY_ID(+)
              AND    DOA_SHIP.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
              AND    DOA_SHIP.ADDRESS_USE_TYPE (+) = 'SHIP_TO'
              AND    HL_SHIP.COUNTRY =FTB.TERRITORY_CODE
              AND    HPS_SHIP.party_site_id = zptp.party_id (+)
			  AND HP_SHIP.PARTY_NAME <> HPS_SHIP.party_site_name