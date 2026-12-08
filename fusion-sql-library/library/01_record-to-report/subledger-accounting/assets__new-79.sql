-- ============================================================
-- REPORT  : Assets (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 79.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
  With  invasstexp
        as
     (
            select
                   iop.organization_code
                 , to_char(iop.organization_id) inventory_org_id
                 , isi.secondary_inventory_name subinventory_code
                 , isi.asset_inventory
                  
                 -- , CASE isi.SUBINVENTORY_TYPE
                          -- when '2'
                                 -- then 'CST_RECEIVING_INSPECTION' -- Receiving type
                          -- when '1'
                                 -- then -- Storage type
                                 -- 'CST_INVENTORY_VALUATION'
                                 -- END
                   -- END 
				  , DECODE (isi.SUBINVENTORY_TYPE,'2','MET_RECEIVING_INSPECTION','1', 'MET_INVENTORY_VALUATION')   mapping_set_code
            from
                   inv_org_parameters        iop
                 , inv_secondary_inventories isi
            where
                   1                       =1
                   and iop.organization_id = isi.organization_id
     )
	 -- select * from cstmap
   , cstmap
     as
     (
            select distinct 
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
                 ,
                                 (
                                        select
                                               iop.organization_code
                                        from
                                               inv_org_parameters iop
                                        where
                                               to_char(iop.organization_id) = xmpsv.INPUT_VALUE_CONSTANT1
                                 )
                                          inventory_org_code
                 , xmpsv.INPUT_VALUE_CONSTANT2     subinventory_code
                 , xmpsv.VALUE_CODE_COMBINATION_ID code_combination_id
            from
                   XLA_MAPPING_SET_VALUES xmpsv
                 , xla_mapping_sets_vl    xmsv
            where
                   1=1
                   -- and xmsv.mapping_set_code IN  ('MET_RECEIVING_INSPECTION')
                   and xmsv.mapping_set_code in ('MET_INVENTORY_VALUATION'
                                               ,'MET_RECEIVING_INSPECTION')
                   and xmsv.mapping_set_code = xmpsv.mapping_set_code
     )  
	  -- select * from cstmap
  , mapper as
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
                 -- and invasstexp.subinventory_code = cstmap.subinventory_code
                 and invasstexp.mapping_set_code  = cstmap.xmsv_set_code
				 )
				 select * from mapper