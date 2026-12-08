-- ============================================================
-- REPORT  : Query (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_ADDRESSES, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 255.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT  HPS.*
    FROM DOO_ORDER_ADDRESSES ORDERADDRESSSHIPTO
      , HZ_RELATIONSHIPS HR_CONTACT_BILL
      , HZ_PARTIES HP_CONTACT_BILL
	  , HZ_PARTY_SITES HPS
	  
    WHERE 1 =1
    AND ORDERADDRESSSHIPTO.ADDRESS_USE_TYPE = 'SHIP_TO'
    AND HR_CONTACT_BILL.OBJECT_ID = HP_CONTACT_BILL.PARTY_ID
    AND HR_CONTACT_BILL.RELATIONSHIP_CODE = 'CONTACT'
    AND ORDERADDRESSSHIPTO.CONTACT_ID = HR_CONTACT_BILL.RELATIONSHIP_ID
	and ORDERADDRESSSHIPTO.HEADER_ID=300000048825664
	AND ORDERADDRESSSHIPTO.party_site_id= HPS.party_site_id
	-- and ORDERADDRESSSHIPTO.HEADER_ID=300000048376561