-- ============================================================
-- REPORT  : Onhand Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, EGP_SYSTEM_ITEMS_V, INV_ITEM_LOCATIONS, INV_ORG_PARAMETERS_V
-- PARAMS  : :P_ORG, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 741.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with valu as
  (
    select
      CAOV.INVENTORY_ITEM_ID
      , CAOV.INVENTORY_ORG_ID
      , round(sum(nvl(CAOV.QUANTITY_ONHAND,0)) ,5)as QUANTITY_ONHAND
      , CAOV.PERIOD_NAME                          as PERIOD_NAME
      , round(sum( CAOV.AMOUNT ),5)               as AMOUNT
      , caov.SUBINVENTORY_CODE
      , IIL.SEGMENT1||'.'||IIL.SEGMENT2||'.'||IIL.SEGMENT3 item_Locator
      ,CAOV.PERIODIC_AVG_COST
      ,CAOV.VU_UNIT_COST
    from
      CST_ATTR_ONHAND_VALUATIONS CAOV
      , INV_ORG_PARAMETERS_V IOP
      , INV_ITEM_LOCATIONS IIL
    where
      1=1
      --and CAOV.QUANTITY_ONHAND<>0
    and IOP.ORGANIZATION_ID  =CAOV.INVENTORY_ORG_ID
    and IOP.ORGANIZATION_CODE='IFI_PLANT'
    and CAOV.PERIOD_NAME =:P_period
    and CAOV.INVENTORY_ORG_ID =nvl(:P_org,IOP.ORGANIZATION_ID)
    AND caov.inventory_org_id =IIL.ORGANIZATION_ID(      +)
    AND caov.SUBINVENTORY_CODE=IIL.SUBINVENTORY_CODE(    +)
    AND caov.LOCATOR_ID       =IIL.INVENTORY_LOCATION_ID(+)
    group by
      CAOV.INVENTORY_ITEM_ID
      , CAOV.INVENTORY_ORG_ID
      , CAOV.PERIOD_NAME
      ,caov.SUBINVENTORY_CODE
      ,IIL.SEGMENT1
      ,IIL.SEGMENT2
      ,IIL.SEGMENT3
      ,CAOV.PERIODIC_AVG_COST
      ,CAOV.VU_UNIT_COST)
select
  IOP.ORGANIZATION_CODE as ORGANIZATION_CODE
  , ESIV.ITEM_NUMBER    as ITEM_NUMBER
  , ESIV.DESCRIPTION    as ITEM_DESCRIPTION
  , valu.SUBINVENTORY_CODE
  , valu.item_Locator
  , ESIV.PRIMARY_UOM_CODE as PRIMARY_UOM_CODE
  , valu.QUANTITY_ONHAND
  , nvl(valu.PERIODIC_AVG_COST,valu.VU_UNIT_COST) item_cost
  , valu.AMOUNT
  , valu.PERIOD_NAME
from
  INV_ORG_PARAMETERS_V IOP
  , EGP_SYSTEM_ITEMS_V ESIV
  , valu
where
  1                       =1
And ESIV.ORGANIZATION_ID  =IOP.ORGANIZATION_ID
and ESIV.ORGANIZATION_ID  =valu.INVENTORY_ORG_ID
and ESIV.INVENTORY_ITEM_ID=valu.INVENTORY_ITEM_ID
and IOP.ORGANIZATION_ID   =nvl(:P_org,IOP.ORGANIZATION_ID)
and IOP.ORGANIZATION_code ='IFI_PLANT'
order by
  valu.SUBINVENTORY_CODE
  ,ESIV.ITEM_NUMBER