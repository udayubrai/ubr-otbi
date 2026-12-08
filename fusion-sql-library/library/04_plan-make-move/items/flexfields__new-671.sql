-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_DF_CONTEXTS_B, FND_DF_SEGMENTS_VL, FND_EF_CATEGORY_CONTEXTS, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 671.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with attr_mapping as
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
      AND fds.name IN ('Spare Part')
      and EFCC.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and FDCB.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and FDS.ENABLED_FLAG                ='Y'
      and fdcb.enabled_flag               = 'Y'
      and fds.context_code                = FDCB.context_code
      and FDS.CONTEXT_CODE(+)             = EFCC.CONTEXT_CODE
  )
select  distinct
  items.INVENTORY_ITEM_ID
, items.Item_number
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
                    AND items.inventory_item_id = EIE.INVENTORY_ITEM_ID
                    and EIE.organization_id IN
                    (
                      SELECT
                        organization_id
                      FROM
                        inv_org_parameters
                      WHERE
                        organization_code = 'GIM'
                    )
                    and eie.acd_type                      = 'PROD'
                    and Upper(trim(atm.ATTRIBUTE_NAME))   = 'SPARE PART'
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
               Upper(trim(ATTRIBUTE_NAME)) = 'SPARE PART'
             fetch first 1 rows only
           )
           , ' ' ) Spare_Part
from
  EGP_SYSTEM_ITEMS_VL items
  
where
  1=1
  and items.organization_id IN
                    (
                      SELECT
                        organization_id
                      FROM
                        inv_org_parameters
                      WHERE
                        organization_code = 'GIM'
                    )
					and ROWNUM=1