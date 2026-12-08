-- ============================================================
-- REPORT  : Shipments (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, FND_LOOKUP_VALUES, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 138@2024-10-04_152233 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
	ReportName/DataModelName:ENFI inv Org Deliver To Location DM
	DataSetName: Datamodel
	Purpose: ENFI inv Org Deliver To Location Report
	************************************************************************
	Change History:
	---DEPO Repair linkage remove

	************************************************************************
	** Ver   Date           Author              Description
	** --   --------       -------           -------------------------------
	** 1    08/05/23       Sreekanth N          Initial Version 1.0
	***************************************************************************/
	/*SELECT iop.organization_code ,
		   iop.organization_id,
		   flv.lookup_code,
		   flv.meaning
	  FROM inv_org_parameters iop,
		   fnd_lookup_values flv
	 WHERE flv.LOOKUP_TYPE (+) ='XXENFI_DELIVER_LOCATION'
	   AND iop.attribute3 = flv.meaning (+)
	   AND flv.language='US'
	   AND flv.enabled_flag='Y'
	   AND (iop.organization_code  IN (:p_org) OR coalesce(:p_org, NULL) IS NULL )*/
	with DELIVER_LOC as (SELECT iop.organization_code ,
		   iop.organization_id,
		   flv.lookup_code,
		   flv.meaning
		   --:p_org param
	  FROM inv_org_parameters iop,
		   fnd_lookup_values flv
	 WHERE flv.LOOKUP_TYPE (+) ='XXENFI_DELIVER_LOCATION'
	   AND iop.attribute3 = flv.meaning (+)
	   AND flv.language='US'
	   AND flv.enabled_flag='Y'
	 --  AND (iop.organization_code  IN (:p_org) OR coalesce(:p_org, NULL) IS NULL )
	   )
,paramater As 
           ( (SELECT regexp_substr(:p_org,'[^|]+', 1,LEVEL) input_p
           	 FROM dual
             CONNECT BY regexp_substr(:p_org,'[^|]+', 1, LEVEL) IS NOT NULL)
           
           )	   
	   
	 /* SELECT loc.organization_code,
			 loc.organization_id,
			 loc.lookup_code,-- Repair_Location_code,
			 loc.meaning, --Repair_Location
	         ecv.category_name,
			 ecv.attribute6 iris_product_subcategory
				
		FROM egp_categories_vl ecv,
			 DELIVER_LOC loc
	   WHERE 1=1 
		 AND ((loc.organization_code||'|'||ecv.category_name)  IN   (SELECT regexp_substr(:p_org,'[^,]+', 1,level)
																	 FROM dual
															   CONNECT BY regexp_substr(:p_org,'[^,]+', 1, level) is not null)
					
				)
	UNION*/
	/* SELECT  loc.organization_code,
			 loc.organization_id,
			 loc.lookup_code,-- Repair_Location_code,
			 loc.meaning, --Repair_Location	
			 null category_name,
			 null iris_product_subcategory
		FROM --egp_categories_vl ecv,
			 DELIVER_LOC loc
	   WHERE 1=1 
		 AND  loc.organization_code in (SELECT regexp_substr(:p_org,'[^|,]+', 1,level)
																	 FROM dual
															   CONNECT BY regexp_substr(:p_org,'[^|,]+', 1, level) is not null)
															   
UNION		*/													   
/*SELECT 
 loc.organization_code organization_code,
 loc.organization_id,
 loc.lookup_code lookup_code,
 loc.meaning,
cat_b.CATEGORY_NAME as category_name,
cat_b.attribute6 iris_for_component
FROM
 egp_item_categories item_cat
,egp_categories_vl cat_b
,egp_category_sets_vl cat_set
,egp_system_items_b itm
,DELIVER_LOC loc
WHERE 1=1
and item_cat.category_id = cat_b.category_id
and item_cat.category_set_id = cat_set.category_set_id
and CATEGORY_SET_NAME = 'Enfinitec Inventory Catalog'
AND item_cat.inventory_item_id=itm.inventory_item_id
AND item_cat.organization_id=itm.organization_id
--and itm.orgnization_id=itm.master_org_id
AND item_cat.organization_id=loc.organization_id
AND (loc.organization_code||'|'||itm.item_number) IN   (SELECT regexp_substr(:p_org,'[^,]+', 1,level)
																	 FROM dual
															   CONNECT BY regexp_substr(:p_org,'[^,]+', 1, level) is not null)*/
SELECT  loc.organization_code organization_code,
        loc.organization_id,
        loc.lookup_code lookup_code,
        loc.meaning,			 
/* 	    mc.category_name as category_name, */ -- Commented by Sreekanth on 03NOV2023
        itm.item_number as category_name, -- Added by Sreekanth on 03NOV2023
	   -- mcb.attribute6 iris_for_component
	   ( SELECT LOOKUP_CODE  
           FROM fnd_lookup_values 
	      WHERE meaning=mcb.attribute6
		    AND LOOKUP_TYPE ='XXENFI_IRIS_PRODUCTS'
            AND LANGUAGE='US'
	        AND enabled_flag='Y') iris_for_component -- Add by  sreekanth on 08NOV2023

  FROM  egp_categories_tl mc
	   ,egp_categories_b mcb
       ,egp_item_categories mic
       ,egp_category_sets_tl mcs
       ,egp_system_items_b itm
       ,DELIVER_LOC loc
 WHERE  1=1
/*     AND (loc.organization_code||'|'||itm.item_number) IN   (SELECT regexp_substr(:p_org,'[^,]+', 1,level)
																	 FROM dual
															   CONNECT BY regexp_substr(:p_org,'[^,]+', 1, level) is not null) */
															   
  AND (loc.organization_code,itm.item_number)  in (SELECT REGEXP_SUBSTR(input_p, '[^, ]+', 1, 1) org, 
                                                          REGEXP_SUBSTR(input_p, '[^, ]+', 1, 2) item 
													 FROM paramater )															   
  AND loc.organization_id = mic.organization_id
  AND mcs.category_set_id = mic.category_set_id
  AND UPPER(mcs.category_set_name) = UPPER('Enfinitec Inventory Catalog')
  AND mcs.LANGUAGE = 'US'
  AND mc.category_id = mic.category_id
  AND mcb.category_id = mic.category_id
  AND mc.LANGUAGE = 'US'
  AND mic.inventory_item_id=itm.inventory_item_id
  AND mic.organization_id=itm.organization_id
--and itm.orgnization_id=itm.master_org_id
  AND mic.organization_id=loc.organization_id