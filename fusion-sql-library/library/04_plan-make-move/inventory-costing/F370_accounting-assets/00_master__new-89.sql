-- ============================================================
-- REPORT  : Accounting Assets (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_B_COSTED_ATTR_ONHAND_V, CST_B_COSTED_VU_COSTS_V, CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, CST_VAL_UNITS_VL, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_PHASES_VL, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, INV_ITEM_LOCATIONS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_AS_OF_DATE, :P_BU, :P_INV_ORG_ID, :P_ITEM, :P_VAL_UNIT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 89.sql (last saved 2025-07-28)
-- FAMILY  : F370 (master)
-- TAGS    : accounting, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with invcstsetup as
     (
            select
                   invsetup.organization_code
                 , invsetup.subinventory_code
                 , cstsetup.inv_org_id inventory_org_id
                 , cstsetup.val_unit_id
                 , cstsetup.cst_val_unit_code
                 , cstsetup.cost_org_id
                 , cstsetup.cost_book_id
                 , invsetup.profile_type
                 , cstsetup.val_structure_id
                 , cstsetup.master_org_id
            from
                   (
                          select
                                 iop.organization_code
                               , iop.organization_id          inventory_org_id
                               , isi.secondary_inventory_name subinventory_code
                               , iop.master_organization_id   master_org_id
                               , CASE isi.asset_inventory
                                        when 2
                                               then isi.secondary_inventory_name
                                        when 1
                                               then
                                               CASE instr(iop.organization_code,'61')
                                                      when 0
                                                             then iop.organization_code
                                                             else isi.secondary_inventory_name
                                               END
                                 END inv_val_unit_code
                               , CASE isi.asset_inventory
                                        when 2
                                               then 'EXPENSE'
                                        when 1
                                               then 'ASSET'
                                               ELSE NULL
                                 END profile_type
                          from
                                 inv_org_parameters        iop
                               , inv_secondary_inventories isi
                          where
                                 1                       =1
                                 and iop.organization_id = isi.organization_id
                                 and
                                 (
                                        isi.disable_date is null
                                        OR isi.disable_date    > nvl(:p_as_of_date,sysdate)
                                 )
                   )
                   invsetup
                 , (
                          select
                                 ccio.inv_org_id
                               , cvub.cost_org_id
                               , cvub.cost_book_id
                               , cvub.val_unit_id
                               , CASE
                                        WHEN cvub.VAL_STRUCTURE_MODE_CODE = 'MANUAL'
                                               then cvub.val_unit_code
                                        WHEN cvub.VAL_STRUCTURE_MODE_CODE = 'AUTO'
                                               then
                                               CASE
                                                      WHEN (
                                                                    cvsb.val_structure_type_code    ='ASSET'
                                                                    or cvsb.val_structure_type_code = 'EXPENSE'
                                                             )
                                                             THEN substr(cvub.val_unit_code,instr(cvub.val_unit_code,'-',1,2)+1, length(cvub.val_unit_code)-instr(cvub.val_unit_code,'-',1,2)+1)
                                                             ELSE NULL
                                               END
                                               ELSE NULL
                                 END cst_val_unit_code
                                 -- ,cvub.val_unit_code  old_val_unit_code
                               , cvub.val_structure_id
                               , ccio.master_organization_id master_org_id
                          from
                                 cst_cost_org_books   ccob
                               , cst_cost_inv_orgs    ccio
                               , cst_val_units_b      cvub
                               , cst_val_structures_b cvsb
                          where
                                 1=1
                                 and sysdate between nvl(ccio.from_date,sysdate) and nvl(ccio.to_date,sysdate)
                                 and ccio.cost_org_id       = ccob.cost_org_id
                                 and ccob.primary_book_flag = 'Y'
                                 and sysdate between nvl(ccob.from_date,sysdate) and nvl(ccob.to_date,sysdate)
                                 and ccio.cost_org_id      = cvub.cost_org_id
                                 and ccob.cost_book_id     = cvub.cost_book_id
                                 and cvub.val_structure_id = cvsb.val_structure_id
                   )
                   cstsetup
            where
                   1                              =1
                   and invsetup.inventory_org_id  = cstsetup.inv_org_id
                   and invsetup.inv_val_unit_code = cstsetup.cst_val_unit_code
     )
   , cscv as
     (
              select
                       cost_org_id
                     , cost_book_id
                     , inventory_item_id
                     , val_unit_id
                     , sum(onhand_value) onhand_value
                     , sum(unit_cost)    unit_cost
                     , SUM
                                (
                                         case
                                                  when cceb.COST_ELEMENT_TYPE = 'MATERIAL'
                                                           then unit_cost
                                                           else 0
                                         end
                                )
                       unit_cost_material
                     , SUM
                                (
                                         case
                                                  when cceb.COST_ELEMENT_TYPE = 'RESOURCE'
                                                           then unit_cost
                                                           else 0
                                         end
                                )
                       unit_cost_Labor
                     , SUM
                                (
                                         case
                                                  when cceb.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
                                                           then unit_cost
                                                           else 0
                                         end
                                )
                       unit_cost_Markup
                     , currency_code
                     , uom_code
                     , cost_method_code
              from
                       --cst_costed_vu_costs_v cscvr
                       cst_b_costed_vu_costs_v cscvr
                     , cst_cost_elements_b     cceb
              where
                       1                         =1
                       and cscvr.cost_element_id = cceb.cost_element_id
                       -- and trunc(nvl(:p_as_of_date,sysdate)) between snapshot_date and eff_to_date
                       and nvl(:p_as_of_date,sysdate) between snapshot_date and eff_to_date -1
              group by
                       cost_org_id
                     , cost_book_id
                     , inventory_item_id
                     , val_unit_id
                     , currency_code
                     , uom_code
                     , cost_method_code
     )
   , getunitcost as
     (
              select
                       cscv.inventory_item_id
                     , ics.inventory_org_id
                     , ics.subinventory_code
                       /* uncomment when cost required at any non-costing transactions which involves subinventory.  e.g. material txns*/
                     , cscv.cost_org_id
                       /* uncomment cost_org_id, cost_book_id, val_unit_id, val_unit_code when deriving cost based on cost related transactions */
                       -- ,cscv.cost_book_id
                       -- ,cscv.val_unit_id
                     , ics.val_unit_id
                     , ics.cst_val_unit_code
                       /* uncomment for information purpose */
                       -- , cscv.cost_element_id   /* uncomment when cost requuired at cost element level */
                     , Avg(cscv.unit_cost) unit_cost
                       /* use avg for across subinventories for same item and org */
                     , Avg(cscv.unit_cost_Material) unit_cost_Material
                       /* use avg for across subinventories for same item and org */
                     , Avg(cscv.unit_cost_labor) unit_cost_labor
                       /* use avg for across subinventories for same item and org */
                     , Avg(cscv.unit_cost_Markup) unit_cost_Markup
                       /* use avg for across subinventories for same item and org */
                     , cscv.currency_code
                     , cscv.uom_code
                       -- , cscv.snapshot_date eff_from_date  /* filter for correct date range record, e.g. sysdate for today's cost or transaction date for cost as of transcation date */
                       -- , cscv.eff_to_date   eff_to_date
              from
                       dual
                     , invcstsetup ics
                       -- , cprofiles  cp
                       -- , cst_costed_vu_costs_v cscv
                     , cscv cscv
              where
                       1                     =1
                       and cscv.cost_org_id  = ics.cost_org_id
                       and cscv.cost_book_id = ics.cost_book_id
                       and cscv.val_unit_id  = ics.val_unit_id
                       -- and ics.cost_org_id = cp.cost_org_id
                       -- and ics.cost_book_id = cp.cost_book_id
                       -- and ics.val_structure_id = cp.val_structure_id
                       -- and ics.profile_type = cp.profile_type
                       -- and ics.master_org_id  = cp.inventory_org_id
                       -- and cscv.inventory_item_id = cp.inventory_item_id
                       -- and ics.inventory_org_id = 300000033943010  -- Sample inventory org
                       -- and cscv.inventory_item_id = 100000015307655 -- Sample item
                       --  cscv.cost_org_id  = 300000033956125 -- Sample cost org id for M01
              group by
                       cscv.inventory_item_id
                     , ics.inventory_org_id
                     , ics.subinventory_code
                       /* uncomment when cost required at any non-costing transactions which involves subinventory.  e.g. material txns*/
                     , cscv.cost_org_id
                       -- , cscv.cost_book_id
                     , ics.val_unit_id
                     , ics.cst_val_unit_code
                       /* uncomment for information purpose */
                       -- , cscv.cost_element_id  /* uncomment when cost requuired at cost element level */
                     , cscv.currency_code
                     , cscv.uom_code
                       -- , cscv.snapshot_date
                       -- , cscv.eff_to_date 	
     )
     /*
     -- old
     ,oh_asofdate AS
     (
     SELECT
     v.cost_org_id
     , v.cost_book_id
     , v.val_unit_id
     , v.inventory_item_id
     , inventory_org_id
     , v.subinventory_code subinventory_code
     , v.locator_id
     , SUM(v.quantity)          quantity
     FROM
     --cst_costed_attr_onhand_v v
     cst_B_costed_attr_onhand_v v
     ,cst_cost_org_books    ccob
     WHERE 1=1
     and v.cost_org_id = ccob.cost_org_id
     and v.cost_book_id = ccob.cost_book_id
     and ccob.primary_book_flag = 'Y'
     and sysdate between nvl(ccob.from_date,sysdate) and nvl(ccob.to_date,sysdate)
     -- and trunc(nvl(:p_as_of_date,SYSDATE)) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
     and nvl(:p_as_of_date,SYSDATE) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
     GROUP BY
     v.cost_org_id
     , v.cost_book_id
     , v.val_unit_id
     , v.inventory_item_id
     , v.inventory_org_id
     , v.subinventory_code
     , v.locator_id
     )
     */
     -- the one from Live On Hand Stock
   , oh_asofdate AS
     (
              SELECT
                       v.cost_org_id
                     , v.cost_book_id
                     , v.val_unit_id
                     , v.inventory_item_id
                     , inventory_org_id
                     , v.subinventory_code subinventory_code
                       --, SUM(ioqd.primary_transaction_quantity)          quantity --SR510944 Manish SR537299
                     , sum(v.quantity) quantity --SR656285 Manish Match the CST report
                     , v.LOCATOR_ID            ---Added by pv
              FROM
                       --cst_costed_attr_onhand_v v
                       cst_B_costed_attr_onhand_v v
                       --INV_ONHAND_QUANTITIES_DETAIL ioqd --SR510944 Manish
                     , cst_cost_org_books ccob
              WHERE
                       1                  =1
                       and v.cost_org_id  = ccob.cost_org_id
                       and v.cost_book_id = ccob.cost_book_id
                       --and ioqd.inventory_item_id = v.inventory_item_id
                       --and ioqd.ORGANIZATION_ID = v.inventory_org_id
                       --AND (ioqd.LOCATOR_ID = V.LOCATOR_ID OR COALESCE(ioqd.LOCATOR_ID , V.LOCATOR_ID) IS NULL) --SR510944 Manish
                       --AND v.subinventory_code = ioqd.subinventory_code
                       and ccob.primary_book_flag = 'Y'
                       and sysdate between nvl(ccob.from_date,sysdate) and nvl(ccob.to_date,sysdate)
                       -- and trunc(nvl(:p_as_of_date,SYSDATE)) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
                       and nvl(:p_as_of_date,SYSDATE) BETWEEN v.snapshot_date AND
                       (
                                v.eff_to_date - 1
                       )
              GROUP BY
                       v.cost_org_id
                     , v.cost_book_id
                     , v.val_unit_id
                     , v.inventory_item_id
                     , v.inventory_org_id
                     , v.subinventory_code
                     , v.LOCATOR_ID ---Added by pv
     )
     /* xla mapping set for  costing  -- Cohu specific */
   , invasstexp
     /* determine xla mapping set based certain values like subinventory type and asset or expense subinventory */
     as
     (
            select
                   iop.organization_code
                 , to_char(iop.organization_id) inventory_org_id
                 , isi.secondary_inventory_name subinventory_code
                 , isi.asset_inventory
                   /*  COHU specific cost validation
                   All EXPESNE subinventoires are validated at subinventory level
                   All ASSET subinventoires are validated at inventory org level except 61 series which is at subinventory level
                   */
                 , CASE isi.SUBINVENTORY_TYPE
                          when '2'
                                 then 'MET_RECEIVING_INSPECTION' -- Receiving type
                          when '1'
                                 then -- Storage type
                                 CASE isi.asset_inventory
                                        when 2
                                               then 'COHUEXPSUB'
                                        when 1
                                               then 'MET_INVENTORY_VALUATION'
                                 END
                   END mapping_set_code
            from
                   inv_org_parameters        iop
                 , inv_secondary_inventories isi
            where
                   1                       =1
                   and iop.organization_id = isi.organization_id
     )
   , cstmap
     /* Deterive code combinations defined at each xla mapping rule. Derive correct values for consistency as for each rule input is either ID (cohu custom ) or code (Oracle seeded). */
     as
     (
            select
                   xmsv.mapping_set_id   xmsv_set_id
                 , xmsv.mapping_set_code xmsv_set_code
                 , xmpsv.INPUT_VALUE_CONSTANT1
                 , xmpsv.INPUT_VALUE_CONSTANT2
                 , xmsv.NUM_INPUTS num_inputs
                 , CASE
                          WHEN (
                                        xmsv.mapping_set_code = 'MET_RECEIVING_INSPECTION'
                                 )
                                 OR (
                                        xmsv.mapping_set_code = 'MET_INVENTORY_VALUATION'
                                 )
                                 THEN
                                 (
                                        select
                                               to_char(iop.organization_id)
                                        from
                                               inv_org_parameters iop
                                        where
                                               iop.organization_code = xmpsv.INPUT_VALUE_CONSTANT1
                                 )
                                 ELSE
                                 CASE INPUT_VALUE_CONSTANT1
                                        when null
                                               then null
                                               ELSE INPUT_VALUE_CONSTANT1
                                 END
                   END inventory_org_id
                 , CASE xmsv.mapping_set_code
                          WHEN 'COHUEXPSUB'
                                 THEN
                                 (
                                        select
                                               iop.organization_code
                                        from
                                               inv_org_parameters iop
                                        where
                                               to_char(iop.organization_id) = xmpsv.INPUT_VALUE_CONSTANT1
                                 )
                                 ELSE
                                 CASE INPUT_VALUE_CONSTANT1
                                        when null
                                               then null
                                               ELSE INPUT_VALUE_CONSTANT1
                                 END
                   END                             inventory_org_code
                 , xmpsv.INPUT_VALUE_CONSTANT2     subinventory_code
                 , xmpsv.VALUE_CODE_COMBINATION_ID code_combination_id
            from
                   XLA_MAPPING_SET_VALUES xmpsv
                 , xla_mapping_sets_vl    xmsv
            where
                   1=1
                   and xmsv.mapping_set_code in ('COHUEXPSUB'
                                               ,'MET_INVENTORY_VALUATION'
                                               ,'MET_RECEIVING_INSPECTION')
                   and xmsv.mapping_set_code = xmpsv.mapping_set_code
     )
   , mapper
     /* Derive mapper which can be directly used in main report.
     Mapping rule values may have wild card (*) or specific values or combination of them.  Different logic derived to segregate them
     (1)  Union1 derives all those where specific values are defined
     (2)  Union2 derives all those where  only wild card (*) defined
     (3)  Union3 derives all those where combinaiton of wild card(*) and specific values deifned
     (e.g. for Union3  Out of 9 subinventories, 3 have specific values but remaining 6 have to be derived based on wild card definition
     */
     as
     (
            select
                   invasstexp.inventory_org_id  inventory_org_id
                 , invasstexp.organization_code organization_code
                 , invasstexp.subinventory_code subinventory_code
                 , cstmap.inventory_org_id      m_inventory_org_id
                 , cstmap.inventory_org_code    m_organization_code
                 , cstmap.subinventory_code     m_subinventory_code
                 , invasstexp.mapping_set_code  mapping_set_code
                 , cstmap.INPUT_VALUE_CONSTANT1
                 , cstmap.INPUT_VALUE_CONSTANT2
                 , cstmap.Code_combination_id
            from
                   invasstexp invasstexp
                 , cstmap     cstmap
            where
                   1                                =1
                   and invasstexp.inventory_org_id  = cstmap.inventory_org_id
                   and invasstexp.subinventory_code = cstmap.subinventory_code
                   and invasstexp.mapping_set_code  = cstmap.xmsv_set_code
            UNION
            select
                   invasstexp.inventory_org_id  inventory_org_id
                 , invasstexp.organization_code organization_code
                 , invasstexp.subinventory_code subinventory_code
                 , cstmap.inventory_org_id      m_inventory_org_id
                 , cstmap.inventory_org_code    m_organization_code
                 , cstmap.subinventory_code     m_subinventory_code
                 , invasstexp.mapping_set_code  mapping_set_code
                 , cstmap.INPUT_VALUE_CONSTANT1
                 , cstmap.INPUT_VALUE_CONSTANT2
                 , cstmap.Code_combination_id
            from
                   invasstexp invasstexp
                 , cstmap     cstmap
            where
                   1                                =1
                   and invasstexp.inventory_org_id  = cstmap.inventory_org_id
                   and invasstexp.mapping_set_code  = cstmap.xmsv_set_code
                   and cstmap.INPUT_VALUE_CONSTANT2 = '*'
                   /* include only wild card record and there should not be any other specific values defined for given mapping set code and input value constant1 (inv org)*/
                   and 0 =
                   (
                          select
                                 nvl(count(*),0)
                          from
                                 XLA_MAPPING_SET_VALUES xmsv2
                          where
                                 1                                =1
                                 and xmsv2.mapping_set_code       = invasstexp.mapping_set_code
                                 and xmsv2.INPUT_VALUE_CONSTANT1  = invasstexp.organization_code
                                 and xmsv2.INPUT_VALUE_CONSTANT2 != '*'
                   )
            UNION
            select
                   invasstexp.inventory_org_id  inventory_org_id
                 , invasstexp.organization_code organization_code
                 , invasstexp.subinventory_code subinventory_code
                 , cstmap.inventory_org_id      m_inventory_org_id
                 , cstmap.inventory_org_code    m_organization_code
                 , cstmap.subinventory_code     m_subinventory_code
                 , invasstexp.mapping_set_code  mapping_set_code
                 , cstmap.INPUT_VALUE_CONSTANT1
                 , cstmap.INPUT_VALUE_CONSTANT2
                 , cstmap.Code_combination_id
            from
                   invasstexp invasstexp
                 , cstmap     cstmap
            where
                   1                                   =1
                   and invasstexp.inventory_org_id     = cstmap.inventory_org_id(+)
                   and invasstexp.mapping_set_code     = cstmap.xmsv_set_code(+)
                   and cstmap.INPUT_VALUE_CONSTANT2(+) = '*'
                   /* Consider wild card entry as well as spcific values. Exclude all those which are derived in UNION1 */
                   and 0 !=
                   (
                          select
                                 nvl(count(*),0)
                          from
                                 XLA_MAPPING_SET_VALUES xmsv2
                          where
                                 1                                =1
                                 and xmsv2.mapping_set_code       = invasstexp.mapping_set_code
                                 and xmsv2.INPUT_VALUE_CONSTANT1  = invasstexp.organization_code
                                 and xmsv2.INPUT_VALUE_CONSTANT2 != '*'
                   )
                   and invasstexp.subinventory_code not in
                   (
                          select
                                 INPUT_VALUE_CONSTANT2
                          from
                                 XLA_MAPPING_SET_VALUES xmsv2
                          where
                                 1                                =1
                                 and xmsv2.mapping_set_code       = invasstexp.mapping_set_code
                                 and xmsv2.INPUT_VALUE_CONSTANT1  = invasstexp.organization_code
                                 and xmsv2.INPUT_VALUE_CONSTANT2 != '*'
                   )
     )
   , eowner as
     (
            select
                   eieb.inventory_item_id
                 , eieb.organization_id
                 , eieb.attribute_char2 eowner
                 , eieb.category_code
            from
                   ego_item_eff_b     eieb
                 , inv_org_parameters iop
            where
                   upper(eieb.context_code) in('COHU_DOC_DETAILS'
                                             ,'COHU_COMPONENT_COMMON'
                                             ,'COHU_PRODUCT_COMMON'
                                             ,'COHU_CPCOMMON')
                   and eieb.implementation_date is not null
                   and eieb.acd_type                      = 'PROD'
                   and sysdate between eieb.version_start_date and nvl(eieb.version_end_date, sysdate + 1)
                   and eieb.organization_id = iop.organization_id
                   and iop.organization_id  = iop.master_organization_id
     )
   , pline as
     (
            select
                   eieb.inventory_item_id
                 , eieb.organization_id
                 , decode(eieb.context_code
                               ,'Cohu_CPCommon', eieb.attribute_char5
                               , eieb.attribute_char3) pl
                 , eieb.category_code
            from
                   ego_item_eff_b     eieb
                 , inv_org_parameters iop
            where
                   1=1
                   AND eieb.context_code in ('Cohu_Component_Common'
                                           ,'Cohu_Doc_Details'
                                           ,'Cohu_ConcDetails'
                                           ,'Cohu_Product_Common'
                                           ,'Cohu_CPCommon')
                   and eieb.implementation_date is not null
                   and eieb.acd_type                      = 'PROD'
                   and sysdate between eieb.version_start_date and nvl(eieb.version_end_date, sysdate + 1)
                   and eieb.organization_id = iop.organization_id
                   and iop.organization_id  = iop.master_organization_id
     )
--
-- Main Query starts MQ
--
select
         iop.organization_code org_code
       , i.item_number
         --  , i.description item_desc
       , REPLACE(REPLACE(i.description, CHR(13), ' '), CHR(10), ' ') AS item_desc
       , oh.quantity                                                    onhand_qty
       , oh.subinventory_code
       , oh.locator_id
       , (
                select
                       nvl(iil.segment1, iil.description)
                FROM
                       inv_item_locations iil
                WHERE
                       iil.inventory_location_id (+) = oh.locator_id
                       AND iil.organization_id (+)   = oh.inventory_org_id
         )
                                             AS "BIN"
       , round(oh.quantity * gc.unit_cost,5) onhand_value
       , gc.unit_cost                        uc
       , gc.unit_cost_Labor                  ucl
       , gc.unit_cost_Material               ucm
       , gc.unit_cost_Markup                 uck
       , gc.currency_code                    cur
       , gc.uom_code
       , mp.code_combination_id
       , ccov.cost_org_name  corg
       , ccbv.cost_book_code cbook
       , cvuv.val_unit_code  valunit
       , i.attribute1        revcogs
       , i.GLOBAL_ATTRIBUTE1 imodel
       , gcc.SEGMENT1        ENTITY
       , gcc.SEGMENT2        ACCOUNT
       , gcc.SEGMENT3        COST_CENTER
       , gcc.SEGMENT4        PRODUCT_LINE
       , gcc.SEGMENT5        INTERCOMPANY
       , gcc.SEGMENT6        TAX
       , gcc.SEGMENT7        FUTURE1
       , gcc.SEGMENT1          ||
         '.'                   ||
                  gcc.SEGMENT2 ||
         '.'                   ||
                  gcc.SEGMENT3 ||
         '.'                   ||
                  gcc.SEGMENT4 ||
         '.'                   ||
                  gcc.SEGMENT5 ||
         '.'                   ||
                  gcc.SEGMENT6 ||
         '.'                   ||
                  gcc.SEGMENT7 gl_account
       , eo.eowner
       , istat.INVENTORY_ITEM_STATUS_NAME istatus
       , iphase.Phase_name                iphase
       , iclass.item_class_name
       , to_char(nvl(:p_as_of_date,sysdate),'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN') asofdate
       , bu.bu_name
       , DECODE(nvl(i.planning_make_buy_code, 0)
                       , 0, 'NA'
                       , 1, 'Make'
                       , 2, 'Buy') AS make_buy
         -- ,uom.description uom
       , cvsb.VAL_STRUCTURE_TYPE_CODE Val_str_type
       , pline.pl
       , mp.inventory_org_id mp_inventory_org_id
         /* product line */
from
         inv_org_parameters  iop
       , egp_system_items_vl i
       , oh_asofdate         oh
         -- , getunitcost gc
       , cscv            gc
       , mapper          mp
       , cst_cost_orgs_v ccov
         --, cst_b_cost_orgs_v ccov
       , cst_cost_books_vl        ccbv
       , cst_val_units_vl         cvuv
       , gl_code_combinations     gcc
       , eowner                   eo
       , EGP_ITEM_STATUS_VL       istat
       , egp_phases_vl            iphase
       , EGP_ITEM_CLASSES_vl      iclass
       , FUN_ALL_BUSINESS_UNITS_V bu
         -- ,inv_units_of_measure_vl uom
       , cst_val_structures_b cvsb
       , pline
where
         1                 =1
         and i.item_number = nvl(:p_item,i.item_number)
         and
         (
                  bu.bu_id in (:p_bu)
                  or coalesce(:p_bu,NULL) is NULL
         )
         and
         (
                  iop.organization_id in (:p_inv_org_id)
                  or coalesce(:p_inv_org_id,NULL) is NULL
         )
         and
         (
                  cvuv.val_unit_id in (:p_val_unit)
                  or coalesce (:p_val_unit, NULL) is NULL
         )
         and iop.business_unit_id = bu.bu_id
         and bu.status            = 'A'
         and oh.inventory_org_id  = iop.organization_id
         and oh.inventory_org_id  = i.organization_id
         and oh.inventory_item_id = i.inventory_item_id
         and oh.cost_org_id       = gc.cost_org_id
         -- and oh.inventory_org_id = gc.inventory_org_id
         and oh.inventory_item_id = gc.inventory_item_id
         and oh.val_unit_id       = gc.val_unit_id
         -- and oh.subinventory_code = gc.subinventory_code
         and oh.inventory_org_id          = mp.inventory_org_id(+)
         and oh.subinventory_code         = mp.subinventory_code(+)
         and oh.cost_org_id               = ccov.cost_org_id
         and oh.cost_book_id              = ccbv.cost_book_id
         and oh.val_unit_id               = cvuv.val_unit_id
         and mp.code_combination_id       = gcc.code_combination_id(+)
         and oh.inventory_item_id         = eo.inventory_item_id(+)
         and iclass.item_class_code       = eo.category_code(+)
         and oh.inventory_item_id         = pline.inventory_item_id(+)
         and iclass.item_class_code       = pline.category_code(+)
         and i.inventory_item_status_code = istat.inventory_item_status_code(+)
         and i.current_phase_code         = iphase.phase_code(+)
         and i.item_catalog_group_id      = iclass.item_class_id
         and cvuv.val_structure_id        = cvsb.val_structure_id
         -- and i.primary_uom_code  = uom.UNIT_OF_MEASURE (+)
order by
         i.item_number
       , iop.organization_code
       , oh.subinventory_code