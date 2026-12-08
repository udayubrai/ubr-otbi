-- ============================================================
-- REPORT  : Costing (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ITEM_NUM, :P_ORG_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1068.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    assembly_num      assembly_num1,
    bom_level         bom_level1,
    round(
        sum(total_cost),
        5
    )                 unit_cost1,
    cost_element_code cost_element_code1
FROM
    (
        SELECT DISTINCT
            CONNECT_BY_ROOT all_bom.assembly_num root_assembly,
            all_bom.assembly_num,
            substr(
                sys_connect_by_path(all_bom.assembly_num, ' <-- '),
                5
            )                                    assembly_path,
            level                                bom_level,
            CONNECT_BY_ISCYCLE                   is_cycle,
            total_cost,
            cost_element_code
        FROM
            (
                SELECT DISTINCT
                    assembly_num,
                    component_num,
                    total_cost,
                    cost_element_code
                FROM
                    (
                        SELECT
                            esib.item_number  assembly_num,
                            esib1.item_number component_num,
                            tot_cost.total_cost,
                            cost_element_code
                        FROM
                            egp_components_b    ecc,
                            egp_structures_b    esb,
                            egp_system_items_vl esib,
                            egp_system_items_vl esib1,
                            inv_org_parameters  inv,
                            item_cost           tot_cost
                        WHERE
                                esb.pk1_value = esib.inventory_item_id
                            AND ecc.pk1_value = esib1.inventory_item_id
                            AND ecc.bill_sequence_id = esb.bill_sequence_id
                            AND esib.organization_id = esib1.organization_id
                            AND esb.pk2_value = esib1.organization_id
                            AND esib.organization_id = inv.organization_id
                            AND tot_cost.inventory_item_id = esib.inventory_item_id
                            AND tot_cost.inv_org_code = inv.organization_code
                            AND inv.organization_code = :p_org_code
							
                    )
            ) all_bom
        START WITH
            all_bom.assembly_num = :p_item_num
        CONNECT BY NOCYCLE
            PRIOR all_bom.component_num = all_bom.assembly_num
        ORDER SIBLINGS BY
            all_bom.assembly_num
    )
WHERE
    bom_level = 1
GROUP BY
    root_assembly,
    assembly_num,
    bom_level,
    cost_element_code
ORDER BY
    bom_level,
    assembly_num