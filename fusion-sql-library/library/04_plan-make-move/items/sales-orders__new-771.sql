-- ============================================================
-- REPORT  : Sales Orders (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FND_LOOKUPS, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG, :P_WO_NUM, :P_WO_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 771.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Header
*******************************************************************************************************************************************
Report Name: MFG017 - Work Order Material Variance Report

Changes:
___________________________________________________________________________________________________________________________________________
Date				DESCRIPTION										by				Ticket#			Remark
___________________________________________________________________________________________________________________________________________
25-Nov-2021			Correction of description and insert header		Franz Keller	SR650507 / CR656899 (20.Jan_2022)
___________________________________________________________________________________________________________________________________________
*******************************************************************************************************************************************
*//*SR297911  MFG017 Work Order Material Variance Report RICE 239 */ 
-- REQUIRED_DATE
-- START_DATE
-- COMPLETION_DATE 
select iop.organization_code,
wwo.work_order_number,
wwo.ATTRIBUTE_CHAR4 parent_wo_number,
esi1.item_number End_item,
esit1.description End_item_desc,
wwop.operation_seq_number,
wwop.operation_type,
to_char(wwop.planned_start_date,'dd/mon/yyyy') start_date,
--wwop.planned_start_date start_date,  -- original 
to_char(wwop.planned_completion_date,'dd/mon/yyyy')completion_date,
--wwop.planned_completion_date completion_date,  -- original 
wwot.operation_name,
wwot.operation_description,
esi2.item_number component_item,
esit2.description component_item_desc,
wwom.item_revision,
to_char(wwom.required_date,'dd/mon/yyyy') required_date,
--wwom.required_date required_date, -- original 
fl.meaning supply_type,
nvl(wwom.quantity,0) quantity_required,
nvl(wwom.issued_quantity,0) issued_quantity,
nvl(wwom.remaining_allocated_quantity,0) allocated_not_issued,
(case 
--	when wwom.supply_type = 'Bulk' then 'Issue NA'
        when nvl(wwom.issued_quantity,0) = 0  then 'Open'
	when (nvl(wwom.quantity,0) - nvl(wwom.issued_quantity,0)) = 0  then 'No Variance'
	when (nvl(wwom.quantity,0) - nvl(wwom.issued_quantity,0)) < 0  then 'Over Issued'
	when (nvl(wwom.quantity,0) - nvl(wwom.issued_quantity,0)) <> 0 then 'Parially Issued'
	else 'NA'
 end) status ,
nvl(wwom.quantity,0) - nvl(wwom.issued_quantity,0) open_quantity
from 
wie_work_orders_b wwo,
inv_org_parameters iop,
wie_wo_operations_b wwop,
wie_wo_operations_tl wwot,
wie_wo_operation_materials wwom,
egp_system_items_b esi1,
EGP_SYSTEM_ITEMS_TL esit1,
egp_system_items_b esi2,
EGP_SYSTEM_ITEMS_TL esit2,
fnd_lookups fl,
wie_wo_statuses_tl wws
where 1=1
and wwo.organization_id = iop.organization_id
and wwop.organization_id = wwo.organization_id
and wwop.work_order_id = wwo.work_order_id
and wwop.wo_operation_id = wwot.wo_operation_id
and wwop.organization_id = wwom.organization_id
and wwop.work_order_id = wwom.work_order_id
and wwop.wo_operation_id = wwom.wo_operation_id
and wwo.organization_id = esi1.organization_id
and wwo.organization_id = esit1.organization_id
and wwo.inventory_item_id = esi1.inventory_item_id
and wwo.inventory_item_id = esit1.inventory_item_id
and wwom.organization_id = esi2.organization_id
and wwom.organization_id = esit2.organization_id
and wwom.inventory_item_id = esi2.inventory_item_id
and wwom.inventory_item_id = esit2.inventory_item_id
and wwom.supply_type = fl.lookup_code
and wwo.work_order_status_id = wws.wo_status_id
and fl.lookup_type in ('EGP_WIP_SUP_TYPE','ORA_WIE_WO_SUPPLY_TYPE')
and wwot.language = 'US'
and esit1.language = 'US'
and esit2.language = 'US'
and fl.meaning <> 'Bulk'
and iop.organization_code = :p_org
and (wwo.work_order_number in (:p_wo_num) or coalesce (:p_wo_num,null) is null)
and (wws.wo_status_name in (:p_wo_status) or coalesce (:p_wo_status,null) is null)
and wwom.inventory_item_id = esit2.inventory_item_id  -- added by ajitabh SR297911
ORDER BY wwo.work_order_number,wwop.operation_seq_number