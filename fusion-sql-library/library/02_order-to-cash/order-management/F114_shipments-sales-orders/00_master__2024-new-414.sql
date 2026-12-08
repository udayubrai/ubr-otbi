-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COSTED_VU_COSTS_V, CST_VAL_UNITS_B, DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_HOLD_CODES_VL, DOO_HOLD_INSTANCES, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, HR_ORGANIZATION_UNITS, HZ_PARTIES, HZ_PARTY_SITES, INV_LICENSE_PLATE_NUMBERS, INV_MATERIAL_STATUSES_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_PICK_SLIP_LINES_V, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINES_ALL, RA_TERMS_VL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :FROM_ITEM_NUM, :FROM_ORDER_NUMBER, :FROM_SHIP_DATE, :ORDER_TYPE, :SHIP_TO_CUSTOMER_NAME, :SHIP_TO_CUSTOMER_NUMBER, :TO_ITEM_NUM, :TO_ORDER_NUMBER, :TO_SHIP_DATE, :WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 414.sql (last saved 2025-07-28)
-- FAMILY  : F114 (master)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*  
--*$*$ M O D I F I C A T I O N   L O G                                     
--*----------------------------------------------------------------------------------------------*  
--* Date        Programmer           Change Req#  Description                       
--* ----------  -------------------  ----------   -------------------------------------------------------*     
--*	02 Jan 2024 Shivani K 		 	  				New Report	
--* ----------  ------------ ------  ------------ -------------------------------------------------------*  
with invcstsetup  
as (
		select invsetup.organization_code
			  ,invsetup.subinventory_code
			  ,cstsetup.inv_org_id  inventory_org_id 
			  ,cstsetup.val_unit_id 
			  ,cstsetup.cst_val_unit_code 
			  ,cstsetup.cost_org_id 
			  ,cstsetup.cost_book_id 
			  ,invsetup.profile_type 
			  ,cstsetup.val_structure_id
			  ,cstsetup.master_org_id
		from 
		 (
			select iop.organization_code
				  ,iop.organization_id inventory_org_id
				  ,isi.secondary_inventory_name subinventory_code 
				  ,iop.master_organization_id master_org_id
				  -- ,isi.asset_inventory
				
				 ,CASE  isi.asset_inventory 
					 when 2 then isi.secondary_inventory_name
					 when 1 then  
							CASE  instr(iop.organization_code,'61')
							  when 0 then iop.organization_code
							  else  isi.secondary_inventory_name 
							END 
				  END  inv_val_unit_code	
               ,CASE  isi.asset_inventory 
			       when 2  then 'EXPENSE'  
				   when 1  then 'ASSET'
				   ELSE  NULL
				END profile_type
			from inv_org_parameters iop 
				,inv_secondary_inventories isi 
			where 1=1
			and iop.organization_id = isi.organization_id
		) invsetup
		,(
			select   ccio.inv_org_id  
					,cvub.cost_org_id 
					,cvub.cost_book_id
					,cvub.val_unit_id  
					,cvub.val_unit_code  cst_val_unit_code 
					,cvub.val_structure_id
					,ccio.master_organization_id  master_org_id
			from cst_cost_org_books    ccob
			  , cst_cost_inv_orgs     ccio
			  , cst_val_units_b       cvub
			where 1=1
			and sysdate between nvl(ccio.from_date,sysdate) and nvl(ccio.to_date,sysdate)
			and ccio.cost_org_id       = ccob.cost_org_id
			and ccob.primary_book_flag = 'Y'
			and sysdate between nvl(ccob.from_date,sysdate) and nvl(ccob.to_date,sysdate)
			and ccio.cost_org_id = cvub.cost_org_id 
			and ccob.cost_book_id = cvub.cost_book_id 
		) cstsetup
where 1=1
and invsetup.inventory_org_id = cstsetup.inv_org_id 
and invsetup.inv_val_unit_code = cstsetup.cst_val_unit_code 
)
/* roll up cost at validation unit level.  Includes total cost (material, labor, markup).  Report run date (sysdate) is cost selection criteria */
,cscv  			as ( 
select
			cost_org_id
		  , cost_book_id
		  , inventory_item_id
		  , val_unit_id
		  , sum(onhand_value) onhand_value
		  , sum(unit_cost)    unit_cost
		  , currency_code
		  , uom_code
		  , cost_method_code
		from
			cst_costed_vu_costs_v cscvr
		where
			1=1
			and sysdate between snapshot_date and eff_to_date
		group by
			cost_org_id
		  , cost_book_id
		  , inventory_item_id
		  , val_unit_id
		  , currency_code
		  , uom_code
		  , cost_method_code
		   )
,getunitcost 	as (
select   cscv.inventory_item_id
		,ics.inventory_org_id
		-- ,ics.subinventory_code  /* uncomment when cost required at any non-costing transactions which involves subinventory.  e.g. material txns*/
		-- ,cscv.cost_org_id    /* uncomment cost_org_id, cost_book_id, val_unit_id, val_unit_code when deriving cost based on cost related transactions */
		-- ,cscv.cost_book_id
		-- ,cscv.val_unit_id 
		  , ics.val_unit_id
	     ,ics.cst_val_unit_code  /* uncomment for information purpose */
		 -- , cscv.cost_element_id   /* uncomment when cost requuired at cost element level */
		 , round(avg(cscv.unit_cost),4) unit_cost  /* use avg for across subinventories for same item and org */
		  , cscv.currency_code
		  , cscv.uom_code
from dual
   , invcstsetup ics 
   , cscv cscv
where 1=1 
 and cscv.cost_org_id = ics.cost_org_id 
 and cscv.cost_book_id = ics.cost_book_id 
 and cscv.val_unit_id = ics.val_unit_id
group by cscv.inventory_item_id
		, ics.inventory_org_id
		-- , ics.subinventory_code  
		, cscv.cost_org_id 
		, cscv.cost_book_id
		, ics.val_unit_id 
		, ics.cst_val_unit_code  
		, cscv.currency_code
		, cscv.uom_code	
)
,Engi_Owner 	as(
select
				eieb.inventory_item_id
			  , eieb.organization_id
			  , eieb.attribute_char2 Engineering_Owner
			  , eieb.category_code
			 from
				ego_item_eff_b eieb
				,inv_org_parameters iop    
			 where
				upper(eieb.context_code) in('XXX')
				and eieb.implementation_date is not null
				and eieb.acd_type                      = 'PROD'
				and sysdate between eieb.version_start_date and nvl(eieb.version_end_date, sysdate + 1)
				and eieb.organization_id =  iop.organization_id
				and iop.organization_id = iop.master_organization_id 
			
			)
,Contact 		as (
select
				eieb.inventory_item_id
			  , eieb.organization_id
			  , eieb.attribute_char2 Contact_type
			  , eieb.category_code
			 from
				ego_item_eff_b eieb
				,inv_org_parameters iop    
			 where
				eieb.context_code in('XXX')
				and eieb.implementation_date is not null
				and eieb.acd_type                      = 'PROD'
				and sysdate between eieb.version_start_date and nvl(eieb.version_end_date, sysdate + 1)
				and eieb.organization_id =  iop.organization_id
				and iop.organization_id = iop.master_organization_id 
)			

,tariff AS ( (
    SELECT
        organization_id,
        inventory_item_id,
        attribute_char1   AS Tariff_Code,
        attribute_char2   AS Tariff_Code_German_Description,
        attribute_date1   AS Tariff_Code_Check_Date,
        attribute_date2   AS Tariff_Code_Desc_Check_Date,
        ROW_NUMBER() OVER(
            PARTITION BY organization_id, inventory_item_id
            ORDER BY
                organization_id, inventory_item_id
        ) AS rownumber
    FROM
        ego_item_eff_b
    WHERE
        1 = 1
        AND context_code = 'XXX'
        AND acd_type = 'PROD'
  
         
))	

SELECT
    a.bu,
    a.source_org,
    a.order_number,
    a.order_line,
    a.customer_po,
    a.customer_po_line_number,
    a.order_type,
    a.ship_to_customer,
    a.party_number,
    a.shipment_number,
    a.shipment_line,
    a.schedule_ship_date,
    a.header_status,
    a.item_number,
    a.item_desc,
    a.quantity,
    a.uom,
    a.shipping_method,
    a.license_plate_number,
    a.packing,
    a.SEAL_CODE,
    a.pick_slip_number,
    a.released_status,
    a.special_request,
    a.project_number,
    a.ship_to_attention,REGEXP_REPLACE(a.shipping_instructions, '[^0-9A-Za-z ]+', ' ') shipping_instructions,
    a.customer_name,
    a.line_request_ship_date,
    a.sales_commit_date,
    a.line_hold_status,
    a.creation_date,
    a.sales_person,
    a.lead_time,
    a.incotem,
    a.ultimate_dropoff_date,
    a.parent_lpn_id,
    a.organization_id,
    a.xx_released_status,
    a.destination_organization,
    a.destination_sub_inventory,
    a.inventory_item_id,
    nvl((
        SELECT
            SUM(primary_transaction_quantity)
        FROM
            inv_onhand_quantities_detail iod
        WHERE
            iod.inventory_item_id = a.inventory_item_id
            AND iod.organization_id = a.organization_id
    ), 0) 
	xx_onhand,
    ( nvl((
        SELECT
            SUM(primary_transaction_quantity)
        FROM
            inv_onhand_quantities_detail iod
        WHERE
            iod.inventory_item_id = a.inventory_item_id
            AND iod.organization_id = a.organization_id
            AND iod.subinventory_code IN(
                SELECT
                    isi.secondary_inventory_name
                FROM
                    fnd_lookup_values           lk, inv_material_statuses_vl    imv, inv_secondary_inventories   isi
                WHERE
                    lk.lookup_code = imv.status_code
                    AND lk.language = 'US'
                    AND lk.lookup_type = 'XXX_INCL_ACTIVE_SUBINV'
                    AND isi.status_id = imv.status_id
                    AND isi.organization_id = a.organization_id
            )
    ), 0) - nvl((
        SELECT
            SUM(reservation_quantity)
        FROM
            inv_reservations ir
        WHERE
            ir.inventory_item_id = a.inventory_item_id
            AND ir.supply_source_type_id = 13 --ON-hand-qty only(Excuding WO,PO,TO)
            AND ir.organization_id = a.organization_id
    ), 0) ) 
	xx_oh_reserve,
    ( SUM(
        CASE
            WHEN a.released_status IN(
                'B', 'R'
            ) THEN
                a.quantity
            ELSE
                0
        END
    ) OVER(
        PARTITION BY(
            CASE
                WHEN a.released_status IN(
                    'B', 'R'
                ) THEN
                    a.inventory_item_id 
			-- ,wdd.ORGANIZATION_ID
            END
        )
        ORDER BY
            a.inventory_item_id, a.creation_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) ) 
	xx_sum
   ,(
        CASE
            WHEN a.xx_released_status IN (
                'B',
                'R'
            ) THEN
                ( ( ( nvl((
                    SELECT
                        SUM(primary_transaction_quantity)
                    FROM
                        inv_onhand_quantities_detail iod
                    WHERE
                        iod.inventory_item_id = a.inventory_item_id
                        AND iod.organization_id = a.organization_id
                        AND iod.subinventory_code IN(
                            SELECT
                                isi.secondary_inventory_name
                            FROM
                                fnd_lookup_values           lk, inv_material_statuses_vl    imv, inv_secondary_inventories   isi
                            WHERE
                                lk.lookup_code = imv.status_code
                                AND lk.language = 'US'
                                AND lk.lookup_type = 'XXX_INCL_ACTIVE_SUBINV'
                                AND isi.status_id = imv.status_id
                                AND isi.organization_id = a.organization_id
                        )
                ), 0) - nvl((
                    SELECT
                        SUM(reservation_quantity)
                    FROM
                        inv_reservations ir
                    WHERE
                        ir.inventory_item_id = a.inventory_item_id
                        AND ir.supply_source_type_id = 13 --ON-hand-qty only(Excuding WO,PO,TO)
                        AND ir.organization_id = a.organization_id
                ), 0) ) - ( SUM(
                    CASE
                        WHEN a.xx_released_status IN(
                            'B', 'R'
                        ) THEN
                            a.quantity
                        ELSE
                            0
                    END
                ) OVER(
                    PARTITION BY(
                        CASE
                            WHEN a.xx_released_status IN(
                                'B', 'R'
                            ) THEN
                                a.inventory_item_id || a.organization_id
			-- ,wdd.ORGANIZATION_ID
                        END
                    )
                    ORDER BY
                        a.inventory_item_id, a.creation_date
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                ) ) ) + a.quantity )
            ELSE
                NULL
        END
    ) xx_recomendation,
    hold_name
	,Ackn_Flag
	,Ackn_Date
    ,a.unit_cost
    ,a.Cost_Info 
    ,a.Engineering_Owner	
	,a.Contact_type
	,a.Payment_term_name
	,a.Revenue_Type
	,a.Item_Comments
	,a.Per_Pack_Qty
	,a.Orig_line_Sa_Com_Dt
	,a.fil_name
	,a.Supply_Type
	, a.make_or_buy
	, a.Ship_to_Site_Name
	, a.Cus_PO_Promise_Date
	, a.Customer_Country
	, tariff.Tariff_Code
	, tariff.Tariff_Code_German_Description
	, TO_CHAR(tariff.Tariff_Code_Check_Date, 'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN') Tariff_Code_Check_Date
	, TO_CHAR(tariff.Tariff_Code_Desc_Check_Date, 'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN') Tariff_Code_Desc_Check_Date
	, TO_CHAR(a.ultimate_dropoff_date, 'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN')  planned_ship_date
	
FROM
    tariff tariff,
	(
        SELECT
            (
                SELECT
                    hru.name
                FROM
                    hr_organization_units hru
                WHERE
                    hru.organization_id = dha.org_id
                    AND ROWNUM = 1
            ) AS bu,
            mp.organization_code          AS source_org,
            wdd.source_header_number      AS order_number,
            to_number(dla.DISPLAY_LINE_NUMBER)       AS order_line,
            dha.customer_po_number        AS customer_po,
            (
                SELECT
                    dfa.customer_po_line_number
                FROM
                    doo_fulfill_lines_all dfa
                WHERE
                    dfa.header_id = dha.header_id
                    AND dfa.line_id = dla.line_id
                    AND ROWNUM = 1
            ) AS customer_po_line_number,
            dha.order_type_code           AS order_type,
            hzp.party_name                AS ship_to_customer,
            hzp.party_number              AS party_number,
            wnd.delivery_id               AS shipment_number,
            wdd.sales_order_line_number   AS shipment_line,
            (
                SELECT
                    dfa.schedule_ship_date
                FROM
                    doo_fulfill_lines_all dfa
                WHERE
                    dfa.header_id = dha.header_id
                    AND dfa.line_id = dla.line_id
                    AND ROWNUM = 1
            ) AS schedule_ship_date,
            dha.status_code               AS header_status,
            item.item_number              AS item_number,
           -- item.description              AS item_desc,
			translate(item.description, chr(10)||chr(11)||chr(13), ' ') AS item_desc,
            wdd.requested_quantity        AS quantity,
            wdd.requested_quantity_uom    AS uom,
            method_tab.shipping_method,
            (
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ) license_plate_number,
            DECODE((
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ), NULL, 'No', 'Yes') packing,
            wdd.seal_code,
            (
                SELECT
                    pick.pick_slip_number
                FROM
                    inv_pick_slip_lines_v pick
                WHERE
                    1 = 1
                    AND pick.move_order_line_id = wdd.move_order_line_id
                    AND ROWNUM = 1
            ) AS pick_slip_number,
            (
                SELECT
                    meaning
                FROM
                    fnd_lookup_values_vl
                WHERE
                    lookup_type = 'WSH_PICK_STATUS'
                    AND lookup_code = wdd.released_status
            ) released_status,
            NULL AS special_request,
            (
                SELECT
                    dhe.attribute_char4
                FROM
                    doo_headers_eff_b dhe
                WHERE
                    dha.header_id = dhe.header_id
                    AND dhe.context_code = 'Reference'
            ) AS project_number,
            (
                SELECT
                    dhe.attribute_char8
                FROM
                    doo_headers_eff_b dhe
                WHERE
                    dha.header_id = dhe.header_id
                    AND dhe.context_code = 'Other Additional Information'
            ) AS ship_to_attention,
            wdd.shipping_instructions,
            (
                SELECT
                    hzp1.party_name
                FROM
                    hz_parties hzp1
                WHERE
                    hzp1.party_id = wdd.sold_to_party_id
            ) customer_name,
            wdd.date_requested            AS line_request_ship_date,
            (
                SELECT
                    dfle.attribute_date1
                FROM
                    doo_fulfill_lines_eff_b   dfle,
                    doo_fulfill_lines_all     dfa
                WHERE
                    dfa.fulfill_line_id = dfle.fulfill_line_id
                    AND dha.header_id = dfa.header_id
                    AND dla.line_id = dfa.line_id
                    AND context_code = 'Other Additional Information'
                     and  DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                     and rownum=1
            ) sales_commit_date,
            (
                CASE
                    WHEN nvl(hold.active_flag, 'N') = 'Y' THEN
                        'Yes'
                    ELSE
                        'No'
                END
            ) line_hold_status,
            dla.creation_date,
            (
                SELECT
                    dhe.attribute_char5
                FROM
                    doo_headers_eff_b dhe
                WHERE
                    dhe.header_id = dha.header_id
                    AND dhe.context_code = 'Sales'
            ) sales_person,
            DECODE(item.planning_make_buy_code, 2,(nvl(item.preprocessing_lead_time, 0) + nvl(item.postprocessing_lead_time, 0) +
            nvl(item.full_lead_time, 0)), item.cumulative_total_lead_time) lead_time,
            wdd.fob_code                  incotem,
            ( SUM(wdd.requested_quantity) OVER(
                PARTITION BY wdd.inventory_item_id
                ORDER BY
                    wdd.inventory_item_id, dla.creation_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) ) sum_al,
            wnd.ATTRIBUTE_DATE1 ultimate_dropoff_date,
            wdd.parent_lpn_id,
            mp.organization_id,
            wdd.released_status           xx_released_status,
            NULL destination_organization,
            NULL destination_sub_inventory,
			item.inventory_item_id,
            hold.hold_name
			,null as Ackn_Flag
			,null as Ackn_Date
			,nvl(gc.unit_cost,-99) unit_cost
            , (CASE   -- If null or cost is zero, display missing cost else display Unit cost.   Businesss do not want actual cost to be displayed 
               WHEN dha.order_type_code = 'WR'        THEN  'Not Applicable'
			   WHEN  nvl(gc.unit_cost,-99) = -99 THEN  'Missing Unit Cost' 
               WHEN  nvl(gc.unit_cost,-99) =  0  THEN  'Missing Unit Cost' 
                ELSE    'Unit Cost Exists' 
             END) Cost_Info 
			,Eng_Owner.Engineering_Owner
			,cnt.Contact_type
------------New columns added on 15 June 2020---------				
			,(select b.description 
				from RA_TERMS_VL b,doo_fulfill_lines_all dfa 
				where 
				b.term_id=(DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('TERM_ID', 'PAYMENT_TERMS', dfa.PAYMENT_TERM_ID))
				AND dha.header_id = dfa.header_id
                AND dla.line_id = dfa.line_id
				and  DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                     and rownum=1				
				) as Payment_term_name
				-- , Revenue_typ.Revenue_Type
				, substr(item.attribute1,instr(item.attribute1,'.')+1) Revenue_Type
			, (
                SELECT
                    dfle.attribute_char2
                FROM
                    doo_fulfill_lines_eff_b   dfle,
                    doo_fulfill_lines_all     dfa
                WHERE
                    dfa.fulfill_line_id 			= dfle.fulfill_line_id
                    AND dha.header_id 				= dfa.header_id
                    AND dla.line_id 				= dfa.line_id
                    AND context_code 				= 'Other Additional Information'
                     and  DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                     and rownum=1
            ) 
			Item_Comments
			, (
                SELECT
                    dfle.ATTRIBUTE_NUMBER2
                FROM
                    doo_fulfill_lines_eff_b   dfle,
                    doo_fulfill_lines_all     dfa
                WHERE
                    dfa.fulfill_line_id = dfle.fulfill_line_id
                    AND dha.header_id = dfa.header_id
                    AND dla.line_id = dfa.line_id
                    AND context_code = 'Other Additional Information'
                     and  DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                     and rownum=1
            ) 
			Per_Pack_Qty
			,(
                SELECT
                    dfle.ATTRIBUTE_DATE3
                FROM
                    doo_fulfill_lines_eff_b   dfle,
                    doo_fulfill_lines_all     dfa
                WHERE
                    dfa.fulfill_line_id = dfle.fulfill_line_id
                    AND dha.header_id = dfa.header_id
                    AND dla.line_id = dfa.line_id
                    AND context_code = 'Other Additional Information'
                     and  DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                     and rownum=1
            ) 
			Orig_line_Sa_Com_Dt
			,(
                SELECT
                    dhe.ATTRIBUTE_CHAR3
                FROM
                    doo_headers_eff_b dhe
                WHERE
                    dha.header_id = dhe.header_id
                    AND dhe.context_code = 'Other Additional Information'
            )
			fil_name		
			, Decode(Item.WIP_SUPPLY_TYPE,1,'Push',2,'Assembly Pull',4,'Bulk',6,'Phantom') Supply_Type
			, DECODE(item.planning_make_buy_code, 2, 'BUY', 1, 'Make') make_or_buy
			,(select shpty_site.party_site_name
				from 
				hz_party_sites        	shpty_site
				,doo_order_addresses		dshadd
				where 			1=1
				AND dshadd.party_site_id 		= shpty_site.party_site_id (+)
				AND dha.header_id 				= dshadd.header_id(+)
				AND dshadd.address_use_type (+) = 'SHIP_TO'
				AND dshadd.fulfill_line_id is null
				and rownum=1
				)AS Ship_to_Site_Name
			,(
                SELECT
                    dfle.ATTRIBUTE_DATE2
                FROM
                    doo_fulfill_lines_eff_b   dfle,
                    doo_fulfill_lines_all     dfa
                WHERE
                    dfa.fulfill_line_id = dfle.fulfill_line_id
                    AND dha.header_id = dfa.header_id
                    AND dla.line_id = dfa.line_id
                    AND context_code = 'Other Additional Information'
                    and DFA.status_code not in ('AWAIT_BILLING','DOO_CANCEL_REQUESTED','CANCELED','SHIPPED','CLOSED')
                    and rownum=1
            ) AS Cus_PO_Promise_Date ------17-June-2020 - This will be renamed as Customer PO Request Date in the report----
			
          ,(       SELECT
                                     ftv.territory_short_name
                              FROM
                                    
                                     hz_parties    hp
								   , fnd_territories_vl ftv
								 
                              WHERE
                                    
									  ftv.territory_code=hp.country
									 and Wdd.ship_to_party_id=hp.party_id
									 and Wdd.ship_to_party_id is not null
									 and rownum=1
          )Customer_Country

	   FROM
            Doo_Headers_All            Dha,
            Doo_Lines_All              Dla,
            Inv_Org_Parameters         Mp,
            Hz_Parties                 Hzp,
            Egp_System_Items_Vl        Item,
            Wsh_New_Deliveries         Wnd,
            Wsh_Delivery_Details       Wdd,
            Wsh_Delivery_Assignments   Wda,									   
			(
                SELECT DISTINCT
                    (
                        SELECT
                            LISTAGG(dhc1.hold_name, ',') WITHIN GROUP(
                                ORDER BY
                                    dhc1.hold_name
                            )
                        FROM
                            doo_hold_instances   dhi1,
                            doo_hold_codes_vl    dhc1
                        WHERE
                            1 = 1
                            AND ( dho.header_id = dhi1.transaction_entity_id1
                                  OR dfl.fulfill_line_id = dhi1.transaction_entity_id1
                                  OR dla.line_id = dhi1.transaction_entity_id1 )
                            AND dhi1.hold_code_id = dhc1.hold_code_id
                            AND dhi1.active_flag = 'Y'
                    ) hold_name,
                    dho.header_id,
                    dfl.line_id,
                    dhi.active_flag
                FROM
                    doo_headers_all         dho,
                    doo_lines_all           dla,
                    doo_fulfill_lines_all   dfl,
                    doo_hold_instances      dhi,
                    doo_hold_codes_vl       dhc
                WHERE
                    1 = 1
                    AND dho.header_id = dfl.header_id
                    AND dho.header_id = dla.header_id
                    AND dla.line_id = dfl.line_id
                    AND ( dho.header_id = dhi.transaction_entity_id1
                          OR dfl.fulfill_line_id = dhi.transaction_entity_id1
                          OR dla.line_id = dhi.transaction_entity_id1 )
                    AND dhi.hold_code_id = dhc.hold_code_id
                    AND dhi.active_flag = 'Y'
            ) 
										hold,
            (
                SELECT
                    upper(party.party_name
                          || '-'
                          || wnd.service_level
                          || '-'
                          || wnd.mode_of_transport) AS shipping_method,
                    wnd.delivery_id
                FROM
                    wsh_new_deliveries   wnd,
                    hz_parties           party
                WHERE
                    1 = 1
                    AND wnd.carrier_id = party.party_id
            ) 
										method_tab
			,getunitcost 				gc -- new table to disply cost information
			,Engi_Owner 				Eng_Owner
            ,egp_item_classes_vl 		icv   
			,Contact 					cnt
		
			
---------------
        WHERE
            1 = 1
			-- new joins to disply cost information starts here
			and wdd.organization_id 				= gc.inventory_org_id(+)
            and wdd.inventory_item_id 				= gc.inventory_item_id(+)
			-- new table to disply cost information ends here
			and item.inventory_item_id				=Eng_Owner.inventory_item_id(+)
			and item.item_catalog_group_id 			= icv.item_class_id(+)
			and icv.item_class_code 				= Eng_Owner.category_code(+)
			and item.inventory_item_id				=cnt.inventory_item_id(+)
			and icv.item_class_code 				= cnt.category_code(+)
			AND hold.line_id (+) 					= dla.line_id
            AND dla.header_id 						= dha.header_id
            AND wdd.organization_id 				= mp.organization_id (+)
            AND hzp.party_id 						= wdd.ship_to_party_id
            AND dha.submitted_flag 					= 'Y'
            AND wnd.delivery_id 					= method_tab.delivery_id (+)
            AND wdd.source_shipment_id 				IN (
                SELECT
                    dfa.fulfill_line_id
                FROM
                    doo_fulfill_lines_all dfa
                WHERE
                    dfa.header_id = dha.header_id
                    AND dfa.line_id = dla.line_id
            )
            AND wdd.inventory_item_id 				= item.inventory_item_id
            AND wdd.organization_id 				= item.organization_id
            AND wdd.source_line_type 				= 'SALES_ORDER'
            AND wdd.released_status 				NOT IN ( 'C', 'I','D')---(Interfaced,shipped, cancelled)
            AND wdd.delivery_detail_id 				= wda.delivery_detail_id (+)
            AND wda.delivery_id 					= wnd.delivery_id (+)
            AND dla.source_line_number 				= wdd.sales_order_line_number (+)
			-- and item.inventory_item_id           	=Revenue_typ.inventory_item_id(+)
			-- and icv.item_class_code              	=Revenue_typ.category_code(+)
			-------
--and  MP.ORGANIZATION_CODE  in (:Warehouse) 
            AND ( mp.organization_id IN (:warehouse)OR coalesce(:warehouse, NULL) IS NULL)
            AND ( hzp.party_name IN (
                :ship_to_customer_name
            )
                  OR coalesce(:ship_to_customer_name, NULL) IS NULL )
            AND ( dha.order_type_code IN (
                :order_type
            )
                  OR coalesce(:order_type, NULL) IS NULL )
            AND ( hzp.party_number IN (
                :ship_to_customer_number
            )
                  OR coalesce(:ship_to_customer_number, NULL) IS NULL )
            AND ( wdd.source_header_number IN (
                :from_order_number
            )
                  OR coalesce(:from_order_number, NULL) IS NULL )
            AND ( wdd.source_header_number IN (
                :to_order_number
            )
                  OR coalesce(:to_order_number, NULL) IS NULL )
            AND ( item.item_number IN (
                :from_item_num
            )
                  OR coalesce(:from_item_num, NULL) IS NULL )
            AND ( item.item_number IN (
                :to_item_num
            )
                  OR coalesce(:to_item_num, NULL) IS NULL )
        UNION ALL
        SELECT
            (
                SELECT
                    hru.name
                FROM
                    hr_organization_units hru
                WHERE
                    hru.organization_id = wdd.organization_id
            ) AS bu,
            iop.organization_code                AS source_org,
            wdd.source_header_number             AS order_number,
            To_number(itol.line_number)                     AS order_line,
            itoh.attribute_char2                 AS customer_po,
            NULL AS customer_po_line_number,
            'TO' AS order_type,
            hrou2.name                           AS ship_to_customer,
            NULL AS party_number,
            wnd.delivery_id                      AS shipment_number,
            wdd.sales_order_line_number          AS shipment_line,
            itol.scheduled_ship_date             AS schedule_ship_date,
            NULL AS header_status,
            item.item_number                     AS item_number,
          --  item.description                     AS item_desc,
			translate(item.description, chr(10)||chr(11)||chr(13), ' ') AS item_desc,
            wdd.requested_quantity               AS quantity,
            wdd.requested_quantity_uom           AS uom,
            method_tab.shipping_method,
            (
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ) license_plate_number,
            DECODE((
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ), NULL, 'No', 'Yes') packing,
            wdd.seal_code,
            (
                SELECT
                    pick.pick_slip_number
                FROM
                    inv_pick_slip_lines_v pick
                WHERE
                    1 = 1
                    AND pick.move_order_line_id = wdd.move_order_line_id
                    AND ROWNUM = 1
            ) AS pick_slip_number,
            (
                SELECT
                    meaning
                FROM
                    fnd_lookup_values_vl
                WHERE
                    lookup_type = 'WSH_PICK_STATUS'
                    AND lookup_code = wdd.released_status
            ) released_status,
            NULL AS special_request,
            NULL AS project_number,
            NULL AS ship_to_attention,
            wdd.shipping_instructions,
            (
                SELECT
                    hzp1.party_name
                FROM
                    hz_parties hzp1
                WHERE
                    hzp1.party_id = wdd.sold_to_party_id
                    AND ROWNUM = 1
            ) customer_name,
            wdd.date_requested                   line_request_ship_date,
            NULL AS sales_commit_date,
            NULL AS line_hold_status,
            itol.creation_date,
            NULL AS sales_person,
            DECODE(item.planning_make_buy_code, 2,(nvl(item.preprocessing_lead_time, 0) + nvl(item.postprocessing_lead_time, 0) +
            nvl(item.full_lead_time, 0)), item.cumulative_total_lead_time) lead_time,
            wdd.fob_code                         incotem,
            ( SUM(wdd.requested_quantity) OVER(
                PARTITION BY wdd.inventory_item_id
                ORDER BY
                    wdd.inventory_item_id, itol.creation_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) ) sum_al,
            wnd.ATTRIBUTE_DATE1 ultimate_dropoff_date,
            wdd.parent_lpn_id,
            iop.organization_id,
            wdd.released_status                  xx_released_status,
            (
                SELECT
                    mp.organization_code
                FROM
                    inv_org_parameters mp
                WHERE
                    itol.destination_organization_id = mp.organization_id
            ) destination_organization,
            itol.destination_subinventory_code   destination_sub_inventory
------------
            ,
            item.inventory_item_id,
            NULL hold_name
			,itol.ATTRIBUTE_CHAR1 AS Ackn_Flag
			,itol.ATTRIBUTE_DATE2 AS Ackn_Date
			,nvl(gc.unit_cost,-99) unit_cost
            , (CASE   -- If null or cost is zero, display missing cost else display Unit cost.   Businesss do not want actual cost to be displayed 
              
			   WHEN  nvl(gc.unit_cost,-99) = -99 THEN  'Missing Unit Cost' 
               WHEN  nvl(gc.unit_cost,-99) =  0  THEN  'Missing Unit Cost' 
                ELSE    'Unit Cost Exists' 
             END) Cost_Info 
            ,Eng_Owner.Engineering_Owner
            ,cnt.Contact_type
------------New columns added on 15 June 2020---------			
			,null Payment_term_name	
				, substr(item.attribute1,instr(item.attribute1,'.')+1) Revenue_Type
			, null Item_Comments
			, null Per_Pack_Qty
			, null Orig_line_Sa_Com_Dt
			,null fil_name
			, Decode(Item.WIP_SUPPLY_TYPE,1,'Push',2,'Assembly Pull',4,'Bulk',6,'Phantom') Supply_Type
			, DECODE(item.planning_make_buy_code, 2, 'BUY', 1, 'Make') make_or_buy
			,(select shpty_site.party_site_name
				from 
				hz_party_sites        	shpty_site
				,doo_order_addresses		dshadd
				where 			1=1
				AND dshadd.party_site_id 			= shpty_site.party_site_id (+)
				AND itoh.header_id 					= dshadd.header_id(+)
				AND dshadd.address_use_type (+) 	= 'SHIP_TO'
				AND dshadd.fulfill_line_id is null
				and rownum=1
				)AS Ship_to_Site_Name
				,null Cus_PO_Promise_Date
			  ,(       SELECT
                                     ftv.territory_short_name
                              FROM
                                    
                                     hz_parties    hp
								   , fnd_territories_vl ftv
								 
                              WHERE
                                    
									  ftv.territory_code=hp.country
									 and Wdd.ship_to_party_id=hp.party_id
									 and Wdd.ship_to_party_id is not null
									 and rownum=1
          )Customer_Country
        FROM
            inv_transfer_order_headers   itoh,
            inv_transfer_order_lines     itol,
            inv_org_parameters           iop,
            hr_organization_units        hrou2,
            egp_system_items_vl           item,
            wsh_new_deliveries           wnd,
            wsh_delivery_details         wdd,
            wsh_delivery_assignments     wda,
            (
                SELECT
                    upper(party.party_name
                          || '-'
                          || wnd.service_level
                          || '-'
                          || wnd.mode_of_transport) AS shipping_method,
                    wnd.delivery_id
                FROM
                    wsh_new_deliveries   wnd,
                    hz_parties           party
                WHERE
                    1 = 1
                    AND wnd.carrier_id = party.party_id
            ) 
			method_tab
			,getunitcost 				gc -- new table to disply cost information
		    ,Engi_Owner 				Eng_Owner
            ,egp_item_classes_vl 		icv   
			, Contact 					cnt	
			
---------------
        WHERE
            1 = 1
			-- new joins to disply cost information starts here
			and wdd.organization_id 				= gc.inventory_org_id(+)
            and wdd.inventory_item_id 				= gc.inventory_item_id(+)
			-- new table to disply cost information ends here
			and item.inventory_item_id				=Eng_Owner.inventory_item_id(+)
			and item.item_catalog_group_id 			= icv.item_class_id(+)
			and icv.item_class_code 				= Eng_Owner.category_code(+)
            and item.inventory_item_id				=cnt.inventory_item_id(+)
            and icv.item_class_code 				= cnt.category_code(+)
            AND iop.organization_id 				= wdd.organization_id
            AND hrou2.organization_id (+) 			= wdd.ship_to_party_id
            AND item.organization_id 				= wdd.organization_id
            AND item.inventory_item_id 				= wdd.inventory_item_id
            AND wnd.delivery_id 					= method_tab.delivery_id (+)
            AND wdd.released_status 				NOT IN ( 'C', 'I','D') --(Interfaced,shipped, cancelled)
            AND wdd.source_line_type 				= 'TRANSFER_ORDER'
            AND wdd.delivery_detail_id 				= wda.delivery_detail_id (+)
            AND wda.delivery_id 					= wnd.delivery_id (+)
            AND itoh.header_number 					= wdd.source_header_number
            AND itol.header_id 						= itoh.header_id
            AND itol.inventory_item_id 				= item.inventory_item_id
            AND itol.line_number 					= wdd.source_line_number
			-- and item.inventory_item_id           	=Revenue_typ.inventory_item_id(+)
			-- and icv.item_class_code              	=Revenue_typ.category_code(+)

--and IOP.ORGANIZATION_CODE IN (:Warehouse)
            AND ( iop.organization_id IN (:warehouse)  OR coalesce(:warehouse, NULL) IS NULL )
            AND ( hrou2.name IN (
                :ship_to_customer_name
            )
                  OR coalesce(:ship_to_customer_name, NULL) IS NULL )
            AND ( NULL IN (
                :order_type
            )
                  OR coalesce(:order_type, NULL) IS NULL )
            AND ( NULL IN (
                :ship_to_customer_number
            )
                  OR coalesce(:ship_to_customer_number, NULL) IS NULL )
            AND ( ( trunc(itol.scheduled_ship_date) ) BETWEEN nvl(:from_ship_date, trunc(itol.scheduled_ship_date)) AND nvl(:to_ship_date
            , trunc(itol.scheduled_ship_date)) )
            AND ( wdd.source_header_number IN (
                :from_order_number
            )
                  OR coalesce(:from_order_number, NULL) IS NULL )
            AND ( wdd.source_header_number IN (
                :to_order_number
            )
                  OR coalesce(:to_order_number, NULL) IS NULL )
            AND ( item.item_number IN (
                :from_item_num
            )
                  OR coalesce(:from_item_num, NULL) IS NULL )
            AND ( item.item_number IN (
                :to_item_num
            )
                  OR coalesce(:from_item_num, NULL) IS NULL )
        UNION ALL
        SELECT
            (
                SELECT
                    hru.name
                FROM
                    hr_organization_units hru
                WHERE
                    hru.organization_id = wdd.organization_id
            ) AS bu,
            iop.organization_code         AS source_org,
            wdd.sales_order_number        AS order_number,
            NULL AS order_line,
            wdd.cust_po_number            AS customer_po,
            NULL AS customer_po_line_number,
            DECODE(wdd.source_line_type, 'RETURN_TO_VENDOR', 'RTV', 'OSP') AS order_type,
            hrou2.name                    AS ship_to_customer,
            NULL AS party_number,
            wnd.delivery_id               AS shipment_number,
            wdd.sales_order_line_number   AS shipment_line,
            NULL AS schedule_ship_date,
            NULL AS header_status,
            item.item_number              AS item_number,
           -- item.description              AS item_desc,
			translate(item.description, chr(10)||chr(11)||chr(13), ' ') AS item_desc,
            wdd.requested_quantity        AS quantity,
            wdd.requested_quantity_uom    AS uom,
            method_tab.shipping_method,
            (
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ) license_plate_number,
            DECODE((
                SELECT
                    lpn.license_plate_number
                FROM
                    inv_license_plate_numbers lpn
                WHERE
                    lpn.lpn_id = wdd.parent_lpn_id
                    AND ROWNUM = 1
            ), NULL, 'No', 'Yes') packing,
            wdd.seal_code,
            (
                SELECT
                    pick.pick_slip_number
                FROM
                    inv_pick_slip_lines_v pick
                WHERE
                    1 = 1
                    AND pick.move_order_line_id = wdd.move_order_line_id
                    AND ROWNUM = 1
            ) AS pick_slip_number,
            (
                SELECT
                    meaning
                FROM
                    fnd_lookup_values_vl
                WHERE
                    lookup_type = 'WSH_PICK_STATUS'
                    AND lookup_code = wdd.released_status
            ) released_status,
            NULL AS special_request,
            NULL AS project_number,
            NULL AS ship_to_attention,
            wdd.shipping_instructions,
            (
                SELECT
                    hzp1.party_name
                FROM
                    hz_parties hzp1
                WHERE
                    hzp1.party_id = wdd.sold_to_party_id
                    AND ROWNUM = 1
            ) customer_name,
            wdd.date_requested            line_request_ship_date,
            NULL AS sales_commit_date,
            NULL AS line_hold_status,
            CASE
                WHEN wdd.source_line_type = 'RETURN_TO_VENDOR' THEN
                    (
                        SELECT
                            pla.creation_date
                        FROM
                            po_lines_all     pla,
                            po_headers_all   pha
                        WHERE
                            pla.po_header_id = pha.po_header_id
                            AND wdd.sales_order_number = pha.segment1
                            AND wdd.sales_order_line_number = pla.line_num
                    )
                ELSE
                    (
                        SELECT
                            wwo.creation_date
                        FROM
                            wie_work_orders_b wwo
                        WHERE
                            wwo.work_order_number = wdd.sales_order_number
							and rownum=1
                    )
            END AS creation_date,
            NULL AS sales_person,
            DECODE(item.planning_make_buy_code, 2,(nvl(item.preprocessing_lead_time, 0) + nvl(item.postprocessing_lead_time, 0) +
            nvl(item.full_lead_time, 0)), item.cumulative_total_lead_time) lead_time,
            wdd.fob_code                  incotem,
            ( SUM(wdd.requested_quantity) OVER(
                PARTITION BY wdd.inventory_item_id
                ORDER BY
                    wdd.inventory_item_id
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) ) sum_al,
            wnd.ATTRIBUTE_DATE1 ultimate_dropoff_date,
            wdd.parent_lpn_id,
            iop.organization_id,
            wdd.released_status           xx_released_status,
            NULL destination_organization,
            NULL destination_sub_inventory,            
            item.inventory_item_id,
            NULL hold_name
			,null as Ackn_Flag
			,null as Ackn_Date
			,0 unit_cost
            ,'Not Applicable' Cost_Info  
            ,Eng_Owner.Engineering_Owner
            ,cnt.Contact_type
------------New columns added on 15 June 2020---------				
			, null Payment_term_name	
			, substr(item.attribute1,instr(item.attribute1,'.')+1) Revenue_Type	
			, null Item_Comments
			, null Per_Pack_Qty
			, null Orig_line_Sa_Com_Dt
			, null fil_name
			, Decode(Item.WIP_SUPPLY_TYPE,1,'Push',2,'Assembly Pull',4,'Bulk',6,'Phantom') Supply_Type
			, DECODE(item.planning_make_buy_code, 2, 'BUY', 1, 'Make') make_or_buy
			, null Ship_to_Site_Name
			,null Cus_PO_Promise_Date
			 ,(       SELECT
                                     ftv.territory_short_name
                              FROM
                                    
                                     hz_parties    hp
								   , fnd_territories_vl ftv
								 
                              WHERE
                                    
									  ftv.territory_code=hp.country
									 and Wdd.ship_to_party_id=hp.party_id
									 and Wdd.ship_to_party_id is not null
									 and rownum=1
          )Customer_Country	
        FROM
            inv_org_parameters         	iop,
            hr_organization_units      	hrou2,
            egp_system_items_vl        	item,
            wsh_new_deliveries         	wnd,
            wsh_delivery_details       	wdd,
            wsh_delivery_assignments   	wda,
            (
                SELECT
                    upper(party.party_name
                          || '-'
                          || wnd.service_level
                          || '-'
                          || wnd.mode_of_transport) AS shipping_method,
                    wnd.delivery_id
                FROM
                    wsh_new_deliveries   wnd,
                    hz_parties           party
                WHERE
                    1 = 1
                    AND wnd.carrier_id = party.party_id
            ) 
										method_tab
			,Engi_Owner 				Eng_Owner
			,Contact 					cnt
            ,egp_item_classes_vl 		icv  				
		 								   
        WHERE
            1 = 1
			
			and item.item_catalog_group_id 			= icv.item_class_id(+)
			and icv.item_class_code 				= Eng_Owner.category_code(+)
			and item.inventory_item_id				= Eng_Owner.inventory_item_id(+)
			and item.inventory_item_id				= cnt.inventory_item_id(+)
            and icv.item_class_code 				= cnt.category_code(+)
			AND iop.organization_id 				= wdd.organization_id
            AND hrou2.organization_id (+) 			= wdd.ship_to_party_id
            AND item.organization_id 				= wdd.organization_id
            AND item.inventory_item_id 				= wdd.inventory_item_id
            AND wnd.delivery_id 					= method_tab.delivery_id (+)
            AND wdd.released_status 				NOT IN ( 'C', 'I','D') --(Interfaced,shipped, cancelled)
            AND wdd.source_line_type 				IN ( 'RETURN_TO_VENDOR','OUTSIDE_PROCESSING' )
            AND wdd.delivery_detail_id 				= wda.delivery_detail_id (+)
            AND wda.delivery_id 					= wnd.delivery_id (+)

            dAND ( iop.organization_id IN (:warehouse )  OR coalesce(:warehouse, NULL) IS NULL )
            AND ( hrou2.name IN (:ship_to_customer_name) OR coalesce(:ship_to_customer_name, NULL) IS NULL )
            AND ( NULL IN (
                :order_type
            )
                  OR coalesce(:order_type, NULL) IS NULL )
            AND ( NULL IN (
                :ship_to_customer_number
            )
                  OR coalesce(:ship_to_customer_number, NULL) IS NULL )
            AND ( wdd.sales_order_number IN (
                :from_order_number
            )
                  OR coalesce(:from_order_number, NULL) IS NULL )
            AND ( wdd.sales_order_number IN (
                :to_order_number
            )
                  OR coalesce(:to_order_number, NULL) IS NULL )
            AND ( item.item_number IN (
                :from_item_num
            )
                  OR coalesce(:from_item_num, NULL) IS NULL )
            AND ( item.item_number IN (
                :to_item_num
            )
                  OR coalesce(:from_item_num, NULL) IS NULL )
    ) a
	
where 1=1

                        AND tariff.organization_id (+) = a.organization_id
						AND tariff.inventory_item_id (+) = a.inventory_item_id  
						AND tariff.rownumber  (+) = 1	
ORDER BY
    a.organization_id,
    a.creation_date