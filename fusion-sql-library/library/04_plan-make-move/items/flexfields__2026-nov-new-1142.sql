-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1142.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH imo_org AS
     (
            SELECT
                   INV_ORG_PARAMETERS.organization_id
                 , INV_ORG_PARAMETERS.organization_code
                 , INV_ORG_PARAMETERS.master_organization_id
            FROM   INV_ORG_PARAMETERS
            WHERE  INV_ORG_PARAMETERS.organization_code = 'IMO' )
   , sustainability_items AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B.inventory_item_id
                                   , EGO_ITEM_EFF_B.organization_id
                                   , EGO_ITEM_EFF_B.attribute_char3 AS sustainability_claim
                     FROM            EGO_ITEM_EFF_B
                     WHERE           EGO_ITEM_EFF_B.context_code    = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B.attribute_char1 = 'Sustainability'
                     AND             EGO_ITEM_EFF_B.attribute_char3 IN ( 'RSPO MB (KCO Mass Balance Required)'
                                                                       , 'RSPO MB (KCO Mass Balance Not Required)'
                                                                       , 'RSPO Segregated'
                                                                       , 'Conventional Palm' ) )
SELECT
         ITEM_NUMBER
FROM     EGP_SYSTEM_ITEMS_B   ESI
       , sustainability_items SI
       , egp_item_classes_vl  icv
WHERE    1                         =1
AND      SI.inventory_item_id      = ESI.inventory_item_id
AND      ESI.MASTER_ORG_ID         = ESI.ORGANIZATION_ID
AND      esi.item_catalog_group_id = icv.item_class_id
AND      icv.item_class_name not in ('Finished Good')
order by 1