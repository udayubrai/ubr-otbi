-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_CHANGE_LINES_B, EGO_ENGINEERING_CHANGES_B, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_B, EGP_ITEM_REVISIONS_B, EGP_PHASES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, INV_ORG_PARAMETERS, MSC_SAFETY_STOCK_TXNS, MSC_SYSTEM_ITEMS
-- PARAMS  : :CH_NOTICE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 94.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*********************************************************************************************************************************************************************
Report Name: PLM066 - Disposition BOM Change Details Report

Changes:
____________________________________________________________________________________________________________________________________________________________________
Version		Date			DESCRIPTION													    by			Ticket#		Remark
____________________________________________________________________________________________________________________________________________________________________					
1.0			24-Jan-2022		Added ID to the report and data model, and insert header		S.Kenova	SR705871    Report ID: PLM066
							Created Report folder in DevOps and added all files			
______________________________________________________________________________________________________________________________

********************************************************************************************************************************************************************
*/
WITH CHANGE AS
     (
            SELECT                   distinct
                   egb.CHANGE_ID
                 , ecl.change_line_id
            FROM
                   EGO_CHANGE_LINES_B        ecl
                 , EGO_ENGINEERING_CHANGES_B egb
            WHERE
                   1                 = 1
                   AND egb.CHANGE_ID = ecl.CHANGE_ID
                   AND egb.CHANGE_NOTICE IN (:CH_NOTICE)
     ),
	 Document_typ as
     (
            select
                   eieb.inventory_item_id
                 , eieb.organization_id
                 , eieb.attribute_char9 Document_Type
                 , eieb.category_code
            from
                   ego_item_eff_b     eieb
                 , inv_org_parameters iop
            where
                   eieb.context_code in('Cohu_Doc_Details')
                   and eieb.implementation_date is not null
                   and eieb.acd_type                      = 'PROD'
                   and sysdate between eieb.version_start_date and nvl(eieb.version_end_date, sysdate + 1)
                   and eieb.organization_id = iop.organization_id
                   and iop.organization_id  = iop.master_organization_id
     )
SELECT *
FROM
       (
              SELECT
                     LEVEL                  BOM_LVL
                   , ESI1.inventory_item_id affected_itm_id
                   , ESI1.organization_id   affected_itm_org_id
                   , ESI1.item_number       affected_item
                   , (
                            select
                                   esiv.Description
                            from
                                   egp_system_items_vl esiv
                            where
                                   esiv.inventory_item_id  = ESI1.inventory_item_id
                                   and esiv.organization_id=ESI1.organization_id
                     )
                     affected_itm_desc
                   , (
                            SELECT
                                   r.revision
                            FROM
                                   egp_item_revisions_b r
                            WHERE
                                   r.inventory_item_id   = ESI1.inventory_item_id
                                   AND r.organization_id = ESI1.organization_id
                                   AND SYSDATE BETWEEN r.effectivity_Date AND NVL (r.end_effectivity_Date, SYSDATE + 1)
                                   and r.implementation_date is not null
                     )
                                          affected_item_rev
                   , eicA.ITEM_CLASS_CODE affected_itm_class
                   , (
                            select
                                   phase.PHASE_NAME
                            from
                                   EGP_PHASES_VL phase
                            where
                                   phase.PHASE_CODE= ESI1.current_phase_code
                     )
                                            affected_itm_phase_code
                   , ESI2.inventory_item_id comp_itm_id
                   , ESI2.organization_id   comp_itm_org_id
                   , ESI2.item_number       comp_Item
                   , (
                            select
                                   esiv.Description
                            from
                                   egp_system_items_vl esiv
                            where
                                   esiv.inventory_item_id  = ESI2.inventory_item_id
                                   and esiv.organization_id=ESI2.organization_id
                     )
                     comp_itm_desc
                   , (
                            SELECT
                                   r.revision
                            FROM
                                   egp_item_revisions_b r
                            WHERE
                                   r.inventory_item_id   = ESI2.inventory_item_id
                                   AND r.organization_id = ESI2.organization_id
                                   AND SYSDATE BETWEEN r.effectivity_Date AND NVL (r.end_effectivity_Date, SYSDATE + 1)
                                   and r.implementation_date is not null
                     )
                                          comp_item_rev
                   , eicC.ITEM_CLASS_CODE comp_itm_class
                   , (
                            select
                                   phase.PHASE_NAME
                            from
                                   EGP_PHASES_VL phase
                            where
                                   phase.PHASE_CODE= ESI2.current_phase_code
                     )
                                            comp_itm_phase_code
                   , ECB.item_num           SEQUENCE
                   , ECB.component_quantity QUANTITY
                   , case
                            when ecb.ACD_TYPE=1
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then 'Added'
                            when ecb.ACD_TYPE=2
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then 'Updated'
                            when ecb.ACD_TYPE=3
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then 'Disabled'
                            when ecb.ACD_TYPE=4
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then 'Deleted'
                            when ecb.ACD_TYPE=5
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then 'Copied'
                                   else 'No Change'
                     end Change_Operation
                   , case
                            when ecb.ACD_TYPE IN (1
                                                , 2
                                                , 3
                                                , 4
                                                , 5)
                                   AND ecb.CHANGE_ID IN
                                   (
                                          SELECT
                                                 CHANGE_ID
                                          FROM
                                                 CHANGE
                                   )
                                   then
                                   (
                                          SELECT
                                                 fnd.Description
                                          from
                                                 fnd_lookup_values_vl fnd
                                          where
                                                 fnd.lookup_code    =ecb.ACD_TYPE
                                                 and fnd.lookup_type='EGP_ACD_TYPE'
                                   )
                                   ELSE 'No changes done'
                     end Change_Operation_Desc
                   , ECB.IMPLEMENTATION_DATE
                   , ECB.effectivity_date
                   , ECB.disable_date
				   ,(
						select  
							   sum(m1.Safety_Stock_Quantity) Safety_Stock
							  
						from msc_system_items m,msc_safety_stock_txns m1,EGP_SYSTEM_ITEMS_B e 
						where 1=1
						and m.ITEM_NAME=e.item_number
						and m.Plan_id = -1
						and m.Inventory_item_id=m1.Inventory_item_id
						and m.Organization_id=m1.Organization_id
						--and trunc(nvl(m1.PERIOD_START_DATE, sysdate)) >= trunc(sysdate)
						--and m.Organization_id=e.Organization_id
						and e.Inventory_item_id=ESI2.Inventory_item_id
						and e.Organization_id=ESI2.Organization_id
					 )Safety_Stock
					 ,(
						select  
							 -- m.organization_code
						Listagg(SUBSTR(m.organization_code, 0, 1), '##') within GROUP (ORDER BY m.organization_code) 
						from msc_system_items m,msc_safety_stock_txns m1,EGP_SYSTEM_ITEMS_B e 
						where 1=1
						and m.ITEM_NAME=e.item_number
						and m.Plan_id = -1
						and m.Inventory_item_id=m1.Inventory_item_id
						and m.Organization_id=m1.Organization_id
						--and trunc(nvl(m1.PERIOD_START_DATE, sysdate)) >= trunc(sysdate)
						--and m.Organization_id=e.Organization_id
						and e.Inventory_item_id=ESI2.Inventory_item_id
						and e.Organization_id=ESI2.Organization_id
						and m.organization_code <> 'GIM'
						 GROUP BY
                         m.ITEM_NAME
					 )Safety_Stock_Org
				  -- , Document_typ.Document_Type
				  , (
                SELECT
                         Listagg(SUBSTR(organization_code, 0, 1), '##') within GROUP (ORDER BY organization_code)
                FROM
                         egp_system_items_vl
                WHERE
                         item_number            = ESI1.ITEM_NUMBER
                         and organization_code <> 'GIM'
                GROUP BY
                         item_number
       )
            AS ORGANIZATION_CODE_CO
			,(select (case when qty_change.component_quantity<>ECB.component_quantity 
			        then 'Yes'
					else 'No'
					end) qty
     			from 
			    egp_components_b qty_change 
				where 
				    ECB.OLD_COMPONENT_SEQUENCE_ID=qty_change.COMPONENT_SEQUENCE_ID	
                    AND ecb.ACD_TYPE=2					
                     
				)Qty_changed_flag
              FROM
                     egp_components_b   ECB
                   , egp_structures_b   ESB
                   , egp_system_items_b ESI1
                   , egp_system_items_b ESI2
                   , EGP_ITEM_CLASSES_B eicA
                   , EGP_ITEM_CLASSES_B eicC
				   -- , Document_typ Document_typ
              WHERE
                     ECB.bill_sequence_id                  = ESB.source_bill_sequence_id
                     AND ESB.pk1_value                     = ESI1.inventory_item_id
                     AND ESB.pk2_value                     = ESI1.organization_id
                     AND ESI1.item_catalog_group_id        = eicA.item_class_id
                     AND ESI2.item_catalog_group_id        = eicC.item_class_id
					 -- and ESI2.inventory_item_id            = Document_typ.inventory_item_id(+)
                     -- and eicC.item_class_code              = Document_typ.category_code(+)
                     AND ECB.pk1_value                     = ESI2.inventory_item_id
                     AND ECB.pk2_value                     = ESI2.organization_id
                     AND ECB.IMPLEMENTATION_DATE IS NOT NULL
                     AND ESI2.organization_id              = ESI1.organization_id
                     -- AND ESB.alternate_bom_designator      = 'Primary' 
					 START WITH ESI1.item_number in (
                                SELECT DISTINCT
                                       item.ITEM_NUMBER PROD
                                FROM
                                       EGO_CHANGE_LINES_B        ecl
                                     , egp_system_items_B        item
                                     , EGO_ENGINEERING_CHANGES_B egb
                                WHERE
                                       1                          = 1
                                       AND egb.CHANGE_ID          = ecl.CHANGE_ID
                                       AND item.inventory_item_id = ecl.PK1_VALUE
                                       AND item.ORGANIZATION_ID   = ecl.ORGANIZATION_ID
                                       -- AND egb.CHANGE_NOTICE IN (:CH_NOTICE)
                         )
                     -- AND ESI1.organization_id              =
                     -- (
                            -- SELECT
                                   -- o.organization_id
                            -- FROM
                                   -- INV_ORG_PARAMETERS o
                            -- WHERE
                                   -- o.organization_code = 'GIM'
                     -- )
                     --**BOM Changes**--
                     -- AND ECB.IMPLEMENTATION_DATE             IS NOT NULL
                     -- AND to_timestamp(ECB.effectivity_date) <= sysdate
                     -- AND NVL(ECB.disable_date,to_timestamp(sysdate)+1) > sysdate
                     AND ecb.CHANGE_ID in
                     (
                            SELECT
                                   egb.CHANGE_ID
                            FROM
                                   CHANGE egb
                     )
                     AND ecb.change_line_id in
                     (
                            SELECT
                                   egb.change_line_id
                            FROM
                                   CHANGE egb
                     )
                     CONNECT BY ESI1.item_number = PRIOR ESI2.item_number
                     -- AND ESI1.organization_id    =
                     -- (
                            -- SELECT
                                   -- o.organization_id
                            -- FROM
                                   -- INV_ORG_PARAMETERS o
                            -- WHERE
                                   -- o.organization_code = 'GIM'
                     -- )
                     --**BOM Changes**--
                     -- AND ECB.IMPLEMENTATION_DATE             IS NOT NULL
                     -- AND to_timestamp(ECB.effectivity_date) <= sysdate
                     -- AND NVL(ECB.disable_date,to_timestamp(sysdate)+1) > sysdate
                     AND ecb.CHANGE_ID in
                     (
                            SELECT
                                   egb.CHANGE_ID
                            FROM
                                   CHANGE egb
                     )
                     AND ecb.change_line_id in
                     (
                            SELECT
                                   egb.change_line_id
                            FROM
                                   CHANGE egb
                     )
                     --ORDER SIBLINGS BY ESI1.item_number, ECB.item_num	
       )