-- ============================================================
-- REPORT  : Shipments Receiving (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_SESSION_USERS, FUN_USER_ROLE_DATA_ASGNMNTS, INV_MATERIAL_TXNS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSACTION_TYPES_VL, INV_UNITS_OF_MEASURE_VL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES
-- PARAMS  : :P_ORGANIZATION_NAME, :P_SHIP_DATE_FROM, :P_SHIP_DATE_TO, :P_SOURCE_ORGANIZATION
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 844.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  odv_to.organization_code || '-' || odv_to.organization_name to_organization_name
  , odv_from.organization_code || '-' || odv_from.organization_name from_organization_name
  , esiv.item_number AS item_number
  , esiv.description AS item_description
  , rsh.shipment_num
  ,
  --add by Jintao Huang
  rsl.line_num
  , rsl.comments AS status
  ,
  --end add
  rsl.to_subinventory
  , iuomv.unit_of_measure unit_of_measure
  , itt.transaction_type_name
  , imt.transaction_id
  ,
  --modified by Jintao Huang
  to_char(rsh.shipped_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')), 1, 3)), 0) / 24, 'dd-MON-yyyy', 'nls_date_language=american') ship_date
  , nvl2(rsl.packing_slip, rsh.comments, '') shipped_date
  ,
  --end modified
  to_char(rsh.expected_receipt_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')), 1, 3)), 0) / 24, 'dd-MON-yyyy', 'nls_date_language=american') expected_receipt_date
  ,
  --modified by  jintao.huang 20221021
  rsl.quantity_shipped AS requested_quantity
  , rsl.packing_slip   AS quantity_shipped
  ,
  --end modified
  rsl.quantity_received
  , rsl.quantity_shipped - rsl.quantity_received quantity_remaining
  ,
  --modified by jintao.huang 20221021
  /*trunc(sysdate) - trunc(rsh.expected_receipt_date)        intransit_age,*/
  trunc(SYSDATE) - trunc(rsh.shipped_date) intransit_age
  ,
  --end modified
  rsl.shipment_line_status_code
  , imt.subinventory_code from_subinventory_code
FROM
  rcv_shipment_headers rsh
  , rcv_shipment_lines rsl
  , inv_organization_definitions_v odv_from
  , inv_organization_definitions_v odv_to
  , fusion.egp_system_items_vl esiv
  , inv_units_of_measure_vl iuomv
  , inv_transaction_types_vl itt
  , inv_material_txns imt
WHERE
  rsl.shipment_header_id          = rsh.shipment_header_id
AND rsl.to_organization_id        = odv_to.organization_id
AND rsl.item_id                   = esiv.inventory_item_id
AND rsl.to_organization_id        = esiv.organization_id
AND rsl.from_organization_id      = odv_from.organization_id
AND rsl.uom_code                  = iuomv.uom_code
AND rsl.source_document_code      = 'INVENTORY'
AND rsl.mmt_transaction_id        = imt.transaction_id
AND imt.transaction_type_id       = itt.transaction_type_id
AND rsl.shipment_line_status_code != 'FULLY RECEIVED'
AND (
    (
      rsh.shipped_date >= :p_ship_date_from
    OR :p_ship_date_from IS NULL)
  AND (
      trunc(rsh.shipped_date) <= :p_ship_date_to
    OR :p_ship_date_to IS NULL))
AND rsl.to_organization_id IN
  (
    SELECT
      fur.inv_organization_id
    FROM
      fnd_session_users fsu
      , fun_user_role_data_asgnmnts fur
      , ase_role_vl arv
      , inv_organization_definitions_v odv
    WHERE
      fsu.user_name         = fnd_global.user_name
    AND fsu.user_guid       = fur.user_guid
    AND odv.organization_id = fur.inv_organization_id
    AND (
        least(:p_organization_name) IS NULL
      OR (
          least(:p_organization_name) IS NOT NULL
        AND odv.organization_name IN (:p_organization_name)))
      -- AND (odv.organization_name IN (:p_organization_name) )
    AND fur.role_name   = arv.code
    AND fur.active_flag = 'Y')
  -- Added by Sreevenu ITSD-95894
AND (
    odv_from.organization_name IN (:p_source_organization)
  OR Least (:p_source_organization) IS NULL)
ORDER BY
  odv_to.organization_name
  , rsh.shipped_date
  , rsh.shipment_num
  , rsl.line_num