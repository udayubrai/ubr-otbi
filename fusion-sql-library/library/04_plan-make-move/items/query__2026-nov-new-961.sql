-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_CLASSES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 961.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         esb.pk1_value AS parent_item_id
       , esb.pk2_value AS organization_id
       , LISTAGG(
           CASE
           WHEN
             eicb.item_class_name = 'Die Specification'
           THEN
             child_esi.item_number
           END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS die_line
       , LISTAGG(
           CASE
           WHEN
             eicb.item_class_name = 'Pkg Specification'
           THEN
             child_esi.item_number
           END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS pkg_number
FROM     fusion.egp_structures_b                                    esb
       , fusion.egp_components_b                                    ecb
       , fusion.egp_system_items_b                                  child_esi
       , fusion.EGP_ITEM_CLASSES_VL                                 eicb
WHERE    esb.bill_sequence_id = ecb.bill_sequence_id
         -- AND      ecb.component_item_id = child_esi.inventory_item_id
AND      ecb.pk1_value                   = child_esi.inventory_item_id
AND      child_esi.organization_id       = esb.pk2_value
AND      child_esi.ITEM_CATALOG_GROUP_ID = eicb.item_class_id
AND      eicb.item_class_name IN ('Die Specification'
                                , 'Pkg Specification')
								-- AND item_number='304-0100'
GROUP BY esb.pk1_value
       , esb.pk2_value