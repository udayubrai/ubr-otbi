-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_V, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ITEM_NUMBER, :P_ORGCODE, :P_WORK_DEF_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 671.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   	             Placard Report                  	                             |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
|  22 Dec 2025    		| Chinmayee K      | Creation of the report as per the   spec document	     |
*===================================================================================================*
*/
---Data set 1 ---For Work definition Item and its Allergens
SELECT
    wwdn.work_def_name,
    esib.item_number      "Item",
    esib.description      "Item Description",
	esib.inventory_item_id,
	esib.organization_id,
    iop.organization_code "Plant",
    alle.attribute_char1   "allergen",
	wwd.work_definition_id,
	alle.description
FROM
    wis_work_definitions         wwd,
    wis_work_definition_names_tl wwdn,  
    wis_work_methods_tl          wwmtl,
    inv_org_parameters           iop,
    egp_system_items_v           esib,
    (
        SELECT
            eff.inventory_item_id,
            eff.organization_id,
            eff.attribute_char1,
			vb.description
        FROM
            ego_item_eff_b eff,
			fnd_vs_value_sets vs,
            fnd_vs_values_vl  vb
        WHERE
                1 = 1
            AND eff.context_code = 'Allergen'     ----(as Specified in spec Document)
            AND eff.attribute_char2 = 'Known To Contain'   ----(as Specified in spec Document)
			AND eff.attribute_char1 = vb.value
			AND vs.value_set_code = 'KCO Allergen'  ----(as Specified in spec Document)
            AND vs.value_set_id = vb.value_set_id
            AND vb.description IS NOT NULL
            AND vb.enabled_flag = 'Y'
    )                            alle
WHERE
        1 = 1
    AND wwd.work_definition_name_id = wwdn.work_definition_name_id
    AND wwdn.language = 'US'
    AND wwd.work_method_id = wwmtl.work_method_id
    AND wwmtl.language = 'US'
    AND wwmtl.work_method_name = 'Process Manufacturing' -----------(as Specified in spec Document)
    AND wwd.organization_id = iop.organization_id
    AND iop.mfg_plant_flag = 'Y'
    AND wwd.inventory_item_id = esib.inventory_item_id
    AND wwd.organization_id = esib.organization_id
    --AND esib.item_number = '0-00036'
    AND esib.inventory_item_id = alle.inventory_item_id (+)
    AND esib.master_org_id = alle.organization_id (+)
	AND ( iop.organization_code IN (:p_orgcode )
          OR least (:p_orgcode) IS NULL )
    AND ( esib.item_number in (:p_Item_number )
          OR least (:p_Item_number) IS NULL )
       AND ( wwdn.work_def_name in (:p_work_def_name )
          OR least (:p_work_def_name) IS NULL ) 		  
	order by 
	iop.organization_code,
	alle.attribute_char1