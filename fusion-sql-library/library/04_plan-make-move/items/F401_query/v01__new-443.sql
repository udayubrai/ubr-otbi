-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_ASSOCIATIONS, EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 443.sql (last saved 2025-07-28)
-- FAMILY  : F401 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  item.item_number
, ega.PRIMARY_FLAG
, iop.organization_code
, item.INVENTORY_ITEM_ID
, item.ORGANIZATION_ID
, DECODE (ega.status_code,'1','Active','2','Inactive') status_code

 FROM EGO_ITEM_ASSOCIATIONS ega , EGP_SYSTEM_ITEMS_B item
          , inv_org_parameters iop WHERE ega.INVENTORY_ITEM_ID=item.INVENTORY_ITEM_ID
            AND ega.ORGANIZATION_ID                           =item.ORGANIZATION_ID
            AND iop.organization_id                           =item.ORGANIZATION_ID
            -- and ega.PRIMARY_FLAG='N'
            AND item.item_number                  ='7209986'
            AND ega.ACD_TYPE                      ='PROD'
            AND ega.IMPLEMENTATION_DATE IS NOT NULL
            AND ega.VERSION_END_DATE        IS NULL