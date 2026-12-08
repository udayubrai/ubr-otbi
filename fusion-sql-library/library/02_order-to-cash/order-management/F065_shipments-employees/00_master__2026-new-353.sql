-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, FND_LOOKUPS, HR_ORGANIZATION_UNITS_F_TL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS
-- PARAMS  : :C_Q1_DELIVERY_ID, :NUM_LPN, :P_FREIGHT_CODE, :P_REPORT_CONTEXT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 353.sql (last saved 2026-11-13)
-- FAMILY  : F065 (master)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Packing Slip Report Data Model	                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 23 Oct 2025    		| Uday Bhasker      | Added FOB Meaning from FND LOOKUP 				 			|
| 24 Oct 2025    		| Uday Bhasker      | Added LE Registraion NUMBER		 				 			|
*===========================================================================================================*
*/

(
       SELECT
              wnd.delivery_id c_q2_delivery_id
            , DECODE(wnd.packing_slip_status
                   , null, SYSDATE
                   , 'D', SYSDATE
                   , 'C',SYSDATE
                   , 'F', NVL (wnd.actual_ship_date,wnd.initial_pickup_date)) c_pack_slip_date
            , wnd.packing_slip_number c_pack_slip_num
            , wnd.initial_pickup_date c_ship_date
            , wnd.organization_id c_del_org_id
            , wnd.delivery_name c_delivery_name
            , wnd.freight_terms_code c_freight_terms_code
            , wnd.fob_code c_fob_code
            , wnd.ship_method_code c_ship_method
            , wnd.waybill c_waybill
            , WSH_PACKING_LIST_RPT.cf_transport_reasonformula(wnd.reason_of_transport) c_reason
            , wnd.description c_external_aspect
            , wnd.gross_weight c_gross_weight
            , wnd.net_weight c_net_weight
            , wnd.weight_uom_code c_weight_uom_code
            , iuom.unit_of_measure c_weight_uom
            , wnd.volume c_volume
            , wnd.volume_uom_code c_volume_uom_code
            , iuom2.unit_of_measure c_volume_uom
            , wnd.additional_shipment_info c_additional_info
            , wnd.ship_to_party_id c_del_customer_id
            , decode (wnd.source_line_type
                    , 'RMA',WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula (wnd.sold_to_party_id)
                    , decode (wnd.source_line_type
                            , 'DROP_SHIP',poz.vendor_name
                            , org_units.organization_name)) c_from_location
            , decode(wnd.source_line_type
                   , 'RMA',loc1.address1
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',loc_vendor.address1
                           , loc.address_line_1)) c_from_address_1
            , decode(wnd.source_line_type
                   , 'RMA',loc1.address2
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',loc_vendor.address2
                           , loc.address_line_2)) c_from_address_2
            , decode(wnd.source_line_type
                   , 'RMA',loc1.address3
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',loc_vendor.address3
                           , loc.address_line_3)) c_from_address_3
            , decode(wnd.source_line_type
                   , 'RMA',loc1.city
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',loc_vendor.city
                           , loc.town_or_city)) c_from_city
            , decode(wnd.source_line_type
                   , 'RMA',nvl(nvl (loc1.province,loc1.state),loc1.county)
                   , decode(wnd.source_line_type
                          , 'DROP_SHIP',nvl(nvl (loc_vendor.province,loc_vendor.state),loc_vendor.county)
                          , nvl(nvl (loc.region_2,loc.region_3),loc.region_1))) c_from_region
            , decode(wnd.source_line_type
                   , 'RMA',loc1.postal_code
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',loc_vendor.postal_code
                           , loc.postal_code)) c_from_postal_code
            , decode(wnd.source_line_type
                   , 'RMA',terr_to.territory_short_name
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',terr_vendor.territory_short_name
                           , terr_from.territory_short_name)) c_from_country
            , decode(wnd.source_line_type
                   , 'RMA',terr_to.territory_code
                   , decode (wnd.source_line_type
                           , 'DROP_SHIP',terr_vendor.territory_code
                           , terr_from.territory_code)) c_from_country_code
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA(decode(wnd.source_line_type
                                                              , 'RMA',loc.address_line_1
                                                              , loc1.address1),:P_REPORT_CONTEXT) c_to_address_1
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(decode(wnd.source_line_type
                                                                , 'RMA',loc.address_line_2
                                                                , loc1.address2),:P_REPORT_CONTEXT,decode(wnd.source_line_type
                                                                                                        , 'RMA',loc.address_line_1
                                                                                                        , loc1.address1)) c_to_address_2
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(decode(wnd.source_line_type
                                                                , 'RMA',loc.address_line_3
                                                                , loc1.address3),:P_REPORT_CONTEXT,decode(wnd.source_line_type
                                                                                                        , 'RMA',loc.address_line_1
                                                                                                        , loc1.address1)) c_to_address_3
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(decode(wnd.source_line_type
                                                                , 'RMA',loc.address_line_4
                                                                , loc1.address4),:P_REPORT_CONTEXT,decode(wnd.source_line_type
                                                                                                        , 'RMA',loc.address_line_1
                                                                                                        , loc1.address1)) c_to_address_4
            , decode(wnd.source_line_type
                   , 'RMA',loc.town_or_city
                   , loc1.city) c_to_city
            , decode(wnd.source_line_type
                   , 'RMA',nvl(nvl (loc.region_2,loc.region_3),loc.region_1)
                   , nvl(nvl(loc1.province,loc1.state),loc1.county)) c_to_region
            , decode(wnd.source_line_type
                   , 'RMA',loc.postal_code
                   , loc1.postal_code) c_to_postal_code
            , decode (wnd.source_line_type
                    , 'RMA',terr_from.territory_short_name
                    , terr_to.territory_short_name) c_to_country
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA(WSH_PACKING_LIST_RPT.F_BILL_TO_CUST_NAME1FORMULA(bill_to.delivery_detail_id),:P_REPORT_CONTEXT) c_cust_name
            , WSH_PACKING_LIST_RPT.CF_TAX_REG_NUM_FORMULA(bill_to.bill_to_party_id, bill_to.bill_to_party_site_id) c_cust_tax
            , WSH_PACKING_LIST_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(ship_to.ship_to_party_id, ship_to.ship_to_party_site_id, wnd.delivery_id, wnd.source_line_type) c_ship_to_cust_tax
            , WSH_PACKING_LIST_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA(loc2.address1,:P_REPORT_CONTEXT) c_bill_address_1
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(loc2.address2,:P_REPORT_CONTEXT,loc2.address1) c_bill_address_2
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(loc2.address3,:P_REPORT_CONTEXT,loc2.address1) c_bill_address_3
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA_2(loc2.address4,:P_REPORT_CONTEXT,loc2.address1) c_bill_address_4
            , loc2.city c_bill_city
            , nvl(nvl(loc2.province,loc2.state),loc2.county) c_bill_region
            , loc2.postal_code c_bill_postal_code
            , terr_bill.territory_short_name c_bill_country
            , to_char(wnd.delivery_id) c_q2_del_chr
            , to_char(wnd.initial_pickup_date ,'DD-MON-YYYY HH24:MI:SS') c_ship_date_time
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
            , wnd.carrier_id wnd_carrier_id
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_to_addr_2formula (loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula (loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name))
                   , decode(wnd.source_line_type
                          , 'DROP_SHIP',(WSH_PACKING_LIST_RPT.cf_to_addr_2formula (loc_vendor.address2,loc_vendor.address3,loc_vendor.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc_vendor.city,loc_vendor.postal_code,nvl (nvl (loc_vendor.province,loc_vendor.state),loc_vendor.county)),terr_vendor.territory_short_name))
                          , (WSH_PACKING_LIST_RPT.cf_from_addr_2formula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name)))) CF_FROM_ADDR_2
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_to_addr_3formula (loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula (loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name))
                   , decode(wnd.source_line_type
                          , 'DROP_SHIP',(WSH_PACKING_LIST_RPT.cf_to_addr_3formula (loc_vendor.address2,loc_vendor.address3,loc_vendor.address4,WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc_vendor.city,loc_vendor.postal_code,nvl(nvl (loc_vendor.province,loc_vendor.state),loc_vendor.county)),terr_vendor.territory_short_name))
                          , (WSH_PACKING_LIST_RPT.cf_from_addr3formula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name)))) CF_FROM_ADDR_3
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_to_cityformula (loc1.address2, loc1.address3,WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name, loc1.address4))
                   , decode(wnd.source_line_type
                          , 'DROP_SHIP', (WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc_vendor.city, loc_vendor.postal_code, nvl ( nvl ( loc_vendor.province , loc_vendor.state ) , loc_vendor.county )))
                          , (WSH_PACKING_LIST_RPT.cf_from_cityformula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name)))) CF_FROM_CITY
            , WSH_PACKING_LIST_RPT.cf_bill_addr_4formula (WSH_PACKING_LIST_RPT.cf_bill_city_state_zipformula(loc2.city, loc2.postal_code, nvl ( nvl ( loc2.province , loc2.state ) , loc2.county )), terr_bill.territory_short_name, loc2.address2, loc2.address3, loc2.address4) CF_BILL_ADDR_4
            , WSH_PACKING_LIST_RPT.cf_bill_addr_2formula(loc2.address2, loc2.address3, loc2.address4, WSH_PACKING_LIST_RPT.cf_bill_city_state_zipformula(loc2.city, loc2.postal_code, nvl ( nvl ( loc2.province , loc2.state ) , loc2.county )), terr_bill.territory_short_name) CF_BILL_ADDR_2
            , WSH_PACKING_LIST_RPT.cf_bill_addr_3formula(loc2.address2, loc2.address3, loc2.address4, WSH_PACKING_LIST_RPT.cf_bill_city_state_zipformula(loc2.city, loc2.postal_code, nvl ( nvl ( loc2.province , loc2.state ) , loc2.county )), terr_bill.territory_short_name) CF_BILL_ADDR_3
            , WSH_PACKING_LIST_RPT.cf_bill_cityformula(loc2.address2, loc2.address3,WSH_PACKING_LIST_RPT.cf_bill_city_state_zipformula(loc2.city, loc2.postal_code, nvl ( nvl ( loc2.province , loc2.state ) , loc2.county )), terr_bill.territory_short_name, loc2.address4) CF_BILL_CITY
            , WSH_PACKING_LIST_RPT.cf_bill_city_state_zipformula(loc2.city, loc2.postal_code, nvl ( nvl ( loc2.province , loc2.state ) , loc2.county )) CF_BILL_CITY_STATE_ZIP
            , decode(wnd.source_line_type
                   , 'RMA',NULL
                   , (WSH_PACKING_LIST_RPT.cf_to_addr_4formula (WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name, loc1.address2, loc1.address3, loc1.address4))) CF_TO_ADDR_4
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_from_addr_2formula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name))
                   , (WSH_PACKING_LIST_RPT.cf_to_addr_2formula (loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula (loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name))) CF_TO_ADDR_2
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_from_addr3formula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name))
                   , (WSH_PACKING_LIST_RPT.cf_to_addr_3formula (loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula (loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name))) CF_TO_ADDR_3
            , decode(wnd.source_line_type
                   , 'RMA',(WSH_PACKING_LIST_RPT.cf_from_cityformula (loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula (loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name))
                   , (WSH_PACKING_LIST_RPT.cf_to_cityformula (loc1.address2, loc1.address3,WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name, loc1.address4))) CF_TO_CITY
            , WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )) CF_TO_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_freight_carrierformula(wnd.ship_method_code, wnd.organization_id, wnd.delivery_id) CF_FREIGHT_CARRIER
            , WSH_PACKING_LIST_RPT.cf_freight_termsformula(wnd.freight_terms_code) CF_FREIGHT_TERMS
            , WSH_PACKING_LIST_RPT.cf_num_of_lpnsformula(:C_Q1_DELIVERY_ID, :NUM_LPN) CF_NUM_OF_LPNS
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )) CF_FROM_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_carrier_addrformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) CF_CARRIER_ADDR
            , WSH_PACKING_LIST_RPT.cf_fobformula(wnd.fob_code) CF_FOB
            , WSH_PACKING_LIST_RPT.cf_vat_reg_numformula(wnd.delivery_id, wnd.organization_id) CF_VAT_REGISTRATION_NUMBER
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA(decode (wnd.source_line_type
                                                               , 'RMA',org_units.organization_name
                                                               , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id)),:P_REPORT_CONTEXT) CF_SOLD_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.CF_ADDRESS_XX_FORMULA(decode (wnd.source_line_type
                                                               , 'RMA',org_units.organization_name
                                                               , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(SHIP_TO.ship_to_party_id)),:P_REPORT_CONTEXT) CF_SHIP_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_pack_slip_statusformula(wnd.packing_slip_status) CF_PACKING_SLIP_STATUS
            , wnd.cod_currency_code c_cod_currency_code
            , wnd.cod_amount c_cod_amount
            , DECODE( wnd.source_line_type
                    , 'RETURN_TO_VENDOR' , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id)
                    , DECODE( wnd.source_line_type
                            , 'DROP_SHIP',poz.vendor_name
                            , NULL)) CF_SUPPLIER_NAME
            , decode(wnd.source_line_type
                   , 'UNREFERENCED_SUPPLIER_RETURN',WSH_PACKING_LIST_RPT.CF_OT_SHIP_TO_LOCATION_FORMULA(wnd.delivery_id)
                   , null) ot_ship_to_location
            , wnd.packing_slip_seq_id
            , wnd.packing_slip_signature
            , wnd.certificate_number
            , wnd.packing_slip_qr_code_text
            , wnd.key_version
            , wnd.confirm_date
            , NVL(substr(wnd.packing_slip_signature, 1,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 11,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 21,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 31,1), '-') signature_hash
            , 'Processado por programa certificado no.' CERTIFICATE_TEXT
            , WSH_PACKING_LIST_RPT.IS_QR_ENABLED() ENABLE_QR
            , wnd.rcv_shipment_num
            , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'MM/dd/YYYY') actual_ship_date
            , loc_whse.address_line_1 warehousel_addr1
            , loc_whse.address_line_2 warehouse_addr2
            , loc_whse.address_line_3 warehouse_addr3
            , loc_whse.address_line_4 warehouse_addr4
            , loc_whse.derived_locale
              ||' '
              ||loc_whse.postal_code warehouse_city
            , terr_whse.territory_short_name warehouse_country
            , hoi.org_information1 warehouse_tax_id
            , WSH_PACKING_LIST_RPT.cf_bill_to_contact1formula(bill_to.contact_id,bill_to.bill_to_party_id) CF_BILL_TO_CONTACT
            , WSH_PACKING_LIST_RPT.cf_ship_to_contact1formula(wnd.delivery_id) CF_SHIP_TO_CONTACT
            , wnd.global_ATTRIBUTE_CATEGORY wnd_global_attribute_category
            , wnd.global_ATTRIBUTE_DATE1 wnd_global_attribute_date1
            , wnd.global_ATTRIBUTE_DATE2 wnd_global_attribute_date2
            , wnd.global_ATTRIBUTE_DATE3 wnd_global_attribute_date3
            , wnd.global_ATTRIBUTE_DATE4 wnd_global_attribute_date4
            , wnd.global_ATTRIBUTE_DATE5 wnd_global_attribute_date5
            , wnd.global_ATTRIBUTE_NUMBER1 wnd_global_attribute_number1
            , wnd.global_ATTRIBUTE_NUMBER2 wnd_global_attribute_number2
            , wnd.global_ATTRIBUTE_NUMBER3 wnd_global_attribute_number3
            , wnd.global_ATTRIBUTE_NUMBER4 wnd_global_attribute_number4
            , wnd.global_ATTRIBUTE_NUMBER5 wnd_global_attribute_number5
            , wnd.global_ATTRIBUTE1 wnd_global_attribute1
            , wnd.global_ATTRIBUTE2 wnd_global_attribute2
            , wnd.global_ATTRIBUTE3 wnd_global_attribute3
            , wnd.global_ATTRIBUTE4 wnd_global_attribute4
            , wnd.global_ATTRIBUTE5 wnd_global_attribute5
            , wnd.global_ATTRIBUTE6 wnd_global_attribute6
            , wnd.global_ATTRIBUTE7 wnd_global_attribute7
            , wnd.global_ATTRIBUTE8 wnd_global_attribute8
            , wnd.global_ATTRIBUTE9 wnd_global_attribute9
            , wnd.global_ATTRIBUTE10 wnd_global_attribute10
            , wnd.global_ATTRIBUTE11 wnd_global_attribute11
            , wnd.global_ATTRIBUTE12 wnd_global_attribute12
            , wnd.global_ATTRIBUTE13 wnd_global_attribute13
            , wnd.global_ATTRIBUTE14 wnd_global_attribute14
            , wnd.global_ATTRIBUTE15 wnd_global_attribute15
            , wnd.global_ATTRIBUTE16 wnd_global_attribute16
            , wnd.global_ATTRIBUTE17 wnd_global_attribute17
            , wnd.global_ATTRIBUTE18 wnd_global_attribute18
            , wnd.global_ATTRIBUTE19 wnd_global_attribute19
            , wnd.global_ATTRIBUTE20 wnd_global_attribute20
            , reg.registered_name le_registered_name
            , loc3.address1 le_addr1
            , loc3.address2 le_addr2
            , loc3.address3 le_addr3
            , loc3.address4 le_addr4
            , loc3.city le_city
            , loc3.country le_country
            , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
            , loc3.postal_code le_postal_code
            , wnd.packing_slip_atcud
            , rsh.container_number container_number
            , (
                       select
                                to_char(dha.request_ship_date,'MM/dd/YYYY')
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       group by dha.request_ship_date ) requested_ship_date
            , (
                       select
                                dheb.attribute_char6
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char6 ) repair_number
            , (
                       select
                                dheb.attribute_char7
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char7 ) end_user
              /* (
              select
              hou.name
              from doo_headers_all dha
              , doo_lines_all dla
              , doo_fulfill_lines_all dfla
              , wsh_delivery_assignments wda
              , wsh_delivery_details wdd
              , hr_organization_units_f_tl hou
              where wnd.delivery_id = wda.delivery_id
              AND wda.delivery_detail_id = wdd.delivery_detail_id
              AND wdd.source_shipment_id = dfla.fulfill_line_id
              AND dfla.line_id = dla.line_id
              AND dla.header_id = dha.header_id
              AND dha.org_id = hou.organization_id
              AND hou.language='US'
              group by hou.name  ) */
            , fun.bu_name
            ,
              CASE
              WHEN
                (
                         select
                                  hou.name
                         from     doo_headers_all dha
                                , doo_lines_all dla
                                , doo_fulfill_lines_all dfla
                                , wsh_delivery_assignments wda
                                , wsh_delivery_details wdd
                                , hr_organization_units_f_tl hou
                         where    wnd.delivery_id = wda.delivery_id
                                  AND wda.delivery_detail_id = wdd.delivery_detail_id
                                  AND wdd.source_shipment_id = dfla.fulfill_line_id
                                  AND dfla.line_id = dla.line_id
                                  AND dla.header_id = dha.header_id
                                  AND dha.org_id = hou.organization_id
                                  AND hou.language='US'
                         group by hou.name ) IN ( 'AU Government Solutions'
                                                , 'GB Government Solutions' )
              THEN
                'Y'
              ELSE
                'N'
              END buflag
            , (
                     SELECT
                            FND_FOB.MEANING
                     FROM   FND_LOOKUPS FND_FOB
                     WHERE  FND_FOB.LOOKUP_TYPE = 'FOB'
                     AND    FND_FOB.LOOKUP_CODE = wnd.fob_code ) AS FOB_MEANING --(Added on 23-Oct-2025)
            , reg.registration_number --(Added on 24-Oct-2025)
            , loc_to.address1 TO_addr1
            , loc_to.address2 TO_addr2
            , loc_to.city TO_city
            , loc_to.country TO_country
            , nvl(nvl(loc_to.province,loc_to.state),loc_to.county) TO_region
            , loc_to.postal_code TO_postal_code
			, reg_TO.registered_name
       FROM   (
                     SELECT
                            wdd.bill_to_location_id bill_to_location_id
                          , wdd.delivery_detail_id delivery_detail_id
                          , wdd.bill_to_contact_id contact_id
                          , wdd.bill_to_party_id
                          , wdd.bill_to_party_site_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) BILL_TO
            , (
                     SELECT
                            wdd.ship_to_party_id ship_to_party_id
                          , wdd.ship_to_party_site_id ship_to_party_site_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) SHIP_TO
            , fnd_territories_TL terr_to
            , fnd_territories_TL terr_bill
            , fnd_territories_TL terr_from
            , fnd_territories_TL terr_vendor
            , fnd_territories_TL terr_whse
            , inv_organization_definitions_v org_units
            , hz_parties cust
            , wsh_new_deliveries wnd
            , hr_locations_all_f loc
            , hz_locations loc1
            , hz_locations loc2
            , hz_locations loc_vendor
            , hr_locations_all_f loc_whse
            , inv_units_of_measure_vl iuom
            , inv_units_of_measure_vl iuom2
            , wsh_shipping_parameters wsp
            , hr_all_organization_units_f hou
            , rcv_shipment_headers rsh
            , poz_suppliers_v poz
            , hr_organization_information hoi
            , XLE_REGISTRATIONS reg
            , HZ_LOCATIONS loc3
            , inv_org_parameters iop
            , FUN_ALL_BUSINESS_UNITS_V FUN
            , XLE_REGISTRATIONS reg_TO
            , HZ_LOCATIONS loc_to
            , inv_organization_definitions_v iop_to
       WHERE  nvl(wnd.ship_to_location_type,'E') = 'E'
       AND    wnd.source_line_type NOT IN ('OUTSIDE_PROCESSING')
       AND    loc.location_id(+) = wnd.initial_pickup_location_id
       AND    loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc1.country = terr_to.territory_code(+)
       AND    loc2.location_id(+) = BILL_TO.bill_to_location_id
       AND    loc.country = terr_from.territory_code(+)
       AND    loc2.country = terr_bill.territory_code(+)
       AND    wnd.organization_id = org_units.organization_id
       AND    loc1.location_id = wnd.ultimate_dropoff_location_id
       AND    loc_vendor.location_id (+) = wnd.initial_pickup_location_id
       AND    loc_vendor.country = terr_vendor.territory_code(+)
       AND    loc_whse.country = terr_whse.territory_code(+)
       AND    decode(loc1.country
                   , null, userenv('LANG')
                   , terr_to.language) = userenv ('LANG')
       AND    decode(loc.country
                   , null, userenv('LANG')
                   , terr_from.language) = userenv ('LANG')
       AND    decode(loc2.country
                   , null, userenv('LANG')
                   , terr_bill.language) = userenv ('LANG')
       AND    decode(loc_vendor.country
                   , null, userenv('LANG')
                   , terr_vendor.language) = userenv('LANG')
       AND    decode(loc_whse.country
                   , null, userenv('LANG')
                   , terr_whse.language) = userenv('LANG')
       AND    cust.party_id (+) = wnd.sold_to_party_id
       AND    iuom.uom_code (+) = wnd.weight_uom_code
       AND    iuom2.uom_code (+) = wnd.volume_uom_code
       AND    wnd.delivery_id=:c_q1_delivery_id
       AND    nvl(wnd.ship_method_code,'DUMMY')=nvl(:p_freight_code,nvl (wnd.ship_method_code,'DUMMY'))
       AND    wnd.organization_id = wsp.organization_id
       AND    wnd.rcv_shipment_header_id = rsh.shipment_header_id(+)
       AND    rsh.vendor_id = poz.vendor_id(+)
       AND    wnd.organization_id = hou.organization_id
       AND    hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.location_id = loc_whse.location_id
       AND    wnd.organization_id = hoi.organization_id (+)
       AND    hoi.org_information_context (+) = 'Employer Identification'
       AND    reg.location_id = loc3.location_id
       AND    iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
       AND    iop.organization_id = wnd.organization_id
       AND    IOP.BUSINESS_UNIT_ID= FUN.BU_ID
       AND    reg.source_table = 'XLE_ENTITY_PROFILES'
       AND    reg.identifying_flag = 'Y'
              -----------TO Legal Entity
       AND    reg_to.location_id(+) = loc_to.location_id
       AND    iop_to.LEGAL_ENTITY(+) = reg_to.SOURCE_ID
       AND    iop_to.location_id(+) = wnd.ultimate_dropoff_location_id
       AND    reg_to.source_table(+) = 'XLE_ENTITY_PROFILES'
       AND    reg_to.identifying_flag(+) = 'Y'
              &LP_REPORT_CONTEXT_CLAUSE )

UNION

(
       SELECT
              wnd.delivery_id c_q2_delivery_id
            , DECODE(wnd.packing_slip_status
                   , null, SYSDATE
                   , 'D', SYSDATE
                   , 'C',SYSDATE
                   , 'F', NVL (wnd.actual_ship_date,wnd.initial_pickup_date)) c_pack_slip_date
            , wnd.packing_slip_number c_pack_slip_num
            , wnd.initial_pickup_date c_ship_date
            , wnd.organization_id c_del_org_id
            , wnd.delivery_name c_delivery_name
            , wnd.freight_terms_code c_freight_terms_code
            , wnd.fob_code c_fob_code
            , wnd.ship_method_code c_ship_method
            , wnd.waybill c_waybill
            , WSH_PACKING_LIST_RPT.cf_transport_reasonformula(wnd.reason_of_transport) c_reason
            , wnd.description c_external_aspect
            , wnd.gross_weight c_gross_weight
            , wnd.net_weight c_net_weight
            , wnd.weight_uom_code c_weight_uom_code
            , iuom.unit_of_measure c_weight_uom
            , wnd.volume c_volume
            , wnd.volume_uom_code c_volume_uom_code
            , iuom2.unit_of_measure c_volume_uom
            , wnd.additional_shipment_info c_additional_info
            , wnd.ship_to_party_id c_del_customer_id
            , org_units.organization_name c_from_location
            , loc.address_line_1 c_from_address_1
            , loc.address_line_2 c_from_address_2
            , loc.address_line_3 c_from_address_3
            , loc.town_or_city c_from_city
            , nvl(nvl(loc.region_2,loc.region_3),loc.region_1) c_from_region
            , loc.postal_code c_from_postal_code
            , terr_from.territory_short_name c_from_country
            , terr_from.territory_code c_from_country_code
            , loc1.address_line_1 c_to_address_1
            , loc1.address_line_2 c_to_address_2
            , loc1.address_line_3 c_to_address_3
            , loc1.address_line_4 c_to_address_4
            , loc1.town_or_city c_to_city
            , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1) c_to_region
            , loc1.postal_code c_to_postal_code
            , terr_to.territory_short_name c_to_country
            , WSH_PACKING_LIST_RPT.F_BILL_TO_CUST_NAME1FORMULA(bill_to.delivery_detail_id) c_cust_name
            , cust.jgzz_fiscal_code c_cust_tax
            , WSH_PACKING_LIST_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(ship_to.ship_to_party_id, ship_to.ship_to_party_site_id, wnd.delivery_id, wnd.source_line_type) c_ship_to_cust_tax
            , WSH_PACKING_LIST_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
            , loc2.address_line_1 c_bill_address_1
            , loc2.address_line_2 c_bill_address_2
            , loc2.address_line_3 c_bill_address_3
            , loc2.address_line_4 c_bill_address_4
            , loc2.town_or_city c_bill_city
            , nvl(nvl(loc2.region_2,loc2.region_3),loc2.region_1) c_bill_region
            , loc2.postal_code c_bill_postal_code
            , terr_bill.territory_short_name c_bill_country
            , to_char(wnd.delivery_id) c_q2_del_chr
            , to_char(wnd.initial_pickup_date ,'DD-MON-YYYY HH24:MI:SS') c_ship_date_time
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
            , wnd.carrier_id wnd_carrier_id
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_CITY
            , null cf_bill_addr_4
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc2.address_line_2, loc2.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc2.town_or_city, loc2.postal_code, nvl ( nvl ( loc2.region_2 , loc2.region_3 ) , loc2.region_1 )), terr_bill.territory_short_name) cf_bill_addr_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc2.address_line_2, loc2.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc2.town_or_city, loc2.postal_code, nvl ( nvl ( loc2.region_2 , loc2.region_3 ) , loc2.region_1 )), terr_bill.territory_short_name) cf_bill_addr_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc2.address_line_2, loc2.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc2.town_or_city, loc2.postal_code, nvl ( nvl ( loc2.region_2 , loc2.region_3 ) , loc2.region_1 )), terr_bill.territory_short_name) cf_bill_city
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc2.town_or_city, loc2.postal_code, nvl ( nvl ( loc2.region_2 , loc2.region_3 ) , loc2.region_1 )) CF_BILL_CITY_STATE_ZIP
            , null cf_to_addr_4
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_addr_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_addr_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_city
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )) CF_TO_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_freight_carrierformula(wnd.ship_method_code, wnd.organization_id, wnd.delivery_id) CF_FREIGHT_CARRIER
            , WSH_PACKING_LIST_RPT.cf_freight_termsformula(wnd.freight_terms_code) CF_FREIGHT_TERMS
            , WSH_PACKING_LIST_RPT.cf_num_of_lpnsformula(:C_Q1_DELIVERY_ID, :NUM_LPN) CF_NUM_OF_LPNS
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )) CF_FROM_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_carrier_addrformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) CF_CARRIER_ADDR
            , WSH_PACKING_LIST_RPT.cf_fobformula(wnd.fob_code) CF_FOB
            , WSH_PACKING_LIST_RPT.cf_vat_reg_numformula(wnd.delivery_id, wnd.organization_id) CF_VAT_REGISTRATION_NUMBER
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id) CF_SOLD_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(SHIP_TO.ship_to_party_id) CF_SHIP_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_pack_slip_statusformula(wnd.packing_slip_status) CF_PACKING_SLIP_STATUS
            , wnd.cod_currency_code c_cod_currency_code
            , wnd.cod_amount c_cod_amount
            , DECODE( wnd.sourcE_line_type
                    , 'RETURN_TO_VENDOR' , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id)
                    , NULL) CF_SUPPLIER_NAME
            , decode(wnd.source_line_type
                   , 'UNREFERENCED_SUPPLIER_RETURN',WSH_PACKING_LIST_RPT.CF_OT_SHIP_TO_LOCATION_FORMULA(wnd.delivery_id)
                   , null) ot_ship_to_location
            , wnd.packing_slip_seq_id
            , wnd.packing_slip_signature
            , wnd.certificate_number
            , wnd.packing_slip_qr_code_text
            , wnd.key_version
            , wnd.confirm_date
            , NVL(substr(wnd.packing_slip_signature, 1,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 11,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 21,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 31,1), '-') signature_hash
            , 'Processado por programa certificado no.' CERTIFICATE_TEXT
            , WSH_PACKING_LIST_RPT.IS_QR_ENABLED() ENABLE_QR
            , wnd.rcv_shipment_num
            , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'MM/dd/YYYY') actual_ship_date
            , loc_whse.address_line_1 warehousel_addr1
            , loc_whse.address_line_2 warehouse_addr2
            , loc_whse.address_line_3 warehouse_addr3
            , loc_whse.address_line_4 warehouse_addr4
            , loc_whse.derived_locale
              ||' '
              ||loc_whse.postal_code warehouse_city
            , terr_whse.territory_short_name warehouse_country
            , hoi.org_information1 warehouse_tax_id
            , WSH_PACKING_LIST_RPT.cf_bill_to_contact1formula(bill_to.contact_id,bill_to.bill_to_party_id) CF_BILL_TO_CONTACT
            , WSH_PACKING_LIST_RPT.cf_ship_to_contact1formula(wnd.delivery_id,cust.party_type) CF_SHIP_TO_CONTACT
            , wnd.global_ATTRIBUTE_CATEGORY wnd_global_attribute_category
            , wnd.global_ATTRIBUTE_DATE1 wnd_global_attribute_date1
            , wnd.global_ATTRIBUTE_DATE2 wnd_global_attribute_date2
            , wnd.global_ATTRIBUTE_DATE3 wnd_global_attribute_date3
            , wnd.global_ATTRIBUTE_DATE4 wnd_global_attribute_date4
            , wnd.global_ATTRIBUTE_DATE5 wnd_global_attribute_date5
            , wnd.global_ATTRIBUTE_NUMBER1 wnd_global_attribute_number1
            , wnd.global_ATTRIBUTE_NUMBER2 wnd_global_attribute_number2
            , wnd.global_ATTRIBUTE_NUMBER3 wnd_global_attribute_number3
            , wnd.global_ATTRIBUTE_NUMBER4 wnd_global_attribute_number4
            , wnd.global_ATTRIBUTE_NUMBER5 wnd_global_attribute_number5
            , wnd.global_ATTRIBUTE1 wnd_global_attribute1
            , wnd.global_ATTRIBUTE2 wnd_global_attribute2
            , wnd.global_ATTRIBUTE3 wnd_global_attribute3
            , wnd.global_ATTRIBUTE4 wnd_global_attribute4
            , wnd.global_ATTRIBUTE5 wnd_global_attribute5
            , wnd.global_ATTRIBUTE6 wnd_global_attribute6
            , wnd.global_ATTRIBUTE7 wnd_global_attribute7
            , wnd.global_ATTRIBUTE8 wnd_global_attribute8
            , wnd.global_ATTRIBUTE9 wnd_global_attribute9
            , wnd.global_ATTRIBUTE10 wnd_global_attribute10
            , wnd.global_ATTRIBUTE11 wnd_global_attribute11
            , wnd.global_ATTRIBUTE12 wnd_global_attribute12
            , wnd.global_ATTRIBUTE13 wnd_global_attribute13
            , wnd.global_ATTRIBUTE14 wnd_global_attribute14
            , wnd.global_ATTRIBUTE15 wnd_global_attribute15
            , wnd.global_ATTRIBUTE16 wnd_global_attribute16
            , wnd.global_ATTRIBUTE17 wnd_global_attribute17
            , wnd.global_ATTRIBUTE18 wnd_global_attribute18
            , wnd.global_ATTRIBUTE19 wnd_global_attribute19
            , wnd.global_ATTRIBUTE20 wnd_global_attribute20
            , reg.registered_name le_registered_name
            , loc3.address1 le_addr1
            , loc3.address2 le_addr2
            , loc3.address3 le_addr3
            , loc3.address4 le_addr4
            , loc3.city le_city
            , loc3.country le_country
            , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
            , loc3.postal_code le_postal_code
            , wnd.packing_slip_atcud
            , null container_number
            , (
                       select
                                to_char(dha.request_ship_date,'MM/dd/YYYY')
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       group by dha.request_ship_date ) requested_ship_date
            , (
                       select
                                dheb.attribute_char6
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char6 ) repair_number
            , (
                       select
                                dheb.attribute_char7
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char7 ) end_user
              /* (
              select
              hou.name
              from doo_headers_all dha
              , doo_lines_all dla
              , doo_fulfill_lines_all dfla
              , wsh_delivery_assignments wda
              , wsh_delivery_details wdd
              , hr_organization_units_f_tl hou
              where wnd.delivery_id = wda.delivery_id
              AND wda.delivery_detail_id = wdd.delivery_detail_id
              AND wdd.source_shipment_id = dfla.fulfill_line_id
              AND dfla.line_id = dla.line_id
              AND dla.header_id = dha.header_id
              AND dha.org_id = hou.organization_id
              AND hou.language='US'
              group by hou.name )  */
            , fun.bu_name
            ,
              CASE
              WHEN
                (
                         select
                                  hou.name
                         from     doo_headers_all dha
                                , doo_lines_all dla
                                , doo_fulfill_lines_all dfla
                                , wsh_delivery_assignments wda
                                , wsh_delivery_details wdd
                                , hr_organization_units_f_tl hou
                         where    wnd.delivery_id = wda.delivery_id
                                  AND wda.delivery_detail_id = wdd.delivery_detail_id
                                  AND wdd.source_shipment_id = dfla.fulfill_line_id
                                  AND dfla.line_id = dla.line_id
                                  AND dla.header_id = dha.header_id
                                  AND dha.org_id = hou.organization_id
                                  AND hou.language='US'
                         group by hou.name ) IN ( 'AU Government Solutions'
                                                , 'GB Government Solutions' )
              THEN
                'Y'
              ELSE
                'N'
              END buflag
            , (
                     SELECT
                            FND_FOB.MEANING
                     FROM   FND_LOOKUPS FND_FOB
                     WHERE  FND_FOB.LOOKUP_TYPE = 'FOB'
                     AND    FND_FOB.LOOKUP_CODE = wnd.fob_code ) AS FOB_MEANING --(Added on 23-Oct-2025)
            , reg.registration_number --(Added on 24-Oct-2025)
            , loc_to.address1 TO_addr1
            , loc_to.address2 TO_addr2
            , loc_to.city TO_city
            , loc_to.country TO_country
            , nvl(nvl(loc_to.province,loc_to.state),loc_to.county) TO_region
            , loc_to.postal_code TO_postal_code
			, reg_TO.registered_name
       FROM   (
                     SELECT
                            wdd.bill_to_location_id bill_to_location_id
                          , wdd.delivery_detail_id delivery_detail_id
                          , wdd.bill_to_contact_id contact_id
                          , wdd.bill_to_party_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) BILL_TO
            , (
                     SELECT
                            wdd.ship_to_party_id ship_to_party_id
                          , wdd.ship_to_party_site_id ship_to_party_site_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) SHIP_TO
            , fnd_territories_TL terr_to
            , fnd_territories_TL terr_bill
            , fnd_territories_TL terr_from
            , fnd_territories_TL terr_whse
            , inv_organization_definitions_v org_units
            , hz_parties cust
            , wsh_new_deliveries wnd
            , hr_locations_all_f loc
            , hr_locations_all_f loc_whse
            , hr_locations loc1
            , hr_locations loc2
            , inv_units_of_measure_vl iuom
            , inv_units_of_measure_vl iuom2
            , wsh_shipping_parameters wsp
            , hr_all_organization_units_f hou
            , hr_organization_information hoi
            , XLE_REGISTRATIONS reg
            , HZ_LOCATIONS loc3
            , inv_org_parameters iop
            , FUN_ALL_BUSINESS_UNITS_V FUN
            , XLE_REGISTRATIONS reg_TO
            , HZ_LOCATIONS loc_to
            , inv_organization_definitions_v iop_to
       WHERE  wnd.ship_to_location_type = 'I'
       AND    loc.location_id(+) = wnd.initial_pickup_location_id
       AND    loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc1.country = terr_to.territory_code(+)
       AND    BILL_TO.bill_to_location_id IS NOT NULL
       AND    loc2.location_id(+) = BILL_TO.bill_to_location_id
       AND    loc.country = terr_from.territory_code(+)
       AND    loc2.country = terr_bill.territory_code(+)
       AND    loc_whse.country = terr_whse.territory_code(+)
       AND    wnd.organization_id = org_units.organization_id
       AND    loc1.location_id = wnd.ultimate_dropoff_location_id
       AND    decode(loc1.country
                   , null, userenv('LANG')
                   , terr_to.language) = userenv ('LANG')
       AND    decode(loc.country
                   , null, userenv('LANG')
                   , terr_from.language) = userenv ('LANG')
       AND    decode(loc2.country
                   , null, userenv('LANG')
                   , terr_bill.language) = userenv ('LANG')
       AND    decode(loc_whse.country
                   , null, userenv('LANG')
                   , terr_whse.language) = userenv('LANG')
       AND    cust.party_id (+) = wnd.sold_to_party_id
       AND    iuom.uom_code (+) = wnd.weight_uom_code
       AND    iuom2.uom_code (+) = wnd.volume_uom_code
       AND    wnd.delivery_id=:c_q1_delivery_id
       and    nvl(wnd.ship_method_code,'DUMMY')=nvl(:p_freight_code,nvl (wnd.ship_method_code,'DUMMY'))
       AND    wnd.organization_id = wsp.organization_id
       AND    wnd.organization_id = hou.organization_id
       AND    hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.location_id = loc_whse.location_id
       AND    wnd.organization_id = hoi.organization_id (+)
       AND    hoi.org_information_context (+) = 'Employer Identification'
       AND    reg.location_id = loc3.location_id
       AND    iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
       AND    iop.organization_id = wnd.organization_id
       AND    IOP.BUSINESS_UNIT_ID= FUN.BU_ID
       AND    reg.source_table = 'XLE_ENTITY_PROFILES'
       AND    reg.identifying_flag = 'Y'
              -----------TO Legal Entity
       AND    reg_to.location_id = loc_to.location_id
       AND    iop_to.LEGAL_ENTITY = reg_to.SOURCE_ID
       AND    iop_to.location_id = wnd.ultimate_dropoff_location_id
       AND    reg_to.source_table = 'XLE_ENTITY_PROFILES'
       AND    reg_to.identifying_flag = 'Y'
              &LP_REPORT_CONTEXT_CLAUSE )

UNION

(
       SELECT
              wnd.delivery_id c_q2_delivery_id
            , DECODE(wnd.packing_slip_status
                   , null, SYSDATE
                   , 'D', SYSDATE
                   , 'C',SYSDATE
                   , 'F', NVL (wnd.actual_ship_date,wnd.initial_pickup_date)) c_pack_slip_date
            , wnd.packing_slip_number c_pack_slip_num
            , wnd.initial_pickup_date c_ship_date
            , wnd.organization_id c_del_org_id
            , wnd.delivery_name c_delivery_name
            , wnd.freight_terms_code c_freight_terms_code
            , wnd.fob_code c_fob_code
            , wnd.ship_method_code c_ship_method
            , wnd.waybill c_waybill
            , WSH_PACKING_LIST_RPT.cf_transport_reasonformula(wnd.reason_of_transport) c_reason
            , wnd.description c_external_aspect
            , wnd.gross_weight c_gross_weight
            , wnd.net_weight c_net_weight
            , wnd.weight_uom_code c_weight_uom_code
            , iuom.unit_of_measure c_weight_uom
            , wnd.volume c_volume
            , wnd.volume_uom_code c_volume_uom_code
            , iuom2.unit_of_measure c_volume_uom
            , wnd.additional_shipment_info c_additional_info
            , wnd.ship_to_party_id c_del_customer_id
            , org_units.organization_name c_from_location
            , loc.address_line_1 c_from_address_1
            , loc.address_line_2 c_from_address_2
            , loc.address_line_3 c_from_address_3
            , loc.town_or_city c_from_city
            , nvl(nvl(loc.region_2,loc.region_3),loc.region_1) c_from_region
            , loc.postal_code c_from_postal_code
            , terr_from.territory_short_name c_from_country
            , terr_from.territory_code c_from_country_code
            , loc1.address_line_1 c_to_address_1
            , loc1.address_line_2 c_to_address_2
            , loc1.address_line_3 c_to_address_3
            , loc1.address_line_4 c_to_address_4
            , loc1.town_or_city c_to_city
            , nvl(nvl(loc1.region_2,loc1.region_3),loc1.region_1) c_to_region
            , loc1.postal_code c_to_postal_code
            , terr_to.territory_short_name c_to_country
            , WSH_PACKING_LIST_RPT.F_BILL_TO_CUST_NAME1FORMULA(bill_to.delivery_detail_id) c_cust_name
            , cust.jgzz_fiscal_code c_cust_tax
            , WSH_PACKING_LIST_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(ship_to.ship_to_party_id, ship_to.ship_to_party_site_id, wnd.delivery_id, wnd.source_line_type) c_ship_to_cust_tax
            , WSH_PACKING_LIST_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
            , null c_bill_address_1
            , null c_bill_address_2
            , null c_bill_address_3
            , null c_bill_address_4
            , null c_bill_city
            , null c_bill_region
            , null c_bill_postal_code
            , null c_bill_country
            , to_char(wnd.delivery_id) c_q2_del_chr
            , to_char(wnd.initial_pickup_date ,'DD-MON-YYYY HH24:MI:SS') c_ship_date_time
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
            , wnd.carrier_id wnd_carrier_id
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_CITY
            , null cf_bill_addr_4
            , null cf_bill_addr_2
            , null cf_bill_addr_3
            , null cf_bill_city
            , null CF_BILL_CITY_STATE_ZIP
            , null cf_to_addr_4
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_addr_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_addr_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc1.address_line_2, loc1.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )), terr_to.territory_short_name) cf_to_city
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc1.town_or_city, loc1.postal_code, nvl ( nvl ( loc1.region_2 , loc1.region_3 ) , loc1.region_1 )) CF_TO_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_freight_carrierformula(wnd.ship_method_code, wnd.organization_id, wnd.delivery_id) CF_FREIGHT_CARRIER
            , WSH_PACKING_LIST_RPT.cf_freight_termsformula(wnd.freight_terms_code) CF_FREIGHT_TERMS
            , WSH_PACKING_LIST_RPT.cf_num_of_lpnsformula(:C_Q1_DELIVERY_ID, :NUM_LPN) CF_NUM_OF_LPNS
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )) CF_FROM_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_carrier_addrformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) CF_CARRIER_ADDR
            , WSH_PACKING_LIST_RPT.cf_fobformula(wnd.fob_code) CF_FOB
            , WSH_PACKING_LIST_RPT.cf_vat_reg_numformula(wnd.delivery_id, wnd.organization_id) CF_VAT_REGISTRATION_NUMBER
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id) CF_SOLD_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(SHIP_TO.ship_to_party_id) CF_SHIP_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_pack_slip_statusformula(wnd.packing_slip_status) CF_PACKING_SLIP_STATUS
            , wnd.cod_currency_code c_cod_currency_code
            , wnd.cod_amount c_cod_amount
            , DECODE( wnd.sourcE_line_type
                    , 'RETURN_TO_VENDOR' , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id)
                    , NULL) CF_SUPPLIER_NAME
            , decode(wnd.source_line_type
                   , 'UNREFERENCED_SUPPLIER_RETURN',WSH_PACKING_LIST_RPT.CF_OT_SHIP_TO_LOCATION_FORMULA(wnd.delivery_id)
                   , null) ot_ship_to_location
            , wnd.packing_slip_seq_id
            , wnd.packing_slip_signature
            , wnd.certificate_number
            , wnd.packing_slip_qr_code_text
            , wnd.key_version
            , wnd.confirm_date
            , NVL(substr(wnd.packing_slip_signature, 1,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 11,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 21,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 31,1), '-') signature_hash
            , 'Processado por programa certificado no.' CERTIFICATE_TEXT
            , WSH_PACKING_LIST_RPT.IS_QR_ENABLED() ENABLE_QR
            , wnd.rcv_shipment_num
            , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'MM/dd/YYYY') actual_ship_date
            , loc_whse.address_line_1 warehousel_addr1
            , loc_whse.address_line_2 warehouse_addr2
            , loc_whse.address_line_3 warehouse_addr3
            , loc_whse.address_line_4 warehouse_addr4
            , loc_whse.derived_locale
              ||' '
              ||loc_whse.postal_code warehouse_city
            , terr_whse.territory_short_name warehouse_country
            , hoi.org_information1 warehouse_tax_id
            , WSH_PACKING_LIST_RPT.cf_bill_to_contact1formula(bill_to.contact_id,bill_to.bill_to_party_id) CF_BILL_TO_CONTACT
            , WSH_PACKING_LIST_RPT.cf_ship_to_contact1formula(wnd.delivery_id,cust.party_type) CF_SHIP_TO_CONTACT
            , wnd.global_ATTRIBUTE_CATEGORY wnd_global_attribute_category
            , wnd.global_ATTRIBUTE_DATE1 wnd_global_attribute_date1
            , wnd.global_ATTRIBUTE_DATE2 wnd_global_attribute_date2
            , wnd.global_ATTRIBUTE_DATE3 wnd_global_attribute_date3
            , wnd.global_ATTRIBUTE_DATE4 wnd_global_attribute_date4
            , wnd.global_ATTRIBUTE_DATE5 wnd_global_attribute_date5
            , wnd.global_ATTRIBUTE_NUMBER1 wnd_global_attribute_number1
            , wnd.global_ATTRIBUTE_NUMBER2 wnd_global_attribute_number2
            , wnd.global_ATTRIBUTE_NUMBER3 wnd_global_attribute_number3
            , wnd.global_ATTRIBUTE_NUMBER4 wnd_global_attribute_number4
            , wnd.global_ATTRIBUTE_NUMBER5 wnd_global_attribute_number5
            , wnd.global_ATTRIBUTE1 wnd_global_attribute1
            , wnd.global_ATTRIBUTE2 wnd_global_attribute2
            , wnd.global_ATTRIBUTE3 wnd_global_attribute3
            , wnd.global_ATTRIBUTE4 wnd_global_attribute4
            , wnd.global_ATTRIBUTE5 wnd_global_attribute5
            , wnd.global_ATTRIBUTE6 wnd_global_attribute6
            , wnd.global_ATTRIBUTE7 wnd_global_attribute7
            , wnd.global_ATTRIBUTE8 wnd_global_attribute8
            , wnd.global_ATTRIBUTE9 wnd_global_attribute9
            , wnd.global_ATTRIBUTE10 wnd_global_attribute10
            , wnd.global_ATTRIBUTE11 wnd_global_attribute11
            , wnd.global_ATTRIBUTE12 wnd_global_attribute12
            , wnd.global_ATTRIBUTE13 wnd_global_attribute13
            , wnd.global_ATTRIBUTE14 wnd_global_attribute14
            , wnd.global_ATTRIBUTE15 wnd_global_attribute15
            , wnd.global_ATTRIBUTE16 wnd_global_attribute16
            , wnd.global_ATTRIBUTE17 wnd_global_attribute17
            , wnd.global_ATTRIBUTE18 wnd_global_attribute18
            , wnd.global_ATTRIBUTE19 wnd_global_attribute19
            , wnd.global_ATTRIBUTE20 wnd_global_attribute20
            , reg.registered_name le_registered_name
            , loc3.address1 le_addr1
            , loc3.address2 le_addr2
            , loc3.address3 le_addr3
            , loc3.address4 le_addr4
            , loc3.city le_city
            , loc3.country le_country
            , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
            , loc3.postal_code le_postal_code
            , wnd.packing_slip_atcud
            , null container_number
            , (
                       select
                                to_char(dha.request_ship_date,'MM/dd/YYYY')
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       group by dha.request_ship_date ) requested_ship_date
            , (
                       select
                                dheb.attribute_char6
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char6 ) repair_number
            , (
                       select
                                dheb.attribute_char7
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char7 ) end_user
            , fun.bu_name
            ,
              CASE
              WHEN
                (
                         select
                                  hou.name
                         from     doo_headers_all dha
                                , doo_lines_all dla
                                , doo_fulfill_lines_all dfla
                                , wsh_delivery_assignments wda
                                , wsh_delivery_details wdd
                                , hr_organization_units_f_tl hou
                         where    wnd.delivery_id = wda.delivery_id
                                  AND wda.delivery_detail_id = wdd.delivery_detail_id
                                  AND wdd.source_shipment_id = dfla.fulfill_line_id
                                  AND dfla.line_id = dla.line_id
                                  AND dla.header_id = dha.header_id
                                  AND dha.org_id = hou.organization_id
                                  AND hou.language='US'
                         group by hou.name ) IN ( 'AU Government Solutions'
                                                , 'GB Government Solutions' )
              THEN
                'Y'
              ELSE
                'N'
              END buflag
            , (
                     SELECT
                            FND_FOB.MEANING
                     FROM   FND_LOOKUPS FND_FOB
                     WHERE  FND_FOB.LOOKUP_TYPE = 'FOB'
                     AND    FND_FOB.LOOKUP_CODE = wnd.fob_code ) AS FOB_MEANING --(Added on 23-Oct-2025)
            , reg.registration_number --(Added on 24-Oct-2025)
            , loc_to.address1 TO_addr1
            , loc_to.address2 TO_addr2
            , loc_to.city TO_city
            , loc_to.country TO_country
            , nvl(nvl(loc_to.province,loc_to.state),loc_to.county) TO_region
            , loc_to.postal_code TO_postal_code
			, reg_TO.registered_name
       FROM   (
                     SELECT
                            wdd.bill_to_location_id bill_to_location_id
                          , wdd.delivery_detail_id delivery_detail_id
                          , wdd.bill_to_contact_id contact_id
                          , wdd.bill_to_party_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) BILL_TO
            , (
                     SELECT
                            wdd.ship_to_party_id ship_to_party_id
                          , wdd.ship_to_party_site_id ship_to_party_site_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) SHIP_TO
            , fnd_territories_TL terr_to
            , fnd_territories_TL terr_from
            , fnd_territories_TL terr_whse
            , inv_organization_definitions_v org_units
            , hz_parties cust
            , wsh_new_deliveries wnd
            , hr_locations_all_f loc
            , hr_locations_all_f loc_whse
            , hr_locations loc1
            , inv_units_of_measure_vl iuom
            , inv_units_of_measure_vl iuom2
            , wsh_shipping_parameters wsp
            , hr_all_organization_units_f hou
            , hr_organization_information hoi
            , XLE_REGISTRATIONS reg
            , HZ_LOCATIONS loc3
            , inv_org_parameters iop
            , FUN_ALL_BUSINESS_UNITS_V FUN
            , XLE_REGISTRATIONS reg_TO
            , HZ_LOCATIONS loc_to
            , inv_organization_definitions_v iop_to
       WHERE  wnd.ship_to_location_type = 'I'
       AND    loc.location_id(+) = wnd.initial_pickup_location_id
       AND    loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc1.country = terr_to.territory_code(+)
       AND    loc.country = terr_from.territory_code(+)
       AND    BILL_TO.bill_to_location_id IS NULL
       AND    loc_whse.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.country = terr_whse.territory_code(+)
       AND    wnd.organization_id = org_units.organization_id
       AND    loc1.location_id = wnd.ultimate_dropoff_location_id
       AND    decode(loc1.country
                   , null, userenv('LANG')
                   , terr_to.language) = userenv ('LANG')
       AND    decode(loc.country
                   , null, userenv('LANG')
                   , terr_from.language) = userenv ('LANG')
       AND    decode(loc_whse.country
                   , null, userenv('LANG')
                   , terr_whse.language) = userenv('LANG')
       AND    cust.party_id (+) = wnd.sold_to_party_id
       AND    iuom.uom_code (+) = wnd.weight_uom_code
       AND    iuom2.uom_code (+) = wnd.volume_uom_code
       AND    wnd.delivery_id=:c_q1_delivery_id
       and    nvl(wnd.ship_method_code,'DUMMY')=nvl(:p_freight_code,nvl (wnd.ship_method_code,'DUMMY'))
       AND    wnd.organization_id = wsp.organization_id
       AND    wnd.organization_id = hou.organization_id
       AND    hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.location_id = loc_whse.location_id
       AND    wnd.organization_id = hoi.organization_id (+)
       AND    hoi.org_information_context (+) = 'Employer Identification'
       AND    reg.location_id = loc3.location_id
       AND    iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
       AND    iop.organization_id = wnd.organization_id
       AND    IOP.BUSINESS_UNIT_ID= FUN.BU_ID
       AND    reg.source_table = 'XLE_ENTITY_PROFILES'
       AND    reg.identifying_flag = 'Y'
              -----------TO Legal Entity
       AND    reg_to.location_id = loc_to.location_id
       AND    iop_to.LEGAL_ENTITY = reg_to.SOURCE_ID
       AND    iop_to.location_id(+) = wnd.ultimate_dropoff_location_id
       AND    reg_to.source_table(+) = 'XLE_ENTITY_PROFILES'
       AND    reg_to.identifying_flag = 'Y'
              &LP_REPORT_CONTEXT_CLAUSE )

UNION

(
       SELECT
              wnd.delivery_id c_q2_delivery_id
            , DECODE(wnd.packing_slip_status
                   , null, SYSDATE
                   , 'D', SYSDATE
                   , 'C',SYSDATE
                   , 'F', NVL (wnd.actual_ship_date,wnd.initial_pickup_date)) c_pack_slip_date
            , wnd.packing_slip_number c_pack_slip_num
            , wnd.initial_pickup_date c_ship_date
            , wnd.organization_id c_del_org_id
            , wnd.delivery_name c_delivery_name
            , wnd.freight_terms_code c_freight_terms_code
            , wnd.fob_code c_fob_code
            , wnd.ship_method_code c_ship_method
            , wnd.waybill c_waybill
            , WSH_PACKING_LIST_RPT.cf_transport_reasonformula(wnd.reason_of_transport) c_reason
            , wnd.description c_external_aspect
            , wnd.gross_weight c_gross_weight
            , wnd.net_weight c_net_weight
            , wnd.weight_uom_code c_weight_uom_code
            , iuom.unit_of_measure c_weight_uom
            , wnd.volume c_volume
            , wnd.volume_uom_code c_volume_uom_code
            , iuom2.unit_of_measure c_volume_uom
            , wnd.additional_shipment_info c_additional_info
            , wnd.ship_to_party_id c_del_customer_id
            , org_units.organization_name c_from_location
            , loc.address_line_1 c_from_address_1
            , loc.address_line_2 c_from_address_2
            , loc.address_line_3 c_from_address_3
            , loc.town_or_city c_from_city
            , nvl(nvl(loc.region_2,loc.region_3),loc.region_1) c_from_region
            , loc.postal_code c_from_postal_code
            , terr_from.territory_short_name c_from_country
            , terr_from.territory_code c_from_country_code
            , loc1.address1 c_to_address_1
            , loc1.address2 c_to_address_2
            , loc1.address3 c_to_address_3
            , loc1.address4 c_to_address_4
            , loc1.city c_to_city
            , nvl(nvl(loc1.province,loc1.state),loc1.county) c_to_region
            , loc1.postal_code c_to_postal_code
            , terr_to.territory_short_name c_to_country
            , WSH_PACKING_LIST_RPT.F_BILL_TO_CUST_NAME1FORMULA(bill_to.delivery_detail_id) c_cust_name
            , cust.jgzz_fiscal_code c_cust_tax
            , WSH_PACKING_LIST_RPT.SHIP_TO_TAX_REG_NUM_FORMULA(ship_to.ship_to_party_id, ship_to.ship_to_party_site_id, wnd.delivery_id, wnd.source_line_type) c_ship_to_cust_tax
            , WSH_PACKING_LIST_RPT.CF_SHIP_FROM_TRN_FORMULA(iop.legal_entity_id) SHIP_FROM_TRN
            , null c_bill_address_1
            , null c_bill_address_2
            , null c_bill_address_3
            , null c_bill_address_4
            , null c_bill_city
            , null c_bill_region
            , null c_bill_postal_code
            , null c_bill_country
            , to_char(wnd.delivery_id) c_q2_del_chr
            , to_char(wnd.initial_pickup_date ,'DD-MON-YYYY HH24:MI:SS') c_ship_date_time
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
            , wnd.carrier_id wnd_carrier_id
            , WSH_PACKING_LIST_RPT.cf_from_addr_2formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_2
            , WSH_PACKING_LIST_RPT.cf_from_addr3formula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_ADDR_3
            , WSH_PACKING_LIST_RPT.cf_from_cityformula(loc.address_line_2, loc.address_line_3, WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )), terr_from.territory_short_name) CF_FROM_CITY
            , null cf_bill_addr_4
            , null cf_bill_addr_2
            , null cf_bill_addr_3
            , null cf_bill_city
            , null CF_BILL_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_to_addr_4formula (WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name, loc1.address2, loc1.address3, loc1.address4) CF_TO_ADDR_4
            , WSH_PACKING_LIST_RPT.cf_to_addr_2formula(loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name) CF_TO_ADDR_2
            , WSH_PACKING_LIST_RPT.cf_to_addr_3formula(loc1.address2, loc1.address3, loc1.address4, WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name) CF_TO_ADDR_3
            , WSH_PACKING_LIST_RPT.cf_to_cityformula(loc1.address2, loc1.address3,WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )), terr_to.territory_short_name, loc1.address4) CF_TO_CITY
            , WSH_PACKING_LIST_RPT.cf_to_city_state_zipformula(loc1.city, loc1.postal_code, nvl ( nvl ( loc1.province , loc1.state ) , loc1.county )) CF_TO_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_freight_carrierformula(wnd.ship_method_code, wnd.organization_id, wnd.delivery_id) CF_FREIGHT_CARRIER
            , WSH_PACKING_LIST_RPT.cf_freight_termsformula(wnd.freight_terms_code) CF_FREIGHT_TERMS
            , WSH_PACKING_LIST_RPT.cf_num_of_lpnsformula(:C_Q1_DELIVERY_ID, :NUM_LPN) CF_NUM_OF_LPNS
            , WSH_PACKING_LIST_RPT.cf_from_city_state_zipformula(loc.town_or_city, loc.postal_code, nvl ( nvl ( loc.region_2 , loc.region_3 ) , loc.region_1 )) CF_FROM_CITY_STATE_ZIP
            , WSH_PACKING_LIST_RPT.cf_carrier_addrformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) CF_CARRIER_ADDR
            , WSH_PACKING_LIST_RPT.cf_fobformula(wnd.fob_code) CF_FOB
            , WSH_PACKING_LIST_RPT.cf_vat_reg_numformula(wnd.delivery_id, wnd.organization_id) CF_VAT_REGISTRATION_NUMBER
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id) CF_SOLD_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(SHIP_TO.ship_to_party_id) CF_SHIP_TO_CUST_NAME
            , WSH_PACKING_LIST_RPT.cf_pack_slip_statusformula(wnd.packing_slip_status) CF_PACKING_SLIP_STATUS
            , wnd.cod_currency_code c_cod_currency_code
            , wnd.cod_amount c_cod_amount
            , DECODE( wnd.sourcE_line_type
                    , 'RETURN_TO_VENDOR' , WSH_PACKING_LIST_RPT.cf_ship_to_cust_name1formula(wnd.sold_to_party_id)
                    , NULL) CF_SUPPLIER_NAME
            , decode(wnd.source_line_type
                   , 'UNREFERENCED_SUPPLIER_RETURN',WSH_PACKING_LIST_RPT.CF_OT_SHIP_TO_LOCATION_FORMULA(wnd.delivery_id)
                   , null) ot_ship_to_location
            , wnd.packing_slip_seq_id
            , wnd.packing_slip_signature
            , wnd.certificate_number
            , wnd.packing_slip_qr_code_text
            , wnd.key_version
            , wnd.confirm_date
            , NVL(substr(wnd.packing_slip_signature, 1,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 11,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 21,1), '-')
              ||NVL(substr(wnd.packing_slip_signature, 31,1), '-') signature_hash
            , 'Processado por programa certificado no.' CERTIFICATE_TEXT
            , WSH_PACKING_LIST_RPT.IS_QR_ENABLED() ENABLE_QR
            , wnd.rcv_shipment_num
            , to_char(nvl(wnd.actual_ship_date,wnd.confirm_date),'MM/dd/YYYY') actual_ship_date
            , loc_whse.address_line_1 warehousel_addr1
            , loc_whse.address_line_2 warehouse_addr2
            , loc_whse.address_line_3 warehouse_addr3
            , loc_whse.address_line_4 warehouse_addr4
            , loc_whse.derived_locale
              ||' '
              ||loc_whse.postal_code warehouse_city
            , terr_whse.territory_short_name warehouse_country
            , hoi.org_information1 warehouse_tax_id
            , WSH_PACKING_LIST_RPT.cf_bill_to_contact1formula(bill_to.contact_id,bill_to.bill_to_party_id) CF_BILL_TO_CONTACT
            , WSH_PACKING_LIST_RPT.cf_ship_to_contact1formula(wnd.delivery_id) CF_SHIP_TO_CONTACT
            , wnd.global_ATTRIBUTE_CATEGORY wnd_global_attribute_category
            , wnd.global_ATTRIBUTE_DATE1 wnd_global_attribute_date1
            , wnd.global_ATTRIBUTE_DATE2 wnd_global_attribute_date2
            , wnd.global_ATTRIBUTE_DATE3 wnd_global_attribute_date3
            , wnd.global_ATTRIBUTE_DATE4 wnd_global_attribute_date4
            , wnd.global_ATTRIBUTE_DATE5 wnd_global_attribute_date5
            , wnd.global_ATTRIBUTE_NUMBER1 wnd_global_attribute_number1
            , wnd.global_ATTRIBUTE_NUMBER2 wnd_global_attribute_number2
            , wnd.global_ATTRIBUTE_NUMBER3 wnd_global_attribute_number3
            , wnd.global_ATTRIBUTE_NUMBER4 wnd_global_attribute_number4
            , wnd.global_ATTRIBUTE_NUMBER5 wnd_global_attribute_number5
            , wnd.global_ATTRIBUTE1 wnd_global_attribute1
            , wnd.global_ATTRIBUTE2 wnd_global_attribute2
            , wnd.global_ATTRIBUTE3 wnd_global_attribute3
            , wnd.global_ATTRIBUTE4 wnd_global_attribute4
            , wnd.global_ATTRIBUTE5 wnd_global_attribute5
            , wnd.global_ATTRIBUTE6 wnd_global_attribute6
            , wnd.global_ATTRIBUTE7 wnd_global_attribute7
            , wnd.global_ATTRIBUTE8 wnd_global_attribute8
            , wnd.global_ATTRIBUTE9 wnd_global_attribute9
            , wnd.global_ATTRIBUTE10 wnd_global_attribute10
            , wnd.global_ATTRIBUTE11 wnd_global_attribute11
            , wnd.global_ATTRIBUTE12 wnd_global_attribute12
            , wnd.global_ATTRIBUTE13 wnd_global_attribute13
            , wnd.global_ATTRIBUTE14 wnd_global_attribute14
            , wnd.global_ATTRIBUTE15 wnd_global_attribute15
            , wnd.global_ATTRIBUTE16 wnd_global_attribute16
            , wnd.global_ATTRIBUTE17 wnd_global_attribute17
            , wnd.global_ATTRIBUTE18 wnd_global_attribute18
            , wnd.global_ATTRIBUTE19 wnd_global_attribute19
            , wnd.global_ATTRIBUTE20 wnd_global_attribute20
            , reg.registered_name le_registered_name
            , loc3.address1 le_addr1
            , loc3.address2 le_addr2
            , loc3.address3 le_addr3
            , loc3.address4 le_addr4
            , loc3.city le_city
            , loc3.country le_country
            , nvl(nvl(loc3.province,loc3.state),loc3.county) le_region
            , loc3.postal_code le_postal_code
            , wnd.packing_slip_atcud
            , null container_number
            , (
                       select
                                to_char(dha.request_ship_date,'MM/dd/YYYY')
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       group by dha.request_ship_date ) requested_ship_date
            , (
                       select
                                dheb.attribute_char6
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char6 ) repair_number
            , (
                       select
                                dheb.attribute_char7
                       from     doo_headers_all dha
                              , doo_lines_all dla
                              , doo_fulfill_lines_all dfla
                              , doo_headers_eff_b dheb
                              , wsh_delivery_assignments wda
                              , wsh_delivery_details wdd
                       where    wnd.delivery_id = wda.delivery_id
                       AND      wda.delivery_detail_id = wdd.delivery_detail_id
                       AND      wdd.source_shipment_id = dfla.fulfill_line_id
                       AND      dfla.line_id = dla.line_id
                       AND      dla.header_id = dha.header_id
                       AND      dha.header_id = dheb.header_id
                       AND      UPPER(dheb.CONTEXT_CODE)='SALES FORCE INFO'
                       group by dheb.attribute_char7 ) end_user
            , fun.bu_name
            ,
              CASE
              WHEN
                (
                         select
                                  hou.name
                         from     doo_headers_all dha
                                , doo_lines_all dla
                                , doo_fulfill_lines_all dfla
                                , wsh_delivery_assignments wda
                                , wsh_delivery_details wdd
                                , hr_organization_units_f_tl hou
                         where    wnd.delivery_id = wda.delivery_id
                                  AND wda.delivery_detail_id = wdd.delivery_detail_id
                                  AND wdd.source_shipment_id = dfla.fulfill_line_id
                                  AND dfla.line_id = dla.line_id
                                  AND dla.header_id = dha.header_id
                                  AND dha.org_id = hou.organization_id
                                  AND hou.language='US'
                         group by hou.name ) IN ( 'AU Government Solutions'
                                                , 'GB Government Solutions' )
              THEN
                'Y'
              ELSE
                'N'
              END buflag
            , (
                     SELECT
                            FND_FOB.MEANING
                     FROM   FND_LOOKUPS FND_FOB
                     WHERE  FND_FOB.LOOKUP_TYPE = 'FOB'
                     AND    FND_FOB.LOOKUP_CODE = wnd.fob_code ) AS FOB_MEANING --(Added on 23-Oct-2025)
            , reg.registration_number --(Added on 24-Oct-2025)
            , loc_to.address1 TO_addr1
            , loc_to.address2 TO_addr2
            , loc_to.city TO_city
            , loc_to.country TO_country
            , nvl(nvl(loc_to.province,loc_to.state),loc_to.county) TO_region
            , loc_to.postal_code TO_postal_code
			, reg_TO.registered_name
       FROM   (
                     SELECT
                            wdd.bill_to_location_id bill_to_location_id
                          , wdd.delivery_detail_id delivery_detail_id
                          , wdd.bill_to_contact_id contact_id
                          , wdd.bill_to_party_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) BILL_TO
            , (
                     SELECT
                            wdd.ship_to_party_id ship_to_party_id
                          , wdd.ship_to_party_site_id ship_to_party_site_id
                     FROM   wsh_delivery_details wdd
                          , wsh_delivery_assignments wda
                     WHERE  wdd.delivery_detail_id = wda.delivery_detail_id
                     and    wda.delivery_id = :c_q1_delivery_id
                     AND    rownum < 2) SHIP_TO
            , fnd_territories_TL terr_to
            , fnd_territories_TL terr_from
            , fnd_territories_TL terr_whse
            , inv_organization_definitions_v org_units
            , hz_parties cust
            , wsh_new_deliveries wnd
            , hr_locations_all_f loc
            , hr_locations_all_f loc_whse
            , hz_locations loc1
            , inv_units_of_measure_vl iuom
            , inv_units_of_measure_vl iuom2
            , wsh_shipping_parameters wsp
            , hr_all_organization_units_f hou
            , hr_organization_information hoi
            , XLE_REGISTRATIONS reg
            , HZ_LOCATIONS loc3
            , inv_org_parameters iop
            , FUN_ALL_BUSINESS_UNITS_V FUN
            , XLE_REGISTRATIONS reg_TO
            , HZ_LOCATIONS loc_to
            , inv_organization_definitions_v iop_to
       WHERE  wnd.source_line_type = 'OUTSIDE_PROCESSING'
       AND    loc.location_id(+) = wnd.initial_pickup_location_id
       AND    loc.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    wnd.organization_id = hou.organization_id
       AND    hou.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    hou.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.location_id(+) = hou.location_id
       AND    loc_whse.effective_start_date(+) <= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc_whse.effective_end_date(+) >= nvl(wnd.actual_ship_date, nvl(wnd.initial_pickup_date,sysdate))
       AND    loc1.country = terr_to.territory_code(+)
       AND    loc.country = terr_from.territory_code(+)
       AND    loc_whse.country = terr_whse.territory_code(+)
       AND    wnd.organization_id = org_units.organization_id
       AND    loc1.location_id = wnd.ultimate_dropoff_location_id
       AND    decode(loc1.country
                   , null, userenv('LANG')
                   , terr_to.language) = userenv ('LANG')
       AND    decode(loc.country
                   , null, userenv('LANG')
                   , terr_from.language) = userenv ('LANG')
       AND    decode(loc_whse.country
                   , null, userenv('LANG')
                   , terr_whse.language) = userenv('LANG')
       AND    cust.party_id (+) = wnd.sold_to_party_id
       AND    iuom.uom_code (+) = wnd.weight_uom_code
       AND    iuom2.uom_code (+) = wnd.volume_uom_code
       AND    wnd.delivery_id=:c_q1_delivery_id
       and    nvl(wnd.ship_method_code,'DUMMY')=nvl(:p_freight_code,nvl (wnd.ship_method_code,'DUMMY'))
       AND    wnd.organization_id = wsp.organization_id
       AND    wnd.organization_id = hoi.organization_id (+)
       AND    hoi.org_information_context (+) = 'Employer Identification'
       AND    reg.location_id = loc3.location_id
       AND    iop.LEGAL_ENTITY_ID = reg.SOURCE_ID
       AND    iop.organization_id = wnd.organization_id
       AND    IOP.BUSINESS_UNIT_ID= FUN.BU_ID
       AND    reg.source_table = 'XLE_ENTITY_PROFILES'
       AND    reg.identifying_flag = 'Y'
              -----------TO Legal Entity
       AND    reg_to.location_id = loc_to.location_id(+)
       AND    iop_to.LEGAL_ENTITY(+) = reg_to.SOURCE_ID
       AND    iop_to.location_id(+) = wnd.ultimate_dropoff_location_id
       AND    reg_to.source_table(+) = 'XLE_ENTITY_PROFILES'
       AND    reg_to.identifying_flag(+) = 'Y'
              &LP_REPORT_CONTEXT_CLAUSE
 )