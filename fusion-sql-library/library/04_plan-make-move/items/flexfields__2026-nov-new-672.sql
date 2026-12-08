-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, FND_VS_VALUE_SETS, FND_VS_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 672.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT      
            wwob.work_definition_id,
			wwob.organization_id,
			wwom.inventory_item_id,
            esiv.item_number,
            esiv.description,
			wsob.attribute_char1,
			al.description allergen
        FROM
		    wis_wd_operations_v          wwob,
            WIS_WD_OPERATION_MATERIALS  wwom,
			wis_standard_operations_b    wsob,
            egp_system_items_v  esiv,
			(
        SELECT
            eff.inventory_item_id,
            eff.organization_id,
			LISTAGG(vb.description, ', ') WITHIN GROUP (ORDER BY vb.description) description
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
			group BY
			eff.inventory_item_id,
            eff.organization_id
    )                            al
        WHERE
                1 = 1
		    	
            AND wwob.wd_operation_id=wwom.wd_operation_id
			AND wwob.standard_operation_id = wsob.standard_operation_id
            AND wwom.inventory_item_id = esiv.inventory_item_id
            AND wwom.organization_id = esiv.organization_id
			AND esiv.inventory_item_id = al.inventory_item_id(+)
            AND esiv.master_org_id = al.organization_id(+)