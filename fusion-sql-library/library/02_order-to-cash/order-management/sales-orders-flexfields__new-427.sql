-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL_V, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, FND_VS_VALUES_VL, HR_LOCATIONS_ALL, HZ_PARTIES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, MSC_XREF_MAPPING, RA_TERMS_VL
-- PARAMS  : :AMT_FORMAT, :LINE_NO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 427.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date        Programmer   Change Req#  Description
--* ----------  ------------ ----------   -------------------------------------------------------*
--* 29 jun 2021 Basavaraj    SR454350     shipping point changes
--* 10 Nov 2021 SSHAIK       SR577379     Added Decode logic for unit price column(Line 465)
--*----------------------------------------------------------------------------------------------*
-----line-level----------------
WITH SHIPPING_POINT AS
  (
    SELECT DISTINCT
      dhel.FULFILL_LINE_ID
    , LOC.LOCATION_CODE
    , LOC.LOCATION_NAME
    , FNDV.VALUE
    , (loc.ADDRESS_LINE_1  ||
      ' '                  ||
        loc.ADDRESS_LINE_2 ||
      ' '                  ||
        loc.POSTAL_CODE    ||
      ' '                  ||
        loc.TOWN_OR_CITY   ||
      ' '                  ||
        loc.REGION_2       ||
      ' '                  ||
        UPPER(ftvl.nls_territory) ) FULL_ADDRESS
    , loc.TOWN_OR_CITY              CITY
    , loc.COUNTRY
    FROM
      HR_LOCATIONS_ALL        LOC
    , fnd_territories_vl      ftvl
    , fnd_vs_values_vl        FNDV
    , DOO_FULFILL_LINES_EFF_B dhel
    WHERE
      1                              = 1
      AND LOC.country                = ftvl.territory_code
      AND LOC.ACTIVE_STATUS          ='A'
      AND LOC.INTERNAL_LOCATION_CODE =FNDV.DESCRIPTION
      AND FNDV.ATTRIBUTE_CATEGORY    ='COHU_Shipping_Point'
      AND dhel.ATTRIBUTE_CHAR15      =FNDV.VALUE
      AND dhel.CONTEXT_CODE          ='Other Additional Information'
  )
select
  rownum seqno
, Item.inventory_item_id
, Item.ORGANIZATION_ID
, (decode(doo_lines_all.UNIT_LIST_PRICE
          ,'0','0'
          , round(Decode(doo_lines_all.UNIT_LIST_PRICE
                         ,'0','0', 100-((doo_lines_all.UNIT_SELLING_PRICE/doo_lines_all.UNIT_LIST_PRICE)*100)),2)) ||
  '% of '                                                                                                          ||
  --round(doo_lines_all.UNIT_LIST_PRICE,2)PRICE,
  DECODE(doo_lines_all.UNIT_LIST_PRICE
         ,'0','0'
         , DECODE(:amt_format
                  ,'US', trim(TO_CHAR(doo_lines_all.UNIT_LIST_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS=''.,'''))
                  , trim(TO_CHAR(doo_lines_all.UNIT_LIST_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')))))as PRICE
, (
    select
      etpi.TP_ITEM_NUMBER
    from
      egp_item_relationships_b  eir
    , EGP_TRADING_PARTNER_ITEMS etpi
    , doo_headers_all           dha1
    where
      1                                     =1
      and eir.tp_item_id                    = etpi.tp_item_id
      and etpi.TP_TYPE                      ='CUSTOMER'
      and eir.inventory_item_id             =Item.inventory_item_id
      and to_number(etpi.TRADING_PARTNER_ID)=to_number(dha1.SOLD_TO_PARTY_ID)
      and dha1.header_id                    =dha.header_id
      and rownum                            =1
  )
  Cust_Item
, (
    select
      etpi.TP_ITEM_DESC
    from
      egp_item_relationships_b  eir
    , EGP_TRADING_PARTNER_ITEMS etpi
    , doo_headers_all           dha1
    where
      1                                     =1
      and eir.tp_item_id                    = etpi.tp_item_id
      and etpi.TP_TYPE                      ='CUSTOMER'
      and eir.inventory_item_id             =Item.inventory_item_id
      and to_number(etpi.TRADING_PARTNER_ID)=to_number(dha1.SOLD_TO_PARTY_ID)
      and dha1.header_id                    =dha.header_id
      and rownum                            =1
  )
                                                            C_Item_Desc
, to_char(sysdate,'DD-Mon-YY','NLS_DATE_LANGUAGE=AMERICAN') rundate
, dha.header_id
,
   --doo_lineS_all.DISPLAY_LINE_NUMBER AS "DISPLAY_LINE_NUMBER",
   DECODE ((:Line_No)
           ,'Cust PO Line NO', dfla.CUSTOMER_PO_LINE_NUMBER
           ,' ', doo_lineS_all.DISPLAY_LINE_NUMBER
           , doo_lineS_all.DISPLAY_LINE_NUMBER)AS "DISPLAY_LINE_NUMBER"
, dfla.line_id
, dfla.FULFILL_LINE_ID
, (
    Select
      to_char(dhe.ATTRIBUTE_DATE1,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN')
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='dates'
      and rownum          =1
  )
  as "Quotation Date"
, (
    Select
      to_char(dhe.ATTRIBUTE_DATE2,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN')
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='dates'
      and rownum          =1
  )
  as "Customer PO Sent Date"
, (
    Select
      to_char(dhe.ATTRIBUTE_DATE3,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN')
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='dates'
      and rownum          =1
  )
  as "Customer PO Receipt Date"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Reference'
      and rownum          =1
  )
  AS "Quotation Number"
, (
    Select
      dhe.ATTRIBUTE_CHAR5
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Reference'
  )
  AS "Quotation Version"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Reference'
      and rownum          =1
  )
  AS "Agreement Number"
, (
    Select
      dhe.ATTRIBUTE_CHAR3
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Reference'
      and rownum          =1
  )
  AS "Referenced Order"
, (
    Select
      dhe.ATTRIBUTE_CHAR4
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Reference'
      and rownum          =1
  )
  AS "Project Number"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Sales'
      and rownum          =1
  )
  AS "Sales Manager"
, (
    Select
      dhe.ATTRIBUTE_CHAR3
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Sales'
      and rownum          =1
  )
  AS "SManager_Email"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Sales'
      and rownum          =1
  )
  AS "Key_Account_Manager"
, (
    Select
      dhe.ATTRIBUTE_CHAR5
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Sales'
      and rownum          =1
  )
  AS "Primary Sales Person"
, (
    Select
      dhe.ATTRIBUTE_CHAR6
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Sales'
      and rownum          =1
  )
  AS "SalesPersonEmail"
, (
    Select
      dhe.ATTRIBUTE_CHAR5
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Other Additional Information'
      and rownum          =1
  )
  AS "Remarks"
,
  ------------Code for Billing Plan Order type PB-----------
  (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 1'
      and rownum          =1
  )
  AS "Milestone1"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 2'
      and rownum          =1
  )
  AS "Milestone2"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 3'
      and rownum          =1
  )
  AS "Milestone3"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 4'
      and rownum          =1
  )
  AS "Milestone4"
, (
    Select
      dhe.ATTRIBUTE_CHAR1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 5'
      and rownum          =1
  )
  AS "Milestone5"
, (
    Select
      dhe.ATTRIBUTE_NUMBER1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 1'
      and rownum          =1
  )
  AS "Percentage1"
, (
    Select
      dhe.ATTRIBUTE_NUMBER1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 2'
      and rownum          =1
  )
  AS "Percentage2"
, (
    Select
      dhe.ATTRIBUTE_NUMBER1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 3'
      and rownum          =1
  )
  AS "Percentage3"
, (
    Select
      dhe.ATTRIBUTE_NUMBER1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 4'
      and rownum          =1
  )
  AS "Percentage4"
, (
    Select
      dhe.ATTRIBUTE_NUMBER1
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 5'
      and rownum          =1
  )
  AS "Percentage5"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 1'
      and rownum          =1
  )
  AS "BillPaytrm1"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 2'
      and rownum          =1
  )
  AS "BillPaytrm2"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 3'
      and rownum          =1
  )
  AS "BillPaytrm3"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 4'
      and rownum          =1
  )
  AS "BillPaytrm4"
, (
    Select
      dhe.ATTRIBUTE_CHAR2
    from
      DOO_HEADERS_EFF_B dhe
    where
      dhe.header_id       =dha.header_id
      and dhe.CONTEXT_CODE='Billing Stage 5'
      and rownum          =1
  )
  AS "BillPaytrm5"
,
  ----------------------------------------------------------------------------
  (
    Select
      dhel.ATTRIBUTE_CHAR1
    from
      DOO_FULFILL_LINES_EFF_B dhel
    where
      dhel.FULFILL_LINE_ID =dfla.FULFILL_LINE_ID
      and dhel.CONTEXT_CODE='Other Additional Information'
      and rownum           =1
  )
  AS "INCOTerm Location"
, (
    Select
      dhel.ATTRIBUTE_CHAR2
    from
      DOO_FULFILL_LINES_EFF_B dhel
    where
      dhel.FULFILL_LINE_ID =dfla.FULFILL_LINE_ID
      and dhel.CONTEXT_CODE='Other Additional Information'
      and rownum           =1
  )
  AS "Item_comments"
, (
    Select
      dhel.ATTRIBUTE_CHAR8
    from
      DOO_FULFILL_LINES_EFF_B dhel
    where
      dhel.FULFILL_LINE_ID =dfla.FULFILL_LINE_ID
      and dhel.CONTEXT_CODE='Other Additional Information'
      and rownum           =1
  )
  AS "Printed_flag"
, (
    Select
      dhel.ATTRIBUTE_CHAR10
    from
      DOO_FULFILL_LINES_EFF_B dhel
    where
      dhel.FULFILL_LINE_ID =dfla.FULFILL_LINE_ID
      and dhel.CONTEXT_CODE='Other Additional Information'
      and rownum           =1
  )
  AS "Line_Remarks"
, dfla.SOURCE_LINE_NUMBER
, item.ITEM_NUMBER as "Stock Code"
, item.DESCRIPTION
, LOWER(iuom.unit_of_measure) Unit
, dfla.ORDERED_QTY            QTY
, DECODE(doo_lines_all.UNIT_SELLING_PRICE
         ,'0', DECODE(dfla.UNIT_SELLING_PRICE
                      ,'0','0'
                      , DECODE(:amt_format
                               ,'US', TO_CHAR(dfla.UNIT_SELLING_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS=''.,''')
                               , TO_CHAR(dfla.UNIT_SELLING_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')))
         , DECODE(:amt_format
                  ,'US', TO_CHAR(doo_lines_all.UNIT_SELLING_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS=''.,''')
                  , TO_CHAR(doo_lines_all.UNIT_SELLING_PRICE,'999G999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')))as "Unit Price"
  ---- Added new decode logic for unit price by sshaik for SR577379
, doo_lines_all.EXTENDED_AMOUNT
, (DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('TERM_ID', 'PAYMENT_TERMS', dfla.PAYMENT_TERM_ID)) as PAYMENT_TERM_ID
, (
    select
      b.description
    from
      RA_TERMS_VL b
    where
      b.term_id=(DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('TERM_ID', 'PAYMENT_TERMS', dfla.PAYMENT_TERM_ID))
  )
  as Payment_term_name
, (
    select
      b.meaning
    from
      FND_LOOKUP_VALUES b
    where
      b.LOOKUP_CODE    =(DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('LOOKUP_CODE', 'FOB', dfla.FOB_POINT_CODE ))
      and b.LOOKUP_TYPE='FOB'
      and b.language   ='US'
      and rownum       =1
  )
  as INCO_TERM
, dfla.FOB_POINT_CODE
, to_char(dfla.SCHEDULE_SHIP_DATE,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN') as "scheduled_ship_date"
,
  --to_char(dfla.LATEST_ACCEPTABLE_SHIP_DATE,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN')
  (
    Select
      to_char(dhel.ATTRIBUTE_DATE1 ,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN')
    from
      DOO_FULFILL_LINES_EFF_B dhel
    where
      dhel.FULFILL_LINE_ID =dfla.FULFILL_LINE_ID
      and dhel.CONTEXT_CODE='Other Additional Information'
      and rownum           =1
  )
                                                                               AS "LATEST_ACCEPTABLE_SHIP_DATE"
, to_char(dfla.SCHEDULE_ARRIVAL_DATE,'dd-Mon-yy','NLS_DATE_LANGUAGE=AMERICAN') as "arival_date"
, doo_lines_all.UNIT_LIST_PRICE
, dfla.status_code
, dfla.supply_Status_code
, item.ITEM_TYPE
, (
    select
      PartyPEO.party_name
    from
      fusion.msc_xref_mapping mxm_CAR
    , fusion.HZ_PARTIES       PartyPEO
    WHERE
      1                            =1
      and TO_CHAR(dfla.CARRIER_ID) = mxm_CAR.target_value
      AND mxm_CAR.entity_name      = 'CARRIERS'
      AND PartyPEO.party_id        = mxm_CAR.source_value
      and rownum                   =1
  )
  forwarder
, case
    when SHIPPING_POINT.COUNTRY IS NOT NULL
      THEN ','||
        SHIPPING_POINT.COUNTRY
      ELSE DECODE(leaddr.SH_FROM
                  ,'',''
                  ,(',' ||
                      leaddr.SH_FROM))
  END SH_FROM
, leaddr.state
, nvl(SHIPPING_POINT.city,leaddr.city)city
, DECODE((dfla.UNIT_SELLING_PRICE*dfla.ORDERED_QTY)
         ,'0','0'
         , DECODE(:amt_format
                  ,'US', TO_CHAR((dfla.UNIT_SELLING_PRICE*dfla.ORDERED_QTY),'999G999G999G999D00','NLS_NUMERIC_CHARACTERS=''.,''')
                  , TO_CHAR((dfla.UNIT_SELLING_PRICE     *dfla.ORDERED_QTY),'999G999G999G999D00','NLS_NUMERIC_CHARACTERS='',.''')))as "Amount"
, leaddr.LOCATION_ID
from
  egp_system_items_vl     item
, doo_fulfill_lines_all   dfla
, doo_lines_all_v         doo_lines_all
, doo_headers_all         dha
, inv_units_of_measure_vl iuom
, (
    select
      "XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
    , mp1.organization_id
    , hz_locations_1.address1
    , hz_locations_1.address2
    , hz_locations_1.address3
    , hz_locations_1.address4
    , hz_locations_1.postal_code
    , hz_locations_1.state
    , hz_locations_1.city
    , hz_locations_1.province
    , "HZ_LOCATIONS_1"."LOCATION_ID"
    , (
        select distinct
          Initcap(meaning)
        From
          fnd_lookup_values_vl
        where
          1=1
          --upper(lookup_code) like '%CN%'
          and lookup_type = 'HZ_DOMAIN_SUFFIX_LIST'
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
          and lookup_type = 'HZ_DOMAIN_SUFFIX_LIST'
          and lookup_code =hz_locations_1.country
      )
      SH_FROM
    from
      "FUSION"."HZ_LOCATIONS" "HZ_LOCATIONS_1"
    , "FUSION"."HZ_PARTY_SITES" "HZ_PARTY_SITES"
    , "FUSION"."HZ_PARTIES" "HZ_PARTIES_1"
    , inv_org_parameters mp1
    , "FUSION"."XLE_ENTITY_PROFILES" "XLE_ENTITY_PROFILES"
    where
      1                                              =1
      and mp1."LEGAL_ENTITY_ID"                      ="XLE_ENTITY_PROFILES"."LEGAL_ENTITY_ID"
      and "XLE_ENTITY_PROFILES"."PARTY_ID"           ="HZ_PARTIES_1"."PARTY_ID"
      and "HZ_PARTIES_1"."PARTY_ID"                  ="HZ_PARTY_SITES"."PARTY_ID"
      and "HZ_LOCATIONS_1"."LOCATION_ID"             ="HZ_PARTY_SITES"."LOCATION_ID"
      and "HZ_PARTY_SITES"."IDENTIFYING_ADDRESS_FLAG"='Y'
      --and DOO_HEADERS_ALL.order_number = '102059'
  )
                 leaddr
, SHIPPING_POINT SHIPPING_POINT
where
  1=1
  --and dha."LEGAL_ENTITY_ID"=leaddr."LEGAL_ENTITY_ID"
  --and dha.order_number='264'
  and dfla."FULFILL_ORG_ID"                      = leaddr.organization_id(+)
  and dfla.FULFILL_LINE_ID                       = SHIPPING_POINT.FULFILL_LINE_ID(+)
  and dha.header_id                              = dfla.header_id
  and dfla.STATUS_CODE                          <>'CANCELLED'
  and dfla.line_id                               = doo_lines_all.line_id
  and doo_lines_all.header_id                    = dha.header_id
  and iuom.uom_code(+)                           = dfla.ordered_uom
  and dfla.inventory_item_id                     = item.inventory_item_id
  and dfla.INVENTORY_ORGANIZATION_ID             = item.organization_id
  and nvl(dfla.canceled_flag,'N')                = 'N'
  and dfla.reference_fline_id              is null
  and doo_lines_all.transform_from_line_id is null
  --and doo_lines_all.reference_line_id is null
  and dfla.inventory_item_id         = item.inventory_item_id
  and dfla.INVENTORY_ORGANIZATION_ID = item.organization_id
order by
  TO_NUMBER(doo_lines_all.DISPLAY_LINE_NUMBER) asc
, dfla.CUSTOMER_PO_LINE_NUMBER