-- ============================================================
-- REPORT  : Purchase Orders Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Lastest Agreement for each Item.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* 
Report Name: Latest Agreement for each Item
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N L O G
--*----------------------------------------------------------------------------------------------*
--* Date    		Programmer  Description
--* ----------   ------------  ----------------------------------------------------------------*
--* 16 Oct 2023  Uday Bhasker  Query to fetch Latest(Creation Date) OPEN Header and Line Agreement for each item   
--*----------------------------------------------------------------------------------------------*
*/
SELECT
  ITEM_NUMBER
  ,SEGMENT1
FROM
  (
    SELECT
      PHA.SEGMENT1
      , EGP.ITEM_NUMBER
      , PHA.CREATION_DATE
      , ROW_NUMBER() OVER
                          (
                            PARTITION BY EGP.ITEM_NUMBER
                            ORDER BY PHA.CREATION_DATE DESC
                          )
      ROWNUM_CNT
    FROM
      PO_LINES_ALL PLA
      , PO_HEADERS_ALL PHA
      , PO_SYSTEM_PARAMETERS_ALL PSP
      , EGP_SYSTEM_ITEMS_VL EGP
    WHERE
      1=1
    AND PHA.TYPE_LOOKUP_CODE IN ('BLANKET'
                                , 'CONTRACT')
    AND PLA.PO_HEADER_ID              = PHA.PO_HEADER_ID
    AND PHA.PRC_BU_ID                 = PSP.PRC_BU_ID
    AND PLA.ITEM_ID                   = EGP.INVENTORY_ITEM_ID( +)
    AND PSP.INVENTORY_ORGANIZATION_ID = EGP.ORGANIZATION_ID(   +)
    AND PHA.DOCUMENT_STATUS           = 'OPEN'
    AND PLA.LINE_STATUS               = 'OPEN'
    -- AND EGP.ITEM_NUMBER               = '7233271'
  )
  -- GROUP by EGP.ITEM_NUMBER
  -- having count(PHA.SEGMENT1) > 1 cnt in Dev3 4636