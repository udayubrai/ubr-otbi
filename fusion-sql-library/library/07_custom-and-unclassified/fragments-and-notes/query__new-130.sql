-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 130.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with BOM ( Assembly_item_id , Assembly_item , Assembly_desc , Parent_item_id , Parent_item , Parent_Desc , Comp_Item_id , Comp_Item , Comp_Item_Desc , Comp_Item_org_id , comp_org , Comp_Qty , Effective_Qty , path , SortSequence , lvl , seq , source_bill_sequence_id , DRAWING_SEQ_NUM , MTBM , MTBM_UOM , start_date , end_date , comp_uom , component_sequence_id ) as
(
 SELECT
  esi2.ASSEMBLY_ITEM_ID  Assembly_item_id
 , ESI2.ASSEMBLY_ITEM    Assembly_item
 , ESI2.ASSEMBLY_ITEM    Assembly_Desc
 , esi2.ASSEMBLY_ITEM_ID Parent_item_id
 , ESI2.ASSEMBLY_ITEM    Parent_item
 , ESI2.ASSEMBLY_ITEM    Parent_Desc
 , ESI2.ASSEMBLY_ITEM_ID Comp_Item_id
 , ESI2.ASSEMBLY_ITEM    Comp_Item
 , ESI2.ASSEMBLY_ITEM    Comp_Item_Desc
 , ESI2.Assembly_Org_id  Comp_Item_org_id
 , ESI2.assembly_org     comp_org
 , 1                     Comp_Qty
 , 1                     Effective_Qty
 , ESI2.ASSEMBLY_ITEM    path
 , to_char(1, '0009')    SortSequence
 , 1                     lvl
 , to_number(NULL)       seq
 , ESI2.source_bill_sequence_id -- rowid/sequence id?
 , to_char(null) DRAWING_SEQ_NUM
 , to_char(null) MTBM
 , to_char(null) MTBM_UOM
 , to_date(null) start_date
 , to_date(null) end_date
 , to_char(null) comp_uom
  -- , eirb.revision          irev  /* item revision */
 , 0 component_sequence_id
 FROM
  ii_bom_asmbly_st ESI2
  --                               ,ss_boms_int SBI
  -- ,EGP_ITEM_REVISIONS_B eirb
 WHERE
  1=1
  --                               and esi2.assembly_item in (select  sbi.bom_item from ss_boms_int sbi where 1=1 and chunk_id = 1)
  -- and esi2.assembly_item in
  -- (
  -- select
  -- i.item_number
  -- from
  -- ii_item_d i
  -- , thelist   tl
  -- where
  -- 1                 =1
  -- and i.item_number = tl.assembly_item
  -- ) -- identified assemblies list. Must here
  and esi2.assembly_item = '8334750001'
  AND ESI2.Assembly_Org  = 'GIM'
 -- AND ESI2.inventory_item_id           = '100000016058548'
 -- AND ESI2.ASSEMBLY_ITEM           = :p_item_number
 -- AND ESI2.inventory_item_id    = eirb.inventory_item_id
 -- AND ESI2.ORGANIZATION_ID     = eirb.organization_id
 -- AND SYSDATE BETWEEN eirb.effectivity_Date AND NVL (eirb.end_effectivity_Date, SYSDATE + 1)
 -- AND eirb.implementation_date is not null
 Union All
 SELECT
  BOMs.ASSEMBLY_ITEM_ID            Assembly_item_id
 , BOMs.ASSEMBLY_ITEM              Assembly_item
 , BOMs.ASSEMBLY_ITEM              Assembly_desc
 , BOMs.Comp_Item_id               Parent_item_id
 , BOMs.Comp_Item                  Parent_item
 , BOMs.Comp_Item_Desc             Parent_Desc
 , ECB.COMP_ITEM_ID                Comp_Item_id
 , ECB.COMP_ITEM                   Comp_Item
 , ECB.COMP_ITEM                   Comp_Item_Desc
 , ECB.COMP_ORG_ID                 Comp_Item_org_id
 , ecb.comp_org                    comp_org
 , ecb.comp_qty                    Comp_Qty
 , BOMs.Effective_Qty*ecb.comp_qty Effective_Qty
 , BOMs.path ||
  '->'       ||
   ECB.COMP_ITEM path
 , BOMs.SortSequence ||
   to_char(ECB.SEQ, '0009') SortSequence
 , BOMs.lvl + 1             lvl
 , ecb.SEQ                  seq
 , BOMs.source_bill_sequence_id
 , ecb.DRAWING_SEQ_NUM
 , ecb.mtbm                                                  MTBM
 , ecb.mtbm                                                  MTBM_UOM
 , ecb.effectivity_Date                                      start_date
 , nvl(ecb.disable_date, to_date('4712-12-31','YYYY-MM-DD')) end_date
 , ecb.primary_uom_code                                      comp_uom
  -- , eirb.revision          irev    /* item revision */
 , ecb.component_sequence_id
 FROM
  BOM               BOMs
 , ii_bom_asmbly_st ESB
 , II_BOM_COMP_ST   ECB
  -- , EGP_SYSTEM_ITEMS_VL ESI2
  -- , EGP_ITEM_REVISIONS_B eirb
 WHERE
  1                                          =1
  AND BOMs.Comp_Item_id                      = ESB.ASSEMBLY_ITEM_ID
  and BOMS.Comp_Item_org_id                  = ESB.ASSEMBLY_ORG_ID
  AND ESB.ALTERNATE_BOM_DESIGNATOR           ='Primary'
  and ECB.BILL_SEQUENCE_ID                   = ESB.SOURCE_BILL_SEQUENCE_ID
  and ECB.IMPLEMENTATION_DATE      IS NOT NULL
  AND to_timestamp(ECB.effectivity_date)    <= sysdate
  AND trunc(nvl(ECB.DISABLE_DATE, sysdate)) >= trunc(sysdate)
)
select *
from
 BOM