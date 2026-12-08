-- ============================================================
-- REPORT  : Revenue Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_REVISIONS_B, EGP_ITEM_STATUS_TL, EGP_SYSTEM_ITEMS_VL, FND_DF_CONTEXTS_B, FND_DF_SEGMENTS_VL, FND_EF_CATEGORY_CONTEXTS, FND_LOOKUP_VALUES, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 672.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with items as
  (
    select
      /*+ MATERIALIZE */
      /*+ PARALLEL(8) */
      INVENTORY_ITEM_ID
    from
      (
        select
          eib.INVENTORY_ITEM_ID
        from
          EGP_SYSTEM_ITEMS_B eib
        where
          1=1
          AND
          (
            eib.last_update_date >= (sysdate - 2 / 24)
            --eib.last_update_date >= (sysdate - 1)
            --SR516148 removed creation_date check by Manish
          )
        --AND ((eib.last_update_date >= (sysdate - 30)) OR (eib.CREATION_DATE >= (sysdate - 30)))
        /*AND eib.organization_id IN (SELECT organization_id
        FROM   inv_org_parameters
        WHERE  organization_code = :P_ORG_CODE)*/
        union
        select
          eieb.inventory_item_id
        from
          ego_item_eff_b eieb
        where
          1=1
          AND
          (
            eieb.last_update_date >= (sysdate - 2 / 24)
            --SR516148 removed creation_date check by Manish
          )
      )
  )
, attr_mapping as
  (
    SELECT
      /*+ MATERIALIZE */
      /*+ PARALLEL */
      EFCC.CATEGORY_CODE Item_Class_Code
    , EFCC.CONTEXT_CODE  Attribute_Group_Internal_Name
    , FDS.NAME           Attribute_Name
    , FDS.COLUMN_NAME    Attribute_Database_Column
    , FDS.ENABLED_FLAG "Attribute Enabled Flag"
    ,
      (
        case
          when FDS.DEFAULT_VALUE is not null
            then fds.default_value
          when fds.DEFAULT_VALUE_NUMBER is not null
            then cast(fds.DEFAULT_VALUE_NUMBER as varchar(150))
          when fds.DEFAULT_VALUE_DATE is not null
            then cast(fds.DEFAULT_VALUE_DATE as varchar(150))
          when fds.DEFAULT_VALUE_TIMESTAMP is not null
            then cast(fds.DEFAULT_VALUE_TIMESTAMP as varchar(150))
            else null
        end
      )
      "Default Value"
    , FDS.Value_Set_ID "Value Set ID"
    , FDCB.MULTIROW_FLAG "Multi Row Flag"
    FROM
      FND_EF_CATEGORY_CONTEXTS EFCC
    , FND_DF_SEGMENTS_VL       FDS
    , FND_DF_CONTEXTS_B        FDCB
    where
      1=1
      AND fds.name IN ( 'Engineering Owner'
                     ,'Engineer Owner'
                     ,'Revenue Type'
                     ,'Replacement Part'
                     ,'Replacement Part Compatibility'
                     ,'Cohu Product Line'
                     ,'Kit Type'
                     , 'Contact Type')
      and EFCC.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and FDCB.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and FDS.ENABLED_FLAG                ='Y'
      and fdcb.enabled_flag               = 'Y'
      and fds.context_code                = FDCB.context_code
      and FDS.CONTEXT_CODE(+)             = EFCC.CONTEXT_CODE
  )
SELECT
  /*+ PARALLEL */
  esi.inventory_item_id
, esi.organization_id
, esi.organization_code
, esi.last_update_date
, esi.item_number
, (
    select
      INVENTORY_ITEM_STATUS_NAME
    from
      EGP_ITEM_STATUS_TL
    where
      INVENTORY_ITEM_STATUS_CODE=esi.inventory_item_status_code
      and language              ='US'
  )
  inventory_item_status
, REPLACE(esi.description,chr(10),' ') "description"
, esi.current_phase_code
, esi.item_catalog_group_id
, esi.trade_item_descriptor
, esi.approval_status
, esi.completeness_score
, esi.primary_uom_code
, esi.secondary_uom_code
, esi.dual_uom_deviation_high
, esi.dual_uom_deviation_low
, esi.long_description
, esi.purchasing_enabled_flag
, esi.list_price_per_unit
, esi.minimum_order_quantity
, esi.maximum_order_quantity
, esi.order_cost
, esi.carrying_cost
, esi.ATTRIBUTE1                                       Rev_Cogs_Category
, substr(esi.ATTRIBUTE1,0,instr(esi.ATTRIBUTE1,'.')-1) product_class
, esi.COSTING_ENABLED_FLAG
, esi.CYCLE_COUNT_ENABLED_FLAG
,
  -- Get concatenated Organization for items
  (
    SELECT
      Listagg(organization_code, '~') within GROUP (ORDER BY organization_code)
    FROM
      egp_system_items_vl
    WHERE
      item_number            = esi.item_number
      and organization_code <> 'GIM'
    GROUP BY
      item_number
  )
       AS ORGANIZATION_CODE_CO
, null    CATEGORY_CO
, (
    SELECT
      item_class_code
    FROM
      egp_item_classes_b
    WHERE
      item_class_id = esi.item_catalog_group_id
      and rownum    =1
  )
                 AS ITEM_CLASS
, eirbc.revision    ITEM_REVISION
, null              COST_ENABLE_FLAG
, null              Cycle_Count_Enable_Flag
, null           AS Product_Type
, null              trade_partner_item
, (
    select
      MEANING
    from
      FND_LOOKUP_VALUES flv
    where
      flv.lookup_type  ='EGP_ITEM_TYPE'
      and flv.LANGUAGE ='US'
      and esi.item_type= flv.LOOKUP_CODE
  )
  AS item_type
  -- ,substr(esi.GLOBAL_ATTRIBUTE1,0,instr(esi.GLOBAL_ATTRIBUTE1,'.')-1) cohu_product_line
  -- ,substr(esi.GLOBAL_ATTRIBUTE1,instr(esi.GLOBAL_ATTRIBUTE1,'.')+1,length(esi.GLOBAL_ATTRIBUTE1)-1) revenue_type	
  /*  ,(SELECT E.ATTRIBUTE_CHAR2
  FROM EGO_ITEM_EFF_B E
  WHERE E.CONTEXT_CODE in ('Cohu_Doc_Details','Cohu_Component_Common','Cohu_Product_Common')
  AND E.INVENTORY_ITEM_ID = esi.INVENTORY_ITEM_ID
  AND E.ORGANIZATION_ID = esi.ORGANIZATION_ID
  AND ROWNUM = 1
  ) AS Engineering_Owner
  */
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id           = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'COHU PRODUCT LINE'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'COHU PRODUCT LINE'
             fetch first 1 rows only
           )
           , ' ' ) AS cohu_product_line
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id           = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'REVENUE TYPE'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'REVENUE TYPE'
             fetch first 1 rows only
           )
           , ' ' ) AS revenue_type
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type            = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME)) in ('ENGINEERING OWNER'
                                                          , 'ENGINEER OWNER')
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) in ('ENGINEERING OWNER'
                                             , 'ENGINEER OWNER')
             fetch first 1 rows only
           )
           , ' ' ) AS Engineering_Owner
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id           = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'KIT TYPE'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'KIT TYPE'
             fetch first 1 rows only
           )
           , ' ' ) As Kit_Type
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id           = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'REPLACEMENT PART'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'REPLACEMENT PART'
             fetch first 1 rows only
           )
           , ' ' ) Replacement_Part
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND uitem.inventory_item_id           = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'REPLACEMENT PART COMPATIBILITY'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'REPLACEMENT PART COMPATIBILITY'
             fetch first 1 rows only
           )
           , ' ' ) Replacement_Part_Compatibility
, coalesce(
            (
              select
                value
              from
                (
                  select distinct
                    Row_number() over (partition by eie.inventory_item_id, eie.organization_id, atm.Attribute_Name, eie.acd_type order by
                                       eie.eff_line_id desc) therownumber
                  ,
                    (
                      case atm.Attribute_database_column
                        when 'ATTRIBUTE_CHAR1'
                          then EIE.ATTRIBUTE_CHAR1
                        when 'ATTRIBUTE_CHAR2'
                          then EIE.ATTRIBUTE_CHAR2
                        when 'ATTRIBUTE_CHAR3'
                          then EIE.ATTRIBUTE_CHAR3
                        when 'ATTRIBUTE_CHAR4'
                          then EIE.ATTRIBUTE_CHAR4
                        when 'ATTRIBUTE_CHAR5'
                          then EIE.ATTRIBUTE_CHAR5
                        when 'ATTRIBUTE_CHAR6'
                          then EIE.ATTRIBUTE_CHAR6
                        when 'ATTRIBUTE_CHAR7'
                          then EIE.ATTRIBUTE_CHAR7
                        when 'ATTRIBUTE_CHAR8'
                          then EIE.ATTRIBUTE_CHAR8
                        when 'ATTRIBUTE_CHAR9'
                          then EIE.ATTRIBUTE_CHAR9
                        when 'ATTRIBUTE_CHAR10'
                          then EIE.ATTRIBUTE_CHAR10
                        when 'ATTRIBUTE_CHAR11'
                          then EIE.ATTRIBUTE_CHAR11
                        when 'ATTRIBUTE_CHAR12'
                          then EIE.ATTRIBUTE_CHAR12
                        when 'ATTRIBUTE_CHAR13'
                          then EIE.ATTRIBUTE_CHAR13
                        when 'ATTRIBUTE_CHAR14'
                          then EIE.ATTRIBUTE_CHAR14
                        when 'ATTRIBUTE_CHAR15'
                          then EIE.ATTRIBUTE_CHAR15
                        when 'ATTRIBUTE_CHAR16'
                          then EIE.ATTRIBUTE_CHAR16
                        when 'ATTRIBUTE_CHAR17'
                          then EIE.ATTRIBUTE_CHAR17
                        when 'ATTRIBUTE_CHAR18'
                          then EIE.ATTRIBUTE_CHAR18
                        when 'ATTRIBUTE_CHAR19'
                          then EIE.ATTRIBUTE_CHAR19
                        when 'ATTRIBUTE_NUMBER1'
                          then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
                        when 'ATTRIBUTE_NUMBER2'
                          then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
                        when 'ATTRIBUTE_NUMBER3'
                          then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
                        when 'ATTRIBUTE_NUMBER4'
                          then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
                        when 'ATTRIBUTE_NUMBER5'
                          then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
                        when 'ATTRIBUTE_NUMBER6'
                          then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
                        when 'ATTRIBUTE_NUMBER7'
                          then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
                        when 'ATTRIBUTE_NUMBER8'
                          then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
                        when 'ATTRIBUTE_NUMBER9'
                          then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
                        when 'ATTRIBUTE_DATE1'
                          then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE2'
                          then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE3'
                          then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
                        when 'ATTRIBUTE_DATE4'
                          then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
                          else null
                      end
                    )
                    Value
                  from
                    EGO_ITEM_EFF_B EIE
                  , ATTR_MAPPING   ATM
                  where
                    EIE.ORGANIZATION_ID =
                    (
                      select
                        master_organization_id
                      from
                        inv_org_parameters
                      fetch first 1 rows only
                    )
                    AND esi.inventory_item_id             = EIE.INVENTORY_ITEM_ID
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'CONTACT TYPE'
                    AND EIE.CONTEXT_CODE                  = atm.Attribute_Group_Internal_Name(+)
                    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
                )
              where
                therownumber = 1
              fetch first 1 rows only
           )
           , (
             select
               "Default Value"
             from
               attr_mapping
             where
               Upper(trim(ATTRIBUTE_NAME)) = 'CONTACT TYPE'
             fetch first 1 rows only
           )
           , ' ' ) AS "Contact Type"
FROM
  egp_system_items_vl  esi
, egp_item_classes_vl  icv
, items                uitem
, EGP_ITEM_REVISIONS_B eirbc
WHERE
  1                             = 1
  and esi.item_catalog_group_id = icv.item_class_id(+)
  AND esi.organization_id IN
  (
    SELECT
      organization_id
    FROM
      inv_org_parameters
    WHERE
      organization_code = :P_ORG_CODE
  )
  AND esi.INVENTORY_ITEM_ID = uitem.INVENTORY_ITEM_ID
  and esi.inventory_item_id = eirbc.inventory_item_id
  and esi.organization_id   = eirbc.organization_id
  AND SYSDATE BETWEEN eirbc.effectivity_Date AND NVL (eirbc.end_effectivity_Date, SYSDATE + 1)
  and eirbc.implementation_date is not null