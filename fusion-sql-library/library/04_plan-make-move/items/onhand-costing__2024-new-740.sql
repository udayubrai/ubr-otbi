-- ============================================================
-- REPORT  : Onhand Costing (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, EGP_CATEGORIES_VL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_V, INV_ORG_PARAMETERS_V
-- PARAMS  : :P_ORG, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 740.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with valu as (
select CAOV.INVENTORY_ITEM_ID,
CAOV.INVENTORY_ORG_ID,
round(sum(nvl(CAOV.QUANTITY_ONHAND,0)) ,5)as QUANTITY_ONHAND,
CAOV.PERIOD_NAME as PERIOD_NAME,
--round(sum( CAOV.VU_AMOUNT ),5) as
round( CAOV.VU_AMOUNT ,5) as AMOUNT,
CAOV.PERIODIC_AVG_COST
from	CST_ATTR_ONHAND_VALUATIONS CAOV, INV_ORG_PARAMETERS_V IOP
where   1=1
and IOP.ORGANIZATION_ID=CAOV.INVENTORY_ORG_ID
and IOP.ORGANIZATION_CODE='IFI_PLANT'
and CAOV.QUANTITY_ONHAND<>0
and	CAOV.PERIOD_NAME =:P_period
and CAOV.INVENTORY_ORG_ID=nvl(:P_org,IOP.ORGANIZATION_ID)   
group by CAOV.INVENTORY_ITEM_ID,
CAOV.INVENTORY_ORG_ID, CAOV.PERIOD_NAME,CAOV.PERIODIC_AVG_COST,CAOV.VU_AMOUNT)


select	 IOP.ORGANIZATION_CODE as ORGANIZATION_CODE,
ESIV.ITEM_NUMBER as ITEM_NUMBER,
ESIV.DESCRIPTION as ITEM_DESCRIPTION,
ec.category_name,
ESIV.PRIMARY_UOM_CODE as PRIMARY_UOM_CODE ,
valu.QUANTITY_ONHAND,
valu.PERIODIC_AVG_COST item_cost,
valu.AMOUNT,
valu.PERIOD_NAME
from INV_ORG_PARAMETERS_V IOP,
EGP_SYSTEM_ITEMS_V ESIV ,
valu,
 (
    select	 
 EIC.INVENTORY_ITEM_ID ,
 EIC.ORGANIZATION_ID ,
 ECS.CATEGORY_SET_NAME ,
 EC.CATEGORY_CODE ,
 ec.category_name
from	
EGP_CATEGORY_SETS_VL ECS,
egp_categories_vl EC,
EGP_ITEM_CATEGORIES EIC
where   1=1
and	 EIC.CATEGORY_SET_ID=ECS.CATEGORY_SET_ID
and	 EIC.CATEGORY_ID=EC.CATEGORY_ID
and	 ECS.CATEGORY_SET_NAME ='Inventory and Costing Catalog'
)ec
where 1=1
AND ESIV.inventory_item_id = ec.inventory_item_id (+)
AND ESIV.ORGANIZATION_ID = ec.organization_id (+)
And ESIV.ORGANIZATION_ID=IOP.ORGANIZATION_ID
and ESIV.ORGANIZATION_ID=valu.INVENTORY_ORG_ID
and ESIV.INVENTORY_ITEM_ID=valu.INVENTORY_ITEM_ID
and IOP.ORGANIZATION_ID=nvl(:P_org,IOP.ORGANIZATION_ID)
and IOP.ORGANIZATION_code='IFI_PLANT'
order by ec.category_name,ESIV.ITEM_NUMBER