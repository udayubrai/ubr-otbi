-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_CLASSES_B, EGP_ITEM_REVISIONS_B, EGP_PHASES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_V, FND_LOOKUPS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_ASSORTMENT_PRODUCT, :P_ASSORTMENT_PRODUCT_DESC
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 158.sql (last saved 2025-07-28)
-- FAMILY  : F397 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--select
-- count(*)
--from
-- (
SELECT
  -- LEVEL                  BOM_LVL
  ESI1.inventory_item_id Assortment_Product_id
, ESI1.organization_id   Assortment_Product_org_id
, ESI1.item_number       Assortment_Product
, ESI1.Description       Assortment_Product_Description
, (
    SELECT
      r.revision
    FROM
      egp_item_revisions_b r
    WHERE
      r.inventory_item_id   = ESI1.inventory_item_id
      AND r.organization_id = ESI1.organization_id
      AND SYSDATE BETWEEN r.effectivity_Date AND NVL (r.end_effectivity_Date, SYSDATE + 1)
      AND r.implementation_date IS NOT NULL
  )
                       Assortment_Product_Rev
, eicA.ITEM_CLASS_CODE Assortment_Product_Class
, (
    SELECT
      phase.PHASE_NAME
    FROM
      EGP_PHASES_VL phase
    WHERE
      phase.PHASE_CODE= ESI1.current_phase_code
  )
                         Assortment_Product_Phase_Code
, ESI2.inventory_item_id Product_Id
, ESI2.organization_id   Product_Org_Id
, ESI2.item_number       Product_Item
, ESI2.Description       Product_Desc
, (
    SELECT
      r.revision
    FROM
      egp_item_revisions_b r
    WHERE
      r.inventory_item_id   = ESI2.inventory_item_id
      AND r.organization_id = ESI2.organization_id
      AND SYSDATE BETWEEN r.effectivity_Date AND NVL (r.end_effectivity_Date, SYSDATE + 1)
      AND r.implementation_date IS NOT NULL
  )
                       Product_Rev
, eicC.ITEM_CLASS_CODE comp_itm_class
, (
    SELECT
      phase.PHASE_NAME
    FROM
      EGP_PHASES_VL phase
    WHERE
      phase.PHASE_CODE= ESI2.current_phase_code
  )
                         Product_phase_code
, ECB.Item_Num           SEQUENCE
, ECB.Component_Quantity QUANTITY
, ECB.IMPLEMENTATION_DATE
, ECB.DISABLE_DATE     End_Date
, ECB.Effectivity_Date Start_Date
, esb.ALTERNATE_BOM_DESIGNATOR
, ESB.source_bill_sequence_id
, iuom.unit_of_measure
, (
    SELECT
      fl.MEANING
    FROM
      fnd_lookups Fl
    WHERE
      fl.LOOKUP_TYPE     = 'EGP_BOM_ITEM_TYPE'
      AND fl.LOOKUP_CODE = ecb.BOM_ITEM_TYPE
  )
  Structure_Item_Type
, (
    SELECT
      fl.MEANING
    FROM
      fnd_lookups Fl
    WHERE
      fl.LOOKUP_TYPE     = 'EGP_WIP_SUP_TYPE'
      AND fl.LOOKUP_CODE = ecb.WIP_SUPPLY_TYPE
  )
  WIP_Supply_Type
, (
    SELECT
      fl.MEANING
    FROM
      fnd_lookups Fl
    WHERE
      fl.LOOKUP_TYPE     = 'EGP_BOM_SO_BASIS'
      AND fl.LOOKUP_CODE = ecb.BASIS_TYPE
  )
                         BASIS_TYPE
, COMPONENT_YIELD_FACTOR Yield
, iop.ORGANIZATION_CODE  Assortment_Product_Org
FROM
  egp_components_b        ECB
, egp_structures_b        ESB
, egp_system_items_v      ESI1
, egp_system_items_v      ESI2
, EGP_ITEM_CLASSES_B      eicA
, EGP_ITEM_CLASSES_B      eicC
, inv_units_of_measure_vl iuom
, inv_org_parameters      iop
WHERE
  ECB.bill_sequence_id           = ESB.source_bill_sequence_id
  AND ESB.pk1_value              = ESI1.inventory_item_id
  AND ESB.pk2_value              = ESI1.organization_id
  AND ESI1.item_catalog_group_id = eicA.item_class_id
  AND ESI2.item_catalog_group_id = eicC.item_class_id
  -- and ESI2.inventory_item_id            = Document_typ.inventory_item_id(+)
  -- and eicC.item_class_code              = Document_typ.category_code(+)
  AND ECB.pk1_value                     = ESI2.inventory_item_id
  AND ECB.pk2_value                     = ESI2.organization_id
  AND ESI1.organization_id              = iop.organization_id
  AND ECB.IMPLEMENTATION_DATE IS NOT NULL
  AND ESI2.organization_id              = ESI1.organization_id
  AND ecb.PRIMARY_UOM_CODE              = iuom.uom_code (+)
  -- AND
  -- (
  -- (
  -- iop.organization_id
  -- )
  -- IN (:P_Org_Code)
  -- OR COALESCE (:P_Org_Code,NULL) IS NULL
  -- )
  AND
  (
    :P_Assortment_Product IS NULL
    OR
    (
      UPPER( ESI1.item_number) LIKE UPPER('%' ||
        :P_Assortment_Product                 ||
      '%')
    )
  )
    AND
  (
    :P_Assortment_Product_Desc IS NULL
    OR
    (
      UPPER( ESI1.Description) LIKE UPPER('%' ||
        :P_Assortment_Product_Desc                 ||
      '%')
    )
  )
   
  --- )
  -- START WITH esi1.item_number='7235034'
  -- CONNECT BY ESI1.item_number = PRIOR ESI2.item_number