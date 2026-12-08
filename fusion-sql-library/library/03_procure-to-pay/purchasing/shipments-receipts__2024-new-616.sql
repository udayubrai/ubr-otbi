-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : GL_CODE_COMBINATIONS, INV_ORGANIZATION_DEFINITIONS_V, PER_PERSON_NAMES_F, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_FROM_DATE, :P_ORG, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 616.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH receipt_details AS
     (SELECT 
			   rsl.po_header_id
			 , rsl.po_line_id
			 , rsl.po_line_location_id
			 , rt.primary_quantity rec_primary_quantity
			 --, rt.quantity         rec_quantity
			 ,(rt.primary_quantity-(SELECT nvl(abs(sum(rt1.primary_quantity)),0) 
							    FROM rcv_transactions rt1
							   WHERE rt1.po_header_id=rsl.po_header_id 
							     AND rt1.po_line_id=rsl.po_line_id
							     AND rt1.destination_type_code = 'RECEIVING'
								 AND rt1.parent_transaction_id= rt.transaction_id
								 AND rt1.transaction_type IN ('RETURN TO VENDOR','CORRECT'))) rec_quantity
			 , rt.uom_code         rec_uom
			 , rt.currency_conversion_rate rec_conv_rate
			 , rt.transaction_type transaction_type
			 , rt.transaction_date transaction_date
			 , ppnf.full_name Receiving_user
			 , rt.currency_code currency_code
			 , rt.po_unit_price       unit_price
			 , rsh.receipt_num receipt_number
			 , rsh.shipment_num shipment_number
			
		FROM
			   rcv_shipment_headers rsh
			 , rcv_shipment_lines   rsl
			 , rcv_transactions     rt
			 , per_person_names_f ppnf
		WHERE
			   1                       = 1
			   AND rt.transaction_type = 'RECEIVE'
			   AND rsh.shipment_header_id = rsl.shipment_header_id
			   AND rsl.shipment_header_id = rt.shipment_header_id(+)
			   AND rsl.shipment_line_id   = rt.shipment_line_id(+)
			   AND rt.employee_id =ppnf.person_id
			   AND ppnf.name_type='GLOBAL'
			   AND Trunc(Sysdate) Between Trunc(ppnf.effective_start_date) and Trunc(ppnf.effective_end_date)
     )

/*--------------------------------Main Query----------------------------*/

Select 
        gcc.segment1||'-'||gcc.segment2||'-'||gcc.segment3||'-'||gcc.segment4||'-'||gcc.segment5||'-'||gcc.segment6 Charge_Account
	  , iop.organization_code organization_code
	  , iop.organization_name organization_name
	  , ps.segment1 Vendor_Number
	  , ps.vendor_name Vendor_name
	  , rd.Receiving_user Receiving_user_name
	  , Pha.segment1 PO_Number
	  , pha.type_lookup_code Po_Type
	  , pla.line_num PO_Line_Num
	  , Null Release_number
	  , rd.shipment_number Shipment_number
	  , rd.transaction_date Transaction_date
	  , rd.transaction_type Transaction_type
	  , rd.receipt_number Receipt_number
	  , Null Item_number
	  , pla.ITEM_DESCRIPTION Item_description
	  , pla.quantity Order_Line_Qty
	  , pla.uom_code PO_Line_UOM
	  , rd.rec_primary_quantity Receiving_Primary_Quantity
	  , rd.rec_quantity Receiving_Quantity
	  , rd.rec_uom Receiving_UOM
	  , pla.AMOUNT Unit_Price
	  , rd.currency_code currency_code
	  , rd.rec_conv_rate currency_conversion_rate
	  , NVL(rd.rec_conv_rate,1)*pla.AMOUNT Value_SAR
	 
From  po_headers_all pha
    , po_lines_all pla
	, po_line_locations_all plla
	, po_distributions_all pda
	, gl_code_combinations gcc
	, inv_organization_definitions_v iop
	, poz_suppliers_v ps
	, receipt_details rd
	-- , egp_system_items esi
Where 1=1
and Trunc(pha.creation_date) between :p_From_Date and :p_To_Date
and pha.po_header_id= pla.po_header_id
and pla.po_line_id= plla.po_line_id
and plla.line_location_id=pda.line_location_id
and plla.ship_to_organization_id=NVL(:p_Org,plla.ship_to_organization_id)
and pla.po_header_id=pda.po_header_id
and pda.code_combination_id=gcc.code_combination_id
and plla.ship_to_organization_id=iop.organization_id
and pha.vendor_id=ps.vendor_id
and pha.po_header_id=rd.po_header_id(+)
and pla.po_line_id= rd.po_line_id(+)
and plla.line_location_id=rd.po_line_location_id(+)
-- and pla.item_id=esi.inventory_item_id
-- and plla.ship_to_organization_id=esi.organization_id
AND upper(pla.purchase_basis)='SERVICES'
--and pha.segment1='PO-IFI-100014'
Order by Pha.segment1