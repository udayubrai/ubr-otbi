-- ============================================================
-- REPORT  : Revenue (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_CATALOG_CATEGORIES, MSC_FULL_PEGGING, MSC_ITEM_CATEGORIES, MSC_SYSTEM_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 711.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with  
item_cat AS
	(
		SELECT
			category_id
		  , CATEGORY_NAME
		  , SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) model
		FROM
			msc_catalog_categories
		WHERE 1=1
			--SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
	)

, mmmsc_temp_mfp AS
  (
    SELECT
      LEVEL peg_level
    , mfp1.*
    FROM
      (
        SELECT
          mfp.*
        FROM
          msc_full_pegging mfp
        WHERE
          1 = 1
          -- AND mfp.plan_id IN (:p_plan_name)
          AND mfp.plan_id = 300000005240064
      )
      mfp1
      START WITH ( pegging_id ,demand_id ) IN
      (
        SELECT 
          mfp.end_pegging_id
        , mfp.demand_id
        FROM
          msc_full_pegging    mfp
        , msc_system_items    msi
        , msc_item_categories mic
        , item_cat
        WHERE
          1 = 1
          -- AND mfp.plan_id IN (:p_plan_name)
          AND mfp.plan_id IN (300000005240064)
          AND mfp.organization_id   = msi.organization_id
          AND mfp.inventory_item_id = msi.inventory_item_id
          AND mfp.plan_id           = msi.plan_id
		  and msi.inventory_item_id= 41578
		  and msi.organization_id = 10002
          AND mic.organization_id   = mfp.organization_id
          AND mic.inventory_item_id = mfp.inventory_item_id
          AND mic.category_id       = item_cat.category_id
      )
      CONNECT BY NOCYCLE PRIOR pegging_id = prev_pegging_id
      AND prior end_pegging_id            = end_pegging_id
  )
select *
from
  mmmsc_temp_mfp 
  -- where 
  -- inventory_item_id= 41578
  -- and organization_id = 10002