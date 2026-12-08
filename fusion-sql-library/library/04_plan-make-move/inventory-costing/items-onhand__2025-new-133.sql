-- ============================================================
-- REPORT  : Items Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_B_COSTED_ATTR_ONHAND_V, CST_B_COSTED_VU_COSTS_V, CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS_X, INV_ORG_PARAMETERS
-- PARAMS  : :ITEM_CLASS, :ITEM_NUMBER, :ORG_CODE, :P_VAL_STR_NAME, :PRODUCT_LINE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 133@2024-10-03_130057 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--************************​
-- Author: Basavaraj Navalagi
-- Modification Date: 08/25/2020​
-- SR294361​
-- Requester: Mauricio Coronado
-- Approver: NA,SQL Perofrmace Tuning
--************************​
with b AS
                 (
                          SELECT
                                   cost_org_id
                                 , cost_book_id
                                 , val_unit_id
                                 , inventory_item_id
                                 , inventory_org_id
                                 , trim(sum(quantity)) total_quantity
                                 , max(vu_quantity)    vu_quantity
                          FROM
                                   --cst_costed_attr_onhand_v
								   cst_b_costed_attr_onhand_v
                          WHERE
                                   SYSDATE BETWEEN snapshot_date AND
                                   (
                                            eff_to_date-1
                                   )
                          group by
                                   cost_org_id
                                 , cost_book_id
                                 , val_unit_id
                                 , inventory_item_id
                                 , inventory_org_id
                 )
               , iod AS
                 (
                        SELECT
                               p.organization_id
                             , p.legal_entity_id legal_entity
                             , hou.NAME          organization_name
                        FROM
                               hr_all_organization_units_x hou
                             , inv_org_parameters          p
                        WHERE
                               p.organization_id = hou.organization_id
                 )
			,prim_cost_book
             as (
                            SELECT   book.cost_book_id , csv.inv_org_id
                                    FROM CST_COST_ORG_BOOKS book ,CST_COST_INV_ORGS csv
                                     WHERE book.PRIMARY_BOOK_FLAG='Y'
                                     and csv.cost_org_id=book.cost_org_id
                  )
           
            SELECT
                     c.cost_org_id
                   , c.cost_book_id
                   , c.val_unit_id
                   , (
                            select
                                   co.cost_org_name
                            from
                                   cst_cost_orgs_v co
                            where
                                   c.cost_org_id= co.cost_org_id
                                   and rownum   =1
                     )
                     Cost_Organization
                   , (
                            select
                                   cb.cost_book_code
                            from
                                   cst_cost_books_vl cb
                            where
                                   c.cost_book_id=cb.cost_book_id
                                   and rownum    =1
                     )
                     cost_book
                   , iod.organization_name
                   , j.organization_code
                   , vv.val_unit_code      Valuation_Unit
                   , vs.val_structure_code Val_Structure_Code
                   , c.inventory_item_id
                   , e.ATTRIBUTE1  Product_Class_Matrix
                   , e.description item_description
                   , c.snapshot_date
                   , e.Item_number        item_number
                   , eicb.ITEM_CLASS_NAME Item_Class
				   , case 
				         when csb.COST_ELEMENT_CODE='Material'
						 then (round(DECODE(max(c.cost_method_code), 'STANDARD',sum(c.unit_cost),max(c.unit_cost)),2))
						 else 0
					 end as MATERIAL_COST	
				 , case 
				         when csb.COST_ELEMENT_CODE='Overhead'
						 then (round(DECODE(max(c.cost_method_code), 'STANDARD',sum(c.unit_cost),max(c.unit_cost)),2))
						 else 0
					 end as OVERHEAD_COST	
                  , case 
				         when csb.COST_ELEMENT_CODE like 'Markup%'
						 then (round(DECODE(max(c.cost_method_code), 'STANDARD',sum(c.unit_cost),max(c.unit_cost)),2))
						 else 0
					 end as MARKUP_COST			
                   , case 
				         when csb.COST_ELEMENT_CODE='Labor'
						 then (round(DECODE(max(c.cost_method_code), 'STANDARD',sum(c.unit_cost),max(c.unit_cost)),2))
						 else 0
					 end as LABOUR_COST
 					 
                      -- (
                            -- select
                                   -- (round(DECODE(max(ccv.cost_method_code), 'STANDARD',sum(ccv.unit_cost),max(ccv.unit_cost)),2))
                            -- from
                                   -- cst_costed_vu_costs_v ccv
                                 -- , CST_COST_ELEMENTS_B   csb
                            -- where
                                   -- ccv.cost_element_id      =csb.cost_element_id
                                   -- and csb.COST_ELEMENT_CODE='Material'
                                   -- and ccv.cost_book_id     =c.cost_book_id
                                   -- and ccv.cost_org_id      =c.cost_org_id
                                   -- and ccv.inventory_item_id=c.inventory_item_id
                                   -- and ccv.val_unit_id      =c.val_unit_id
                                   -- and SYSDATE BETWEEN ccv.snapshot_date AND
                                   -- (
                                          -- ccv.eff_to_date-1
                                   -- )
                     -- )
                     -- MATERIAL_COST
                   -- , (
                            -- select
                                   -- (round(DECODE(max(ccv.cost_method_code), 'STANDARD',sum(ccv.unit_cost),max(ccv.unit_cost)),2))
                            -- from
                                   -- cst_costed_vu_costs_v ccv
                                 -- , CST_COST_ELEMENTS_B   csb
                            -- where
                                   -- ccv.cost_element_id      =csb.cost_element_id
                                   -- and csb.COST_ELEMENT_CODE='Overhead'
                                   -- and ccv.cost_book_id     = c.cost_book_id
                                   -- and ccv.cost_org_id      =c.cost_org_id
                                   -- and ccv.inventory_item_id= c.inventory_item_id
                                   -- and ccv.val_unit_id      =c.val_unit_id
                                   -- and SYSDATE BETWEEN ccv.snapshot_date AND
                                   -- (
                                          -- ccv.eff_to_date-1
                                   -- )
                     -- )
                     -- OVERHEAD_COST
                   -- , (
                            -- select
                                   -- (round(DECODE(max(ccv.cost_method_code), 'STANDARD',sum(ccv.unit_cost),max(ccv.unit_cost)),2))
                            -- from
                                   -- cst_costed_vu_costs_v ccv
                                 -- , CST_COST_ELEMENTS_B   csb
                            -- where
                                   -- ccv.cost_element_id          =csb.cost_element_id
                                   -- and csb.COST_ELEMENT_CODE like 'Markup%'
                                 --  in('Markup-M01','Markup-M41','Markup-P41','Markup-P02')
                                   -- and ccv.cost_book_id     = c.cost_book_id
                                   -- and ccv.cost_org_id      =c.cost_org_id
                                   -- and ccv.inventory_item_id= c.inventory_item_id
                                   -- and ccv.val_unit_id      =c.val_unit_id
                                   -- and SYSDATE BETWEEN ccv.snapshot_date AND
                                   -- (
                                          -- ccv.eff_to_date-1
                                   -- )
                     -- )
                     -- MARKUP_COST
                   -- , (
                            -- select
                                   -- (round(DECODE(max(ccv.cost_method_code), 'STANDARD',sum(ccv.unit_cost),max(ccv.unit_cost)),2))
                            -- from
                                   -- cst_costed_vu_costs_v ccv
                                 -- , CST_COST_ELEMENTS_B   csb
                            -- where
                                   -- ccv.cost_element_id      =csb.cost_element_id
                                   -- and csb.COST_ELEMENT_CODE='Labor'
                                   -- and ccv.cost_book_id     = c.cost_book_id
                                   -- and ccv.cost_org_id      =c.cost_org_id
                                   -- and ccv.inventory_item_id= c.inventory_item_id
                                   -- and ccv.val_unit_id      =c.val_unit_id
                                   -- and SYSDATE BETWEEN ccv.snapshot_date AND
                                   -- (
                                          -- ccv.eff_to_date-1
                                   -- )
                     -- )
                                               -- LABOUR_COST
                   , round(sum(unit_cost),2)   total_unit_cost
                   , max(uom_code)             uom_code
                   , max(currency_code)        currency_code
                   , max(cost_method_code)     cost_method_code
                   , e.ATTRIBUTE1           AS ProductLine
            FROM
                     --cst_costed_vu_costs_v c
					 cst_b_costed_vu_costs_v c
                   , b
                   , iod
                   , inv_org_parameters   j
                   , egp_system_items_vl  e
                   , cst_val_structures_b vs
                   , CST_VAL_UNITS_VL     vv
                   , EGP_ITEM_CLASSES_vl  eicb
				   , CST_COST_ELEMENTS_B  csb
				  
                 
            WHERE
                     SYSDATE BETWEEN c.snapshot_date AND
                     (
                              c.eff_to_date-1
                     )
					 and c.cost_element_id =csb.cost_element_id(+)
                     and c.cost_org_id  = b.cost_org_id
                     AND c.cost_book_id = b.cost_book_id
                     AND c.cost_book_id IN
                     (
                            SELECT
                                   book.cost_book_id
                            FROM
                                   prim_cost_book book
                            WHERE 1=1
                                   
                                   and j.organization_id    =book.inv_org_id
                     )
                     AND c.val_unit_id       = b.val_unit_id
                     AND c.inventory_item_id = b.inventory_item_id
                     and iod.organization_id =j.organization_id
                     ------------------
                     and e.inventory_item_id     =c.inventory_item_id
                     and iod.organization_id     =e.organization_id
                     AND e.item_catalog_group_id = eicb.item_class_id(+)
                     ------------------
                     and c.val_unit_id       =vv.val_unit_id (+)
                     and vv.val_structure_id = vs.val_structure_id(+)
                     and
                     (
                              vs.val_structure_id in (:p_val_str_name)
                              or COALESCE (:p_val_str_name,null) is null
                     )
                     AND b.inventory_org_id= iod.organization_id
                     AND
                     (
                              j.organization_id in(:org_code)
                              or COALESCE (:org_code,null) is null
                     )
                     AND
                     (
                              e.inventory_item_id IN (:item_number)
                              or COALESCE (:item_number,null) is null
                     )
                     AND
                     (
                              e.item_catalog_group_id IN (:item_class)
                              or COALESCE (:item_class,null) is null
                     )
                     AND
                     (
                              e.attribute1 IN (:product_Line)
                              or COALESCE (:product_Line,null) is null
                     )
                   
            group by
                     c.cost_org_id
					,csb.cost_element_code
                   , c.cost_book_id
                   , eicb.ITEM_CLASS_NAME
                   , c.val_unit_id
                   , e.ATTRIBUTE1
                   , vs.val_structure_id
                   , c.inventory_item_id
                   , e.Item_number
                   , e.description
                   , iod.organization_name
                   , j.organization_code
                   , e.item_catalog_group_id
                   , c.snapshot_date
                   , vv.val_unit_code
                   , vs.val_structure_code