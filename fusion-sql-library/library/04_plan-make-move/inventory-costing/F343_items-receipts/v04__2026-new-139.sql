-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_STD_COST_DETAILS, CST_STD_COSTS, EGP_SYSTEM_ITEMS_VL, HR_ORG_UNIT_CLASSIFICATIONS_X, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_FROM_DATE, :P_ITEM, :P_LOT, :P_ORGCODE, :P_REASON, :P_SUBINV, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 139.sql (last saved 2026-11-13)
-- FAMILY  : F343 (variant)
-- TAGS    : items, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--created by Prinal-06102025 Report_Name: Inventory Adjustment Detail report.  
WITH invadjust AS (
    SELECT
      --  esib.organization_id,
        --esib.inventory_item_id,
        iodv.organization_code,
        iodv.organization_name,
        esib.item_number,
        esib.description                                     item_description,
        to_char(imt.transaction_date, 'YYYY/MM/DD HH:MM:SS') transaction_date,
        itrv.reason_name                                     reason_code,
        iln.lot_number                                       lot,
        imt.subinventory_code                                subinventory,
        ittt.transaction_type_name,
        imt.transaction_uom,
        nvl(imt.transaction_quantity, 0)                     trx_quantity,
        SUM(caov.unit_cost)                                  unit_cost
    FROM
        inv_organization_definitions_v iodv,
		HR_ORG_UNIT_CLASSIFICATIONS_X  hou,
        egp_system_items_vl            esib,
        (
            SELECT
                round(unit_cost, 4) unit_cost,
                inventory_item_id,
                organization_id
            FROM
                cst_std_costs        ctc,
                cst_std_cost_details cscd
            WHERE
                    1 = 1
                AND ctc.std_cost_id = cscd.std_cost_id
            GROUP BY
                unit_cost,
                inventory_item_id,
                organization_id
        )                              caov,
        inv_material_txns              imt,
        inv_transaction_types_tl       ittt,
        inv_transaction_reasons_vl     itrv,
        inv_lot_numbers                iln
    WHERE
            1 = 1
			and iodv.organization_id=hou.organization_id
			and hou.CLASSIFICATION_CODE='INV'
			and hou.STATUS='A'
        AND iodv.organization_id = esib.organization_id
        AND esib.inventory_item_id = caov.inventory_item_id
        AND esib.organization_id = caov.organization_id
        AND esib.inventory_item_id = imt.inventory_item_id
        AND esib.organization_id = imt.organization_id
        AND imt.transaction_type_id = ittt.transaction_type_id
        AND imt.reason_id = itrv.reason_id (+)
        AND esib.organization_id = iln.organization_id
        AND esib.inventory_item_id = iln.inventory_item_id
        AND ittt.transaction_type_name IN ( 'Account Alias Issue', 'Account Alias Receipt' )
        AND iodv.organization_code = 'KY110'
      --  AND esib.item_number = '714-5000'
        --AND iln.lot_number = 'KR100120925-120901'
    GROUP BY
       -- esib.organization_id,
       -- esib.inventory_item_id,
        iodv.organization_code,
        iodv.organization_name,
        esib.item_number,
        esib.description,
        to_char(imt.transaction_date, 'YYYY/MM/DD HH:MM:SS'),
        itrv.reason_name,
        iln.lot_number,
        imt.subinventory_code,
        ittt.transaction_type_name,
        imt.transaction_uom,
        nvl(imt.transaction_quantity, 0)
)
SELECT
    invadjust.*,
   round((invadjust.trx_quantity * invadjust.unit_cost),4)  total_cost
FROM
    invadjust
	
	where 1=1
-- and reason_code is not null
	AND ( ORGANIZATION_CODE IN ( :P_ORGCODE )
          OR LEAST(:P_ORGCODE) IS NULL )      --Inventory Organization
	AND ( subinventory IN ( :P_subinv )
          OR LEAST(:P_subinv) IS NULL )			--Subinventory
	AND ( item_number IN ( :P_Item )
          OR LEAST(:P_Item) IS NULL )      --Item Number
	AND ( reason_code IN ( :P_reason )
          OR LEAST(:P_reason) IS NULL )			--Reason Code
/* 	AND (  IN ( :P_trxType )
          OR LEAST(:P_trxType) IS NULL )			--Transaction Type
	AND ( item_number IN ( :P_Item )
          OR LEAST(:P_Item) IS NULL )      --Document Type */
	AND ( lot IN ( :P_lot )
          OR LEAST(:P_lot) IS NULL )			--Lot	  
		  
		  
	AND ( ( TRUNC(transaction_date) >= NVL(:P_FROM_DATE, TRUNC(transaction_date))
            AND TRUNC(transaction_date) <= NVL(:P_TO_DATE, TRUNC(transaction_date)) )
          OR :P_FROM_DATE IS NULL )