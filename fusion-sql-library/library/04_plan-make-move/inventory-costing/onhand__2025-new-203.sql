-- ============================================================
-- REPORT  : Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_B_COSTED_ATTR_ONHAND_V, CST_COST_ORG_BOOKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 203@2024-10-25_113141 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      v.cost_org_id
      , v.cost_book_id
      , v.val_unit_id
      , v.inventory_item_id
      , inventory_org_id
      -- , v.subinventory_code subinventory_code
      --, SUM(ioqd.primary_transaction_quantity)          quantity --SR510944 Manish SR537299
      , sum(v.quantity) quantity --SR656285 Manish Match the CST report
      -- , v.LOCATOR_ID             ---Added by pv
    FROM
      --cst_costed_attr_onhand_v v
      cst_B_costed_attr_onhand_v v
      --INV_ONHAND_QUANTITIES_DETAIL ioqd --SR510944 Manish
      , cst_cost_org_books ccob
    WHERE
      1                =1
    and v.cost_org_id  = ccob.cost_org_id
    and v.cost_book_id = ccob.cost_book_id
      --and ioqd.inventory_item_id = v.inventory_item_id
      --and ioqd.ORGANIZATION_ID = v.inventory_org_id
      --AND (ioqd.LOCATOR_ID = V.LOCATOR_ID OR COALESCE(ioqd.LOCATOR_ID , V.LOCATOR_ID) IS NULL) --SR510944 Manish
      --AND v.subinventory_code = ioqd.subinventory_code
    and ccob.primary_book_flag = 'Y'
    and sysdate between nvl(ccob.from_date,sysdate)
    and nvl(ccob.to_date,sysdate)
    and SYSDATE BETWEEN v.snapshot_date AND (
        v.eff_to_date - 1 )
		AND v.cost_book_id =300000002970790
		and v.inventory_item_id=100000003207879
    GROUP BY
      v.cost_org_id
      , v.cost_book_id
      , v.val_unit_id
      , v.inventory_item_id
      , v.inventory_org_id
      -- , v.subinventory_code
      -- , v.LOCATOR_ID