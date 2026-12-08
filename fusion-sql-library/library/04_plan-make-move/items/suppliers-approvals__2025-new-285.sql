-- ============================================================
-- REPORT  : Suppliers Approvals (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_VL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, PO_APPROVED_SUPPLIER_LIST, POZ_SUPPLIERS_V
-- PARAMS  : :P_CATEGORY, :P_ITEM, :P_JIO, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 285@2025-01-28_155239 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SUPPLIERS AS
  (
    SELECT
      PSV.VENDOR_NAME
      ,ASL.ATTRIBUTE_NUMBER6 QTY
      ,ASL.ATTRIBUTE_NUMBER1 MOQ
      ,asl.item_id
    FROM
      PO_APPROVED_SUPPLIER_LIST ASL
      ,POZ_SUPPLIERS_V PSV
    WHERE
      1               =1
    AND PSV.VENDOR_ID = ASL.VENDOR_ID
    -- AND psv.VENDOR_NAME='CCL PUERTO RICO INC'
    -- AND asl.item_id=100000003209763
  )
SELECT
  ecv.category_code Jio_Code
  , ecv.description Jio_Description
  , sup.VENDOR_NAME Vendor_Name
  , SUP.QTY Qty
  , esi.item_number Item
  , esi.description Item_Descr
  , SUP.MOQ MOQ_Or_LOT
From
  Egp_system_items_vl esi
  , egp_item_categories eic
  , egp_category_sets_vl ecs
  , egp_categories_vl ecv
  , suppliers sup
Where
  1                      =1
and esi.organization_id  =esi.master_org_id
and esi.inventory_item_id=eic.inventory_item_id
and esi.organization_id  =eic.organization_id
and eic.category_set_id  =ecs.category_set_id
and ecs.category_set_name='JIO Group'
and eic.category_id      = ecv.category_id
AND ESI.inventory_item_id=SUP.item_id
-- AND ESI.ITEM_NUMBER='CP100197'
 AND (
     ecv.category_code IN (:p_Category)
    OR Coalesce(:p_Category, NULL) IS NULL ) 
	AND (
     esi.item_number IN (:p_Item)
    OR Coalesce(:p_Item, NULL) IS NULL )	
	AND (
      ecv.category_code  IN (:P_JIO)
    OR Coalesce(:P_JIO, NULL) IS NULL )
	AND (
     sup.VENDOR_NAME  IN (:P_VENDOR)
    OR Coalesce(:P_VENDOR, NULL) IS NULL )
	order by esi.item_number