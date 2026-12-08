-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FND_LOOKUP_VALUES_VL, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_VL, INV_TXN_SOURCE_TYPES_VL, INV_UNIT_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 990.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  imt.transaction_id
  ,iop.organization_code warehouse_code
  , TO_CHAR(imt.creation_date,'DD-MON-YYYY') txn_creation_date
  , ittv.transaction_type_name
  , flva.meaning transaction_action
  , itst.transaction_source_type_name
  , esi.item_number
  , imt.subinventory_code
  , imt.transaction_quantity
  , imt.transaction_uom
  , imt.transaction_date
  , imt.transaction_source_name
  , iut.serial_number
FROM
  inv_material_txns imt
  , inv_org_parameters iop
  , egp_system_items_b esi
  , inv_transaction_types_vl ittv
  , fnd_lookup_values_vl flva
  , inv_txn_source_types_vl itst
  , inv_unit_transactions iut
WHERE
  imt.organization_id               = iop.organization_id
AND imt.organization_id             = esi.organization_id
AND imt.inventory_item_id           = esi.inventory_item_id
AND imt.transaction_type_id         = ittv.transaction_type_id
AND ittv.transaction_action_id      = flva.lookup_code
AND flva.lookup_type                = 'INV_TRANSACTION_ACTION'
AND flva.enabled_flag               = 'Y'
AND ittv.transaction_source_type_id = itst.transaction_source_type_id
AND imt.transaction_id              = iut.transaction_id(+)
AND UPPER(ittv.transaction_type_name)                    IN ('WORK IN PROCESS MATERIAL ISSUE'
                                         , 'WORK IN PROCESS PRODUCT COMPLETION')
AND UPPER(itst.transaction_source_type_name) = 'WORK ORDER'
-- AND esi.item_number                          = NVL(:p_item_number,esi.item_number)
-- AND iop.organization_code                    = NVL(:p_org_code,iop.organization_code)
-- AND imt.transaction_source_name              = NVL(:p_wo_number, imt.transaction_source_name)
-- AND esi.item_number                          = NVL(:p_item_number, esi.item_number)
ORDER BY
  imt.creation_date desc
  
  CombeWorkOrderTravelerExtensibleTemplateMaster