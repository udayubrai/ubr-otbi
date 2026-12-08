-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORGANIZATION_DEFINITIONS_V, MSC_XREF_MAPPING, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ACCOUNT_NUMBER, :P_ACT_SHIP_FROM_DATE, :P_ACT_SHIP_TO_DATE, :P_OPEN_FLAG, :P_SCH_SHIP_FROM_DATE, :P_SCH_SHIP_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 191.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
order_number,
source_order_number,
order_creation_date,
order_created_by,
customer_po_number,
order_type_code,
transactional_currency_code,
submitted_flag,
customer_name,
customer_account_number,
"Header OPEN Flag",
"Header STATUS",
ship_to_site_number,
ship_to_site_name,
ship_to_address1,
ship_to_address2,
ship_to_address3,
ship_to_city,
ship_to_state,
ship_to_province,
ship_to_postal_code,
ship_to_country,
bill_to_site_number,
bill_to_site_name,
bill_to_address1,
bill_to_address2,
bill_to_address3,
bill_to_city,
bill_to_state,
bill_to_province,
bill_to_postal_code,
bill_to_country,
display_line_number,
ordered_qty,
ordered_uom,
FREIGHT_TERM,
payment_term,
 CASE
     WHEN SITE_CODE IS NOT NULL THEN
		SITE_CODE
 ELSE	
		SHIP_FROM_ORG
 END Ship_from_org, 
ITEM_NUMBER, 
item_description,
line_creation_date,
line_created_by,
category_code,
unit_list_price,
unit_selling_price,
DISCOUNT,
EXTENDED_AMOUNT,
actual_ship_date,
confirm_date,
request_ship_date,
schedule_ship_date,
shipment_number,
invoice_number,
shipped_qty,
FULFILL_LINE_NUMBER,
"Fulfill Line OPEN Flag",
"Fulfill Line STATUS",
shipment,
brand,
Transplace_status,
Transplace_err_msg,
transplace_ref_ID,
carrier_pickup_date,
mode_of_transport,
carrier_scac,
container_id,
bill_of_lading,
ocean_shipment_status,
ocean_shipment_ETA,
"SUPPLIER NAME",
"SUPPLIER SITE CODE"	,
SITE_CODE,
ETD,
ETA,
ATD,
ATA,
"DROP SHIP SITE"
FROM(
-- Open Order Lines
SELECT 
   dha.order_number,
    dha.source_order_number,
   to_Char(dha.creation_date,'MM/DD/YYYY')            order_creation_date,
    dha.created_by               order_created_by,
    dha.customer_po_number,
    dha.order_type_code,
    dha.transactional_currency_code,
    dha.submitted_flag,
    (
        SELECT
            hp.party_name
        FROM
            hz_parties hp
        WHERE
            hp.party_id = dha.sold_to_party_id
    )                            customer_name,  
    bt_hca.account_number        customer_account_number,
    dha.open_flag                "Header OPEN Flag",
    dha.status_code              "Header STATUS",
--Ship
    st_hps.party_site_number     ship_to_site_number,
    st_hps.party_site_name       ship_to_site_name,
    st_hl.address1               ship_to_address1,
    st_hl.address2               ship_to_address2,
    st_hl.address3               ship_to_address3,
    st_hl.city                   ship_to_city,
    nvl(st_hl.state,st_hl.province)                  ship_to_state,
    st_hl.province               ship_to_province,
    st_hl.postal_code            ship_to_postal_code,
    st_hl.country                ship_to_country,
--Bill
    bt_hps.party_site_number     bill_to_site_number,
    bt_hps.party_site_name       bill_to_site_name,
    bt_hl.address1               bill_to_address1,
    bt_hl.address2               bill_to_address2,
    bt_hl.address3               bill_to_address3,
    bt_hl.city                   bill_to_city,
    nvl(bt_hl.state,bt_hl.province)                  bill_to_state,
    bt_hl.province               bill_to_province,
    bt_hl.postal_code            bill_to_postal_code,
    bt_hl.country                bill_to_country,
    -- Line  
    dla.display_line_number,
   -- dla.open_flag                "Line OPEN Flag",
   -- dla.status_code              "Line STATUS",
    dla.ordered_qty,
    dla.ordered_uom, 
-- Added below two column as on 22-Feb-2023
             --**  Wdd.requested_quantity                             shipment_line_qty  ,
             --**  wdd.REQUESTED_QUANTITY_UOM                         shipment_line_qty_uom                ,
-- End of addition
    -- These should come from Order line
--   bt_hca.attribute2 freight_term, 
 (SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= dfla.FREIGHT_TERMS_CODE
   AND Entity_Name    = 'WSH_FREIGHT_CHARGE_TERMS'
) FREIGHT_TERM,
  (select name from ra_terms 
 where term_id =  
(SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= to_char(dfla.PAYMENT_TERM_ID)
   AND Entity_Name    = 'PAYMENT_TERMS')
)  
payment_term,
--- Add 
  (select distinct c.organization_code||' '||c.organization_name
from inv_organization_definitions_v c
where 1=1 
and dfla.FULFILL_ORG_ID= c.organization_id
) Ship_from_org, 
   (select distinct b.item_number 
     from EGP_SYSTEM_ITEMS_B  b
     Where b.inventory_item_id = dla.inventory_item_id
     and b.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)
) ITEM_NUMBER, 
    (select distinct description
               from  EGP_SYSTEM_ITEMS_TL c
                              Where language='US'
                              and c.inventory_item_id = dla.inventory_item_id
     and c.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)) item_description,
   to_char(CAST(FROM_TZ(CAST(dla.creation_date  AS TIMESTAMP), 'UTC') 
				at time zone 'America/New_York' AS Date),'MM/DD/YYYY')            line_creation_date,
    dla.created_by               line_created_by,
    dla.category_code,
    dla.unit_list_price,
    dla.unit_selling_price,
	(dla.unit_list_price - dla.unit_selling_price ) DISCOUNT,
    dla.extended_amount,
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.actual_ship_date   AS TIMESTAMP), 'UTC') 
								at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) actual_ship_date,
    
     ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.confirm_date   AS TIMESTAMP), 'UTC') 
							at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) confirm_date,
   
    to_char(CAST(FROM_TZ(CAST(dfla.request_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY') request_ship_date , 
    to_char(CAST(FROM_TZ(CAST(dfla.schedule_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  schedule_ship_date , 
-- to_char(dfla.schedule_ship_date,'MM/DD/YYYY')schedule_ship_date,

               /*(select distinct delivery_name 
                              from doo_fulfill_line_details  dfld 
                              where dfld.fulfill_line_id = dfla.fulfill_line_id
AND TASK_TYPE = 'Shipment' ) Shipment_Number, */
( select distinct wnd.delivery_name
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1 -- need to check and remove this later Uma 2/28/2023
    ) shipment_number,            -- modified column as on 22-Feb-2023
               (Select distinct rcta.trx_number 
                              from ra_customer_trx_all rcta,
                                             ra_customer_trx_lines_all ra
                              --            ,ra_cust_trx_types_all rctt
                              where ra.interface_line_attribute5 = to_char(dfla.fulfill_line_id)
                              and rcta.customer_trx_id = ra.customer_trx_id
                              --and rcta.CUST_TRX_TYPE_SEQ_ID= rctt.CUST_TRX_TYPE_SEQ_ID
                              and rcta.CUST_TRX_TYPE_SEQ_ID = dfla.billing_trx_type_id
                              and rcta.CT_REFERENCE = dha.order_number
							  and rownum=1)    invoice_number , 
    dfla.shipped_qty shipped_qty,
    dfla.FULFILL_LINE_NUMBER,
    dfla.open_flag               "Fulfill Line OPEN Flag",
    dfla.status_code             "Fulfill Line STATUS",
     ( select distinct wnd.delivery_id
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) shipment,
--**   wdd.delivery_detail_id ,
--**   heff_hgf.attribute_char1     document_set,
--**   heff_hgf.attribute_char2     total_order_weight_kg,
--**   heff_hgf.attribute_char3     total_order_weight_lb,
    heff_hgf.attribute_char4     brand,
--**   leff_gff.attribute_char1     line_weight_in_kg,
--**   leff_gff.attribute_char2     line_weight_in_lb,
    ( select distinct wnd.attribute1 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) Transplace_status,
  -- '150'||'.'||wnd.attribute10||'.51411.'|| wnd.attribute14||'.'||wnd.attribute16||'.'||'000'||'.'||wnd.attribute15||'.'||'000'  gl_code,				
    ( select distinct wnd.attribute2 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) Transplace_err_msg,
    ( select distinct wnd.attribute3 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) transplace_ref_ID,
   
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.attribute_date1   AS TIMESTAMP), 'UTC') 
									at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    )carrier_pickup_date,
    
    ( select distinct wnd.attribute5 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) mode_of_transport,
    
    ( select distinct wnd.attribute4 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) carrier_scac,
    
    ( select distinct wnd.attribute11 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) container_id,
    
   ( select distinct wnd.attribute12 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) bill_of_lading,
    
    ( select distinct wnd.attribute6 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) ocean_shipment_status,    
    ( select distinct wnd.attribute7 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) ocean_shipment_ETA      ,
		(
			select distinct psv.VENDOR_NAME 
			  from 
			POZ_SUPPLIERS_V psv
		   ,Fusion.Msc_Xref_Mapping Mxm1
			where 
				MXM1.entity_name        = 'SUPPLIERS'
			AND MXM1.TARGET_VALUE       = dfla.SUPPLIER_ID
			AND PSV.vendor_id           = MXM1.source_value
		) "SUPPLIER NAME" , 
	(
		select distinct pssam.VENDOR_SITE_CODE
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "SUPPLIER SITE CODE"	,
-------------------------------Below columns added as part of VLS Phase2 -----------------
	( select distinct wnd.ATTRIBUTE_DATE2
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETD,
	( select distinct wnd.ATTRIBUTE_DATE3
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETA,
	 	( select distinct wnd.ATTRIBUTE_DATE4
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATD,
	  ( select distinct wnd.ATTRIBUTE_DATE5
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATA 
, 
	(
		select distinct pssam.attribute1
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) SITE_CODE,
	(
		select 'DS100'
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "DROP SHIP SITE"	
-------------------------------END OF ADDITION---------------------	
FROM 
    doo_headers_all         dha,
       --ship_to
    doo_order_addresses     dooas,
    hz_party_sites          st_hps,
    hz_locations            st_hl,
        --Bill_to
    doo_order_addresses     dooab,
    hz_cust_site_uses_all   bt_hcsua,
    hz_cust_acct_sites_all  bt_hcasa,
    hz_cust_accounts        bt_hca,
    hz_party_sites          bt_hps,
    hz_locations            bt_hl,
        --Lines
    doo_lines_all           dla,
        --Fulfill Lines
    doo_fulfill_lines_all   dfla,
   -- doo_fulfill_line_details fd,
        -- flexfields
    doo_headers_eff_b       heff_hgf,
    doo_fulfill_lines_eff_b leff_gff
    -- shipment tables
  --  wsh_delivery_details wdd,
  --  wsh_delivery_assignments wda,
  --   wsh_new_Deliveries wnd
   
WHERE
        dha.header_id = dla.header_id   
--Ship To
    AND dha.header_id = dooas.header_id
    AND dooas.address_use_type = 'SHIP_TO'
    AND dooas.party_site_id = st_hps.party_site_id
    AND st_hps.location_id = st_hl.location_id
--Bill To
    AND dha.header_id = dooab.header_id
    AND dooab.address_use_type = 'BILL_TO'
    AND dooab.cust_acct_site_use_id = bt_hcsua.site_use_id
    AND bt_hcsua.cust_acct_site_id = bt_hcasa.cust_acct_site_id
    AND bt_hcasa.cust_account_id = bt_hca.cust_account_id
    AND bt_hcasa.party_site_id = bt_hps.party_site_id
    AND bt_hps.location_id = bt_hl.location_id
--Lines
    AND dla.header_id = dfla.header_id
    AND dla.line_id = dfla.line_id
--header flexfields
    AND dha.header_id = heff_hgf.header_id (+)
    AND heff_hgf.context_code (+) = 'Header Generic Flexfields'
--Line Flex fields
    AND dfla.fulfill_line_id = leff_gff.fulfill_line_id (+)
    AND leff_gff.context_code (+) = 'Generic Flexfields'                              
    AND dha.status_code != 'DOO_REFERENCE'
    and dha.status_code!='DOO_DRAFT'
--Shipments
   --  and dfla.fulfill_line_id=wdd.source_shipment_id (+)
  --   and wdd.delivery_detail_id=wda.delivery_detail_id (+)
  --   and wda.delivery_id=wnd.delivery_id (+)
   --  and wnd.confirm_date is null 
     --Parameters
and 'Y' = :P_OPEN_FLAG
and dfla.open_flag=:P_OPEN_FLAG --Open flag
--and trunc(dha.creation_date) between nvl(to_date(:P_FROM_DATE,'YYYY-MM-DD'),dha.creation_date)  and  nvl(to_date(:P_TO_DATE,'YYYY-MM-DD'),dha.creation_date)               
and bt_hca.account_number = nvl(:P_ACCOUNT_NUMBER,bt_hca.account_number)
and dfla.actual_ship_date is null --- not shipped yet 
--AND  dha.order_number = '1041'
UNION
-------------------------------------------------------------------------------------------------------------------
-- Open Order Lines-SHIP confirmed, awaiting billing
-------------------------------------------------------------------------------------------------------------------
SELECT 
   dha.order_number,
    dha.source_order_number,
   to_Char(dha.creation_date,'MM/DD/YYYY')            order_creation_date,
    dha.created_by               order_created_by,
    dha.customer_po_number,
    dha.order_type_code,
    dha.transactional_currency_code,
    dha.submitted_flag,
    (
        SELECT
            hp.party_name
        FROM
            hz_parties hp
        WHERE
            hp.party_id = dha.sold_to_party_id
    )                            customer_name,  
    bt_hca.account_number        customer_account_number,
    dha.open_flag                "Header OPEN Flag",
    dha.status_code              "Header STATUS",
--Ship
    st_hps.party_site_number     ship_to_site_number,
    st_hps.party_site_name       ship_to_site_name,
    st_hl.address1               ship_to_address1,
    st_hl.address2               ship_to_address2,
    st_hl.address3               ship_to_address3,
    st_hl.city                   ship_to_city,
    nvl(st_hl.state,st_hl.province)                  ship_to_state,
    st_hl.province               ship_to_province,
    st_hl.postal_code            ship_to_postal_code,
    st_hl.country                ship_to_country,
--Bill
    bt_hps.party_site_number     bill_to_site_number,
    bt_hps.party_site_name       bill_to_site_name,
    bt_hl.address1               bill_to_address1,
    bt_hl.address2               bill_to_address2,
    bt_hl.address3               bill_to_address3,
    bt_hl.city                   bill_to_city,
    nvl(bt_hl.state,bt_hl.province)                  bill_to_state,
    bt_hl.province               bill_to_province,
    bt_hl.postal_code            bill_to_postal_code,
    bt_hl.country                bill_to_country,
    -- Line  
    dla.display_line_number,
   -- dla.open_flag                "Line OPEN Flag",
   -- dla.status_code              "Line STATUS",
    dla.ordered_qty,
    dla.ordered_uom, 
-- Added below two column as on 22-Feb-2023
             --**  Wdd.requested_quantity                             shipment_line_qty  ,
             --**  wdd.REQUESTED_QUANTITY_UOM                         shipment_line_qty_uom                ,
-- End of addition
    -- These should come from Order line
--   bt_hca.attribute2 freight_term, 
 (SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= dfla.FREIGHT_TERMS_CODE
   AND Entity_Name    = 'WSH_FREIGHT_CHARGE_TERMS'
) FREIGHT_TERM,
  (select name from ra_terms 
 where term_id =  
(SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= to_char(dfla.PAYMENT_TERM_ID)
   AND Entity_Name    = 'PAYMENT_TERMS')
)  
payment_term,
  (select distinct c.organization_code||' '||c.organization_name
from inv_organization_definitions_v c
where 1=1 
and dfla.FULFILL_ORG_ID= c.organization_id
) Ship_from_org, 
   (select distinct b.item_number 
     from EGP_SYSTEM_ITEMS_B  b
     Where b.inventory_item_id = dla.inventory_item_id
     and b.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)
) ITEM_NUMBER, 
    (select distinct description
               from  EGP_SYSTEM_ITEMS_TL c
                              Where language='US'
                              and c.inventory_item_id = dla.inventory_item_id
     and c.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)) item_description,
   to_char(CAST(FROM_TZ(CAST(dla.creation_date  AS TIMESTAMP), 'UTC') 
				at time zone 'America/New_York' AS Date),'MM/DD/YYYY')            line_creation_date,
    dla.created_by               line_created_by,
    dla.category_code,
    dla.unit_list_price,
    dla.unit_selling_price,
	(dla.unit_list_price - dla.unit_selling_price ) DISCOUNT,
    dla.extended_amount,
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.actual_ship_date   AS TIMESTAMP), 'UTC') 
								at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) actual_ship_date,
    
     ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.confirm_date   AS TIMESTAMP), 'UTC') 
							at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) confirm_date,
   
    to_char(CAST(FROM_TZ(CAST(dfla.request_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY') request_ship_date , 
    to_char(CAST(FROM_TZ(CAST(dfla.schedule_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  schedule_ship_date , 
               /*(select distinct delivery_name 
                              from doo_fulfill_line_details  dfld
                              where dfld.fulfill_line_id = dfla.fulfill_line_id
AND TASK_TYPE = 'Shipment' ) Shipment_Number, */
( select distinct wnd.delivery_name
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) shipment_number,            -- modified column as on 22-Feb-2023
               (Select doofld.billing_transaction_number 
    from 
     doo_fulfill_line_details doofld
      where 1=1
      and doofld.fulfill_line_id=dfla.fulfill_line_id
       and doofld.task_type='Invoice')    invoice_number , 
    dfla.shipped_qty shipped_qty,
    dfla.FULFILL_LINE_NUMBER,
    dfla.open_flag               "Fulfill Line OPEN Flag",
    dfla.status_code             "Fulfill Line STATUS",
     ( select distinct wnd.delivery_id
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) shipment,
--**   wdd.delivery_detail_id ,
--**   heff_hgf.attribute_char1     document_set,
--**   heff_hgf.attribute_char2     total_order_weight_kg,
--**   heff_hgf.attribute_char3     total_order_weight_lb,
    heff_hgf.attribute_char4     brand,
--**   leff_gff.attribute_char1     line_weight_in_kg,
--**   leff_gff.attribute_char2     line_weight_in_lb,
    ( select distinct wnd.attribute1 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) Transplace_status,
  -- '150'||'.'||wnd.attribute10||'.51411.'|| wnd.attribute14||'.'||wnd.attribute16||'.'||'000'||'.'||wnd.attribute15||'.'||'000'  gl_code,				
    ( select distinct wnd.attribute2 
     from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) Transplace_err_msg,
    ( select distinct wnd.attribute3 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) transplace_ref_ID,
   
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.attribute_date1   AS TIMESTAMP), 'UTC') 
									at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    )carrier_pickup_date,
    
    ( select distinct wnd.attribute5 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) mode_of_transport,
    
    ( select distinct wnd.attribute4 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) carrier_scac,
    
    ( select distinct wnd.attribute11 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) container_id,
    
   ( select distinct wnd.attribute12 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) bill_of_lading,
    
    ( select distinct wnd.attribute6 
        from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) ocean_shipment_status,
    
    ( select distinct wnd.attribute7 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) ocean_shipment_ETA      ,
		(
			select distinct psv.VENDOR_NAME 
			  from 
			POZ_SUPPLIERS_V psv
		   ,Fusion.Msc_Xref_Mapping Mxm1
			where 
				MXM1.entity_name        = 'SUPPLIERS'
			AND MXM1.TARGET_VALUE       = dfla.SUPPLIER_ID
			AND PSV.vendor_id           = MXM1.source_value
		) "SUPPLIER NAME" , 
	(
		select distinct pssam.VENDOR_SITE_CODE
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "SUPPLIER SITE CODE"	 ,
	-------------------------------Below columns added as part of VLS Phase2 -----------------
	( select distinct wnd.ATTRIBUTE_DATE2
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETD,
	( select distinct wnd.ATTRIBUTE_DATE3
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETA,
	 	( select distinct wnd.ATTRIBUTE_DATE4
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATD,
	  ( select distinct wnd.ATTRIBUTE_DATE5
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATA 
, 
	(
		select distinct pssam.attribute1
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) SITE_CODE,
	(
		select 'DS100'
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "DROP SHIP SITE"	
-------------------------------END OF ADDITION---------------------
FROM 
    doo_headers_all         dha,
       --ship_to
    doo_order_addresses     dooas,
    hz_party_sites          st_hps,
    hz_locations            st_hl,
        --Bill_to
    doo_order_addresses     dooab,
    hz_cust_site_uses_all   bt_hcsua,
    hz_cust_acct_sites_all  bt_hcasa,
    hz_cust_accounts        bt_hca,
    hz_party_sites          bt_hps,
    hz_locations            bt_hl,
        --Lines
    doo_lines_all           dla,
        --Fulfill Lines
    doo_fulfill_lines_all   dfla,
   -- doo_fulfill_line_details fd,
        -- flexfields
    doo_headers_eff_b       heff_hgf,
    doo_fulfill_lines_eff_b leff_gff
    -- shipment tables
  --  wsh_delivery_details wdd,
  --  wsh_delivery_assignments wda,
  --   wsh_new_Deliveries wnd
   
WHERE
        dha.header_id = dla.header_id   
--Ship To
    AND dha.header_id = dooas.header_id
    AND dooas.address_use_type = 'SHIP_TO'
    AND dooas.party_site_id = st_hps.party_site_id
    AND st_hps.location_id = st_hl.location_id
--Bill To
    AND dha.header_id = dooab.header_id
    AND dooab.address_use_type = 'BILL_TO'
    AND dooab.cust_acct_site_use_id = bt_hcsua.site_use_id
    AND bt_hcsua.cust_acct_site_id = bt_hcasa.cust_acct_site_id
    AND bt_hcasa.cust_account_id = bt_hca.cust_account_id
    AND bt_hcasa.party_site_id = bt_hps.party_site_id
    AND bt_hps.location_id = bt_hl.location_id
--Lines
    AND dla.header_id = dfla.header_id
    AND dla.line_id = dfla.line_id
--header flexfields
    AND dha.header_id = heff_hgf.header_id (+)
    AND heff_hgf.context_code (+) = 'Header Generic Flexfields'
--Line Flex fields
    AND dfla.fulfill_line_id = leff_gff.fulfill_line_id (+)
    AND leff_gff.context_code (+) = 'Generic Flexfields'                              
    AND dha.status_code != 'DOO_REFERENCE'
    and dha.status_code!='DOO_DRAFT'
--Shipments
   --  and dfla.fulfill_line_id=wdd.source_shipment_id (+)
  --   and wdd.delivery_detail_id=wda.delivery_detail_id (+)
  --   and wda.delivery_id=wnd.delivery_id (+)
   --  and wnd.confirm_date is null 
     --Parameters
and 'Y' = :P_OPEN_FLAG
and dfla.open_flag=:P_OPEN_FLAG --Open flag
--and trunc(dha.creation_date) between nvl(to_date(:P_FROM_DATE,'YYYY-MM-DD'),dha.creation_date)  and  nvl(to_date(:P_TO_DATE,'YYYY-MM-DD'),dha.creation_date)               
and bt_hca.account_number = nvl(:P_ACCOUNT_NUMBER,bt_hca.account_number)
and dfla.actual_ship_date is not null -- shipped lines

-----------------------------------------
UNION
---------------------------------------------------------------------------------------------------------------
-------------------------------------------------- Closed SO Lines---------------------------------------------
SELECT 
   dha.order_number,
    dha.source_order_number,
   to_Char(dha.creation_date,'MM/DD/YYYY')            order_creation_date,
    dha.created_by               order_created_by,
    dha.customer_po_number,
    dha.order_type_code,
    dha.transactional_currency_code,
    dha.submitted_flag,
    (
        SELECT
            hp.party_name
        FROM
            hz_parties hp
        WHERE
            hp.party_id = dha.sold_to_party_id
    )                            customer_name,  
    bt_hca.account_number        customer_account_number,
    dha.open_flag                "Header OPEN Flag",
    dha.status_code              "Header STATUS",
--Ship
    st_hps.party_site_number     ship_to_site_number,
    st_hps.party_site_name       ship_to_site_name,
    st_hl.address1               ship_to_address1,
    st_hl.address2               ship_to_address2,
    st_hl.address3               ship_to_address3,
    st_hl.city                   ship_to_city,
    NVL(st_hl.state,st_hl.province)                  ship_to_state,
    st_hl.province               ship_to_province,
    st_hl.postal_code            ship_to_postal_code,
    st_hl.country                ship_to_country,
--Bill
    bt_hps.party_site_number     bill_to_site_number,
    bt_hps.party_site_name       bill_to_site_name,
    bt_hl.address1               bill_to_address1,
    bt_hl.address2               bill_to_address2,
    bt_hl.address3               bill_to_address3,
    bt_hl.city                   bill_to_city,
    nvl(bt_hl.state,bt_hl.province)                  bill_to_state,
    bt_hl.province               bill_to_province,
    bt_hl.postal_code            bill_to_postal_code,
    bt_hl.country                bill_to_country,
    -- Line  
    dla.display_line_number,
   -- dla.open_flag                "Line OPEN Flag",
   -- dla.status_code              "Line STATUS",
    dla.ordered_qty,
    dla.ordered_uom, 
-- Added below two column as on 22-Feb-2023
             --**  Wdd.requested_quantity                             shipment_line_qty  ,
             --**  wdd.REQUESTED_QUANTITY_UOM                         shipment_line_qty_uom                ,
-- End of addition
    -- These should come from Order line
--   bt_hca.attribute2 freight_term, 
 (SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= dfla.FREIGHT_TERMS_CODE
   AND Entity_Name    = 'WSH_FREIGHT_CHARGE_TERMS'
) FREIGHT_TERM,
  (select name from ra_terms 
 where term_id =  
(SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= to_char(dfla.PAYMENT_TERM_ID)
   AND Entity_Name    = 'PAYMENT_TERMS')
)  
payment_term,
  (select distinct c.organization_code||' '||c.organization_name
from inv_organization_definitions_v c
where 1=1 
and dfla.FULFILL_ORG_ID= c.organization_id
) Ship_from_org, 
   (select distinct b.item_number 
     from EGP_SYSTEM_ITEMS_B  b
     Where b.inventory_item_id = dla.inventory_item_id
     and b.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)
) ITEM_NUMBER, 
    (select distinct description
               from  EGP_SYSTEM_ITEMS_TL c
                              Where language='US'
                              and c.inventory_item_id = dla.inventory_item_id
     and c.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)) item_description,
   to_char(CAST(FROM_TZ(CAST(dla.creation_date  AS TIMESTAMP), 'UTC') 
				at time zone 'America/New_York' AS Date),'MM/DD/YYYY')            line_creation_date,
    dla.created_by               line_created_by,
    dla.category_code,
    dla.unit_list_price,
    dla.unit_selling_price,
    (dla.unit_list_price - dla.unit_selling_price ) DISCOUNT,
	dla.extended_amount,
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.actual_ship_date   AS TIMESTAMP), 'UTC') 
								at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
       from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) actual_ship_date,
    
     ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.confirm_date   AS TIMESTAMP), 'UTC') 
							at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
      where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) confirm_date,
   
    to_char(CAST(FROM_TZ(CAST(dfla.request_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY') request_ship_date , 
    to_char(CAST(FROM_TZ(CAST(dfla.schedule_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  schedule_ship_date , 
               /*(select distinct delivery_name 
                              from doo_fulfill_line_details  dfld
                              where dfld.fulfill_line_id = dfla.fulfill_line_id
AND TASK_TYPE = 'Shipment' ) Shipment_Number, */
( select distinct wnd.delivery_name
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) shipment_number,            -- modified column as on 22-Feb-2023
               (Select doofld.billing_transaction_number 
    from 
     doo_fulfill_line_details doofld
      where 1=1
      and doofld.fulfill_line_id=dfla.fulfill_line_id
       and doofld.task_type='Invoice')    invoice_number , 
    dfla.shipped_qty shipped_qty,
    dfla.FULFILL_LINE_NUMBER,
    dfla.open_flag               "Fulfill Line OPEN Flag",
    dfla.status_code             "Fulfill Line STATUS",
     ( select distinct wnd.delivery_id
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) shipment,
--**   wdd.delivery_detail_id ,
--**   heff_hgf.attribute_char1     document_set,
--**   heff_hgf.attribute_char2     total_order_weight_kg,
--**   heff_hgf.attribute_char3     total_order_weight_lb,
    heff_hgf.attribute_char4     brand,
--**   leff_gff.attribute_char1     line_weight_in_kg,
--**   leff_gff.attribute_char2     line_weight_in_lb,
    ( select distinct wnd.attribute1 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) Transplace_status,
  -- '150'||'.'||wnd.attribute10||'.51411.'|| wnd.attribute14||'.'||wnd.attribute16||'.'||'000'||'.'||wnd.attribute15||'.'||'000'  gl_code,				
    ( select distinct wnd.attribute2 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) Transplace_err_msg,
    ( select distinct wnd.attribute3 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) transplace_ref_ID,
   
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.attribute_date1   AS TIMESTAMP), 'UTC') 
						at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    )carrier_pickup_date,
    
    ( select distinct wnd.attribute5 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
    where wnd.delivery_name=doofld.delivery_name
     and  doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) mode_of_transport,
    
    ( select distinct wnd.attribute4 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) carrier_scac,
    
    ( select distinct wnd.attribute11 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) container_id,
    
   ( select distinct wnd.attribute12 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
    where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) bill_of_lading,
    
    ( select distinct wnd.attribute6 
      from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
    where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) ocean_shipment_status,
    
    ( select distinct wnd.attribute7 
    from wsh_new_deliveries wnd,
     doo_fulfill_line_details doofld
     where wnd.delivery_name=doofld.delivery_name
      and doofld.fulfill_line_id=dfla.fulfill_line_id
      and doofld.task_type='Shipment'
    ) ocean_shipment_ETA      ,
	(
			select distinct psv.VENDOR_NAME 
			  from 
			POZ_SUPPLIERS_V psv
		   ,Fusion.Msc_Xref_Mapping Mxm1
			where 
				MXM1.entity_name        = 'SUPPLIERS'
			AND MXM1.TARGET_VALUE       = dfla.SUPPLIER_ID
			AND PSV.vendor_id           = MXM1.source_value
		) "SUPPLIER NAME" , 
	(
		select distinct pssam.VENDOR_SITE_CODE
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "SUPPLIER SITE CODE"	,
	-------------------------------Below columns added as part of VLS Phase2 -----------------
	( select distinct wnd.ATTRIBUTE_DATE2
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETD,
	( select distinct wnd.ATTRIBUTE_DATE3
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETA,
	 	( select distinct wnd.ATTRIBUTE_DATE4
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATD,
	  ( select distinct wnd.ATTRIBUTE_DATE5
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATA  ,
	  (
		select distinct pssam.attribute1
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) SITE_CODE ,
	(
		select 'DS100'
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "DROP SHIP SITE"	
-------------------------------END OF ADDITION---------------------	

FROM 
    doo_headers_all         dha,
       --ship_to
    doo_order_addresses     dooas,
    hz_party_sites          st_hps,
    hz_locations            st_hl,
        --Bill_to
    doo_order_addresses     dooab,
    hz_cust_site_uses_all   bt_hcsua,
    hz_cust_acct_sites_all  bt_hcasa,
    hz_cust_accounts        bt_hca,
    hz_party_sites          bt_hps,
    hz_locations            bt_hl,
        --Lines
    doo_lines_all           dla,
        --Fulfill Lines
    doo_fulfill_lines_all   dfla,
   -- doo_fulfill_line_details fd,
        -- flexfields
    doo_headers_eff_b       heff_hgf,
    doo_fulfill_lines_eff_b leff_gff
    -- shipment tables
  --  wsh_delivery_details wdd,
  --  wsh_delivery_assignments wda,
  --   wsh_new_Deliveries wnd
   
WHERE
        dha.header_id = dla.header_id   
--Ship To
    AND dha.header_id = dooas.header_id
    AND dooas.address_use_type = 'SHIP_TO'
    AND dooas.party_site_id = st_hps.party_site_id
    AND st_hps.location_id = st_hl.location_id
--Bill To
    AND dha.header_id = dooab.header_id
    AND dooab.address_use_type = 'BILL_TO'
    AND dooab.cust_acct_site_use_id = bt_hcsua.site_use_id
    AND bt_hcsua.cust_acct_site_id = bt_hcasa.cust_acct_site_id
    AND bt_hcasa.cust_account_id = bt_hca.cust_account_id
    AND bt_hcasa.party_site_id = bt_hps.party_site_id
    AND bt_hps.location_id = bt_hl.location_id
--Lines
    AND dla.header_id = dfla.header_id
    AND dla.line_id = dfla.line_id
--header flexfields
    AND dha.header_id = heff_hgf.header_id (+)
    AND heff_hgf.context_code (+) = 'Header Generic Flexfields'
--Line Flex fields
    AND dfla.fulfill_line_id = leff_gff.fulfill_line_id (+)
    AND leff_gff.context_code (+) = 'Generic Flexfields'                              
    AND dha.status_code != 'DOO_REFERENCE'
    and dha.status_code!='DOO_DRAFT'
--Shipments
   --  and dfla.fulfill_line_id=wdd.source_shipment_id (+)
  --   and wdd.delivery_detail_id=wda.delivery_detail_id (+)
  --   and wda.delivery_id=wnd.delivery_id (+)
   --  and wnd.confirm_date is null 
     --Parameters
and 'N' = :P_OPEN_FLAG
and dfla.open_flag=:P_OPEN_FLAG --Open flag
and 	trunc(dfla.actual_ship_date) between to_char(trunc(:P_ACT_SHIP_FROM_DATE),'YYYY-MM-DD')   and to_char(trunc(:P_ACT_SHIP_TO_DATE),'YYYY-MM-DD')
--AND  trunc(dfla.actual_ship_date) between to_date(:P_ACT_SHIP_FROM_DATE,'YYYY-MM-DD')   and to_date(:P_ACT_SHIP_TO_DATE,'YYYY-MM-DD') 	
and bt_hca.account_number = nvl(:P_ACCOUNT_NUMBER,bt_hca.account_number)
UNION
--------------------------------------------------------------------------------------------------------------------------------------------------
-- ALL Order Lines and Schedule ship date is mandatory
SELECT 
   dha.order_number,
    dha.source_order_number,
   to_Char(dha.creation_date,'MM/DD/YYYY')            order_creation_date,
    dha.created_by               order_created_by,
    dha.customer_po_number,
    dha.order_type_code,
    dha.transactional_currency_code,
    dha.submitted_flag,
    (
        SELECT
            hp.party_name
        FROM
            hz_parties hp
        WHERE
            hp.party_id = dha.sold_to_party_id
    )                            customer_name,  
    bt_hca.account_number        customer_account_number,
    dha.open_flag                "Header OPEN Flag",
    dha.status_code              "Header STATUS",
--Ship
    st_hps.party_site_number     ship_to_site_number,
    st_hps.party_site_name       ship_to_site_name,
    st_hl.address1               ship_to_address1,
    st_hl.address2               ship_to_address2,
    st_hl.address3               ship_to_address3,
    st_hl.city                   ship_to_city,
    NVL(st_hl.state,st_hl.province)                  ship_to_state,
    st_hl.province               ship_to_province,
    st_hl.postal_code            ship_to_postal_code,
    st_hl.country                ship_to_country,
--Bill
    bt_hps.party_site_number     bill_to_site_number,
    bt_hps.party_site_name       bill_to_site_name,
    bt_hl.address1               bill_to_address1,
    bt_hl.address2               bill_to_address2,
    bt_hl.address3               bill_to_address3,
    bt_hl.city                   bill_to_city,
    NVL(bt_hl.state,bt_hl.province)                  bill_to_state,
    bt_hl.province               bill_to_province,
    bt_hl.postal_code            bill_to_postal_code,
    bt_hl.country                bill_to_country,
    -- Line  
    dla.display_line_number,
   -- dla.open_flag                "Line OPEN Flag",
   -- dla.status_code              "Line STATUS",
    dla.ordered_qty,
    dla.ordered_uom, 
-- Added below two column as on 22-Feb-2023
             --**  Wdd.requested_quantity                             shipment_line_qty  ,
             --**  wdd.REQUESTED_QUANTITY_UOM                         shipment_line_qty_uom                ,
-- End of addition
    -- These should come from Order line
--   bt_hca.attribute2 freight_term, 
 (SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= dfla.FREIGHT_TERMS_CODE
   AND Entity_Name    = 'WSH_FREIGHT_CHARGE_TERMS'
) FREIGHT_TERM,
  (select name from ra_terms 
 where term_id =  
(SELECT SOURCE_VALUE 
  FROM   Fusion.Msc_Xref_Mapping
  WHERE  TARGET_VALUE= to_char(dfla.PAYMENT_TERM_ID)
   AND Entity_Name    = 'PAYMENT_TERMS')
)  
payment_term,
  (select distinct c.organization_code||' '||c.organization_name
from inv_organization_definitions_v c
where 1=1 
and dfla.FULFILL_ORG_ID= c.organization_id
) Ship_from_org, 
   (select distinct b.item_number 
     from EGP_SYSTEM_ITEMS_B  b
     Where b.inventory_item_id = dla.inventory_item_id
     and b.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)
) ITEM_NUMBER, 
    (select distinct description
               from  EGP_SYSTEM_ITEMS_TL c
                              Where language='US'
                              and c.inventory_item_id = dla.inventory_item_id
     and c.organization_id = nvl(dfla.fulfill_org_id, dla.inventory_organization_id)) item_description,
   to_char(CAST(FROM_TZ(CAST(dla.creation_date  AS TIMESTAMP), 'UTC') 
				at time zone 'America/New_York' AS Date),'MM/DD/YYYY')            line_creation_date,
    dla.created_by               line_created_by,
    dla.category_code,
    dla.unit_list_price,
    dla.unit_selling_price,
	(dla.unit_list_price - dla.unit_selling_price ) DISCOUNT,
    dla.extended_amount,
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.actual_ship_date   AS TIMESTAMP), 'UTC') 
								at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  AND to_char(CAST(FROM_TZ(CAST(wnd.actual_ship_date   AS TIMESTAMP), 'UTC') 
								at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  BETWEEN (:P_ACT_SHIP_FROM_DATE) AND (:P_ACT_SHIP_TO_DATE)
	  and rownum=1
    ) actual_ship_date,
    
     ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.confirm_date   AS TIMESTAMP), 'UTC') 
							at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) confirm_date,
   
    to_char(CAST(FROM_TZ(CAST(dfla.request_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY') request_ship_date , 
    to_char(CAST(FROM_TZ(CAST(dfla.schedule_ship_date   AS TIMESTAMP), 'UTC') 
at time zone 'America/New_York' AS Date),'MM/DD/YYYY')  schedule_ship_date , 
               /*(select distinct delivery_name 
                              from doo_fulfill_line_details  dfld
                              where dfld.fulfill_line_id = dfla.fulfill_line_id
AND TASK_TYPE = 'Shipment' ) Shipment_Number, */
( select distinct wnd.delivery_name
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1 -- need to check and remove this later Uma 2/28/2023
    ) shipment_number,            -- modified column as on 22-Feb-2023
               (Select distinct rcta.trx_number 
                              from ra_customer_trx_all rcta,
                                             ra_customer_trx_lines_all ra
                              --            ,ra_cust_trx_types_all rctt
                              where ra.interface_line_attribute5 = to_char(dfla.fulfill_line_id)
                              and rcta.customer_trx_id = ra.customer_trx_id
                              --and rcta.CUST_TRX_TYPE_SEQ_ID= rctt.CUST_TRX_TYPE_SEQ_ID
                              and rcta.CUST_TRX_TYPE_SEQ_ID = dfla.billing_trx_type_id
                              and rcta.CT_REFERENCE = dha.order_number
							  and rownum=1)    invoice_number , 
    dfla.shipped_qty shipped_qty,
    dfla.FULFILL_LINE_NUMBER,
    dfla.open_flag               "Fulfill Line OPEN Flag",
    dfla.status_code             "Fulfill Line STATUS",
     ( select distinct wnd.delivery_id
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) shipment,
--**   wdd.delivery_detail_id ,
--**   heff_hgf.attribute_char1     document_set,
--**   heff_hgf.attribute_char2     total_order_weight_kg,
--**   heff_hgf.attribute_char3     total_order_weight_lb,
    heff_hgf.attribute_char4     brand,
--**   leff_gff.attribute_char1     line_weight_in_kg,
--**   leff_gff.attribute_char2     line_weight_in_lb,
    ( select distinct wnd.attribute1 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) Transplace_status,
  -- '150'||'.'||wnd.attribute10||'.51411.'|| wnd.attribute14||'.'||wnd.attribute16||'.'||'000'||'.'||wnd.attribute15||'.'||'000'  gl_code,				
    ( select distinct wnd.attribute2 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) Transplace_err_msg,
    ( select distinct wnd.attribute3 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) transplace_ref_ID,
   
    ( select distinct to_char(CAST(FROM_TZ(CAST(wnd.attribute_date1   AS TIMESTAMP), 'UTC') 
									at time zone 'America/New_York' AS Date),'MM/DD/YYYY') 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    )carrier_pickup_date,
    
    ( select distinct wnd.attribute5 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) mode_of_transport,
    
    ( select distinct wnd.attribute4 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) carrier_scac,
    
    ( select distinct wnd.attribute11 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) container_id,
    
   ( select distinct wnd.attribute12 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) bill_of_lading,
    
    ( select distinct wnd.attribute6 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) ocean_shipment_status,
    
    ( select distinct wnd.attribute7 
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id
	  and rownum=1
    ) ocean_shipment_ETA      ,
		(
			select distinct psv.VENDOR_NAME 
			  from 
			POZ_SUPPLIERS_V psv
		   ,Fusion.Msc_Xref_Mapping Mxm1
			where 
				MXM1.entity_name        = 'SUPPLIERS'
			AND MXM1.TARGET_VALUE       = dfla.SUPPLIER_ID
			AND PSV.vendor_id           = MXM1.source_value
		) "SUPPLIER NAME" , 
	(
		select distinct pssam.VENDOR_SITE_CODE
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "SUPPLIER SITE CODE"	,
	-------------------------------Below columns added as part of VLS Phase2 -----------------
	( select distinct wnd.ATTRIBUTE_DATE2
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETD,
	( select distinct wnd.ATTRIBUTE_DATE3
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ETA,
	 	( select distinct wnd.ATTRIBUTE_DATE4
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATD,
	  ( select distinct wnd.ATTRIBUTE_DATE5
      from wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
      where wnd.delivery_id=wda.delivery_id
      and wda.delivery_detail_id=wdd.delivery_detail_id
      and wdd.source_shipment_id=dfla.fulfill_line_id 
	  ) ATA , 
	  (
		select distinct pssam.attribute1
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) SITE_CODE ,
	(
		select 'DS100'
		From 
				fusion.POZ_SUPPLIER_SITES_ALL_M PSSAM
				,Fusion.Msc_Xref_Mapping Mxm2
		WHERE 
				MXM2.entity_name        = 'SUPPLIER_SITES'
			AND MXM2.TARGET_VALUE       = dfla.SUPPLIER_site_ID 
			AND PSSAM.Vendor_site_id    = MXM2.source_value
	) "DROP SHIP SITE"	
-------------------------------END OF ADDITION---------------------	
FROM 
    doo_headers_all         dha,
       --ship_to
    doo_order_addresses     dooas,
    hz_party_sites          st_hps,
    hz_locations            st_hl,
        --Bill_to
    doo_order_addresses     dooab,
    hz_cust_site_uses_all   bt_hcsua,
    hz_cust_acct_sites_all  bt_hcasa,
    hz_cust_accounts        bt_hca,
    hz_party_sites          bt_hps,
    hz_locations            bt_hl,
        --Lines
    doo_lines_all           dla,
        --Fulfill Lines
    doo_fulfill_lines_all   dfla,
   -- doo_fulfill_line_details fd,
        -- flexfields
    doo_headers_eff_b       heff_hgf,
    doo_fulfill_lines_eff_b leff_gff
    -- shipment tables
  --  wsh_delivery_details wdd,
  --  wsh_delivery_assignments wda,
  --   wsh_new_Deliveries wnd
WHERE
        dha.header_id = dla.header_id   
--Ship To
    AND dha.header_id = dooas.header_id
    AND dooas.address_use_type = 'SHIP_TO'
    AND dooas.party_site_id = st_hps.party_site_id
    AND st_hps.location_id = st_hl.location_id
--Bill To
    AND dha.header_id = dooab.header_id
    AND dooab.address_use_type = 'BILL_TO'
    AND dooab.cust_acct_site_use_id = bt_hcsua.site_use_id
    AND bt_hcsua.cust_acct_site_id = bt_hcasa.cust_acct_site_id
    AND bt_hcasa.cust_account_id = bt_hca.cust_account_id
    AND bt_hcasa.party_site_id = bt_hps.party_site_id
    AND bt_hps.location_id = bt_hl.location_id
--Lines
    AND dla.header_id = dfla.header_id
    AND dla.line_id = dfla.line_id
--header flexfields
    AND dha.header_id = heff_hgf.header_id (+)
    AND heff_hgf.context_code (+) = 'Header Generic Flexfields'
--Line Flex fields
    AND dfla.fulfill_line_id = leff_gff.fulfill_line_id (+)
    AND leff_gff.context_code (+) = 'Generic Flexfields'                              
    AND dha.status_code != 'DOO_REFERENCE'
    and dha.status_code!='DOO_DRAFT'
--Shipments
   --  and dfla.fulfill_line_id=wdd.source_shipment_id (+)
  --   and wdd.delivery_detail_id=wda.delivery_detail_id (+)
  --   and wda.delivery_id=wnd.delivery_id (+)
   --  and wnd.confirm_date is null 
     --Parameters
and 'ALL' = :P_OPEN_FLAG
and dfla.open_flag= dfla.open_flag --All Flag
-- and (
      -- TRUNC(dfla.schedule_ship_date) between nvl(:P_SCH_SHIP_FROM_DATE,TRUNC(dfla.schedule_ship_date))and nvl(:P_SCH_SHIP_TO_DATE,TRUNC(dfla.schedule_ship_date))
     -- )
--AND  trunc(dfla.schedule_ship_date) between to_date(:P_SCH_SHIP_FROM_DATE,'YYYY-MM-DD')   and to_date(:P_SCH_SHIP_TO_DATE,'YYYY-MM-DD') 	               	 
AND  dfla.schedule_ship_date between to_char(trunc(:P_SCH_SHIP_FROM_DATE),'YYYY-MM-DD') and 
                                                                to_char(trunc(:P_SCH_SHIP_TO_DATE),'YYYY-MM-DD') 
and bt_hca.account_number = nvl(:P_ACCOUNT_NUMBER,bt_hca.account_number) )
--AND  dha.order_number = '1041'
order by schedule_ship_date asc