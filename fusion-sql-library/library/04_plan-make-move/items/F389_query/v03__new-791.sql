-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_REVISIONS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : :ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 791.sql (last saved 2025-07-28)
-- FAMILY  : F389 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH BOMStructure ( PARENT_ITEM ,BLevel ,CHILD_ITEM ,CHILD_DESC ,CHILD_QUANTITY ,s_item ,s_item_desc ,COMPINVID ,COMPORGID ,REVISION ,s_item2 ,s_item_desc2 ,CHILD_ITEM2 ,CHILD_DESC2 ,CHILD_QUANTITY2 ,REVISION2 ,scompinvid ,scomporgid ) AS
(
  SELECT
    ---------------------Rev1
    ''                     PARENT_ITEM
  , 0                      BLevel
  , ESI2.ITEM_Number       CHILD_ITEM
  , ESI2.DESCRIPTION       CHILD_DESC
  , 1                      CHILD_QUANTITY
  , esi2.item_number       s_item
  , esi2.description       s_item_desc
  , esi2.inventory_item_id COMPINVID
  , ESI2.ORGANIZATION_ID   COMPORGID
  , EIRB.REVISION
    --------------------------Rev2
  , esi2.item_number s_item2
  , esi2.description s_item_desc2
  , ESI2.ITEM_Number CHILD_ITEM2
  , ESI2.DESCRIPTION CHILD_DESC2
  , 1                CHILD_QUANTITY2
    --,EIRB.REVISION REVISION2
  , (
      select
        Revision
      from
        (
          select
            eirb1.Revision
          , ROW_NUMBER()over(PARTITION by eirb1.INVENTORY_ITEM_ID order by
                             eirb1.creation_date DESC)as rownumber
          FROM
            EGP_SYSTEM_ITEMS_VL  ESI3
          , EGP_ITEM_REVISIONS_B EIRB1
          WHERE
            ESI3.ORGANIZATION_CODE      = 'ITM'
            and EIRB1.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            AND EIRB1.ORGANIZATION_ID   = ESI3.ORGANIZATION_ID
            --            and EIRB.REVISION=1
            AND
            (
              ESI3.ITEM_NUMBER||
              '('             ||
                EIRB1.REVISION||
              ')'
            )
            in (:Item_number)
        )
      where
        rownumber=1
    )
    as REVISION2
  , (
      select
        INVENTORY_ITEM_ID
      from
        (
          select
            ESI3.INVENTORY_ITEM_ID
          , ROW_NUMBER()over(PARTITION by eirb1.INVENTORY_ITEM_ID order by
                             eirb1.creation_date DESC)as rownumber
          FROM
            EGP_SYSTEM_ITEMS_VL  ESI3
          , EGP_ITEM_REVISIONS_B EIRB1
          WHERE
            ESI3.ORGANIZATION_CODE      = 'ITM'
            and EIRB1.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            AND EIRB1.ORGANIZATION_ID   = ESI3.ORGANIZATION_ID
            --            and EIRB.REVISION=1
            AND
            (
              ESI3.ITEM_NUMBER||
              '('             ||
                EIRB1.REVISION||
              ')'
            )
            in (:Item_number)
        )
      where
        rownumber=1
    )
    as scompinvid
  , (
      select
        ORGANIZATION_ID
      from
        (
          select
            ESI3.ORGANIZATION_ID
          , ROW_NUMBER()over(PARTITION by eirb1.INVENTORY_ITEM_ID order by
                             eirb1.creation_date DESC)as rownumber
          FROM
            EGP_SYSTEM_ITEMS_VL  ESI3
          , EGP_ITEM_REVISIONS_B EIRB1
          WHERE
            ESI3.ORGANIZATION_CODE      = 'ITM'
            and EIRB1.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            AND EIRB1.ORGANIZATION_ID   = ESI3.ORGANIZATION_ID
            --            and EIRB.REVISION=1
            AND
            (
              ESI3.ITEM_NUMBER||
              '('             ||
                EIRB1.REVISION||
              ')'
            )
            in (:Item_number)
        )
      where
        rownumber=1
    )
    as scomporgid
  FROM
    EGP_SYSTEM_ITEMS_VL  ESI2
  , EGP_ITEM_REVISIONS_B EIRB
  WHERE
    ESI2.ORGANIZATION_CODE     = 'ITM'
    and EIRB.INVENTORY_ITEM_ID = ESI2.INVENTORY_ITEM_ID
    AND EIRB.ORGANIZATION_ID   = ESI2.ORGANIZATION_ID
    --            and EIRB.REVISION=1
    AND
    (
      ESI2.ITEM_NUMBER||
      '('             ||
        EIRB.REVISION ||
      ')'
    )
    in (:Item_number )
  UNION ALL
  SELECT
    /*+ PARALLEL(32) */
    BOMs.CHILD_ITEM        PARENT_ITEM
  , BOMs.BLevel + 1        BLevel
  , esi2.ITEM_Number       CHILD_ITEM
  , ESI2.DESCRIPTION       CHILD_DESC
  , ECB.COMPONENT_QUANTITY CHILD_QUANTITY
  , s_item
  , s_item_desc
  , esi2.inventory_item_id COMPINVID
  , ESI2.ORGANIZATION_ID   COMPORGID
  , BOMs.REVISION
  , s_item2
  , s_item_desc2
  , (
      select
        item_number
      from
        (
          select
            ESI3.item_number
          , ROW_NUMBER()over(PARTITION by eirb1.INVENTORY_ITEM_ID order by
                             eirb1.creation_date DESC)as rownumber
          FROM
            EGP_SYSTEM_ITEMS_VL  ESI3
          , EGP_ITEM_REVISIONS_B EIRB1
          WHERE
            ESI3.ORGANIZATION_CODE      = 'ITM'
            and EIRB1.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            AND EIRB1.ORGANIZATION_ID   = ESI3.ORGANIZATION_ID
            and ESI3.INVENTORY_ITEM_ID  =BOMs.SCOMPINVID
            AND ESI3.ORGANIZATION_ID    =BOMS.SCOMPORGID
            and EIRB1.REVISION          =2
            AND
            (
              ESI3.ITEM_NUMBER||
              '('             ||
                EIRB1.REVISION||
              ')'
            )
            in (:Item_number)
        )
      where
        rownumber=1
    )
    as CHILD_ITEM2
    --ESI2.item_number CHILD_ITEM2
  , ESI2.DESCRIPTION       CHILD_DESC2
  , ECB.COMPONENT_QUANTITY CHILD_QUANTITY2
  , BOMs.REVISION2
  , null SCOMPINVID
  , null SCOMPORGID
  FROM
    BOMStructure         BOMs
  , EGP_COMPONENTS_B     ECB
  , EGP_SYSTEM_ITEMS_VL  ESI2
  , EGP_STRUCTURES_B     ESB
  -- , EGP_ITEM_REVISIONS_B EIRB2
  WHERE
    BOMs.COMPINVID                        = ESB.PK1_Value
    AND BOMS.COMPORGID                    = ESB.PK2_Value
    -- and BOMs.SCOMPINVID                   = ESB.PK1_Value
    -- AND BOMS.SCOMPORGID                   = ESB.PK2_Value
    AND ESB.ALTERNATE_BOM_DESIGNATOR      = 'Primary'
    AND ECB.BILL_SEQUENCE_ID              = ESB.SOURCE_BILL_SEQUENCE_ID
    AND ECB.IMPLEMENTATION_DATE IS NOT NULL
    AND ECB.PK1_VALUE                     = ESI2.INVENTORY_ITEM_ID
    AND ECB.PK2_VALUE                     = ESI2.ORGANIZATION_ID
    -- and EIRB2.INVENTORY_ITEM_ID           = ESI2.INVENTORY_ITEM_ID
    -- AND EIRB2.ORGANIZATION_ID             = ESI2.ORGANIZATION_ID
    -- AND EIRB2.REVISION                    ='1'
)
,BOMList AS
(
  SELECT
    /*+ MATERIALIZE */
    /*+ PARALLEL(16) */
    rownum BOMLine
  , BOMLevel
  ,"Parent Item"
  ,"Child Item"
  ,"Child Item Description"
  , Quantity
  , s_item
  , s_item_desc
  , COMPONENT_ORG_ID
  , COMPONENT_INVENTORY_ID
  , REVISION
  , s_item2
  , s_item_desc2
  ,"Child Item2"
  ,"Child Item Description2"
  , Quantity2
  , REVISION2
  , SCOMPONENT_ORG_ID
  , SCOMPONENT_INVENTORY_ID
  FROM
    (
      SELECT
        /*+ PARALLEL(16) */
        BOMStr.BLevel BOMLevel
      , BOMStr.PARENT_ITEM "Parent Item"
      , BOMStr.CHILD_ITEM "Child Item"
      , BOMStr.CHILD_DESC "Child Item Description"
      , BOMStr.CHILD_QUANTITY Quantity
      , s_item
      , s_item_desc
      , BOMStr.COMPORGID COMPONENT_ORG_ID
      , BOMStr.COMPINVID COMPONENT_INVENTORY_ID
      , BOMStr.REVISION
      , s_item2
      , s_item_desc2
      , BOMStr.CHILD_ITEM2 "Child Item2"
      , BOMStr.CHILD_DESC "Child Item Description2"
      , BOMStr.CHILD_QUANTITY Quantity2
      , BOMStr.REVISION2
      , BOMStr.SCOMPORGID SCOMPONENT_ORG_ID
      , BOMStr.SCOMPINVID SCOMPONENT_INVENTORY_ID
      FROM
        BOMStructure BOMStr
    )
)
SELECT
  unique
  /* PARALLEL(16) */
  --BOMLine
  BOMLevel BOM_Level
, s_item
, s_item_desc
  --,"Parent Item"
,"Child Item"
,"Child Item Description"
, (
    SELECT
      EIR.REVISION
    FROM
      EGP_ITEM_REVISIONS_B EIR
    WHERE
      BOML.COMPONENT_INVENTORY_ID = EIR.INVENTORY_ITEM_ID
      AND BOML.COMPONENT_ORG_ID   = EIR.ORGANIZATION_ID
      AND TRUNC(SYSDATE) BETWEEN TRUNC(EIR.EFFECTIVITY_DATE) AND TRUNC(NVL(EIR.END_EFFECTIVITY_DATE - 1, SYSDATE))
      AND ROWNUM = 1
  )
  c_REVISION
, Quantity
, REVISION
, s_item2
, s_item_desc2
,"Child Item2"
,"Child Item Description2"
, (
    SELECT
      EIR.REVISION
    FROM
      EGP_ITEM_REVISIONS_B EIR
    WHERE
      BOML.SCOMPONENT_INVENTORY_ID = EIR.INVENTORY_ITEM_ID
      AND BOML.SCOMPONENT_ORG_ID   = EIR.ORGANIZATION_ID
      AND TRUNC(SYSDATE) BETWEEN TRUNC(EIR.EFFECTIVITY_DATE) AND TRUNC(NVL(EIR.END_EFFECTIVITY_DATE - 1, SYSDATE))
      AND ROWNUM = 1
  )
  c_REVISION2
, Quantity2
, REVISION2
,
  (
    CASE
      WHEN Quantity = Quantity2
        THEN 'no'
        ELSE 'yes'
    END
  )
  AS delta
FROM
  BOMList BOML
where
  revision=1
order by
  REVISION
, BOM_Level