-- ============================================================
-- REPORT  : Onhand Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_WRITEOFF_COSTS, GL_DATE
-- PARAMS  : :P_COST_BOOK, :P_COST_METHOD, :P_COST_ORG, :P_FROM_DATE, :P_INV_ORG, :P_ITEM, :P_TO_DATE, :P_VALUATION_UNIT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 447.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Header
****************************************************************************************
Report Name: CST023 - Item Cost History Report

Changes:
__________________________________________________________________
Ver. Date          DESCRIPTION          by                        Ticket#       Requester
__________________________________________________________________	
1.0 8-NOv-23   Creation of report    Ishan Nayak                 SR850967    Franziska Koidl

__________________________________________________________________

****************************************************************************************
*/
WITH oh_asofdate AS
(
   Select * from 
 (SELECT costedvuonhandpeo.cost_book_id,
       costedvuonhandpeo.cost_org_id,
       costedvuonhandpeo.inventory_item_id,
       costedvuonhandpeo.inventory_org_id,
       SUM(costedvuonhandpeo.quantity_onhand) quantity,
       CASE cost_method_code
         WHEN 'STANDARD' THEN standard_cost
         WHEN 'PERPETUAL_AVERAGE' THEN perp_average_cost
         WHEN 'ACTUAL' THEN vu_unit_cost
         WHEN 'PERIODIC_AVERAGE' THEN periodic_avg_cost
         ELSE NULL
       END                                    unit_cost,
       costedvuonhandpeo.val_unit_id
	   , 1 link 
FROM   cst_attr_onhand_valuations CostedVuOnhandPEO
       
WHERE  1 = 1
   -- AND d.LINK = costedvuonhandpeo.link(+)
   AND Trunc(:p_from_date) > NVL(costedvuonhandpeo.start_date+1-1,:p_from_date-1)
   AND Trunc(:p_from_date) <= NVL(costedvuonhandpeo.end_date + 1,:p_from_date)
   AND ( ( costedvuonhandpeo.cost_org_id ) IN ( :P_Cost_Org )
          OR Coalesce (:P_Cost_Org, NULL) IS NULL )
   AND ( ( costedvuonhandpeo.inventory_item_id ) IN ( :P_Item )
          OR Coalesce (:P_Item, NULL) IS NULL )
   AND ( ( costedvuonhandpeo.cost_book_id ) IN ( :P_Cost_Book )
          OR Coalesce (:P_Cost_Book, NULL) IS NULL )
   AND ( ( costedvuonhandpeo.val_unit_id ) IN ( :P_Valuation_Unit )
          OR Coalesce (:P_Valuation_Unit, NULL) IS NULL )
GROUP  BY costedvuonhandpeo.cost_book_id,
          costedvuonhandpeo.cost_org_id,
          costedvuonhandpeo.inventory_item_id,
          costedvuonhandpeo.inventory_org_id,
          CASE cost_method_code
            WHEN 'STANDARD' THEN standard_cost
            WHEN 'PERPETUAL_AVERAGE' THEN perp_average_cost
            WHEN 'ACTUAL' THEN vu_unit_cost
            WHEN 'PERIODIC_AVERAGE' THEN periodic_avg_cost
            ELSE NULL
          END,
          costedvuonhandpeo.val_unit_id 
)		  c,
(SELECT '1' LINK1
        FROM   dual)  d
		where 1=1
		and d.link1 = c.link(+)
			  )
SELECT a.*,

SUM(a.cumu_qty) OVER(ORDER BY a."Transaction Date" 
     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
          AS "Cumulative Qty",
	SUM(a.Ext_Cumu_Val) OVER(ORDER BY a."Transaction Date" 
     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
          AS	  "Ext Cumulative Value"
FROM   (
SELECT   ccov.cost_org_name "Cost Organization" ,
         ccbv.cost_book_code "Cost Book" ,
         hou.NAME "Inventory Organization" ,
         NULL "Costing Status" ,
         NULL "Accounting Status" ,
         i.item_number "Item" ,
         i.description "Item Description" ,
         -- NULL "Resource" ,
         NULL "Transaction Type" ,
         'Beginning Balance' "Transaction Number" ,
         :p_from_date "Transaction Date",
         nvl(oh.quantity,0) "Transaction Quantity" ,
         NULL "Transaction Cost",
         NULL "Transaction Value",
         Round(nvl(oh.quantity,0) * nvl(abs(oh.unit_cost),0),5) Ext_Cumu_Val,
         nvl(oh.quantity,0) Cumu_Qty ,
		 
         0 "Moving Average Cost" ,
         NULL "Transaction UOM",
         NULL "Reference Type" ,
         NULL "Reference Number" ,
         NULL "Work Order Number" ,
         NULL "Transaction Identification",
         NULL "Valuation Structure Type",
         NULL "Valuation Structure Code",
         NULL val_unit ,
         NULL "Costed Date",
         NULL "Cost Profile",
         NULL "Receipt Without Cost",
         NULL "Referenced RMA Cost",
		 null COST_METHOD_CODE
FROM     
(
                SELECT *
                FROM   (
                                SELECT   ccdl.unit_cost,
                                         ccdl.gl_date,
                                         ct.inventory_org_id,
                                         ct.inventory_item_id,
                                         ct.cost_org_id,
                                         ct.cost_book_id,
                                         ct.val_unit_id,
                                         Row_number() OVER ( partition BY ct.inventory_item_id,ct.inventory_org_id, ct.cost_org_id, ct.cost_book_id, ct.val_unit_id ORDER BY ccdl.gl_date ) row_num
                                FROM     cst_transactions ct ,
                                         (
                                                 Select Distinct round(unit_cost, 5) unit_cost, transaction_id, gl_date from(
												  SELECT   Sum(clc.unit_cost) unit_cost ,
												           clc.eff_date gl_date,
														   ccdl.distribution_id,
														   clc.transaction_id
												  FROM     cst_cost_distribution_lines ccdl,
												  cst_cost_distributions ccd,
												  cst_layer_costs clc
												  WHERE    1=1
												  AND      ccd.distribution_id = ccdl.distribution_id
												  AND      clc.TRANSACTION_COST_ID  =  ccdl.TRANSACTION_COST_ID
												  AND      clc.distribution_id      = ccdl.distribution_id
												  AND      clc.cost_element_id =  ccdl.cost_element_id
												  AND      ccdl.accounting_line_type in ( 'INVENTORY_VALUATION','INVENTORY_WRITEOFF')
												  AND      ( (
                                                                         clc.inventory_item_id ) IN (:P_Item) )
												  AND      ( (
																	     ccd.cost_organization_id ) IN (:P_Cost_Org)
															 OR       COALESCE (:P_Cost_Org,NULL) IS NULL 
															 )
                                              AND      ( (
                                                                         clc.cost_book_id ) IN (:P_Cost_Book) )
												  GROUP BY ccdl.distribution_id ,
												           clc.eff_date,
														   clc.transaction_id
														   )
														   ) ccdl
                                WHERE    1=1
                                AND      ccdl.gl_date BETWEEN Nvl(:p_from_date,sysdate) AND      sysdate
                                
                                AND      ct.transaction_id = ccdl.transaction_id )
                WHERE  1=1
                AND    row_num = 1 ) ctt,
         cst_cost_orgs_v ccov ,
         cst_cost_books_vl ccbv ,
         egp_system_items_vl i ,
         hr_organization_units_f_tl hou ,
         oh_asofdate oh
WHERE    1=1
         --
         --
AND      ctt.inventory_org_id = i.organization_id
AND      ctt.inventory_item_id = i.inventory_item_id
         --
AND      hou.organization_id = i.organization_id
AND      hou.language = 'US'
         --

AND      ctt.cost_org_id = ccov.cost_org_id
         --
AND      ctt.cost_book_id = ccbv.cost_book_id

         -- Parameters --

AND      ( (
                           ccov.cost_org_id ) IN (:P_Cost_Org)
         OR       COALESCE (:P_Cost_Org,NULL) IS NULL 
		 )
AND      ( (
                           i.organization_id ) IN (:P_Inv_Org)
         OR       COALESCE (:P_Inv_Org,NULL) IS NULL )
AND      ( (
                           ccbv.cost_book_id ) IN (:P_Cost_Book)
         OR       COALESCE (:P_Cost_Book,NULL) IS NULL 
		 )
AND      ( (
                           i.inventory_item_id ) IN (:P_Item)
         OR       COALESCE (:P_Item,NULL) IS NULL 
		 )

UNION
SELECT   ccov.cost_org_name "Cost Organization" ,
         ccbv.cost_book_code "Cost Book" ,
         hou.NAME "Inventory Organization" ,
         csts.meaning "Costing Status" ,
         fas.meaning "Accounting Status" ,
         i.item_number "Item" ,
         i.description "Item Description" ,
         -- NULL "Resource" ,
         cattv.base_txn_type_name "Transaction Type" ,
         (nvl(txrs.meaning,cattv.base_txn_type_name)
                  ||' - '
                  ||ct.txn_source_doc_number) "Transaction Number" ,
		ct.transaction_date "Transaction Date",
         
         ct.transaction_qty "Transaction Quantity" ,
         abs(ccdl.unit_cost) "Transaction Cost",
         (Nvl(ct.transaction_qty,0)*Nvl( abs(ccdl.unit_cost),0)) "Transaction Value",
         (Nvl(ct.transaction_qty,0)*Nvl( abs(ccdl.unit_cost),0)) Ext_Cumu_Val,
         ct.transaction_qty Cumu_Qty,
         NULL "Moving Average Cost",
         ct.transaction_uom_code "Transaction UOM",
         txrs.meaning "Reference Type" ,
         ct.txn_source_ref_doc_number "Reference Number" ,
         Decode(ct.txn_source_ref_doc_type ,'WO',ct.txn_source_ref_doc_number,'') "Work Order Number" ,
         ct.transaction_id "Transaction Identification",
         cvsb.val_structure_type_code "Valuation Structure Type",
         cvsb.val_structure_code "Valuation Structure Code",
         cvut.val_unit_code val_unit ,
         ct.cost_date "Costed Date",
         ccfb.cost_profile_code "Cost Profile",
         crrc.meaning "Receipt Without Cost",
         crwc.meaning "Referenced RMA Cost",
		 ct.COST_METHOD_CODE
		
 FROM     
         (
		 Select Distinct round(unit_cost,5) unit_cost , transaction_id, gl_date,EVENT_TYPE_CODE from(
                  SELECT   Sum(clc.unit_cost) unit_cost ,
												           ccd.gl_date,
														   ccdl.distribution_id,
														   clc.transaction_id,
														   ccd.EVENT_TYPE_CODE
												  FROM     cst_cost_distribution_lines ccdl,
												  cst_cost_distributions ccd,
												  cst_layer_costs clc
												  WHERE    1=1
												  AND      ccd.distribution_id = ccdl.distribution_id
												  AND      clc.TRANSACTION_COST_ID  =  ccdl.TRANSACTION_COST_ID
												  AND      clc.distribution_id      = ccdl.distribution_id
												  AND      clc.cost_element_id =  ccdl.cost_element_id
												  AND      ccd.COST_TRANSACTION_TYPE != 'ADJUST'
												  AND      ccdl.accounting_line_type in ( 'INVENTORY_VALUATION','INVENTORY_WRITEOFF')
												  AND      ( (
                                                                         clc.inventory_item_id ) IN (:P_Item) )
                                              AND      ( (
                                                                         clc.cost_book_id ) IN (:P_Cost_Book) )
                                              AND      ( (
                                                                         clc.val_unit_id ) IN (:P_Valuation_Unit)
                                                       OR       COALESCE (:P_Valuation_Unit,NULL) IS NULL )
												  GROUP BY ccdl.distribution_id ,
												           ccd.gl_date,
														   clc.transaction_id,
														   ccd.EVENT_TYPE_CODE
						   )
						  
				  
				  ) ccdl ,
         cst_cost_orgs_v ccov ,
         -- cst_transactions ct ,
         cst_cost_books_vl ccbv ,
         egp_system_items_vl i ,
         hr_organization_units_f_tl hou ,
         fnd_lookup_values_vl csts ,
         fnd_lookup_values_vl fas ,
         fnd_lookup_values_vl txrs ,
         fnd_lookup_values_vl crrc ,
         fnd_lookup_values_vl crwc ,
		 
         cst_all_txn_types_v cattv ,
         cst_cost_profiles_b ccfb ,
      
         cst_val_structures_b cvsb,
         cst_val_units_b cvut
WHERE    1=1
    
         --
AND      ct.inventory_org_id = i.organization_id
AND      ct.inventory_item_id = i.inventory_item_id
         --
AND      hou.organization_id = i.organization_id
AND      hou.language = 'US'
         --
AND      cattv.base_txn_type_id = ct.base_txn_type_id
AND      cattv.base_txn_source_type_id != 0
         --
AND      ccfb.cost_profile_id = ct.cost_profile_id
         --
AND      cvsb.val_structure_id = ct.val_structure_id
         --
AND      cvut.val_unit_id = ct.val_unit_id

         --
AND      csts.lookup_code(+) = ct.cost_status
AND      csts.lookup_type(+) = 'CST_COST_STATUS'
AND      csts.enabled_flag(+) = 'Y'
         --
AND      fas.lookup_code(+) = ct.accounting_status
AND      fas.lookup_type(+) = 'CST_ACCOUNTING_STATUS'
AND      fas.enabled_flag(+) = 'Y'
         --
AND      txrs.lookup_code(+) = ct.txn_source_ref_doc_type
AND      txrs.lookup_type(+) = 'CST_COST_SOURCES'
AND      txrs.enabled_flag(+) = 'Y'
         --
AND      crrc.lookup_code(+) = ct.referenced_rma_cost_code
AND      crrc.lookup_type(+) = 'CST_REFERENCED_RMA_COST'
AND      crrc.enabled_flag(+) = 'Y'
         --
AND      crwc.lookup_code(+) = ct.receipt_without_cost_code
AND      crwc.lookup_type(+) = 'CST_RECEIPT_WITHOUT_COST'
AND      crwc.enabled_flag(+) = 'Y'
         --

AND      ct.cost_org_id = ccov.cost_org_id
         --
AND      ct.cost_book_id = ccbv.cost_book_id
         --
AND      ct.transaction_id = ccdl.transaction_id

         -- Parameters --
AND      trunc(ccdl.gl_date) BETWEEN :p_from_date AND :p_to_date
AND      ( (
                           ccov.cost_org_id ) IN (:P_Cost_Org)
        
		 )
AND      ( (
                           ccbv.cost_book_id ) IN (:P_Cost_Book)
       
		 )
AND      ( (
                           i.organization_id ) IN (:P_Inv_Org)
       
		 )
AND      ( (
                           ct.COST_METHOD_CODE ) IN (:P_Cost_Method)
        
		 )
AND      ( (
                           i.inventory_item_id ) IN (:P_Item)
        
		 )
AND      ( (
                           cvut.val_unit_id ) IN (:P_Valuation_Unit)
         OR       COALESCE (:P_Valuation_Unit,NULL) IS NULL )
		 UNION
SELECT   ccov.cost_org_name "Cost Organization" ,
         ccbv.cost_book_code "Cost Book" ,
         hou.NAME "Inventory Organization" ,
         csts.meaning "Costing Status" ,
         fas.meaning "Accounting Status" ,
         i.item_number "Item" ,
         i.description "Item Description" ,
        
         'Work in Process Product Cost Adjustment' "Transaction Type" ,
         (nvl(txrs.meaning,cattv.base_txn_type_name)
                  ||' - '
                  ||ct.txn_source_doc_number) "Transaction Number" ,
         ccdl.gl_date "Transaction Date",
         ct.transaction_qty "Transaction Quantity" ,
         ccdl.unit_cost "Transaction Cost",
         (Nvl(ct.transaction_qty,0)*Nvl( ccdl.unit_cost,0)) "Transaction Value",
         (Nvl(ct.transaction_qty,0)*Nvl( ccdl.unit_cost,0)) Ext_Cumu_Val,
         0 Cumu_Qty,
         NULL "Moving Average Cost",
         ct.transaction_uom_code "Transaction UOM",
         txrs.meaning "Reference Type" ,
         ct.txn_source_ref_doc_number "Reference Number" ,
         Decode(ct.txn_source_ref_doc_type ,'WO',ct.txn_source_ref_doc_number,'') "Work Order Number" ,
         ct.transaction_id "Transaction Identification",
         cvsb.val_structure_type_code "Valuation Structure Type",
         cvsb.val_structure_code "Valuation Structure Code",
         cvut.val_unit_code val_unit ,
         ct.cost_date "Costed Date",
         ccfb.cost_profile_code "Cost Profile",
         crrc.meaning "Receipt Without Cost",
         crwc.meaning "Referenced RMA Cost",
		 ct.COST_METHOD_CODE
		
 FROM     
         (
		 Select Distinct round(unit_cost,5) unit_cost , transaction_id, gl_date,EVENT_TYPE_CODE from(
                  SELECT   Sum(clc.unit_cost) unit_cost ,
												           to_date(to_char(clc.eff_date,'DD/MM/YYYY HH24:MI'), 'DD/MM/YYYY HH24:MI') gl_date,
														   ccdl.distribution_id,
														   clc.transaction_id,
														   ccd.EVENT_TYPE_CODE
												  FROM     cst_cost_distribution_lines ccdl,
												  cst_cost_distributions ccd,
												  (SELECT cl.unit_cost,
                                      cl.transaction_id,
                                      cl.transaction_cost_id,
                                      cl.distribution_id,
                                      cl.cost_element_id,
                                      cl.inventory_item_id,
                                      cl.cost_book_id,
                                      cl.val_unit_id,
									  cl.eff_date
                               FROM   cst_layer_costs cl
                               UNION
                               SELECT cl.unit_cost,
                                      cl.transaction_id,
                                      cl.transaction_cost_id,
                                      cl.distribution_id,
                                      cl.cost_element_id,
                                      cl.inventory_item_id,
                                      cl.cost_book_id,
                                      cl.val_unit_id,
									  cl.eff_date
                               FROM   cst_writeoff_costs cl) clc
												  WHERE    1=1
												  AND      ccd.distribution_id = ccdl.distribution_id
												  AND      clc.TRANSACTION_COST_ID  =  ccdl.TRANSACTION_COST_ID
												  AND      clc.distribution_id      = ccdl.distribution_id
												  AND      clc.cost_element_id =  ccdl.cost_element_id
												  AND      ccd.COST_TRANSACTION_TYPE = 'ADJUST'
												  AND      ccdl.accounting_line_type in ( 'INVENTORY_VALUATION','INVENTORY_WRITEOFF')
												  AND      ( (
                                                                         clc.inventory_item_id ) IN (:P_Item) )
                                              AND      ( (
                                                                         clc.cost_book_id ) IN (:P_Cost_Book) )
                                              AND      ( (
                                                                         clc.val_unit_id ) IN (:P_Valuation_Unit)
                                                       OR       COALESCE (:P_Valuation_Unit,NULL) IS NULL )
												  GROUP BY ccdl.distribution_id ,
												           to_date(to_char(clc.eff_date,'DD/MM/YYYY HH24:MI'), 'DD/MM/YYYY HH24:MI'),
														   clc.transaction_id,
														   ccd.EVENT_TYPE_CODE
						   )
						  
				  
				  ) ccdl ,
         cst_cost_orgs_v ccov ,
         cst_transactions ct ,
         cst_cost_books_vl ccbv ,
         egp_system_items_vl i ,
         hr_organization_units_f_tl hou ,
         fnd_lookup_values_vl csts ,
         fnd_lookup_values_vl fas ,
         fnd_lookup_values_vl txrs ,
         fnd_lookup_values_vl crrc ,
         fnd_lookup_values_vl crwc ,
		 
         cst_all_txn_types_v cattv ,
         cst_cost_profiles_b ccfb ,
         -- oh_asofdate oh ,
         cst_val_structures_b cvsb,
         cst_val_units_b cvut
WHERE    1=1
 
         --
AND      ct.inventory_org_id = i.organization_id
AND      ct.inventory_item_id = i.inventory_item_id
         --
AND      hou.organization_id = i.organization_id
AND      hou.language = 'US'
         --
AND      cattv.base_txn_type_id = ct.base_txn_type_id
AND      cattv.base_txn_source_type_id != 0
         --
AND      ccfb.cost_profile_id = ct.cost_profile_id
         --
AND      cvsb.val_structure_id = ct.val_structure_id
         --
AND      cvut.val_unit_id = ct.val_unit_id

         --
AND      csts.lookup_code(+) = ct.cost_status
AND      csts.lookup_type(+) = 'CST_COST_STATUS'
AND      csts.enabled_flag(+) = 'Y'
         --
AND      fas.lookup_code(+) = ct.accounting_status
AND      fas.lookup_type(+) = 'CST_ACCOUNTING_STATUS'
AND      fas.enabled_flag(+) = 'Y'
         --
AND      txrs.lookup_code(+) = ct.txn_source_ref_doc_type
AND      txrs.lookup_type(+) = 'CST_COST_SOURCES'
AND      txrs.enabled_flag(+) = 'Y'
         --
AND      crrc.lookup_code(+) = ct.referenced_rma_cost_code
AND      crrc.lookup_type(+) = 'CST_REFERENCED_RMA_COST'
AND      crrc.enabled_flag(+) = 'Y'
         --
AND      crwc.lookup_code(+) = ct.receipt_without_cost_code
AND      crwc.lookup_type(+) = 'CST_RECEIPT_WITHOUT_COST'
AND      crwc.enabled_flag(+) = 'Y'
        
AND      ct.cost_org_id = ccov.cost_org_id
         --
AND      ct.cost_book_id = ccbv.cost_book_id
         --
AND      ct.transaction_id = ccdl.transaction_id

         -- Parameters --
AND      trunc(ccdl.gl_date) BETWEEN :p_from_date AND :p_to_date
AND      ( (
                           ccov.cost_org_id ) IN (:P_Cost_Org)
      
		 )
AND      ( (
                           ccbv.cost_book_id ) IN (:P_Cost_Book)
        
		 )
AND      ( (
                           i.organization_id ) IN (:P_Inv_Org)
        
		 )
AND      ( (
                           ct.COST_METHOD_CODE ) IN (:P_Cost_Method)
       
		 )
AND      ( (
                           i.inventory_item_id ) IN (:P_Item)
        
		 )
AND      ( (
                           cvut.val_unit_id ) IN (:P_Valuation_Unit)
         OR       COALESCE (:P_Valuation_Unit,NULL) IS NULL )
         
         ) a
         
Order by a."Transaction Date"