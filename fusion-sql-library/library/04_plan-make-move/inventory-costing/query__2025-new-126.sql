-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ANALYSIS_GROUPS_B, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_ELEMENT_ANALYSIS_GROUPS, CST_PERIODIC_AVG_COSTS, INV_ORG_PARAMETERS
-- PARAMS  : :P_COST_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 126@2024-10-01_183302 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        iop.organization_code,
        cpac.cost_org_id,
        cpac.cost_book_id,
        cpac.inventory_item_id,
        period_name,
		cagb.analysis_group_code,
        ceb.cost_element_code,
        ceb.cost_element_type,
		periodic_avg_cost,
		cost_owned_txn_amount,
        cost_owned_txn_quantity
    FROM
        cst_periodic_avg_costs cpac,
        cst_cost_elements_b    ceb,
        cst_cost_inv_orgs      civ,
        inv_org_parameters     iop,
        cst_cost_org_books     cob,
		cst_element_analysis_groups ceag,
		cst_analysis_groups_b cagb
    WHERE
            cpac.cost_element_id = ceb.cost_element_id
        AND cpac.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND civ.cost_org_id = cob.cost_org_id
		AND civ.cost_org_id = :p_cost_org_id
		AND ceb.cost_element_id = ceag.cost_element_id(+)
		AND ceag.analysis_group_id = cagb.analysis_group_id(+)
        AND cob.primary_book_flag = 'Y'