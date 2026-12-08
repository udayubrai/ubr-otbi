-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_SAFETY_STOCK_TXNS, MSC_SYSTEM_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 807.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  nvl(SUM(safety_stock_quantity),0) safety_stock
, INVENTORY_ITEM_ID
from
  (
    select
      mss.safety_stock_quantity
    , mss.INVENTORY_ITEM_ID
    , mss.organization_id
    , mss.period_start_date
    , dense_rank() over(partition by mss.INVENTORY_ITEM_ID,mss.organization_id order by
                        mss.period_start_date desc) safety
    from
      msc_safety_stock_txns mss
      -- , msc_system_items      msi
    WHERE
      1=1
      AND inventory_item_id IN (select INVENTORY_ITEM_ID from msc_system_items where item_name='00000015R7482' )

  )
where 1=1
  -- safety = 1
group by
  INVENTORY_ITEM_ID