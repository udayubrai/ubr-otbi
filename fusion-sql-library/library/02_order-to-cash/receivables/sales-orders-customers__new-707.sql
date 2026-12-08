-- ============================================================
-- REPORT  : Sales Orders Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_STANDARD_TEXT_B, AR_STANDARD_TEXT_TL, DOO_HEADERS_ALL, DOO_ORDER_ADDRESSES, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, HR_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, XLE_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 707.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
---SO Prepared BY
with salesrep as
  (
    select
      doh.order_number
    , doh.source_order_system
    , doh.header_id
      --,dsc.percent
    , sper.party_name sales_person
    , sper.primary_phone_country_code
    , sper.primary_phone_area_code
    , sper.primary_phone_number
    , sper.EMAIL_ADDRESS
    from
      hz_parties      sper
    , doo_headers_all doh
      -- ,doo_sales_credits dsc
    where
      1=1 --dsc.header_id = doh.header_id
      --and   doh.submitted_flag = 'Y'
      and doh.salesperson_id = sper.party_id
  )
, warranty_term1 as
  (
    select
      SL.STANDARD_TEXT_ID
    , SB.NAME
    , SL.TEXT as Terms
    from
      AR_STANDARD_TEXT_TL SL
    , AR_STANDARD_TEXT_B  SB
    WHERE
      1                      =1
      and SB.NAME            ='DE FOOTER'
      and SL.LANGUAGE        ='US'
      and SL.STANDARD_TEXT_ID=SB.STANDARD_TEXT_ID
  )
select
  dha.source_order_system Source_order_System
, dha.source_order_number Source_order_number
, dha.status_code
, dha.ORDER_TYPE_CODE    order_type
, wt1.Terms              DE_FOOTER
, dha.customer_po_number Purchase_Order
, dha.open_flag          Order_Open_Flag
, dha.order_number       Order_Number
  --,dha.ordered_date Order_date
, to_char(dha.ordered_date,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN') as "ordered_date"
, dha.header_id
  --,HZ_CUST_ACCOUNTS_1.ACCOUNT_NUMBER as "customer_number",
 , sh_party.party_number as "customer_number"
  --HZ_CUST_ACCOUNTS_1.ACCOUNT_NAME as "customer_name",
 , sh_party.party_name as "customer_name"
, dha.CUSTOMER_PO_NUMBER
, dha.ORG_ID
, sr.sales_person                 SalesPerson
, sr.EMAIL_ADDRESS                SalesPerson_email
, sr.primary_phone_number         Sales_Person_Pno
, dha.TRANSACTIONAL_CURRENCY_CODE as "CURRENCY_CODE"
, (
    select
      hru.NAME
    from
      hr_organization_units hru
    where
      hru.organization_id=dha.org_id
  )
  AS "BUSINESS UNIT"
, (
    select
      fnd.meaning
    from
      hr_organization_units hru
    , FND_LOOKUP_VALUES     fnd
    where
      1                         =1
      and hru.organization_id   =dha.org_id
      -- and fnd.LOOKUP_TYPE       ='COHU_OC_MD'
      and upper(fnd.LOOKUP_CODE)=upper(hru.NAME)
      and fnd.LANGUAGE          ='US'
  )
  AS "Managing Director"
, (
    select
      fnd.meaning
    from
      hr_organization_units hru
    , FND_LOOKUP_VALUES     fnd
    where
      1                         =1
      and hru.organization_id   =dha.org_id
      -- and fnd.LOOKUP_TYPE       ='COHU_OC_ADDRESS'
      and upper(fnd.LOOKUP_CODE)=upper(hru.NAME)
      and fnd.LANGUAGE          ='US'
  )
  AS "LE_TEL"
, (
    select
      fnd.Description
    from
      hr_organization_units hru
    , FND_LOOKUP_VALUES     fnd
    where
      1                         =1
      and hru.organization_id   =dha.org_id
      -- and fnd.LOOKUP_TYPE       ='COHU_OC_ADDRESS'
      and upper(fnd.LOOKUP_CODE)=upper(hru.NAME)
      and fnd.LANGUAGE          ='US'
  )
  AS "LE_FAX"
, (
    select
      decode(fnd.LOOKUP_CODE
             ,'Cohu CH Ismeca','TVA/VAT:'||
                 fnd.tag
             ,'Cohu DE Rasco','VAT:'||
                 fnd.tag
             , fnd.tag)
    from
      hr_organization_units hru
    , FND_LOOKUP_VALUES     fnd
    where
      1                         =1
      and hru.organization_id   =dha.org_id
      -- and fnd.LOOKUP_TYPE       ='COHU_OC_ADDRESS'
      and upper(fnd.LOOKUP_CODE)=upper(hru.NAME)
      and fnd.LANGUAGE          ='US'
  )
  AS "LE_GST_NO"
, (
    select
      fnd.Description
    from
      hr_organization_units hru
    , FND_LOOKUP_VALUES     fnd
    where
      1                         =1
      and hru.organization_id   =dha.org_id
      -- and fnd.LOOKUP_TYPE       ='COHU_BU_ADDRESS'
      and upper(fnd.LOOKUP_CODE)=upper(hru.NAME)
      and fnd.LANGUAGE          ='US'
  )
  AS "LE_Header_Address"
-- , DECODE(:WARRNTY_TERMS
         -- ,'Spares Terms','1'
         -- ,'2') as "term_flag"
-- , DECODE(:amt_format
         -- ,'EUROPE','EUR'
         -- ,'USD') as "TRANSACTIONAL_CURRENCY_CODE"
, (
    select
      HZ_LOCATIONS_1.address1     ||
      ' '                         ||
        HZ_LOCATIONS_1.address2   ||
      ' '                         ||
        HZ_LOCATIONS_1.POSTAL_CODE||
      ' '                         ||
        HZ_LOCATIONS_1.CITY       ||
      ','                         ||
        HZ_LOCATIONS_1.STATE      ||
      ' '                         ||
        (
        select distinct
          Initcap(meaning)
        From
          fnd_lookup_values_vl
        where
          1=1
          --upper(lookup_code) like '%CN%'
          -- and lookup_type = 'JEES_EURO_COUNTRY_CODES'
          and lookup_code =hz_locations_1.country
      )
    from
      "FUSION"."HZ_LOCATIONS" "HZ_LOCATIONS_1"
    , "FUSION"."HZ_PARTY_SITES" "HZ_PARTY_SITES"
    , "FUSION"."HZ_PARTIES" "HZ_PARTIES_1"
    , "FUSION"."XLE_ENTITY_PROFILES" "XLE_ENTITY_PROFILES"
    where
      dha."LEGAL_ENTITY_ID"                        ="XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
      and "XLE_ENTITY_PROFILES"."PARTY_ID"         ="HZ_PARTIES_1"."PARTY_ID"
      and "HZ_PARTIES_1"."PARTY_ID"                ="HZ_PARTY_SITES"."PARTY_ID"
      and "HZ_LOCATIONS_1"."LOCATION_ID"           ="HZ_PARTY_SITES"."LOCATION_ID"
      and "HZ_PARTY_SITES".IDENTIFYING_ADDRESS_FLAG='Y'
      --and DOO_HEADERS_ALL.order_number = '102059'
      and rownum=1
  )
  as "address_holder"
-- , leaddr.address1
-- , leaddr.address2
-- , leaddr.address3
-- , leaddr.address4
-- , leaddr.postal_code
-- , leaddr.city
-- , leaddr.state
-- , leaddr.province
-- , leaddr.country
-- , leaddr.SH_FROM
-- , leaddr.le_email
, (
    select
      upper(XLE_ENTITY_PROFILES.name)
    from
      "FUSION"."HZ_LOCATIONS" "HZ_LOCATIONS_1"
    , "FUSION"."HZ_PARTY_SITES" "HZ_PARTY_SITES"
    , "FUSION"."HZ_PARTIES" "HZ_PARTIES_1"
    , "FUSION"."XLE_ENTITY_PROFILES" "XLE_ENTITY_PROFILES"
    where
      dha."LEGAL_ENTITY_ID"               ="XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
      and "XLE_ENTITY_PROFILES"."PARTY_ID"="HZ_PARTIES_1"."PARTY_ID"
      and "HZ_PARTIES_1"."PARTY_ID"       ="HZ_PARTY_SITES"."PARTY_ID"
      and "HZ_LOCATIONS_1"."LOCATION_ID"  ="HZ_PARTY_SITES"."LOCATION_ID"
      --and DOO_HEADERS_ALL.order_number = '102059'
      and "HZ_PARTY_SITES".IDENTIFYING_ADDRESS_FLAG='Y'
      and rownum                                   =1
  )
  as "header_holder"
, (
    select
      registration_number
    from
      XLE_REGISTRATIONS
    where
      SOURCE_TABLE  = 'XLE_ENTITY_PROFILES'
      and source_id = dha.legal_entity_id
  )
  BU_VAT_NUMBER
, (
    select
      min(upper( a.tag))
    from
      FND_LOOKUP_VALUES_VL a
    , (
        select distinct
          legal_entity_id
        , name
        from
          hr_legal_entities
        where
          status ='A'
      )
      le
    where
      le.name                = a.lookup_code
      and le.legal_entity_id = dha.legal_entity_id
      -- and a.lookup_type      = 'XXJD_LE_LOGOS'
  )
  logo_bu
from
  "FUSION"."DOO_HEADERS_ALL" dha

  -- "FUSION"."DOO_ORDER_ADDRESSES" "DOO_ORDER_ADDRESSES",
  --  "FUSION"."HZ_CUST_ACCOUNTS" "HZ_CUST_ACCOUNTS_1",
/*    (
    select
      "XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
    , hz_locations_1.address1
    , hz_locations_1.address2
    , hz_locations_1.address3
    , hz_locations_1.address4
    , hz_locations_1.postal_code
    , hz_locations_1.city
    , hz_locations_1.state
    , hz_locations_1.province
    , (
        select distinct
          Initcap(meaning)
        From
          fnd_lookup_values_vl
        where
          1=1
          --upper(lookup_code) like '%CN%'
          -- and lookup_type = 'JEES_EURO_COUNTRY_CODES'
          and lookup_code =hz_locations_1.country
      )
      country
    , (
        select distinct
          (lookup_code)
        From
          fnd_lookup_values_vl
        where
          1=1
          --upper(lookup_code) like '%CN%'
          -- and lookup_type = 'JEES_EURO_COUNTRY_CODES'
          and lookup_code =hz_locations_1.country
      )
      SH_FROM
    , (
        select
          a.description
        from
          FND_LOOKUP_VALUES_VL a
        , (
            select distinct
              legal_entity_id
            , name
            from
              hr_legal_entities
            where
              status ='A'
          )
          le
        where
          le.name                = a.lookup_code
          and le.legal_entity_id ="XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
          -- and a.lookup_type      = 'XXJD_LE_LOGOS'
      )
      le_email
    from
      "FUSION"."HZ_LOCATIONS" "HZ_LOCATIONS_1"
    , "FUSION"."HZ_PARTY_SITES" "HZ_PARTY_SITES"
    , "FUSION"."HZ_PARTIES" "HZ_PARTIES_1"
    , "FUSION"."XLE_ENTITY_PROFILES" "XLE_ENTITY_PROFILES"
    where
      1=1
      -- dha."LEGAL_ENTITY_ID"="XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
      and "XLE_ENTITY_PROFILES"."PARTY_ID"         ="HZ_PARTIES_1"."PARTY_ID"
      and "HZ_PARTIES_1"."PARTY_ID"                ="HZ_PARTY_SITES"."PARTY_ID"
      and "HZ_LOCATIONS_1"."LOCATION_ID"           ="HZ_PARTY_SITES"."LOCATION_ID"
      and "HZ_PARTY_SITES".IDENTIFYING_ADDRESS_FLAG='Y'
      --and DOO_HEADERS_ALL.order_number = '102059'
  )
  leaddr */
,
   -- "FUSION"."HZ_PARTIES" "HZ_PARTIES",
   salesrep      sr
, warranty_term1 wt1
,
   ---ship_to
  hz_locations        sh_loc
, hz_parties          sh_party
, hz_party_sites      shpty_site
, doo_order_addresses ship_doa
where
  1=1
  -- and
  -- (
    -- (
      -- dha.order_number
    -- )
    -- >= (:From_Sales_Order)
  -- )-- or COALESCE (:From_Sales_Order,null) is null)
  -- and
  -- (
    -- (
      -- dha.order_number
    -- )
    -- <= (:To_Sales_Order)
  -- )-- or COALESCE (:To_Sales_Order,null) is null)
  -- and dha."LEGAL_ENTITY_ID"      =leaddr."LEGAL_ENTITY_ID"
  -- and dha.header_id              = sr.header_id(+)
  -- and nvl(dha.canceled_flag,'N') = 'N'
  -- and
  -- (
    -- dha.reference_header_id          = dha.header_id
    -- or dha.reference_header_id is null
  -- )
  --and  dha.submitted_flag = 'Y'
  ------ship_to:
  -- and sh_party.party_id              = shpty_site.party_id
  -- and ship_doa.header_id             = dha."HEADER_ID"
  -- and ship_doa.address_use_type      = 'SHIP_TO'
  -- and ship_doa.fulfill_line_id is null
  -- and ship_doa.party_id              = shpty_site.party_id
  -- and ship_doa.party_site_id         = shpty_site.party_site_id
  -- and shpty_site.location_id         = sh_loc.location_id
  -- and
  -- (
    -- dha.org_id in (:p_org_id)
    -- OR coalesce(:p_org_id, NULL) IS NULL
  -- )