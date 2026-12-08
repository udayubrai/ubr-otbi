-- ============================================================
-- REPORT  : Shipments Projects (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_ORDER_PRICING_DETAILS_V, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FND_TERRITORIES_TL, FND_TERRITORIES_VL, HR_LOCATIONS, HR_LOCATIONS_ALL_F, HR_ORGANIZATION_V, HZ_LOCATIONS, HZ_ORIG_SYSTEMS_VL, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, MSC_APPS_INSTANCES, RCV_SUPPLIER_RETURN_HEADERS, RCV_SUPPLIER_RETURN_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_REPORT_CONTEXT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 597.sql (last saved 2026-11-25)
-- FAMILY  : F091 (master)
-- TAGS    : shipments, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SHIP_TO_LE AS
     (
                     SELECT DISTINCT
                                     OrganizationParameterPEO.ORGANIZATION_ID
                                   , XleEntityProfiles.NAME AS LE_NAME
                                   , TransferOrderLinePEO.HEADER_ID
                     FROM            INV_ORG_PARAMETERS OrganizationParameterPEO
                                   , XLE_ENTITY_PROFILES XleEntityProfiles
                                   , INV_TRANSFER_ORDER_LINES TransferOrderLinePEO
                     WHERE           OrganizationParameterPEO.LEGAL_ENTITY_ID = XleEntityProfiles.LEGAL_ENTITY_ID
                     AND             TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID = OrganizationParameterPEO.ORGANIZATION_ID )
   , Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR17 ShipTo_EIN
                 , DHE.HEADER_ID
                 , DHA.ORDER_NUMBER
            FROM   DOO_HEADERS_EFF_B DHE
                 , DOO_HEADERS_ALL DHA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='SALES FORCE INFO'
            AND    DHA.HEADER_ID= DHE.HEADER_ID
            AND    DHA.SUBMITTED_FLAG='Y')
select
         wnd.delivery_id delivery_id3
       , to_char(wnd.delivery_id) delivery_id_chr
       , to_char(wnd.initial_pickup_date, 'YYYY-MM-DD') ship_date
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code) currency_code
       , wnd.carrier_id ship_via
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure weight_uom
       , wnd.number_of_lpn num_lpn
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.country
              , loc.country) country_of_origin
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address1
              , loc.address_line_1) from_addr1
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address2
              , loc.address_line_2) from_addr2
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address3
              , loc.address_line_3) from_addr3
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address4
              , loc.address_line_4) from_addr4
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.city
                ||', '
                ||nvl(nvl(loc2.province,loc2.state),loc2.county)
                ||' '
                ||loc2.postal_code
              , loc.derived_locale
                ||' '
                ||loc.postal_code) from_city_state
       , decode(wdd.source_line_type
              , 'DROP_SHIP',terr_from2.territory_short_name
              , terr_from.territory_short_name) from_country
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA(loc1.address1,:P_REPORT_CONTEXT) to_addr1
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA_2(loc1.address2,:P_REPORT_CONTEXT,loc1.address1) to_addr2
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA_2(loc1.address3,:P_REPORT_CONTEXT,loc1.address1) to_addr3
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA_2(loc1.address4,:P_REPORT_CONTEXT,loc1.address1) to_addr4
       , loc1.city
         ||', '
         ||nvl(nvl(loc1.province,loc1.state),loc1.county)
         ||' '
         ||loc1.postal_code to_city
       , terr_to.territory_short_name to_country
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
         -- , mc.description description_category
       , sum( nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)) item_cost
       , sum(nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) extended_cost
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , sum(nvl(wdd.shipped_quantity,wdd.requested_quantity)) shipped_quantity
       , wdd.requested_quantity_uom requested_quantity_uom_code
       , iuom2.unit_of_measure requested_quantity_uom
       , wdd.cust_po_number po
       , wdd.sales_order_number order_num
       , wdd.source_header_number source_header_num
       , wdd.source_header_id header_id10
       , to_char(wdd.source_header_id) source_header_id_chr
       , wdd.source_line_id line_id
       , to_char(wdd.source_line_id) source_line_id_chr
       , wdd.sold_to_party_id sold_to_party_id
       , wdd.ship_to_contact_id
       , wdd.src_requested_quantity_uom source_uom_code
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.project_id) project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.task_id) task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.pjc_project_id) pjc_project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.pjc_task_id) pjc_task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.project_id) project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.task_id) task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.pjc_project_id) pjc_project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.pjc_task_id) pjc_task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_coo_formula(wdd.country_of_origin_code) inv_country_of_origin
       , iuom3.unit_of_measure source_uom
       , wdd.item_description item_description
       , wnd.attribute1 wnd_attribute1
       , wnd.attribute2 wnd_attribute2
       , wnd.attribute3 wnd_attribute3
       , wnd.attribute4 wnd_attribute4
       , wnd.attribute5 wnd_attribute5
       , wnd.attribute6 wnd_attribute6
       , wnd.attribute7 wnd_attribute7
       , wnd.attribute8 wnd_attribute8
       , wnd.attribute9 wnd_attribute9
       , wnd.attribute10 wnd_attribute10
       , wnd.attribute11 wnd_attribute11
       , wnd.attribute12 wnd_attribute12
       , wnd.attribute13 wnd_attribute13
       , wnd.attribute14 wnd_attribute14
       , wnd.attribute15 wnd_attribute15
       , wnd.attribute16 wnd_attribute16
       , wnd.attribute17 wnd_attribute17
       , wnd.attribute18 wnd_attribute18
       , wnd.attribute19 wnd_attribute19
       , wnd.attribute20 wnd_attribute20
       , wnd.attribute_date1 wnd_attribute_date1
       , wnd.attribute_date2 wnd_attribute_date2
       , wnd.attribute_date3 wnd_attribute_date3
       , wnd.attribute_date4 wnd_attribute_date4
       , wnd.attribute_date5 wnd_attribute_date5
       , wnd.attribute_timestamp1 wnd_attribute_timestamp1
       , wnd.attribute_timestamp2 wnd_attribute_timestamp2
       , wnd.attribute_timestamp3 wnd_attribute_timestamp3
       , wnd.attribute_timestamp4 wnd_attribute_timestamp4
       , wnd.attribute_timestamp5 wnd_attribute_timestamp5
       , wnd.attribute_number1 wnd_attribute_number1
       , wnd.attribute_number2 wnd_attribute_number2
       , wnd.attribute_number3 wnd_attribute_number3
       , wnd.attribute_number4 wnd_attribute_number4
       , wnd.attribute_number5 wnd_attribute_number5
       , wnd.attribute_number6 wnd_attribute_number6
       , wnd.attribute_number7 wnd_attribute_number7
       , wnd.attribute_number8 wnd_attribute_number8
       , wnd.attribute_number9 wnd_attribute_number9
       , wnd.attribute_number10 wnd_attribute_number10
       , wdd.requested_quantity2 secondary_req_quantity
       , wdd.requested_quantity_uom2 requested_quantity_uom2_code
       , iuom4.unit_of_measure requested_quantity_uom2
       , wnd.port_of_loading port_of_loading
       , wnd.port_of_discharge port_of_discharge
       , wnd.waybill waybill
       , wdd.delivery_detail_id delivery_detail_id10
       , to_char(wdd.delivery_detail_id) delivery_detail_id_chr
       , WSH_COMMERCIAL_INVOICE_RPT.c_ship_viaformula(wnd.delivery_id, wnd.carrier_id, wdd.organization_id) C_ship_via
       , WSH_COMMERCIAL_INVOICE_RPT.c_num_boxesformula(wnd.delivery_id, wnd.number_of_lpn) C_num_boxes
       , WSH_COMMERCIAL_INVOICE_RPT.c_data_foundformula(wnd.delivery_id) C_DATA_FOUND
       , WSH_COMMERCIAL_INVOICE_RPT.cf_customer_nameformula() CF_customer_name
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA(WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.sold_to_party_id),:P_REPORT_CONTEXT) F_SHIP_TO_CUST_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.CF_ADDRESS_XX_FORMULA(WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.ship_to_party_id),:P_REPORT_CONTEXT) REAL_SHIP_TO_CUST_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr1_p CP_ship_to_addr1
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr2_p CP_ship_to_addr2
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr3_p CP_ship_to_addr3
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr4_p CP_ship_to_addr4
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_city_state_p CP_ship_to_city_state
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_country_p CP_ship_to_country
       , WSH_COMMERCIAL_INVOICE_RPT.cf_contact_nameformula(wdd.ship_to_contact_id,wdd.delivery_detail_id) CF_contact_name
       , WSH_COMMERCIAL_INVOICE_RPT.cf_commodity_classformula(wdd.inventory_item_id, wdd.organization_id) CF_COMMODITY_CLASS
       , WSH_COMMERCIAL_INVOICE_RPT.c_item_dispformula(wdd.customer_item_id, wdd.inventory_item_id, wdd.organization_id, wdd.item_description) C_item_disp
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wnd.rcv_shipment_num
       , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'YYYY-MM-DD') actual_ship_date
       , wdd.end_assembly_item_number
       , (
                select
                       egp.description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.item_number = wdd.end_assembly_item_number) end_assembly_description
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_ITEM_COST
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) DOO_EXTENDED_COST
       , SUM(NVL(doo_prices.unit_discount, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_UNIT_DISCOUNT
       , SUM(NVL(doo_prices.NET_PRICE, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_NET_COST
       , WSH_COMMERCIAL_INVOICE_RPT.CF_TAX_REG_NUM_FORMULA(wnd.delivery_id) CUST_TAX_NUMBER
       , WSH_COMMERCIAL_INVOICE_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(wnd.delivery_id) SHIP_TO_TAX_REG_NUMBER
       , WSH_COMMERCIAL_INVOICE_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-') signature_hash
       , 'Processado por programa certificado no.' CERTIFICATE_TEXT
       , WSH_COMMERCIAL_INVOICE_RPT.IS_QR_ENABLED() ENABLE_QR
       , WSH_COMMERCIAL_INVOICE_RPT.cf_1formula() CF_WAREHOUSE_NAME
       , decode(wdd.source_line_type
              , 'DROP_SHIP',poz.vendor_name
              , wsh_commercial_invoice_rpt.cf_1formula()) CF_SHIP_FROM_NAME
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99)) txn_id
       , loc_whse.address_line_1 warehouse_addr1
       , loc_whse.address_line_2 warehouse_addr2
       , loc_whse.address_line_3 warehouse_addr3
       , loc_whse.address_line_4 warehouse_addr4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code warehouse_city
       , terr_whse.territory_short_name warehouse_country
       , NULL warehouse_tax_id
       , wnd.source_line_type wnd_source_line_type
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.city
              , loc.town_or_city) pt_from_city
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.postal_code
              , loc.postal_code) pt_from_postal_code
       , decode(wnd.source_line_type
              , 'DROP_SHIP',nvl(nvl(loc2.province,loc2.state),loc2.county)
              , nvl(nvl(loc.region_2,loc.region_3),loc.region_1)) pt_from_region
       , loc1.city pt_to_city
       , loc1.postal_code pt_to_postal_code
       , nvl(nvl(loc1.province,loc1.state),loc1.county) pt_to_region
       , reg.registered_name le_registered_name
       , loc3.address1 le_addr1
       , loc3.address2 le_addr2
       , loc3.address3 le_addr3
       , loc3.address4 le_addr4
       , loc3.city le_city
       , ftv_LE.territory_short_name le_country
       , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
       , loc3.postal_code le_postal_code
       , urtvl.vendor_item_num supplier_item_number
       , urtv.ONE_TIME_SHIP_TO_ADDRESS one_time_ship_to_location
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.original_item_id
                and    wdd.original_item_id is not null) original_item_number
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , rsh.container_number container_number
       , loc4.address1 bill_addr1
       , loc4.address2 bill_addr2
       , loc4.address3 bill_addr3
       , loc4.address4 bill_addr4
       , loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code bill_city_Concat
       , loc4.city Bill_City
       , nvl(nvl(loc4.province,loc4.state),loc4.county) bill_State
       , loc4.postal_code bill_postal_code
       , terr_bill.territory_short_name bill_country
       , to_char(zm.note_txt) note_txt
       , (
                select
                       hou.name
                from   inv_org_parameters iop
                     , hr_organization_v hou
                where  wdd.organization_id = iop.organization_id
                AND    iop.business_unit_id = hou.organization_id (+)
                AND    hou.classification_code(+) = 'FUN_BUSINESS_UNIT') business_unit
       ,
         CASE
         WHEN
           (
                  select
                         hou.name
                  from   inv_org_parameters iop
                       , hr_organization_v hou
                  where  wdd.organization_id = iop.organization_id
                         AND iop.business_unit_id = hou.organization_id (+)
                         AND hou.classification_code(+) = 'FUN_BUSINESS_UNIT') IN ( 'AU Government Solutions'
                                                                                  , 'GB Government Solutions' )
         THEN
           'Y'
         ELSE
           'N'
         END buflag
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.country
              , loc.country) origin
       , ship_to_party.jgzz_fiscal_code ship_cust_tax
       , bill_to_party.jgzz_fiscal_code bill_cust_tax
       , (
                  select
                           flv.meaning
                  from     fnd_lookups flv
                  where    flv.lookup_code = wnd.fob_code
                  AND      flv.lookup_type = 'FOB'
                  group by flv.meaning) FOB
       , (
                select
                       attribute1
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id) hs_code
       , (
                select
                       iop.organization_name
                from   inv_organization_definitions_v iop
                where  wdd.organization_id = iop.organization_id ) org_name
       , reg.registration_number
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_number
       , (
                select
                       description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_Desc
       , wdd.SHIP_TO_LOCATION_TYPE
       , STL.LE_NAME TO_LE
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code REP_REGISTRATION_NUMBER --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name
from     wsh_new_deliveries wnd
       , wsh_delivery_assignments wda
       , wsh_delivery_details wdd
       , hr_locations_all_f loc
       , hz_locations loc1
       , hz_locations loc2
       , hr_locations_all_f loc_whse
         -- , egp_categories_b mc
         -- , egp_item_categories mic
         -- , egp_default_category_sets mdc
       , fnd_territories_TL terr_to
       , fnd_territories_TL terr_from
       , fnd_territories_TL terr_from2
       , fnd_territories_TL terr_whse
       , fnd_territories_vl ftv_LE
       , inv_units_of_measure_vl iuom
       , inv_units_of_measure_vl iuom2
       , inv_units_of_measure_vl iuom3
       , inv_units_of_measure_vl iuom4
       , RCV_SUPPLIER_RETURN_LINES urtvl
       , RCV_SUPPLIER_RETURN_HEADERS urtv
       , (
                SELECT
                       wdd_pt.delivery_detail_id
                     , netdopdv.priced_quantity_uom_code
                     , netdopdv.header_currency_unit_price unit_price
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , netdopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                FROM   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v listdopdv
                     , doo_order_pricing_details_v netdopdv
                WHERE  wdd_pt.source_system_id = hos.orig_system_id
                AND    hos.status = 'A'
                AND    mai.instance_id = hos.orig_system_id
                AND    mai.order_orch_type = 2
                AND    listdopdv.fulfill_line_id = wdd_pt.source_shipment_id
                AND    listdopdv.charge_applies_to = 'PRICE'
                AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
                AND    netdopdv.fulfill_line_id = wdd_pt.source_shipment_id
                AND    netdopdv.charge_applies_to = 'PRICE'
                AND    netdopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is null
                
                union
                
                SELECT
                       wdd_pt.delivery_detail_id
                     , netdopdv.priced_quantity_uom_code
                     , netdopdv.header_currency_unit_price unit_price
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , netdopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                FROM   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v listdopdv
                     , doo_order_pricing_details_v netdopdv
                WHERE  wdd_pt.source_system_id = hos.orig_system_id
                AND    hos.status = 'A'
                AND    mai.instance_id = hos.orig_system_id
                AND    mai.order_orch_type = 2
                AND    listdopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                AND    listdopdv.charge_applies_to = 'PRICE'
                AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
                AND    netdopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                AND    netdopdv.charge_applies_to = 'PRICE'
                AND    netdopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is not null) doo_prices
       , hz_parties sold_to_party
       , wsh_shipping_parameters wsp
       , HR_ALL_ORGANIZATION_UNITS_F HOU
       , rcv_shipment_headers rsh
       , poz_suppliers_v poz
       , XLE_REGISTRATIONS reg
       , HZ_LOCATIONS loc3
       , inv_org_parameters iop
       , hz_locations loc4
       , fnd_territories_TL terr_bill
       , zmm_notes zm
       , hz_parties ship_to_party
       , hz_parties bill_to_party
       , egp_system_items_vl item --added on 05/12/25
       , inv_transfer_order_headers toh --added on 05/12/25
       , hr_locations toh_loc1 --added on 05/12/25
       , SHIP_TO_LE STL
       , Header_DFF HD --added on 20/1/26
       , hz_party_sites ship_to_site
       , hz_cust_accounts hca
where    nvl(wdd.SHIP_TO_LOCATION_TYPE,'E') = 'E'
AND      toh.HEADER_ID= STL.HEADER_ID(+)
AND      wnd.source_line_type <> 'RMA'
AND      wnd.delivery_id = wda.delivery_id
AND      (
           wdd.requested_quantity > 0
           OR wdd.released_status != 'D')
AND      wdd.delivery_detail_id = wda.delivery_detail_id
AND      wda.delivery_id is not null
AND      wnd.weight_uom_code = iuom.uom_code (+)
AND      wdd.requested_quantity_uom = iuom2.uom_code
AND      wdd.src_requested_quantity_uom = iuom3.uom_code (+)
AND      wdd.requested_quantity_uom2 = iuom4.uom_code (+)
AND      wdd.ship_from_location_id = loc.location_id (+)
AND      loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      wdd.ship_from_location_id = loc2.location_id (+)
AND      wdd.ship_to_location_id = loc1.location_id
         -- AND wdd.organization_id = mic.organization_id
         -- AND wdd.inventory_item_id = mic.inventory_item_id
AND      loc.country = terr_from.territory_code(+)
AND      loc1.country = terr_to.territory_code(+)
AND      loc2.country = terr_from2.territory_code(+)
AND      decode(loc.country
              , null, userenv('LANG')
              , terr_from.language) = userenv('LANG')
AND --Bugfix 6524448
         decode(loc1.country
              , null, userenv('LANG')
              , terr_to.language) = userenv('LANG')
AND --Bugfix 6524448
         decode(loc2.country
              , null, userenv('LANG')
              , terr_from2.language) = userenv('LANG')
         -- AND mic.category_id = mc.category_id
         -- AND mic.category_set_id = mdc.category_set_id
         -- AND mdc.functional_area_id = 7
AND      doo_prices.delivery_detail_id(+) = wdd.delivery_detail_id
AND      sold_to_party.party_id = wdd.sold_to_party_id
AND      wnd.organization_id = wsp.organization_id
AND      wnd.rcv_shipment_header_id = rsh.shipment_header_id(+)
AND      rsh.vendor_id = poz.vendor_id (+)
AND      wdd.organization_id = HOU.ORGANIZATION_ID
AND      hou.effective_start_date(+) <= nvl(wnd.actual_ship_date,nvl(wdd.date_scheduled,sysdate))
AND      hou.effective_end_date(+) >= nvl(wnd.actual_ship_date,nvl(wdd.date_scheduled,sysdate))
AND      loc_whse.effective_start_date (+) <= nvl(wnd.actual_ship_date,nvl(wdd.date_scheduled,sysdate))
AND      loc_whse.effective_end_date (+) >= nvl(wnd.actual_ship_date,nvl(wdd.date_scheduled,sysdate))
AND      hou.location_id = loc_whse.location_id
AND      loc_whse.country = terr_whse.territory_code(+)
AND      decode(loc_whse.country
              , null, userenv('LANG')
              , terr_whse.language) = userenv('LANG')
AND      reg.location_id = loc3.location_id
AND      LOC3.country= ftv_LE.territory_code(+)
AND      iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
AND      iop.organization_id = wnd.organization_id
AND      reg.source_table = 'XLE_ENTITY_PROFILES'
AND      reg.identifying_flag = 'Y'
AND      wdd.sales_order_number = urtv.supplier_return_number (+)
AND      urtv.supplier_return_header_id = urtvl.supplier_return_header_id (+)
AND      wdd.source_line_number = urtvl.supplier_return_line_number (+)
AND      wdd.bill_to_location_id = loc4.location_id (+)
AND      loc4.country = terr_bill.territory_code(+)
AND      decode(loc4.country
              , null, userenv('LANG')
              , terr_bill.language) = userenv('LANG')
AND--Bugfix 6524448
         to_char(wnd.delivery_id) = zm.source_object_uid (+)
AND      zm.note_type_code(+) = 'SHIPPING_MARKS'
AND      wdd.ship_to_party_id = ship_to_party.party_id(+)
AND      wdd.SHIP_TO_PARTY_SITE_ID = ship_to_site.PARTY_SITE_ID(+)
AND      ship_to_party.PARTY_ID = ship_to_site.PARTY_ID(+)
AND      wdd.bill_to_party_id = bill_to_party.party_id(+)
         -----
AND      item.inventory_item_id = wdd.Inventory_item_id -- added on 05/12/25
AND      item.organization_id=wdd.organization_id -- added on 05/12/25
AND      wdd.SOURCE_HEADER_NUMBER = toh.HEADER_NUMBER( +)-- added on 05/12/25
AND      wdd.ship_to_location_id = toh_loc1.location_id(+) -- added on 05/12/25
AND      wdd.sales_order_number = HD.order_number (+) -- added on 20/1/26
AND      wdd.bill_to_party_id= hca.party_id(+)
         &LP_DELIVERY_ID
         &LP_FREIGHT_CODE
         &LP_ORGANIZATION_ID
         &LP_DATE_RANGE
         &LP_REPORT_CONTEXT_CLAUSE
group by wnd.delivery_id
       , to_char(wnd.delivery_id)
       , wnd.source_line_type
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code)
       , wnd.carrier_id
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure
       , wnd.number_of_lpn
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.country
              , loc.country)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address1
              , loc.address_line_1)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address2
              , loc.address_line_2)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address3
              , loc.address_line_3)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.address4
              , loc.address_line_4)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.city
                ||', '
                ||nvl(nvl(loc2.province,loc2.state),loc2.county)
                ||' '
                ||loc2.postal_code
              , loc.derived_locale
                ||' '
                ||loc.postal_code)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',terr_from2.territory_short_name
              , terr_from.territory_short_name)
       , loc1.address1
       , loc1.address2
       , loc1.address3
       , loc1.address4
       , loc1.city
         ||', '
         ||nvl(nvl(loc1.province,loc1.state),loc1.county)
         ||' '
         ||loc1.postal_code
       , terr_to.territory_short_name
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
       , sold_to_party.jgzz_fiscal_code
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-')
         -- , mc.description
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , wdd.requested_quantity
       , wdd.src_requested_quantity
       , wdd.requested_quantity_uom
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , iuom2.unit_of_measure
       , wdd.cust_po_number
       , wdd.sales_order_number
       , wdd.source_header_number
       , wdd.source_header_id
       , to_char(wdd.source_header_id)
       , wdd.source_line_id
       , to_char(wdd.source_line_id)
       , wdd.sold_to_party_id
       , wdd.ship_to_party_id
       , wdd.ship_to_contact_id
       , wdd.src_requested_quantity_uom
       , iuom3.unit_of_measure
       , wdd.item_description
       , wnd.attribute1
       , wnd.attribute2
       , wnd.attribute3
       , wnd.attribute4
       , wnd.attribute5
       , wnd.attribute6
       , wnd.attribute7
       , wnd.attribute8
       , wnd.attribute9
       , wnd.attribute10
       , wnd.attribute11
       , wnd.attribute12
       , wnd.attribute13
       , wnd.attribute14
       , wnd.attribute15
       , wnd.attribute16
       , wnd.attribute17
       , wnd.attribute18
       , wnd.attribute19
       , wnd.attribute20
       , wnd.attribute_date1
       , wnd.attribute_date2
       , wnd.attribute_date3
       , wnd.attribute_date4
       , wnd.attribute_date5
       , wnd.attribute_timestamp1
       , wnd.attribute_timestamp2
       , wnd.attribute_timestamp3
       , wnd.attribute_timestamp4
       , wnd.attribute_timestamp5
       , wnd.attribute_number1
       , wnd.attribute_number2
       , wnd.attribute_number3
       , wnd.attribute_number4
       , wnd.attribute_number5
       , wnd.attribute_number6
       , wnd.attribute_number7
       , wnd.attribute_number8
       , wnd.attribute_number9
       , wnd.attribute_number10
       , wdd.requested_quantity2
       , wdd.requested_quantity_uom2
       , iuom4.unit_of_measure
       , wnd.port_of_loading
       , wnd.port_of_discharge
       , wnd.waybill
       , wdd.delivery_detail_id
       , to_char(wdd.delivery_detail_id)
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wdd.end_assembly_item_number
       , wnd.rcv_shipment_num
       , nvl(wnd.actual_ship_date,wnd.confirm_date)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',poz.vendor_name
              , wsh_commercial_invoice_rpt.cf_1formula())
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99))
       , loc_whse.address_line_1
       , loc_whse.address_line_2
       , loc_whse.address_line_3
       , loc_whse.address_line_4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code
       , terr_whse.territory_short_name
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.city
              , loc.town_or_city)
       , decode(wdd.source_line_type
              , 'DROP_SHIP',loc2.postal_code
              , loc.postal_code)
       , decode(wnd.source_line_type
              , 'DROP_SHIP',nvl(nvl(loc2.province,loc2.state),loc2.county)
              , nvl(nvl(loc.region_2,loc.region_3),loc.region_1))
       , loc1.city
       , loc1.postal_code
       , nvl(nvl(loc1.province,loc1.state),loc1.county)
       , reg.registered_name
       , loc3.address1
       , loc3.address2
       , loc3.address3
       , loc3.address4
       , loc3.city
       , ftv_LE.territory_short_name
       , nvl(nvl(loc3.province,loc3.state),loc3.county)
       , loc3.postal_code
       , iop.legal_entity_id
       , urtvl.vendor_item_num
       , urtv.ONE_TIME_SHIP_TO_ADDRESS
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , rsh.container_number
       , loc4.address1
       , loc4.address2
       , loc4.address3
       , loc4.address4
       , (loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code)
       , loc4.city
       , nvl(nvl(loc4.province,loc4.state),loc4.county)
       , loc4.postal_code
       , terr_bill.territory_short_name
       , to_char(zm.note_txt)
       , ship_to_party.jgzz_fiscal_code
       , bill_to_party.jgzz_fiscal_code
       , wnd.fob_code
       , reg.registration_number
       , STL.LE_NAME
       , wdd.SHIP_TO_LOCATION_TYPE
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name

UNION

select
         wnd.delivery_id delivery_id3
       , to_char(wnd.delivery_id) delivery_id_chr
       , to_char(wnd.initial_pickup_date, 'YYYY-MM-DD') ship_date
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code) currency_code
       , wnd.carrier_id ship_via
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure weight_uom
       , wnd.number_of_lpn num_lpn
       , loc.country country_of_origin
       , loc.address_line_1 from_addr1
       , loc.address_line_2 from_addr2
       , loc.address_line_3 from_addr3
       , loc.address_line_4 from_addr4
       , loc.derived_locale
         ||' '
         ||loc.postal_code from_city_state
       , terr_from.territory_short_name from_country
       , loc1.address_line_1 to_addr1
       , loc1.address_line_2 to_addr2
       , loc1.address_line_3 to_addr3
       , loc1.address_line_4 to_addr4
       , loc1.derived_locale
         ||' '
         ||loc1.postal_code to_city_state
       , terr_to.territory_short_name to_country
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
         -- , mc.description description_category
       , sum( nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)) item_cost
       , sum(nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) extended_cost
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , sum(nvl(wdd.shipped_quantity,wdd.requested_quantity)) shipped_quantity
       , wdd.requested_quantity_uom requested_quantity_uom_code
       , iuom2.unit_of_measure requested_quantity_uom
       , wdd.cust_po_number po
       , wdd.sales_order_number order_num
       , wdd.source_header_number source_header_num
       , wdd.source_header_id header_id10
       , to_char(wdd.source_header_id) source_header_id_chr
       , wdd.source_line_id line_id
       , to_char(wdd.source_line_id) source_line_id_chr
       , wdd.sold_to_party_id sold_to_party_id
       , wdd.ship_to_contact_id
       , wdd.src_requested_quantity_uom source_uom_code
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.project_id) project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.task_id) task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.pjc_project_id) pjc_project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.pjc_task_id) pjc_task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.project_id) project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.task_id) task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.pjc_project_id) pjc_project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.pjc_task_id) pjc_task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_coo_formula(wdd.country_of_origin_code) inv_country_of_origin
       , iuom3.unit_of_measure source_uom
       , wdd.item_description item_description
       , wnd.attribute1 wnd_attribute1
       , wnd.attribute2 wnd_attribute2
       , wnd.attribute3 wnd_attribute3
       , wnd.attribute4 wnd_attribute4
       , wnd.attribute5 wnd_attribute5
       , wnd.attribute6 wnd_attribute6
       , wnd.attribute7 wnd_attribute7
       , wnd.attribute8 wnd_attribute8
       , wnd.attribute9 wnd_attribute9
       , wnd.attribute10 wnd_attribute10
       , wnd.attribute11 wnd_attribute11
       , wnd.attribute12 wnd_attribute12
       , wnd.attribute13 wnd_attribute13
       , wnd.attribute14 wnd_attribute14
       , wnd.attribute15 wnd_attribute15
       , wnd.attribute16 wnd_attribute16
       , wnd.attribute17 wnd_attribute17
       , wnd.attribute18 wnd_attribute18
       , wnd.attribute19 wnd_attribute19
       , wnd.attribute20 wnd_attribute20
       , wnd.attribute_date1 wnd_attribute_date1
       , wnd.attribute_date2 wnd_attribute_date2
       , wnd.attribute_date3 wnd_attribute_date3
       , wnd.attribute_date4 wnd_attribute_date4
       , wnd.attribute_date5 wnd_attribute_date5
       , wnd.attribute_timestamp1 wnd_attribute_timestamp1
       , wnd.attribute_timestamp2 wnd_attribute_timestamp2
       , wnd.attribute_timestamp3 wnd_attribute_timestamp3
       , wnd.attribute_timestamp4 wnd_attribute_timestamp4
       , wnd.attribute_timestamp5 wnd_attribute_timestamp5
       , wnd.attribute_number1 wnd_attribute_number1
       , wnd.attribute_number2 wnd_attribute_number2
       , wnd.attribute_number3 wnd_attribute_number3
       , wnd.attribute_number4 wnd_attribute_number4
       , wnd.attribute_number5 wnd_attribute_number5
       , wnd.attribute_number6 wnd_attribute_number6
       , wnd.attribute_number7 wnd_attribute_number7
       , wnd.attribute_number8 wnd_attribute_number8
       , wnd.attribute_number9 wnd_attribute_number9
       , wnd.attribute_number10 wnd_attribute_number10
       , wdd.requested_quantity2 secondary_req_quantity
       , wdd.requested_quantity_uom2 requested_quantity_uom2_code
       , iuom4.unit_of_measure requested_quantity_uom2
       , wnd.port_of_loading port_of_loading
       , wnd.port_of_discharge port_of_discharge
       , wnd.waybill waybill
       , wdd.delivery_detail_id delivery_detail_id10
       , to_char(wdd.delivery_detail_id) delivery_detail_id_chr
       , WSH_COMMERCIAL_INVOICE_RPT.c_ship_viaformula(wnd.delivery_id, wnd.carrier_id, wdd.organization_id) C_ship_via
       , WSH_COMMERCIAL_INVOICE_RPT.c_num_boxesformula(wnd.delivery_id, wnd.number_of_lpn) C_num_boxes
       , WSH_COMMERCIAL_INVOICE_RPT.c_data_foundformula(wnd.delivery_id) C_DATA_FOUND
       , WSH_COMMERCIAL_INVOICE_RPT.cf_customer_nameformula() CF_customer_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.sold_to_party_id) F_SHIP_TO_CUST_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.ship_to_party_id) REAL_SHIP_TO_CUST_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr1_p CP_ship_to_addr1
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr2_p CP_ship_to_addr2
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr3_p CP_ship_to_addr3
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr4_p CP_ship_to_addr4
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_city_state_p CP_ship_to_city_state
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_country_p CP_ship_to_country
       , WSH_COMMERCIAL_INVOICE_RPT.cf_contact_nameformula(wdd.ship_to_contact_id,wdd.delivery_detail_id,wdd.source_line_type, wdd.sold_to_party_id) CF_contact_name
       , WSH_COMMERCIAL_INVOICE_RPT.cf_commodity_classformula(wdd.inventory_item_id, wdd.organization_id) CF_COMMODITY_CLASS
       , WSH_COMMERCIAL_INVOICE_RPT.c_item_dispformula(wdd.customer_item_id, wdd.inventory_item_id, wdd.organization_id, wdd.item_description) C_item_disp
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wnd.rcv_shipment_num
       , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'YYYY-MM-DD') actual_ship_date
       , wdd.end_assembly_item_number
       , (
                select
                       egp.description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.item_number = wdd.end_assembly_item_number) end_assembly_description
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_ITEM_COST
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) DOO_EXTENDED_COST
       , SUM(NVL(doo_prices.unit_discount, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_UNIT_DISCOUNT
       , SUM(NVL(doo_prices.NET_PRICE, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_NET_COST
       , sold_to_party.jgzz_fiscal_code CUST_TAX_NUMBER
       , WSH_COMMERCIAL_INVOICE_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(wnd.delivery_id) SHIP_TO_TAX_REG_NUMBER
       , WSH_COMMERCIAL_INVOICE_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-') signature_hash
       , 'Processado por programa certificado no.' CERTIFICATE_TEXT
       , WSH_COMMERCIAL_INVOICE_RPT.IS_QR_ENABLED() ENABLE_QR
       , WSH_COMMERCIAL_INVOICE_RPT.cf_1formula() CF_WAREHOUSE_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.cf_1formula() CF_SHIP_FROM_NAME
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99)) txn_id
       , loc_whse.address_line_1 warehouse_addr1
       , loc_whse.address_line_2 warehouse_addr2
       , loc_whse.address_line_3 warehouse_addr3
       , loc_whse.address_line_4 warehouse_addr4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code warehouse_city
       , terr_whse.territory_short_name warehouse_country
       , NULL warehouse_tax_id
       , wnd.source_line_type wnd_source_line_type
       , loc.town_or_city pt_from_city
       , loc.postal_code pt_from_postal_code
       , nvl(nvl(loc.region_2,loc.region_3),loc.region_1) pt_from_region
       , loc1.town_or_city pt_to_city
       , loc1.postal_code pt_to_postal_code
       , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1) pt_to_region
       , reg.registered_name le_registered_name
       , loc3.address1 le_addr1
       , loc3.address2 le_addr2
       , loc3.address3 le_addr3
       , loc3.address4 le_addr4
       , loc3.city le_city
       , ftv_LE.territory_short_name le_country
       , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
       , loc3.postal_code le_postal_code
       , urtvl.vendor_item_num supplier_item_number
       , urtv.ONE_TIME_SHIP_TO_ADDRESS one_time_ship_to_location
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.original_item_id
                and    wdd.original_item_id is not null) original_item_number
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , null container_number
       , loc4.address1 bill_addr1
       , loc4.address2 bill_addr2
       , loc4.address3 bill_addr3
       , loc4.address4 bill_addr4
       , loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code bill_city_Concat
       , loc4.city Bill_City
       , nvl(nvl(loc4.province,loc4.state),loc4.county) bill_State
       , loc4.postal_code bill_postal_code
       , terr_bill.territory_short_name bill_country
       , to_char(zm.note_txt) note_txt
       , (
                select
                       hou.name
                from   inv_org_parameters iop
                     , hr_organization_v hou
                where  wdd.organization_id = iop.organization_id
                AND    iop.business_unit_id = hou.organization_id (+)
                AND    hou.classification_code(+) = 'FUN_BUSINESS_UNIT') business_unit
       ,
         CASE
         WHEN
           (
                  select
                         hou.name
                  from   inv_org_parameters iop
                       , hr_organization_v hou
                  where  wdd.organization_id = iop.organization_id
                         AND iop.business_unit_id = hou.organization_id (+)
                         AND hou.classification_code(+) = 'FUN_BUSINESS_UNIT') IN ( 'AU Government Solutions'
                                                                                  , 'GB Government Solutions' )
         THEN
           'Y'
         ELSE
           'N'
         END buflag
       , loc.country origin
       , ship_to_party.jgzz_fiscal_code ship_cust_tax
       , bill_to_party.jgzz_fiscal_code bill_cust_tax
       , (
                  select
                           flv.meaning
                  from     fnd_lookups flv
                  where    flv.lookup_code = wnd.fob_code
                  AND      flv.lookup_type = 'FOB'
                  group by flv.meaning) FOB
       , (
                select
                       attribute1
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id) hs_code
       , (
                select
                       iop.organization_name
                from   inv_organization_definitions_v iop
                where  wdd.organization_id = iop.organization_id ) org_name
       , reg.registration_number
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_number
       , (
                select
                       description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_Desc
       , wdd.SHIP_TO_LOCATION_TYPE
       , STL.LE_NAME TO_LE
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code REP_REGISTRATION_NUMBER --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name
from     wsh_new_deliveries wnd
       , wsh_delivery_assignments wda
       , wsh_delivery_details wdd
       , hr_locations_all_f loc
       , hr_locations loc1
       , hr_locations_all_f loc_whse
         -- , egp_categories_b mc
         -- , egp_item_categories mic
         -- , egp_default_category_sets mdc
       , fnd_territories_TL terr_to
       , fnd_territories_TL terr_from
       , fnd_territories_TL terr_whse
       , fnd_territories_vl ftv_LE
       , inv_units_of_measure_vl iuom
       , inv_units_of_measure_vl iuom2
       , inv_units_of_measure_vl iuom3
       , inv_units_of_measure_vl iuom4
       , RCV_SUPPLIER_RETURN_LINES urtvl
       , RCV_SUPPLIER_RETURN_HEADERS urtv
       , (
                select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is null
                
                union
                
                select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is not null) doo_prices
       , hz_parties sold_to_party
       , wsh_shipping_parameters wsp
       , HR_ALL_ORGANIZATION_UNITS_F HOU
       , XLE_REGISTRATIONS reg
       , HZ_LOCATIONS loc3
       , inv_org_parameters iop
       , hz_locations loc4
       , fnd_territories_TL terr_bill
       , zmm_notes zm
       , hz_parties ship_to_party
       , hz_parties bill_to_party
       , egp_system_items_vl item --added on 05/12/25
       , inv_transfer_order_headers toh --added on 05/12/25
       , hr_locations toh_loc1 --added on 05/12/25
       , SHIP_TO_LE STL
       , Header_DFF HD --added on 20/1/26
       , hz_party_sites ship_to_site
       , hz_cust_accounts hca
where    wdd.SHIP_TO_LOCATION_TYPE = 'I'
AND      toh.HEADER_ID= STL.HEADER_ID(+)
AND      wnd.delivery_id = wda.delivery_id
AND      (
           wdd.requested_quantity > 0
           OR wdd.released_status != 'D')
AND      wdd.delivery_detail_id = wda.delivery_detail_id
AND      wda.delivery_id is not null
AND      wnd.weight_uom_code = iuom.uom_code (+)
AND      wdd.requested_quantity_uom = iuom2.uom_code
AND      wdd.src_requested_quantity_uom = iuom3.uom_code (+)
AND      wdd.requested_quantity_uom2 = iuom4.uom_code (+)
AND      wdd.ship_from_location_id = loc.location_id (+)
AND      loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      wdd.ship_to_location_id = loc1.location_id
         -- AND wdd.organization_id = mic.organization_id
         -- AND wdd.inventory_item_id = mic.inventory_item_id
AND      loc.country = terr_from.territory_code(+)
AND      loc1.country = terr_to.territory_code(+)
AND      decode(loc.country
              , null, userenv('LANG')
              , terr_from.language) = userenv('LANG')
AND --Bugfix 6524448
         decode(loc1.country
              , null, userenv('LANG')
              , terr_to.language) = userenv('LANG')
         -- AND --Bugfix 6524448
         -- mic.category_id = mc.category_id
         -- AND mic.category_set_id = mdc.category_set_id
         -- AND mdc.functional_area_id = 7
AND      doo_prices.delivery_detail_id(+) = wdd.delivery_detail_id
AND      sold_to_party.party_id = wdd.sold_to_party_id
AND      wnd.organization_id = wsp.organization_id
AND      wdd.organization_id = HOU.ORGANIZATION_ID
AND      hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled, sysdate))
AND      loc_whse.effective_start_date (+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc_whse.effective_end_date (+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      hou.location_id = loc_whse.location_id
AND      loc_whse.country = terr_whse.territory_code(+)
AND      decode(loc_whse.country
              , null, userenv('LANG')
              , terr_whse.language) = userenv('LANG')
AND      reg.location_id = loc3.location_id
AND      LOC3.country= ftv_LE.territory_code(+)
AND      iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
AND      iop.organization_id = wnd.organization_id
AND      reg.source_table = 'XLE_ENTITY_PROFILES'
AND      reg.identifying_flag = 'Y'
AND      wdd.sales_order_number = urtv.supplier_return_number (+)
AND      urtv.supplier_return_header_id = urtvl.supplier_return_header_id (+)
AND      wdd.source_line_number = urtvl.supplier_return_line_number (+)
AND      wdd.bill_to_location_id = loc4.location_id (+)
AND      loc4.country = terr_bill.territory_code(+)
AND      decode(loc4.country
              , null, userenv('LANG')
              , terr_bill.language) = userenv('LANG')
AND --Bugfix 6524448
         to_char(wnd.delivery_id) = zm.source_object_uid (+)
AND      zm.note_type_code(+) = 'SHIPPING_MARKS'
AND      wdd.ship_to_party_id = ship_to_party.party_id(+)
AND      wdd.SHIP_TO_PARTY_SITE_ID = ship_to_site.PARTY_SITE_ID(+)
AND      ship_to_party.PARTY_ID = ship_to_site.PARTY_ID(+)
AND      wdd.bill_to_party_id = bill_to_party.party_id(+)
AND      item.inventory_item_id = wdd.Inventory_item_id -- added on 05/12/25
AND      item.organization_id=wdd.organization_id -- added on 05/12/25
AND      wdd.SOURCE_HEADER_NUMBER = toh.HEADER_NUMBER( +)-- added on 05/12/25
AND      wdd.ship_to_location_id = toh_loc1.location_id(+) -- added on 05/12/25
AND      wdd.sales_order_number = HD.order_number (+) -- added on 20/1/26
AND      wdd.bill_to_party_id= hca.party_id(+)
         &LP_DELIVERY_ID
         &LP_FREIGHT_CODE
         &LP_ORGANIZATION_ID
         &LP_DATE_RANGE
         &LP_REPORT_CONTEXT_CLAUSE
group by wnd.delivery_id
       , to_char(wnd.delivery_id)
       , wnd.source_line_type
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code)
       , wnd.carrier_id
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure
       , wnd.number_of_lpn
       , loc.country
       , loc.address_line_1
       , loc.address_line_2
       , loc.address_line_3
       , loc.address_line_4
       , loc.derived_locale
         ||' '
         ||loc.postal_code
       , terr_from.territory_short_name
       , loc1.address_line_1
       , loc1.address_line_2
       , loc1.address_line_3
       , loc1.address_line_4
       , loc1.derived_locale
         ||' '
         ||loc1.postal_code
       , terr_to.territory_short_name
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
       , sold_to_party.jgzz_fiscal_code
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-')
         -- , mc.description
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , wdd.requested_quantity
       , wdd.src_requested_quantity
       , wdd.requested_quantity_uom
       , iuom2.unit_of_measure
       , wdd.cust_po_number
       , wdd.sales_order_number
       , wdd.source_header_number
       , wdd.source_header_id
       , to_char(wdd.source_header_id)
       , wdd.source_line_id
       , to_char(wdd.source_line_id)
       , wdd.sold_to_party_id
       , wdd.ship_to_party_id
       , wdd.ship_to_contact_id
       , wdd.src_requested_quantity_uom
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , iuom3.unit_of_measure
       , wdd.item_description
       , wnd.attribute1
       , wnd.attribute2
       , wnd.attribute3
       , wnd.attribute4
       , wnd.attribute5
       , wnd.attribute6
       , wnd.attribute7
       , wnd.attribute8
       , wnd.attribute9
       , wnd.attribute10
       , wnd.attribute11
       , wnd.attribute12
       , wnd.attribute13
       , wnd.attribute14
       , wnd.attribute15
       , wnd.attribute16
       , wnd.attribute17
       , wnd.attribute18
       , wnd.attribute19
       , wnd.attribute20
       , wnd.attribute_date1
       , wnd.attribute_date2
       , wnd.attribute_date3
       , wnd.attribute_date4
       , wnd.attribute_date5
       , wnd.attribute_timestamp1
       , wnd.attribute_timestamp2
       , wnd.attribute_timestamp3
       , wnd.attribute_timestamp4
       , wnd.attribute_timestamp5
       , wnd.attribute_number1
       , wnd.attribute_number2
       , wnd.attribute_number3
       , wnd.attribute_number4
       , wnd.attribute_number5
       , wnd.attribute_number6
       , wnd.attribute_number7
       , wnd.attribute_number8
       , wnd.attribute_number9
       , wnd.attribute_number10
       , wdd.requested_quantity2
       , wdd.requested_quantity_uom2
       , iuom4.unit_of_measure
       , wnd.port_of_loading
       , wnd.port_of_discharge
       , wnd.waybill
       , wdd.delivery_detail_id
       , to_char(wdd.delivery_detail_id)
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wdd.end_assembly_item_number
       , wnd.rcv_shipment_num
       , nvl(wnd.actual_ship_date,wnd.confirm_date)
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99))
       , loc_whse.address_line_1
       , loc_whse.address_line_2
       , loc_whse.address_line_3
       , loc_whse.address_line_4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code
       , terr_whse.territory_short_name
       , loc.town_or_city
       , loc.postal_code
       , nvl(nvl(loc.region_2,loc.region_3),loc.region_1)
       , loc1.town_or_city
       , loc1.postal_code
       , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1)
       , reg.registered_name
       , loc3.address1
       , loc3.address2
       , loc3.address3
       , loc3.address4
       , loc3.city
       , ftv_LE.territory_short_name
       , nvl(nvl(loc3.province,loc3.state),loc3.county)
       , loc3.postal_code
       , iop.legal_entity_id
       , urtvl.vendor_item_num
       , urtv.ONE_TIME_SHIP_TO_ADDRESS
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , loc4.address1
       , loc4.address2
       , loc4.address3
       , loc4.address4
       , (loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code)
       , loc4.city
       , nvl(nvl(loc4.province,loc4.state),loc4.county)
       , loc4.postal_code
       , terr_bill.territory_short_name
       , to_char(zm.note_txt)
       , ship_to_party.jgzz_fiscal_code
       , bill_to_party.jgzz_fiscal_code
       , wnd.fob_code
       , reg.registration_number
       , wdd.SHIP_TO_LOCATION_TYPE
       , STL.LE_NAME
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name

UNION

select
         wnd.delivery_id delivery_id3
       , to_char(wnd.delivery_id) delivery_id_chr
       , to_char(wnd.initial_pickup_date, 'YYYY-MM-DD') ship_date
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code) currency_code
       , wnd.carrier_id ship_via
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure weight_uom
       , wnd.number_of_lpn num_lpn
       , loc.country country_of_origin
       , loc.address1 from_addr1
       , loc.address2 from_addr2
       , loc.address3 from_addr3
       , loc.address4 from_addr4
       , loc.city
         ||', '
         ||nvl(nvl(loc.province,loc.state),loc.county)
         ||' '
         ||loc.postal_code from_city_state
       , terr_from.territory_short_name from_country
       , loc1.address_line_1 to_addr1
       , loc1.address_line_2 to_addr2
       , loc1.address_line_3 to_addr3
       , loc1.address_line_4 to_addr4
       , loc1.derived_locale
         ||' '
         ||loc1.postal_code to_city_state
       , terr_to.territory_short_name to_country
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
         -- , mc.description description_category
       , sum( nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom,wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)) item_cost
       , sum(nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom,wdd.src_requested_quantity_uom,NVL(wdd.shipped_quantity,wdd.requested_quantity),wdd.inventory_item_id)) extended_cost
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , sum(nvl(wdd.shipped_quantity,wdd.requested_quantity)) shipped_quantity
       , wdd.requested_quantity_uom requested_quantity_uom_code
       , iuom2.unit_of_measure requested_quantity_uom
       , wdd.cust_po_number po
       , wdd.sales_order_number order_num
       , wdd.source_header_number source_header_num
       , wdd.source_header_id header_id10
       , to_char(wdd.source_header_id) source_header_id_chr
       , wdd.source_line_id line_id
       , to_char(wdd.source_line_id) source_line_id_chr
       , NULL sold_to_party_id
       , NULL ship_to_contact_id
       , wdd.src_requested_quantity_uom source_uom_code
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.project_id) project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.task_id) task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('PROJECT', wdd.pjc_project_id) pjc_project_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_projects_formula('TASK', wdd.pjc_task_id) pjc_task_number
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.project_id) project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.task_id) task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('PROJECT', wdd.pjc_project_id) pjc_project_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_projectstasksname_formula('TASK', wdd.pjc_task_id) pjc_task_name
       , WSH_COMMERCIAL_INVOICE_RPT.f_inv_coo_formula(wdd.country_of_origin_code) inv_country_of_origin
       , iuom3.unit_of_measure source_uom
       , wdd.item_description item_description
       , wnd.attribute1 wnd_attribute1
       , wnd.attribute2 wnd_attribute2
       , wnd.attribute3 wnd_attribute3
       , wnd.attribute4 wnd_attribute4
       , wnd.attribute5 wnd_attribute5
       , wnd.attribute6 wnd_attribute6
       , wnd.attribute7 wnd_attribute7
       , wnd.attribute8 wnd_attribute8
       , wnd.attribute9 wnd_attribute9
       , wnd.attribute10 wnd_attribute10
       , wnd.attribute11 wnd_attribute11
       , wnd.attribute12 wnd_attribute12
       , wnd.attribute13 wnd_attribute13
       , wnd.attribute14 wnd_attribute14
       , wnd.attribute15 wnd_attribute15
       , wnd.attribute16 wnd_attribute16
       , wnd.attribute17 wnd_attribute17
       , wnd.attribute18 wnd_attribute18
       , wnd.attribute19 wnd_attribute19
       , wnd.attribute20 wnd_attribute20
       , wnd.attribute_date1 wnd_attribute_date1
       , wnd.attribute_date2 wnd_attribute_date2
       , wnd.attribute_date3 wnd_attribute_date3
       , wnd.attribute_date4 wnd_attribute_date4
       , wnd.attribute_date5 wnd_attribute_date5
       , wnd.attribute_timestamp1 wnd_attribute_timestamp1
       , wnd.attribute_timestamp2 wnd_attribute_timestamp2
       , wnd.attribute_timestamp3 wnd_attribute_timestamp3
       , wnd.attribute_timestamp4 wnd_attribute_timestamp4
       , wnd.attribute_timestamp5 wnd_attribute_timestamp5
       , wnd.attribute_number1 wnd_attribute_number1
       , wnd.attribute_number2 wnd_attribute_number2
       , wnd.attribute_number3 wnd_attribute_number3
       , wnd.attribute_number4 wnd_attribute_number4
       , wnd.attribute_number5 wnd_attribute_number5
       , wnd.attribute_number6 wnd_attribute_number6
       , wnd.attribute_number7 wnd_attribute_number7
       , wnd.attribute_number8 wnd_attribute_number8
       , wnd.attribute_number9 wnd_attribute_number9
       , wnd.attribute_number10 wnd_attribute_number10
       , wdd.requested_quantity2 secondary_req_quantity
       , wdd.requested_quantity_uom2 requested_quantity_uom2_code
       , iuom4.unit_of_measure requested_quantity_uom2
       , wnd.port_of_loading port_of_loading
       , wnd.port_of_discharge port_of_discharge
       , wnd.waybill waybill
       , wdd.delivery_detail_id delivery_detail_id10
       , to_char(wdd.delivery_detail_id) delivery_detail_id_chr
       , WSH_COMMERCIAL_INVOICE_RPT.c_ship_viaformula(wnd.delivery_id,wnd.carrier_id, wdd.organization_id) C_ship_via
       , WSH_COMMERCIAL_INVOICE_RPT.c_num_boxesformula(wnd.delivery_id,wnd.number_of_lpn) C_num_boxes
       , WSH_COMMERCIAL_INVOICE_RPT.c_data_foundformula(wnd.delivery_id) C_DATA_FOUND
       , WSH_COMMERCIAL_INVOICE_RPT.cf_customer_nameformula() CF_customer_name
       , org_units.organization_name F_SHIP_TO_CUST_NAME
       , org_units.organization_name REAL_SHIP_TO_CUST_NAME
       ,
         --                 WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.sold_to_party_id) F_SHIP_TO_CUST_NAME,
         WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr1_p CP_ship_to_addr1
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr2_p CP_ship_to_addr2
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr3_p CP_ship_to_addr3
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_addr4_p CP_ship_to_addr4
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_city_state_p CP_ship_to_city_state
       , WSH_COMMERCIAL_INVOICE_RPT.CP_ship_to_country_p CP_ship_to_country
       , NULL CF_contact_name
       ,
         --                 WSH_COMMERCIAL_INVOICE_RPT.cf_contact_nameformula(wdd.ship_to_contact_id) CF_contact_name,
         WSH_COMMERCIAL_INVOICE_RPT.cf_commodity_classformula(wdd.inventory_item_id,wdd.organization_id) CF_COMMODITY_CLASS
       , WSH_COMMERCIAL_INVOICE_RPT.c_item_dispformula(wdd.customer_item_id,wdd.inventory_item_id, wdd.organization_id, wdd.item_description) C_item_disp
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wnd.rcv_shipment_num
       , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'YYYY-MM-DD') actual_ship_date
       , wdd.end_assembly_item_number
       , (
                select
                       egp.description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.item_number = wdd.end_assembly_item_number) end_assembly_description
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_ITEM_COST
       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) DOO_EXTENDED_COST
       , SUM(NVL(doo_prices.unit_discount, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_UNIT_DISCOUNT
       , SUM(NVL(doo_prices.NET_PRICE, 0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id)) DOO_NET_COST
       , sold_to_party.jgzz_fiscal_code CUST_TAX_NUMBER
       , -- HLG - WHAT SHOULD THIS BE FOR RMA?
         WSH_COMMERCIAL_INVOICE_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(wnd.delivery_id) SHIP_TO_TAX_REG_NUMBER
       , WSH_COMMERCIAL_INVOICE_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-') signature_hash
       , 'Processado por programa certificado no.' CERTIFICATE_TEXT
       , WSH_COMMERCIAL_INVOICE_RPT.IS_QR_ENABLED() ENABLE_QR
       , WSH_COMMERCIAL_INVOICE_RPT.cf_1formula() CF_WAREHOUSE_NAME
       , WSH_COMMERCIAL_INVOICE_RPT.f_ship_to_cust_nameformula(wdd.ship_to_party_id) CF_SHIP_FROM_NAME
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99)) txn_id
       , loc_whse.address_line_1 warehouse_addr1
       , loc_whse.address_line_2 warehouse_addr2
       , loc_whse.address_line_3 warehouse_addr3
       , loc_whse.address_line_4 warehouse_addr4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code warehouse_city
       , terr_whse.territory_short_name warehouse_country
       , NULL warehouse_tax_id
       , wnd.source_line_type wnd_source_line_type
       , loc.city pt_from_city
       , loc.postal_code pt_from_postal_code
       , nvl(nvl(loc.province,loc.state),loc.county) pt_from_region
       , loc1.town_or_city pt_to_city
       , loc1.postal_code pt_to_postal_code
       , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1) pt_to_region
       , reg.registered_name le_registered_name
       , loc3.address1 le_addr1
       , loc3.address2 le_addr2
       , loc3.address3 le_addr3
       , loc3.address4 le_addr4
       , loc3.city le_city
       , ftv_LE.territory_short_name le_country
       , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
       , loc3.postal_code le_postal_code
       , NULL supplier_item_number
       , NULL one_time_ship_to_location
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.original_item_id
                and    wdd.original_item_id is not null) original_item_number
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , null container_number
       , loc4.address1 bill_addr1
       , loc4.address2 bill_addr2
       , loc4.address3 bill_addr3
       , loc4.address4 bill_addr4
       , loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code bill_city_Concat
       , loc4.city Bill_City
       , nvl(nvl(loc4.province,loc4.state),loc4.county) bill_State
       , loc4.postal_code bill_postal_code
       , terr_bill.territory_short_name bill_country
       , to_char(zm.note_txt) note_txt
       , (
                select
                       hou.name
                from   inv_org_parameters iop
                     , hr_organization_v hou
                where  wdd.organization_id = iop.organization_id
                AND    iop.business_unit_id = hou.organization_id (+)
                AND    hou.classification_code(+) = 'FUN_BUSINESS_UNIT') business_unit
       ,
         CASE
         WHEN
           (
                  select
                         hou.name
                  from   inv_org_parameters iop
                       , hr_organization_v hou
                  where  wdd.organization_id = iop.organization_id
                         AND iop.business_unit_id = hou.organization_id (+)
                         AND hou.classification_code(+) = 'FUN_BUSINESS_UNIT') IN ( 'AU Government Solutions'
                                                                                  , 'GB Government Solutions' )
         THEN
           'Y'
         ELSE
           'N'
         END buflag
       , loc.country origin
       , ship_to_party.jgzz_fiscal_code ship_cust_tax
       , bill_to_party.jgzz_fiscal_code bill_cust_tax
       , (
                  select
                           flv.meaning
                  from     fnd_lookups flv
                  where    flv.lookup_code = wnd.fob_code
                  AND      flv.lookup_type = 'FOB'
                  group by flv.meaning) FOB
       , (
                select
                       attribute1
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id) hs_code
       , (
                select
                       iop.organization_name
                from   inv_organization_definitions_v iop
                where  wdd.organization_id = iop.organization_id ) org_name
       , reg.registration_number
       , (
                select
                       item_number
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_number
       , (
                select
                       description
                from   egp_system_items_vl egp
                where  egp.organization_id = wdd.organization_id
                and    egp.inventory_item_id = wdd.inventory_item_id ) xx_item_Desc
       , wdd.SHIP_TO_LOCATION_TYPE
       , STL.LE_NAME TO_LE
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code REP_REGISTRATION_NUMBER --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name
from     wsh_new_deliveries wnd
       , wsh_delivery_assignments wda
       , wsh_delivery_details wdd
       , hr_locations_all_f loc1
       , hz_locations loc
       , hr_locations_all_f loc_whse
       , inv_organization_definitions_v org_units
         -- , egp_categories_b mc
         -- , egp_item_categories mic
         -- , egp_default_category_sets mdc
       , fnd_territories_TL terr_to
       , fnd_territories_TL terr_from
       , fnd_territories_TL terr_whse
       , fnd_territories_vl ftv_LE
       , inv_units_of_measure_vl iuom
       , inv_units_of_measure_vl iuom2
       , inv_units_of_measure_vl iuom3
       , inv_units_of_measure_vl iuom4
       , RCV_SUPPLIER_RETURN_LINES urtvl
       , RCV_SUPPLIER_RETURN_HEADERS urtv
       , (
                select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is null
                
                union
                
                select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , ListDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is not null) doo_prices
       , hz_parties sold_to_party
       , wsh_shipping_parameters wsp
       , HR_ALL_ORGANIZATION_UNITS_F HOU
       , XLE_REGISTRATIONS reg
       , HZ_LOCATIONS loc3
       , inv_org_parameters iop
       , hz_locations loc4
       , fnd_territories_TL terr_bill
       , zmm_notes zm
       , hz_parties ship_to_party
       , hz_parties bill_to_party
       , egp_system_items_vl item --added on 05/12/25
       , inv_transfer_order_headers toh --added on 05/12/25
       , hr_locations toh_loc1 --added on 05/12/25
       , SHIP_TO_LE STL
       , Header_DFF HD --added on 20/1/26
       , hz_party_sites ship_to_site
       , hz_cust_accounts HCA
where    wnd.source_line_type = 'RMA'
AND      toh.HEADER_ID= STL.HEADER_ID(+)
AND      wnd.delivery_id = wda.delivery_id
AND      (
           wdd.requested_quantity > 0
           OR wdd.released_status != 'D')
AND      wdd.delivery_detail_id = wda.delivery_detail_id
AND      wda.delivery_id is not null
AND      wnd.weight_uom_code = iuom.uom_code (+)
AND      wdd.requested_quantity_uom = iuom2.uom_code
AND      wdd.src_requested_quantity_uom = iuom3.uom_code (+)
AND      wdd.requested_quantity_uom2 = iuom4.uom_code (+)
AND      wdd.ship_to_location_id = loc.location_id (+)
AND      wdd.ship_from_location_id = loc1.location_id
AND      loc1.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc1.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
         -- AND wdd.organization_id = mic.organization_id
         -- AND wdd.inventory_item_id = mic.inventory_item_id
AND      loc.country = terr_from.territory_code(+)
AND      loc1.country = terr_to.territory_code(+)
AND      decode(loc.country
              , null, userenv('LANG')
              , terr_from.language) = userenv('LANG')
AND --Bugfix 6524448
         decode(loc1.country
              , null, userenv('LANG')
              , terr_to.language) = userenv('LANG')
AND --Bugfix 6524448
         wnd.organization_id = org_units.organization_id
         -- AND mic.category_id = mc.category_id
         -- AND mic.category_set_id = mdc.category_set_id
         -- AND mdc.functional_area_id = 7
AND      doo_prices.delivery_detail_id(+) = wdd.delivery_detail_id
AND      sold_to_party.party_id = wdd.sold_to_party_id
AND      wnd.organization_id = wsp.organization_id
AND      wdd.organization_id = HOU.ORGANIZATION_ID
AND      hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc_whse.effective_start_date (+) <= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      loc_whse.effective_end_date (+) >= nvl(wnd.actual_ship_date, nvl(wdd.date_scheduled,sysdate))
AND      hou.location_id = loc_whse.location_id
AND      loc_whse.country = terr_whse.territory_code(+)
AND      decode(loc_whse.country
              , null, userenv('LANG')
              , terr_whse.language) = userenv('LANG')
AND      reg.location_id = loc3.location_id
AND      LOC3.country= ftv_LE.territory_code(+)
AND      iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
AND      iop.organization_id = wnd.organization_id
AND      reg.source_table = 'XLE_ENTITY_PROFILES'
AND      reg.identifying_flag = 'Y'
AND      wdd.bill_to_location_id = loc4.location_id (+)
AND      loc4.country = terr_bill.territory_code(+)
AND      decode(loc4.country
              , null, userenv('LANG')
              , terr_bill.language) = userenv('LANG')
AND --Bugfix 6524448
         to_char(wnd.delivery_id) = zm.source_object_uid (+)
AND      zm.note_type_code(+) = 'SHIPPING_MARKS'
AND      wdd.ship_to_party_id = ship_to_party.party_id(+)
AND      wdd.SHIP_TO_PARTY_SITE_ID = ship_to_site.PARTY_SITE_ID(+)
AND      ship_to_party.PARTY_ID = ship_to_site.PARTY_ID(+)
AND      wdd.bill_to_party_id = bill_to_party.party_id(+)
AND      item.inventory_item_id = wdd.Inventory_item_id -- added on 05/12/25
AND      item.organization_id=wdd.organization_id -- added on 05/12/25
AND      wdd.SOURCE_HEADER_NUMBER = toh.HEADER_NUMBER( +)-- added on 05/12/25
AND      wdd.ship_to_location_id = toh_loc1.location_id(+) -- added on 05/12/25
AND      wdd.sales_order_number = HD.order_number (+) -- added on 20/1/26
AND      wdd.bill_to_party_id= hca.party_id(+)
         &LP_DELIVERY_ID
         &LP_FREIGHT_CODE
         &LP_ORGANIZATION_ID
         &LP_DATE_RANGE
         &LP_REPORT_CONTEXT_CLAUSE
group by wnd.delivery_id
       , to_char(wnd.delivery_id)
       , wnd.source_line_type
       , wnd.initial_pickup_date
       , nvl(wnd.currency_code, wdd.currency_code)
       , wnd.carrier_id
       , wnd.gross_weight
       , wnd.weight_uom_code
       , iuom.unit_of_measure
       , wnd.number_of_lpn
       , loc.country
       , loc.address1
       , loc.address2
       , loc.address3
       , loc.address4
       , loc.city
         ||', '
         ||nvl(nvl(loc.province,loc.state),loc.county)
         ||' '
         ||loc.postal_code
       , terr_from.territory_short_name
       , loc1.address_line_1
       , loc1.address_line_2
       , loc1.address_line_3
       , loc1.address_line_4
       , loc1.derived_locale
         ||' '
         ||loc1.postal_code
       , terr_to.territory_short_name
       , wnd.commercial_invoice_number
       , wnd.commercial_invoice_seq_id
       , wnd.commercial_invoice_signature
       , wnd.gross_amount
       , wnd.net_amount
       , wnd.certificate_number
       , wnd.commercial_inv_qr_code_text
       , wnd.key_version
       , wnd.confirm_date
       , sold_to_party.jgzz_fiscal_code
       , NVL(substr(wnd.commercial_invoice_signature, 1,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 11,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 21,1), '-')
         ||NVL(substr(wnd.commercial_invoice_signature, 31,1), '-')
         -- , mc.description
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, 1, wdd.inventory_item_id)
       , nvl(wdd.unit_price,0) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, wdd.src_requested_quantity_uom, NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)
       , wdd.organization_id
       , wdd.inventory_item_id
       , wdd.customer_item_id
       , wdd.requested_quantity
       , wdd.src_requested_quantity
       , wdd.requested_quantity_uom
       , iuom2.unit_of_measure
       , wdd.cust_po_number
       , wdd.sales_order_number
       , wdd.source_header_number
       , wdd.source_header_id
       , to_char(wdd.source_header_id)
       , wdd.source_line_id
       , to_char(wdd.source_line_id)
       , wdd.sold_to_party_id
       , wdd.ship_to_party_id
       , wdd.ship_to_contact_id
       , wdd.src_requested_quantity_uom
       , wdd.pjc_project_id
       , wdd.pjc_task_id
       , wdd.project_id
       , wdd.task_id
       , wdd.country_of_origin_code
       , iuom3.unit_of_measure
       , wdd.item_description
       , wnd.attribute1
       , wnd.attribute2
       , wnd.attribute3
       , wnd.attribute4
       , wnd.attribute5
       , wnd.attribute6
       , wnd.attribute7
       , wnd.attribute8
       , wnd.attribute9
       , wnd.attribute10
       , wnd.attribute11
       , wnd.attribute12
       , wnd.attribute13
       , wnd.attribute14
       , wnd.attribute15
       , wnd.attribute16
       , wnd.attribute17
       , wnd.attribute18
       , wnd.attribute19
       , wnd.attribute20
       , wnd.attribute_date1
       , wnd.attribute_date2
       , wnd.attribute_date3
       , wnd.attribute_date4
       , wnd.attribute_date5
       , wnd.attribute_timestamp1
       , wnd.attribute_timestamp2
       , wnd.attribute_timestamp3
       , wnd.attribute_timestamp4
       , wnd.attribute_timestamp5
       , wnd.attribute_number1
       , wnd.attribute_number2
       , wnd.attribute_number3
       , wnd.attribute_number4
       , wnd.attribute_number5
       , wnd.attribute_number6
       , wnd.attribute_number7
       , wnd.attribute_number8
       , wnd.attribute_number9
       , wnd.attribute_number10
       , wdd.requested_quantity2
       , wdd.requested_quantity_uom2
       , iuom4.unit_of_measure
       , wnd.port_of_loading
       , wnd.port_of_discharge
       , wnd.waybill
       , wdd.delivery_detail_id
       , to_char(wdd.delivery_detail_id)
       , wdd.source_line_type
       , wdd.source_line_number
       , wdd.source_shipment_id
       , wdd.source_shipment_number
       , wdd.sales_order_line_number
       , wdd.sales_order_shipment_number
       , wdd.end_assembly_item_number
       , wnd.rcv_shipment_num
       , nvl(wnd.actual_ship_date,wnd.confirm_date)
       , org_units.organization_name
       , wdd.ship_to_party_id
       , nvl(wdd.transaction_id,nvl(wdd.transaction_temp_id,-99))
       , loc_whse.address_line_1
       , loc_whse.address_line_2
       , loc_whse.address_line_3
       , loc_whse.address_line_4
       , loc_whse.derived_locale
         ||' '
         ||loc_whse.postal_code
       , terr_whse.territory_short_name
       , loc.city
       , loc.postal_code
       , nvl(nvl(loc.province,loc.state),loc.county)
       , loc1.town_or_city
       , loc1.postal_code
       , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1)
       , reg.registered_name
       , loc3.address1
       , loc3.address2
       , loc3.address3
       , loc3.address4
       , loc3.city
       , ftv_LE.territory_short_name
       , nvl(nvl(loc3.province,loc3.state),loc3.county)
       , loc3.postal_code
       , iop.legal_entity_id
       , urtvl.vendor_item_num
       , urtv.ONE_TIME_SHIP_TO_ADDRESS
       , wdd.allow_item_substitution_flag
       , wdd.original_item_id
       , wdd.original_delivery_detail_id
       , wdd.new_source_shipment_id
       , wdd.new_source_shipment_number
       , wnd.commercial_inv_atcud
       , loc4.address1
       , loc4.address2
       , loc4.address3
       , loc4.address4
       , (loc4.city
         ||', '
         ||nvl(nvl(loc4.province,loc4.state),loc4.county)
         ||' '
         ||loc4.postal_code)
       , loc4.city
       , nvl(nvl(loc4.province,loc4.state),loc4.county)
       , loc4.postal_code
       , terr_bill.territory_short_name
       , to_char(zm.note_txt)
       , ship_to_party.jgzz_fiscal_code
       , bill_to_party.jgzz_fiscal_code
       , wnd.fob_code
       , reg.registration_number
       , STL.LE_NAME
       , wdd.SHIP_TO_LOCATION_TYPE
       , HD.ShipTo_EIN --added on 20/1/26
       , bill_to_party.jgzz_fiscal_code --added on 20/1/26
       , ship_to_site.Party_Site_Name
       , hca.account_name
  &LP_ORDER_BY_CLAUSE