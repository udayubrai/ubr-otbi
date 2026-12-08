-- ============================================================
-- REPORT  : Accounting Suppliers (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_PURCHASE_ORDER_DTLS, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Accrual test query.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       fabuv.bu_name
       -- ,fabuv1.bu_name Profit_center_bu_name
     , cpod.PO_NUMBER
     , gcc1.segment1       ||
       '-'                 ||
              gcc1.segment2||
       '-'                 ||
              gcc1.segment3||
       '-'                 ||
              gcc1.segment4||
       '-'                 ||
              gcc1.segment5||
       '-'                 ||
              gcc1.segment6||
       '-'                 ||
              gcc1.segment7 Accrual_Account
			  , iodv.organization_name 
			  hps.party_site_name
			  psv.vendor_name
			    , cpod.vendor_id
                               , cpod.vendor_site_id
FROM
       cmr_accr_reconc_headers  crs
     , cmr_accr_reconc_dtls     card
     , cmr_purchase_order_dtls  cpod
     , fun_all_business_units_v fabuv
       -- , fun_all_business_units_v       fabuv1
     , gl_code_combinations gcc1
	 , inv_organization_definitions_v iodv
WHERE
       crs.cmr_accr_reconc_header_id   = card.cmr_accr_reconc_header_id
       AND cpod.cmr_po_distribution_id = crs.cmr_po_distribution_id
       AND cpod.PO_NUMBER              ='1781846'
       and crs.sold_to_business_unit_id= fabuv.bu_id
       -- and crs.profit_bu_iD= fabuv1.bu_id
       AND gcc1.code_combination_id                =crs.accrual_account_id
       and cpod.inventory_item_idinventory_item_id = esiv.inventory_item_id
       and crs.INVENTORY_ORGANIZATION_ID           = esiv.organization_id
	         AND iodv.organization_id          =crs.INVENTORY_ORGANIZATION_ID
			 AND hps.party_site_id          = pssv.party_site_id
       AND pssv.vendor_site_id        = b.vendor_site_id
	   
	   