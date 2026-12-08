-- ============================================================
-- REPORT  : Revenue Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGO_MANUFACTURER_EFF_B, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_ITEM_REVISIONS_B, EGP_ITEM_STATUS_TL, EGP_PHASES_VL, EGP_REFERENCE_DESIGNATORS, EGP_STRUCTURES_B, EGP_SUBSTITUTE_COMPONENTS, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_DF_SEGMENTS_VL, FND_EF_CATEGORY_CONTEXTS, HZ_PARTIES
-- PARAMS  : :P_ITEM1, :P_LEVEL, :P_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 287@2025-01-30_231853 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--************************
-- Prepared for Combe as part of Global Design.  Logic developed by Inspirage, LLC., part of Accenture
-- Copyright Accenture.  Do not transfer.
-- BOM with EFF Attributes and Quantities DM
--  Data Set Name: BOMExtendedQuantites
-- 2024-04-19: v1.0 SG - Initial Code for Combe Global Design
-- 2024-07-18: v1.1 SG - SQL updated with new names for Legacy Item Number and QC Category Code.
-- 2024-07-19: v1.2 SG - Add attributes for BOM and Parent Item.
-- 2024-10-02: v1.3 SG - Add Org Assignments Column for each Item
-- 2024-10-14: v1.4 SG - Add Common Structures, add Packaging String
-- 2024-10-16: v1.5 SG - Add Substitute Items
-- 2025-01-27: v1.6 SG - Change AML Preferred Status to just MPN Status
-- Input Parameters: Org Code :P_ORG;  ITEM_NUMBER :P_ITEM1;  Max BOM Level :P_LEVEL
--************************
with const
  (
    maxLevel) as
  (
    select
      15 as maxLevel
    from
      dual)
  , LCP_MAP as
  (
    SELECT
      PHASES.PHASE_NAME as LifeCycle
      , PHASES.PHASE_CODE
    FROM
      EGP_PHASES_VL PHASES )
  , SUBST_ITEMS AS
  (
    SELECT
      SUBS.COMPONENT_SEQUENCE_ID
      ,SUB_ITM.ITEM_Number SUB_ITEM
    FROM
      EGP_SUBSTITUTE_COMPONENTS SUBS
    JOIN
      EGP_SYSTEM_ITEMS_VL SUB_ITM
    ON
      1                              =1
    AND SUBS.SUBSTITUTE_COMPONENT_ID = SUB_ITM.INVENTORY_ITEM_ID
    AND SUB_ITM.ACD_TYPE             = 'PROD'
    AND SUB_ITM.ORGANIZATION_CODE    = 'COMBE'
    WHERE
      1=1 )
  , const2 AS
  (
    SELECT
      'https://' || EXTERNAL_VIRTUAL_HOST INSTANCE_URL
    FROM
      FUSION.ASK_DEPLOYED_DOMAINS
    WHERE
      DEPLOYED_DOMAIN_NAME='FADomain')
  , BOMStructure
  (
    PARENT_ITEM
    , BLevel
    , CHILD_ITEM
    , COMPINVID
    , COMPORGID
    , LC
    , Status
    , CHILD_DESC
    , ParentFullSequence
    , FullSequence
    , ComponentParentSequence
    , IC
    , PARENT_IC
    ,
    --CLCO,
    CHILD_QUANTITY
    , ChildSequence
    , SortSequence
    , UnitOfMeasure
    , SEQUENCE_NUM
    , RefDes
    , BOMID
    , SUPPLY_TYPE
    , PARENT_ITEM_ID
    , YIELD
    , SUBST_ITEM_LIST ) as
  (
    SELECT
      '' PARENT_ITEM
      , 1 BLevel
      , ESI2.ITEM_Number CHILD_ITEM
      , esi2.inventory_item_id COMPINVID
      , ESI2.ORGANIZATION_ID COMPORGID
      , ESI2.CURRENT_PHASE_CODE LC
      , (
        select
          stattl.INVENTORY_ITEM_STATUS_NAME
        from
          EGP_ITEM_STATUS_TL stattl
        where
          ESI2.INVENTORY_ITEM_STATUS_CODE=stattl.INVENTORY_ITEM_STATUS_CODE
        and stattl.LANGUAGE              ='US' ) Status
      , ESI2.DESCRIPTION CHILD_DESC
      , '' ParentFullSequence
      , '' FullSequence
      , 0 ComponentParentSequence
      , ESI2.item_catalog_group_id IC
      , null PARENT_IC
      ,
      -- EIC1.ITEM_CLASS_CODE CLCO,
      1 CHILD_QUANTITY
      , 0 ChildSequence
      , to_char(1, '0009') SortSequence
      , ESI2.PRIMARY_UOM_CODE UnitOfMeasure
      , 0 SEQUENCE_NUM
      , '' RefDes
      , null BOMID
      , null SUPPLY_TYPE
      , null PARENT_ITEM_ID
      , null YIELD
      , null SUBST_ITEM_LIST
    FROM
      EGP_SYSTEM_ITEMS_VL ESI2
    WHERE
      ESI2.ORGANIZATION_CODE = :P_ORG
    and ESI2.ITEM_NUMBER     = :P_ITEM1
    
    Union All
    
    SELECT
      /*+ PARALLEL(32) */
      BOMs.CHILD_ITEM PARENT_ITEM
      , BOMs.BLevel + 1 BLevel
      , esi2.ITEM_Number CHILD_ITEM
      , esi2.inventory_item_id COMPINVID
      , ESI2.ORGANIZATION_ID COMPORGID
      , ESI2.CURRENT_PHASE_CODE LC
      , (
        select
          stattl.INVENTORY_ITEM_STATUS_NAME
        from
          EGP_ITEM_STATUS_TL stattl
        where
          ESI2.INVENTORY_ITEM_STATUS_CODE=stattl.INVENTORY_ITEM_STATUS_CODE
        and stattl.LANGUAGE              ='US' ) Status
      , ESI2.DESCRIPTION CHILD_DESC
      , BOMs.FullSequence ParentFullSequence
      , BOMs.FullSequence || ECB.COMPONENT_SEQUENCE_ID || '/' FullSequence
      , BOMs.ChildSequence ComponentParentSequence
      , ESI2.item_catalog_group_id IC
      , BOMs.IC PARENT_IC
      ,
      -- EIC2.ITEM_CLASS_CODE CLCO,
      ECB.COMPONENT_QUANTITY CHILD_QUANTITY
      , ECB.COMPONENT_SEQUENCE_ID ChildSequence
      , BOMs.SortSequence || to_char(ECB.ITEM_NUM, '0009') SortSequence
      , ECB.PRIMARY_UOM_CODE UnitOfMeasure
      , ECB.ITEM_NUM SEQUENCE_NUM
      , (
        select
          ERD.COMPONENT_REFERENCE_DESIGNATOR
        from
          EGP_REFERENCE_DESIGNATORS ERD
        where
          ECB.COMPONENT_SEQUENCE_ID = ERD.REF_DESIG_SEQUENCE_ID ) RefDes
      , ECB.BILL_SEQUENCE_ID BOMID
      , ECB.WIP_SUPPLY_TYPE SUPPLY_TYPE
      , BOMs.COMPINVID PARENT_ITEM_ID
      , ECB.COMPONENT_YIELD_FACTOR YIELD
      , (
        select
          Listagg(SUBST_ITEMS.SUB_ITEM, ', ') within group (ORDER BY SUBST_ITEMS.SUB_ITEM) "ItemList"
        from
          SUBST_ITEMS SUBST_ITEMS
        where
          SUBST_ITEMS.COMPONENT_SEQUENCE_ID = ECB.COMPONENT_SEQUENCE_ID ) SUBST_ITEM_LIST
    FROM
      BOMStructure BOMs
      , EGP_STRUCTURES_B ESB
      , EGP_COMPONENTS_B ECB
      , EGP_SYSTEM_ITEMS_VL ESI2--,
      -- EGP_ITEM_CLASSES_B EIC2
    WHERE
      BOMs.COMPINVID                 = ESB.PK1_Value
    and BOMS.COMPORGID               = ESB.PK2_Value
    AND ESB.ALTERNATE_BOM_DESIGNATOR ='Primary'
    and ECB.BILL_SEQUENCE_ID         = ESB.SOURCE_BILL_SEQUENCE_ID
    and ECB.IMPLEMENTATION_DATE IS NOT NULL
    AND to_timestamp(ECB.effectivity_date)    <= sysdate
    AND trunc(nvl(ECB.DISABLE_DATE, sysdate)) >= trunc(sysdate)
      -- and (ecb.change_id is null or ecb.change_id = -1) --commented 23Mar22
      --AND NVL(ECB.disable_date,to_timestamp(sysdate)+1) > sysdate
    AND ECB.PK1_VALUE = ESI2.INVENTORY_ITEM_ID
    AND ECB.PK2_VALUE = ESI2.ORGANIZATION_ID
    -- and EIC2.ITEM_CLASS_ID = ESI2.item_catalog_group_id
  )
  , BOMList as
  (
    select
      /*+ MATERIALIZE */
      /*+ PARALLEL(16) */
      rownum BOMLine
      , BOMLevel
      , Class
      , ClassCode
      , Item
      , "Item Description"
      , ParentFullSequence
      , FullSequence
      , ComponentParentSequence
      , ComponentSequence
      , "Life Cycle"
      , Sequence
      , Quantity
      , UOM
      , ReferenceDesignator
      , COMPONENT_ORG_ID
      , COMPONENT_INVENTORY_ID
      , "Item Status"
      , ParentBOM
      , SUPPLY_TYPE
      , PARENT_CLASS
      , PARENT_ITEM_ID
      , YIELD
      , SUBST_ITEM_LIST
    from
      (
        SELECT
          /*+ PARALLEL(16) */
          BOMStr.BLevel BOMLevel
          , BOMStr.IC Class
          , EICB.ITEM_CLASS_CODE ClassCode
          , BOMStr.CHILD_ITEM Item
          , BOMStr.CHILD_DESC "Item Description"
          , BOMStr.ParentFullSequence ParentFullSequence
          , BOMStr.FullSequence FullSequence
          , BOMStr.ComponentParentSequence ComponentParentSequence
          , BOMStr.ChildSequence ComponentSequence
          , BOMStr.LC "Life Cycle"
          , BOMStr.SEQUENCE_NUM Sequence
          , BOMStr.CHILD_QUANTITY Quantity
          , BOMStr.UnitOfMeasure UOM
          , BOMStr.RefDes ReferenceDesignator
          , BOMStr.COMPORGID COMPONENT_ORG_ID
          , BOMStr.COMPINVID COMPONENT_INVENTORY_ID
          , BOMStr.Status "Item Status"
          , BOMStr.BOMID ParentBOM
          , BOMStr.SortSequence
          , BOMStr.SUPPLY_TYPE SUPPLY_TYPE
          , PARENT_CLASS.ITEM_CLASS_NAME PARENT_CLASS
          , BOMStr.PARENT_ITEM_ID
          , BOMStr.YIELD
          , BOMStr.SUBST_ITEM_LIST
        FROM
          BOMStructure BOMStr
          , EGP_ITEM_CLASSES_B EICB
          , EGP_ITEM_CLASSES_VL PARENT_CLASS
        where
          BOMStr.IC          = EICB.ITEM_CLASS_ID
        AND BOMStr.PARENT_IC = PARENT_CLASS.ITEM_CLASS_ID(+)
        order by
          BOMStr.SortSequence ))
  , attr_mapping as
  (
    SELECT
      /*+ MATERIALIZE */
      /*+ PARALLEL(16) */
      EFCC.CATEGORY_CODE Item_Class_Code
      , (
        SELECT
          ITEM_CLASS_CODE
        FROM
          EGP_ITEM_CLASSES_B
        where
          ITEM_CLASS_ID= EIC.PARENT_ITEM_CLASS_ID ) "Parent Item Class Code"
      , EIC.ENABLED_FLAG "Item Class Enabled"
      , EFCC.CONTEXT_CODE Attribute_Group_Internal_Name
      , FDS.NAME Attribute_Name
      , FDS.COLUMN_NAME Attribute_Database_Column
      , FDS.ENABLED_FLAG "Attribute Enabled Flag"
      , FDS.DEFAULT_VALUE "Default Value"
      , FDS.Value_Set_ID "Value Set ID"
    FROM
      FND_EF_CATEGORY_CONTEXTS EFCC
      , FND_DF_SEGMENTS_VL FDS
      , EGP_ITEM_CLASSES_B EIC
    where
      1=1
      -- Tailor this list to the wanted EFF Names
    and fds.name in ( 'Brand'
                    ,'Sub Brand'
                    ,'Product Code'
                    ,'Legacy Item Number'
                    ,'Case Quantity'
                    ,'UPC/EAN (Each)'
                    ,'GTIN (Case)'
                    ,'QC Category Code'
                    ,'Hazardous'
                    -- NEW v1.2
                    ,'Innerpack Bundle'
                    ,'Innerpack Retail Unit?'
                    ,'Bundle Type'
                    ,'Supercedes'
                    ,'Superceded By' )
    and EFCC.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
    and FDS.CONTEXT_CODE(+)             = EFCC.CONTEXT_CODE
    and EFCC.CATEGORY_CODE              = EIC.ITEM_CLASS_CODE )
  , BOM_Attributes as
  (
    select distinct
      /*+ MATERIALIZE */
      /*+ PARALLEL(16) */
      BOML1.COMPONENT_ORG_ID BOMATORGID
      , BOML1.COMPONENT_INVENTORY_ID BOMATINVITEMID
      , ATM.ATTRIBUTE_NAME BOMATATTR
      , ATM.ATTRIBUTE_GROUP_INTERNAL_NAME
      , (
        case
          atm.Attribute_database_column
        when
          'ATTRIBUTE_CHAR1'
        then
          EIE.ATTRIBUTE_CHAR1
        when
          'ATTRIBUTE_CHAR2'
        then
          EIE.ATTRIBUTE_CHAR2
        when
          'ATTRIBUTE_CHAR3'
        then
          EIE.ATTRIBUTE_CHAR3
        when
          'ATTRIBUTE_CHAR4'
        then
          EIE.ATTRIBUTE_CHAR4
        when
          'ATTRIBUTE_CHAR5'
        then
          EIE.ATTRIBUTE_CHAR5
        when
          'ATTRIBUTE_CHAR6'
        then
          EIE.ATTRIBUTE_CHAR6
        when
          'ATTRIBUTE_CHAR7'
        then
          EIE.ATTRIBUTE_CHAR7
        when
          'ATTRIBUTE_CHAR8'
        then
          EIE.ATTRIBUTE_CHAR8
        when
          'ATTRIBUTE_CHAR9'
        then
          EIE.ATTRIBUTE_CHAR9
        when
          'ATTRIBUTE_CHAR10'
        then
          EIE.ATTRIBUTE_CHAR10
        when
          'ATTRIBUTE_CHAR11'
        then
          EIE.ATTRIBUTE_CHAR11
        when
          'ATTRIBUTE_CHAR12'
        then
          EIE.ATTRIBUTE_CHAR12
        when
          'ATTRIBUTE_CHAR13'
        then
          EIE.ATTRIBUTE_CHAR13
        when
          'ATTRIBUTE_CHAR14'
        then
          EIE.ATTRIBUTE_CHAR14
        when
          'ATTRIBUTE_CHAR15'
        then
          EIE.ATTRIBUTE_CHAR15
        when
          'ATTRIBUTE_CHAR16'
        then
          EIE.ATTRIBUTE_CHAR16
        when
          'ATTRIBUTE_CHAR17'
        then
          EIE.ATTRIBUTE_CHAR17
        when
          'ATTRIBUTE_CHAR18'
        then
          EIE.ATTRIBUTE_CHAR18
        when
          'ATTRIBUTE_CHAR19'
        then
          EIE.ATTRIBUTE_CHAR19
        when
          'ATTRIBUTE_NUMBER1'
        then
          cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
        when
          'ATTRIBUTE_NUMBER2'
        then
          cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
        when
          'ATTRIBUTE_NUMBER3'
        then
          cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
        when
          'ATTRIBUTE_NUMBER4'
        then
          cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
        when
          'ATTRIBUTE_NUMBER5'
        then
          cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
        when
          'ATTRIBUTE_NUMBER6'
        then
          cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
        when
          'ATTRIBUTE_NUMBER7'
        then
          cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
        when
          'ATTRIBUTE_NUMBER8'
        then
          cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
        when
          'ATTRIBUTE_NUMBER9'
        then
          cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
        when
          'ATTRIBUTE_DATE1'
        then
          cast(EIE.ATTRIBUTE_DATE1 as varchar(150))
        when
          'ATTRIBUTE_DATE2'
        then
          cast(EIE.ATTRIBUTE_DATE2 as varchar(150))
        when
          'ATTRIBUTE_DATE3'
        then
          cast(EIE.ATTRIBUTE_DATE3 as varchar(150))
        when
          'ATTRIBUTE_DATE4'
        then
          cast(EIE.ATTRIBUTE_DATE4 as varchar(150))
        else
          null
        end ) BOMATValue
    from
      EGO_ITEM_EFF_B EIE
      , ATTR_MAPPING ATM
      , BOMList BOML1
    where
      BOML1.COMPONENT_ORG_ID         = EIE.ORGANIZATION_ID
    AND BOML1.COMPONENT_INVENTORY_ID = EIE.INVENTORY_ITEM_ID
    AND EIE.CONTEXT_CODE             = atm.Attribute_Group_Internal_Name
    AND SYSDATE BETWEEN Nvl(EIE.VERSION_START_DATE, SYSDATE - 1)
    AND Nvl(EIE.VERSION_END_DATE, SYSDATE                   + 10)
    AND EIE.IMPLEMENTATION_DATE IS NOT NULL
    and EIE.change_line_id = -1 )
  , ManufacturerList as
  (
    select distinct
      /*+ MATERIALIZE */
      PAR.PARTY_ID PARTYID
                            , nvl(ETPI.TP_ITEM_NUMBER, '') TPITEMNO
                            , nvl(ETPI.TP_ITEM_DESC, '') MFRPARTDES
                            , nvl(PAR.PARTY_NAME, '') MANUF
                            , nvl(EIR1.STATUS_CODE,'None') AMLSTAT0
                            , DECODE (EIR1.STATUS_CODE
                            , 'ORA_PREFERRED', 'Preferred'
          , 'ORA_ALTERNATE' , 'Alternate'
            , 'ORA_OBSOLETE','Disqualified'
              , 'None') AMLSTAT
      , MAN_EFF.ATTRIBUTE_CHAR1 MFR_STAT
      , BOML2.COMPONENT_INVENTORY_ID COMPINVID1
      , BOML2.COMPONENT_ORG_ID COMPORGID1
    from
      EGP_ITEM_RELATIONSHIPS_B EIR1
      , EGP_TRADING_PARTNER_ITEMS ETPI
      , HZ_PARTIES PAR
      , BOMList BOML2
      , EGO_MANUFACTURER_EFF_B MAN_EFF
    where
      EIR1.INVENTORY_ITEM_ID        = BOML2.COMPONENT_INVENTORY_ID
    and EIR1.MASTER_ORGANIZATION_ID = BOML2.COMPONENT_ORG_ID
    and EIR1.ITEM_RELATIONSHIP_TYPE = 'MFG_PART_NUM'
    and ETPI.TP_ITEM_ID             = EIR1.TP_ITEM_ID
    and ETPI.TRADING_PARTNER_ID     = PAR.PARTY_ID
    and (
        EIR1.STATUS_CODE is not null
      or (
          PAR.PARTY_NAME is not null
        and EIR1.STATUS_code is null))
    and MAN_EFF.CONTEXT_CODE (+) = 'CMB_MFR_EFFs'
    and MAN_EFF.PARTY_ID (    +) = PAR.PARTY_ID
    order by
      nvl(EIR1.STATUS_CODE,'None') desc
      , PAR.PARTY_ID )
      , LCP_MAP as
  (
    SELECT
      PHASES.PHASE_NAME as LifeCycle
      , PHASES.PHASE_CODE
    FROM
      EGP_PHASES_VL PHASES )
  , REVISION_DATA AS
  (
    SELECT
      EIR.REVISION
      ,EIR.INVENTORY_ITEM_ID
      ,EIR.ORGANIZATION_ID
      ,EIR.EFFECTIVITY_DATE
    FROM
      EGP_ITEM_REVISIONS_B EIR
    WHERE
      1=1
      --AND BOML.COMPONENT_INVENTORY_ID = EIR.INVENTORY_ITEM_ID
      --AND BOML.COMPONENT_ORG_ID = EIR.ORGANIZATION_ID
    AND TRUNC(SYSDATE) BETWEEN TRUNC(EIR.EFFECTIVITY_DATE)
    AND TRUNC(NVL(EIR.END_EFFECTIVITY_DATE-1,SYSDATE))
    AND EIR.IMPLEMENTATION_DATE IS NOT NULL
    --AND ROWNUM=1
  )
--- MAIN QUERY
select
  /* PARALLEL(16) */
  BOMLine
  , LPAD(BOMLevel, BOMLevel, '.') BOM_Level
  , EICB.ITEM_CLASS_NAME "Item Class"
  , Item
  , "Item Description"
  /* CHANGE To Subquery in V1.2 to get Effectivity Date with Revision (
  SELECT EIR.REVISION
  FROM
  EGP_ITEM_REVISIONS_B
  EIR
  WHERE
  BOML.COMPONENT_INVENTORY_ID = EIR.INVENTORY_ITEM_ID
  AND BOML.COMPONENT_ORG_ID = EIR.ORGANIZATION_ID
  AND TRUNC(SYSDATE) BETWEEN TRUNC(EIR.EFFECTIVITY_DATE)
  AND TRUNC(NVL(EIR.END_EFFECTIVITY_DATE-1,SYSDATE))
  AND ROWNUM=1
  )
  REVISION, */
  ,COALESCE(REVISION_DATA.REVISION,'0') REVISION
  ,trunc(REVISION_DATA.EFFECTIVITY_DATE) REV_EFFECTIVITY_DATE
  --"Life Cycle",
  ,(
    SELECT
      LIFECYCLE
    from
      LCP_MAP
    WHERE
      LCP_MAP.PHASE_CODE = "Life Cycle") AS "Life Cycle"
  ,Sequence
  ,Quantity
  ,
  -- Calculate Case or Batch Quantity.  TODO: Fix with real column data.
  CASE
  WHEN
    BOML.PARENT_CLASS IN ('Finished Good'
                         ,'WIP')
  THEN
    Quantity*coalesce(
    (
      select
        BOMATVALUE
      from
        BOM_Attributes BOMAT
      where
        BOMAT.BOMATINVITEMID = BOML.PARENT_ITEM_ID
      and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
      and BOMAT.BOMATATTR    = 'Case Quantity'
      and rownum             =1),'1')
  WHEN
    BOML.PARENT_CLASS IN ('Formula')
  THEN
    Quantity*1000
  ELSE
    Quantity
  END AS CASEQUANTITY
  , (
    case
    when
      (
        select
          min(BOMUn.quantity)
        from
          BOMList BOMUn
        start with BOMUn.BOMLine = BOML.BOMLine
connect by BOMUn.FullSequence = prior BOMun.ParentFullSequence ) > 0
    then
      (
        select
          round(exp(sum(ln(BOMUna.quantity))),2)
        from
          BOMList BOMUna
        start with BOMUna.BOMLine      = BOML.BOMLine
        connect by BOMUna.FullSequence = prior BOMuna.ParentFullSequence )
    when
      (
        select
          min(BOMUn.quantity)
        from
          BOMList BOMUn
        start with BOMUn.BOMLine      = BOML.BOMLine
        connect by BOMUn.FullSequence = prior BOMun.ParentFullSequence ) = 0
    then
      0
    else
      (
        select
          round(exp(sum(ln(ABS(BOMUna.quantity)))),2)*-1
        from
          BOMList BOMUna
        start with BOMUna.BOMLine      = BOML.BOMLine
        connect by BOMUna.FullSequence = prior BOMuna.ParentFullSequence )
    end ) "Effective Quantity", UOM, ReferenceDesignator, "Item Status",
  /* Removed v1.2 due to Subquery for Revision
  (
  select trunc(EIREV.EFFECTIVITY_DATE)
  from EGP_ITEM_REVISIONS_B
  EIREV
  where
  EIREV.INVENTORY_ITEM_ID = BOML.COMPONENT_INVENTORY_ID
  and EIREV.ORGANIZATION_ID = BOML.COMPONENT_ORG_ID
  AND TRUNC(SYSDATE) BETWEEN TRUNC(EIREV.EFFECTIVITY_DATE)
  AND TRUNC(NVL(EIREV.END_EFFECTIVITY_DATE-1,SYSDATE))
  AND ROWNUM=1
  )
  EffectivityDate, */
  -- EFF Attributes for Components
  ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'UPC/EAN (Each)'
    and rownum             =1 ), '') ) UPCEAN, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'GTIN (Case)'
    and rownum             =1 ), '') ) GTIN, (CASE
  WHEN
    BOML.PARENT_CLASS IN ('Finished Good','WIP')
  THEN
    coalesce(
    (
      select
        BOMATVALUE
      from
        BOM_Attributes BOMAT
      where
        BOMAT.BOMATINVITEMID = BOML.PARENT_ITEM_ID
      and BOMAT.BOMATORGID = BOML.COMPONENT_ORG_ID
      and BOMAT.BOMATATTR  = 'Case Quantity'
      and rownum           =1),'1')
  WHEN
    BOML.PARENT_CLASS IN ('Formula')
  THEN
    '1000'
  ELSE
    '1'
  END) AS CaseCount, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Brand'
    and rownum             =1 ), '') ) Brand, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Sub Brand'
    and rownum             =1 ), '') ) SubBrand, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Product Code'
    and rownum             =1 ), '') ) ProductCode, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Legacy Item Number'
    and rownum             =1 ), '') ) LegacyNumber, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'QC Category Code'
    and rownum             =1 ), '') ) QCCategoryCode, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Hazardous'
    and rownum             =1 ), '') ) HazardCode,
  -- Added V1.2
  ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Innerpack Bundle'
    and rownum             =1 ), '') ) InnerpackBundle, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Innerpack Retail Unit?'
    and rownum             =1 ), '') ) InnerpackRetailUnit, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Bundle Type'
    and rownum             =1 ), '') ) BundleType, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Supercedes'
    and rownum             =1 ), '') ) Supercedes, ( coalesce(
  (
    select
      BOMATVALUE
    from
      BOM_Attributes BOMAT
    where
      BOMAT.BOMATINVITEMID = BOML.COMPONENT_INVENTORY_ID
    and BOMAT.BOMATORGID   = BOML.COMPONENT_ORG_ID
    and BOMAT.BOMATATTR    = 'Superceded By'
    and rownum             =1 ), '') ) SupercededBy,
  -- END EFF Attributes for Components
  -- Manufacturer Part Information
  (
    select
      Listagg(ManLi.MANUF, ' | ') within group (order by manli.MANUF, manli.PartyID) "ManufList"
    from
      ManufacturerList ManLi
    where
      BOML.COMPONENT_ORG_ID         = ManLi.COMPORGID1
    and BOML.COMPONENT_INVENTORY_ID = ManLi.COMPINVID1 ) Manufacturer,
  (
    select
      Listagg(ManLi.TPITEMNO, ' | ') within group (order by manli.MANUF, manli.PartyID) "ManufList"
    from
      ManufacturerList ManLi
    where
      BOML.COMPONENT_ORG_ID         = ManLi.COMPORGID1
    and BOML.COMPONENT_INVENTORY_ID = ManLi.COMPINVID1 ) ManufacturerPartNumber,
  (
    select
      Listagg(ManLi.MFRPARTDES, ' | ') within group (order by manli.MANUF, manli.PartyID) "ManufList"
    from
      ManufacturerList ManLi
    where
      BOML.COMPONENT_ORG_ID         = ManLi.COMPORGID1
    and BOML.COMPONENT_INVENTORY_ID = ManLi.COMPINVID1 ) ManufacturerPartDescription,
  -- NOTE: This is now returning the Manufacturer Quality Status
  (
    select
      Listagg(ManLi.MFR_STAT, ' | ') within group (order by manli.MANUF, manli.PartyID) "ManufList"
    from
      ManufacturerList ManLi
    where
      BOML.COMPONENT_ORG_ID         = ManLi.COMPORGID1
    and BOML.COMPONENT_INVENTORY_ID = ManLi.COMPINVID1 ) AMLStatus, BOML.ComponentSequence, SUPPLY_TYPE, BOML.YIELD ,BOML.COMPONENT_INVENTORY_ID ,BOML.COMPONENT_ORG_ID
  -- Org Listing
  ,
  (
    select
      Listagg(ORG_ITEM.ORGANIZATION_CODE, ', ') within group (ORDER BY ORG_ITEM.ORGANIZATION_CODE) "OrgList"
    from
      EGP_SYSTEM_ITEMS_VL ORG_ITEM
    where
      ORG_ITEM.inventory_item_id = BOML.COMPONENT_INVENTORY_ID
    AND ORG_ITEM.ACD_TYPE        = 'PROD'
    AND ORG_ITEM.ORGANIZATION_CODE NOT IN ('COMBE') ) ORG_LIST , BOML.SUBST_ITEM_LIST from BOMList BOML JOIN EGP_ITEM_CLASSES_VL EICB ON BOML.Class = EICB.item_class_id
  --DocCount DocCo,
  LEFT JOIN REVISION_DATA REVISION_DATA ON 1=1
  AND BOML.COMPONENT_INVENTORY_ID           = REVISION_DATA.INVENTORY_ITEM_ID
  AND BOML.COMPONENT_ORG_ID                 = REVISION_DATA.ORGANIZATION_ID CROSS JOIN const where 1=1
  -- Added to limit number of levels to print out
  and to_number(BOMLevel) <= COALESCE (to_number(:P_LEVEL),const.maxLevel) order by BOMLINE