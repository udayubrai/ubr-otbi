-- ============================================================
-- REPORT  : Onhand (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG, :P_SUBITEM, :P_WDN
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1072.sql (last saved 2026-11-25)
-- FAMILY  : F391 (variant)
-- TAGS    : onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===*====*
|                             Ingradient Substitution Report                                      |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                         		 |
|---------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |--------------------------------------------------------|
| 01 Sep 2026    		| AI Team         | Creation of the report as per the initial discussion	 |
| 07 Sep 2026    		| AI Team   | Changes to the DM as perrevised functional requests 	 |
| 09 Sep 2026    		| Satyanarayana   | modified the query removed duplicate warehouse CTE and Added the parameters|
*===*====
*/
WITH warehouse AS
     (
              SELECT
                       organization_id
                     , inventory_item_id
                     , SUM(
                         CASE
                         WHEN
                           subinventory_code = 'STORAGE'
                         THEN
                           transaction_quantity
                         ELSE
                           0
                         END ) AS warehouse_qty
                     , SUM(
                         CASE
                         WHEN
                           subinventory_code = 'STORAGE'
                         THEN
                           0
                         ELSE
                           transaction_quantity
                         END ) AS in_process_qty
              FROM     inv_onhand_quantities_detail
              GROUP BY organization_id
                     , inventory_item_id )
   , item AS
     (
            SELECT
                   a.item_number
                 , a.organization_id
                 , a.inventory_item_id
                 , a. primary_uom_code
                 , b.description
            FROM   egp_system_items_b  a
                 , egp_system_items_tl b
            WHERE  a.inventory_item_id = b.inventory_item_id
            AND    a.organization_id   = b.organization_id
            AND    b.language          = 'US'
            AND    (
                     a.item_number IN ( :p_subitem )
                     OR least(:p_subitem) IS NULL ) )
SELECT
          inv_org_parameters.organization_code             AS organization_code
        , wis_work_definitions.work_definition_header_name AS work_definition_header_name
        , WIS_WORK_DEFINITION_NAMES_VL.WORK_DEF_NAME
        , WIS_WORK_DEFINITION_NAMES_VL.WORK_DEF_NAME_DESCRIPTION
        , item.item_number      AS item_number
        , item.description      AS description
        , item.primary_uom_code AS primary_uom_code
        , warehouse_agg.warehouse_qty
        , warehouse_agg.in_process_qty
        , egp_system_items_b_sub.item_number      AS item_number_2
        , egp_system_items_b_sub.description      AS description_2
        , egp_system_items_b_sub.primary_uom_code AS primary_uom_code_2
        ,
          CASE
          WHEN
            EXISTS
            (
                   SELECT
                          1
                   FROM   egp_components_b subcomp
                   WHERE  subcomp.bill_sequence_id = egp_components_b.bill_sequence_id )
          THEN
            'Yes'
          ELSE
            'No'
          END AS related_item_id
        ,
          CASE
          WHEN
            EXISTS
            (
                   SELECT
                          1
                   FROM   wis_wd_op_sub_materials
                   WHERE  component_sequence_id = egp_components_b.component_sequence_id )
          THEN
            'Yes'
          ELSE
            'No'
          END                              AS related_item_id_2
        , sub_warehouse_agg.warehouse_qty  warehouse_qty_2
        , sub_warehouse_agg.in_process_qty in_process_qty_2
FROM      wis_work_definitions
LEFT JOIN WIS_WORK_DEFINITION_NAMES_VL
on        wis_work_definitions.WORK_DEFINITION_NAME_ID=WIS_WORK_DEFINITION_NAMES_VL.WORK_DEFINITION_NAME_ID
LEFT JOIN inv_org_parameters
ON        inv_org_parameters.organization_id = wis_work_definitions.organization_id
          --LEFT JOIN WIS_WD_OPERATIONS_B ON WIS_WD_OPERATIONS_B.WORK_DEFINITION_ID = WIS_WORK_DEFINITIONS.WORK_DEFINITION_ID
LEFT JOIN egp_components_b
ON        egp_components_b.bill_sequence_id = wis_work_definitions.bill_sequence_id
LEFT JOIN item
ON        item.inventory_item_id = egp_components_b.pk1_value
AND       item.organization_id   = egp_components_b.pk2_value
LEFT JOIN warehouse warehouse_agg
ON        warehouse_agg.organization_id   = item.organization_id
AND       warehouse_agg.inventory_item_id = item.inventory_item_id
LEFT JOIN item egp_system_items_b_comp
ON        egp_system_items_b_comp.inventory_item_id = egp_components_b.pk1_value
AND       egp_system_items_b_comp.organization_id   = egp_components_b.pk2_value
LEFT JOIN egp_item_relationships_b
ON        egp_item_relationships_b.inventory_item_id      = egp_system_items_b_comp.inventory_item_id
AND       egp_item_relationships_b.item_relationship_type = 'RELATED_ITEM'
LEFT JOIN item egp_system_items_b_sub
ON        egp_system_items_b_sub.inventory_item_id = egp_item_relationships_b.related_item_id
AND       egp_system_items_b_sub.organization_id   = egp_components_b.pk2_value
LEFT JOIN warehouse sub_warehouse_agg
ON        sub_warehouse_agg.organization_id    = egp_system_items_b_sub.organization_id
AND       sub_warehouse_agg.inventory_item_id  = egp_system_items_b_sub.inventory_item_id
-- WHERE     work_definition_header_name          = '6-1122-M'
-- AND       inv_org_parameters.organization_code = 'KY110'
AND       (
            inv_org_parameters.organization_code IN ( :p_org )
            OR least(:p_org) IS NULL )
AND       (
            egp_system_items_b_sub.item_number IN ( :p_subitem )
            OR least(:p_subitem) IS NULL )
AND       (
            WORK_DEF_NAME IN ( :p_wdn )
            OR least(:p_wdn) IS NULL )
          --and 1=2