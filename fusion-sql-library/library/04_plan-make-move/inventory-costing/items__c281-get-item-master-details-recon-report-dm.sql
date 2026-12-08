-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : C281- Get Item Master Details Recon Report DM.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        esib.ITEM_NUMBER
      ,iop.organization_code
      , esib.PRIMARY_UOM_CODE
FROM
        EGP_SYSTEM_ITEMS_B esib
      , INV_ORG_PARAMETERS iop
WHERE
        esib.organization_id  = iop.organization_id
AND     iop.organization_code = 'IMO'
and     esib.INVENTORY_ITEM_STATUS_CODE not in ('InProcess'
                                             ,'NonTrans'
                                             ,'Inactive')
and     esib.ITEM_TYPE not in ('EXP'
                            ,'P'
                            ,'STYLE')