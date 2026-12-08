-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_REVISIONS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : :ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 793.sql (last saved 2025-07-28)
-- FAMILY  : F389 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH BOMStructure ( PARENT_ITEM ,BLevel ,CHILD_ITEM ,CHILD_DESC ,CHILD_QUANTITY ,s_item ,s_item_desc ,COMPINVID ,COMPORGID ,REVISION,s_item2 ,s_item_desc2 ,CHILD_ITEM2 ,CHILD_DESC2 ,CHILD_QUANTITY2 ,REVISION2 ) AS
(
  SELECT
    ''                     PARENT_ITEM
  , 0                      BLevel
  , NULL       CHILD_ITEM
  , NULL       CHILD_DESC
  , 1                      CHILD_QUANTITY
  , esi2.item_number       s_item
  , esi2.description       s_item_desc
  , esi2.inventory_item_id COMPINVID
  , ESI2.ORGANIZATION_ID   COMPORGID
  , EIRB.revision
  , '0' REVISION2
  , null s_item2
  , null s_item_desc2
  , null CHILD_ITEM2
  , null CHILD_DESC2
  , null CHILD_QUANTITY2
  FROM
    EGP_SYSTEM_ITEMS_VL  ESI2
  , EGP_ITEM_REVISIONS_B EIRB
  WHERE
    ESI2.ORGANIZATION_CODE     = 'ITM'
    and EIRB.INVENTORY_ITEM_ID = ESI2.INVENTORY_ITEM_ID
    AND EIRB.ORGANIZATION_ID   = ESI2.ORGANIZATION_ID
    AND
    (
      ESI2.ITEM_NUMBER||
      '('             ||
        EIRB.REVISION ||
      ')'
    )
    in (:Item_number )
	and            Revision='1'

  UNION ALL
  SELECT
    /*+ PARALLEL(32) */
    NULL       PARENT_ITEM
  , 1        BLevel
  , BOMs.CHILD_ITEM       CHILD_ITEM
  , BOMs.CHILD_DESC       CHILD_DESC
  , BOMs.CHILD_QUANTITY
  , BOMs.s_item
  , BOMs.s_item_desc
  , BOMs.COMPINVID
  , BOMs.COMPORGID
  , BOMs.REVISION
  , ESI2.item_number s_item2
  , esi2.description s_item_desc2
  , null CHILD_ITEM2
  , null CHILD_DESC2
  , null CHILD_QUANTITY2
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
            and  EIRB1.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            AND  EIRB1.ORGANIZATION_ID = ESI3.ORGANIZATION_ID            
			-- and ESI2.INVENTORY_ITEM_ID = ESI3.INVENTORY_ITEM_ID
            -- AND ESI2.ORGANIZATION_ID = ESI3.ORGANIZATION_ID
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
          REVISION2
  FROM
    BOMStructure        BOMs
  , EGP_COMPONENTS_B    ECB
  , EGP_SYSTEM_ITEMS_VL ESI2
  , EGP_STRUCTURES_B    ESB
    -- , EGP_ITEM_REVISIONS_B EIRB2
  WHERE
    BOMs.COMPINVID                        = ESB.PK1_Value
    AND BOMS.COMPORGID                    = ESB.PK2_Value
    AND ESB.ALTERNATE_BOM_DESIGNATOR      = 'Primary'
    AND ECB.BILL_SEQUENCE_ID              = ESB.SOURCE_BILL_SEQUENCE_ID
    AND ECB.IMPLEMENTATION_DATE IS NOT NULL
    AND ECB.PK1_VALUE                     = ESI2.INVENTORY_ITEM_ID
    AND ECB.PK2_VALUE                     = ESI2.ORGANIZATION_ID
	    -- and EIRB2.INVENTORY_ITEM_ID           = ESI2.INVENTORY_ITEM_ID
    -- AND EIRB2.ORGANIZATION_ID             = ESI2.ORGANIZATION_ID
	-- and EIRB2.Revision='1'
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
  , CHILD_ITEM2
  , CHILD_DESC2
  , CHILD_QUANTITY2
  , REVISION2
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
      , BOMStr.s_item2
      , BOMStr.s_item_desc2
      , BOMStr.CHILD_ITEM2
      , BOMStr.CHILD_DESC2
      , BOMStr.CHILD_QUANTITY2
      , BOMStr.REVISION2
      FROM
        BOMStructure BOMStr
		where REVISION=1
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
,CHILD_ITEM2
,CHILD_DESC2
,CHILD_QUANTITY2
,REVISION2


FROM
  BOMList BOML
order by
  REVISION
  --BREAK ON REVISION SKIP PAGE ON REVISION SKIP 1