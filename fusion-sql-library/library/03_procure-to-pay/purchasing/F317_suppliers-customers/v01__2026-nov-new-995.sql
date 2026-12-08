-- ============================================================
-- REPORT  : Suppliers Customers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, HR_ALL_ORGANIZATION_UNITS_F, HR_LOCATIONS, HZ_ORG_CONTACTS, INV_ORG_PARAMETERS, MSC_ITEM_SOURCING_V, MSC_PLANNING, MSC_SYSTEM_ITEMS_V, PO_APPROVED_SUPPLIER_LIST, PO_ASL_ATTRIBUTES, PO_ASL_DOCUMENTS, PO_ASL_STATUSES, PO_HEADERS_ALL, PO_LINES_ALL, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_ITEM_NUMBER, :P_ORGANIZATION_CODE, :P_VENDOR_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 995.sql (last saved 2026-11-25)
-- FAMILY  : F317 (variant)
-- TAGS    : suppliers, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===*====*
|                             Devex ING SKU PV PM Origin Report                                    |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                         		 |
|---------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |--------------------------------------------------------|
| 10 June 2026    		| Sravanthi     | Creation of the report as per the initial discussion	 |
*===*====*
*/
WITH pm_sites AS
     (
            SELECT
                   pssv1.city              pm_city
                 , pssv1.state             pm_state
                 , pssv1.country           pm_country
                 , pssv1.attribute_number1 pm_number
                 , pssv1.vendor_site_code  pm_supllier_site
                 ,
                   /* CASE
                   WHEN pssv1.effective_end_date <= sysdate THEN
                   'Disabled'
                   ELSE
                   'Active'
                   END */
                   pas.status pm_supplier_status
                 , pssv1.vendor_id
                 , pssv1.vendor_site_id
                 , pasl1.item_id
                 , pasl1.primary_vendor_item
            FROM   poz_supplier_sites_v      pssv1
                 , poz_suppliers_v           psv1
                 , po_approved_supplier_list pasl1
                 , PO_ASL_STATUSES           pas
            WHERE  1                = 1
            AND    pssv1.attribute1 = 'Y'
                   --and pssv1.PURCHASING_SITE_FLAG='Y'
            AND    pssv1.vendor_id      = psv1.vendor_id
            AND    pasl1.vendor_id      = psv1.vendor_id
            AND    pasl1.vendor_site_id = pssv1.vendor_site_id
            and    pasl1.asl_status_id  = pas.status_id )
   , pv_sites AS
     (
            SELECT
                   pssv1.city              pv_city
                 , pssv1.state             pv_state
                 , pssv1.country           pv_country
                 , pssv1.attribute_number1 pv_number
                 , psv1.vendor_name        pv_vendor_name
                 , pssv1.vendor_site_code  pv_supllier_site
                 ,
                   /* CASE
                   WHEN pssv1.effective_end_date <= sysdate THEN
                   'Disabled'
                   ELSE
                   'Active'
                   END */
                   pas.status pv_supplier_status
                 , pssv1.vendor_id
                 , pasl1.item_id
                 , pssv1.vendor_site_id
                 , pasl1.primary_vendor_item
            FROM   poz_supplier_sites_v      pssv1
                 , poz_suppliers_v           psv1
                 , po_approved_supplier_list pasl1
                 , PO_ASL_STATUSES           pas
            WHERE  1 = 1
            AND    (
                     pssv1.attribute1 IS NULL
                     OR pssv1.attribute1 <> 'Y' )
                   --and pssv1.PURCHASING_SITE_FLAG='Y'
            AND    pssv1.vendor_id      = psv1.vendor_id
            AND    pasl1.vendor_id      = psv1.vendor_id
            AND    pasl1.vendor_site_id = pssv1.vendor_site_id
            and    pasl1.asl_status_id  = pas.status_id )
   , customer_code AS
     (
            SELECT
                   inventory_item_id
                 , organization_id
                 , attribute_char2 ownership_customer_code
                 , (
                                   SELECT DISTINCT
                                                   c.description
                                   FROM            fnd_flex_value_sets a
                                                 , fnd_flex_values     b
                                                 , fnd_flex_values_tl  c
                                   WHERE           a.flex_value_set_id   = b.flex_value_set_id
                                   AND             b.flex_value_id       = c.flex_value_id
                                   AND             enabled_flag          = 'Y'
                                   AND             a.flex_value_set_name = 'KCO Brand Owner'
                                   AND             b.flex_value          = attribute_char2
                                   AND             ROWNUM                = 1 ) ownership_customer
            FROM   ego_item_eff_b
            WHERE  context_code = 'IngredientDetails' )
   , wms_attributes AS
     (
            SELECT
                   eieb.attribute_number14 shelf_life_days_on_receipt
                 , eieb.attribute_number1  vendor_shelf_life
                 , decode(eieb.attribute_char11
                        , 'N', 'Pallet'
                        , 'Bulk') receiving_configuration
                 , organization_id
                 , inventory_item_id
            FROM   ego_item_eff_b eieb
            WHERE  1            = 1
            AND    context_code = 'WMS Attributes' )
   , msc_planning AS
     (
            select
                   *
            from   (
                                   select distinct
                                                   mis.RANK
                                                 , mis.ALLOCATION_PERCENT
                                                 , mis.VENDOR_NAME
                                                 , mis.VENDOR_SITE_CODE
                                                 , mis.ORGANIZATION_CODE
                                                 , (
                                                          select
                                                                 msis.processing_lead_time
                                                          from   msc_item_suppliers msis
                                                          where  1                     =1
                                                          and    mis.plan_id           = msis.plan_id
                                                          AND    mis.inventory_item_id = msis.inventory_item_id
                                                          AND    mis.vendor_id         = msis.supplier_id
                                                          AND    mis.vendor_site_id    = msis.supplier_site_id ) FIXED_LEAD_TIME
                                                 ,
                                                   case
                                                   when
                                                     mis.RANK                  ='1'
                                                     and mis.ALLOCATION_PERCENT=100
                                                   THEN
                                                     'Yes'
                                                   ELSE
                                                     'No'
                                                   end primary_supplier
                                                 , msi.item_name
                                   from            MSC_ITEM_SOURCING_V mis
                                                 , msc_system_items_v  msi
                                   where           1                     =1 --mis.inventory_item_id=11141
                                   and             mis.SOURCE_TYPE       ='3'
                                   and             mis.inventory_item_id = msi.inventory_item_id
                                   and             mis.organization_id   =msi.ORGANIZATION_ID
                                   and             mis.plan_id           = msi.plan_id )
            where  1=1
            and    FIXED_LEAD_TIME is not null )
SELECT DISTINCT
                esiv.item_number
              , esiv.description
              , psv.vendor_name
              , ect.category_name
              , pssv.vendor_site_code v1
              ,
                --psv.segment1 vendor_number,
                pv.pv_number        vendor_number
              , pv.pv_supllier_site vendor_site_code
              , pv.pv_supplier_status
              , esiv.inventory_item_status_code item_status
              , pv.pv_city
              , pv.pv_state
              , pv.pv_country
              , pv.primary_vendor_item pv_customer_code
              , pasl.disable_flag
              , pm.pm_number
              ,
                --ss.pm_vendor_name,
                pm.pm_city
              , pm.pm_state
              , pm.pm_country
              , pm.pm_supllier_site
              , pm.pm_supplier_status
              , pm.primary_vendor_item pm_customer_code
              , ecb.attribute1         purchasing_planner
              , pasl.attribute_number1 primary_units_per_pallet
              , paa.min_order_qty
              , paa.fixed_lot_multiple
              , esiv.shelf_life_days cm_shelf_life
              , (
                       SELECT
                              LISTAGG(DISTINCT pssv1.name, ', ') WITHIN GROUP( ORDER BY pssv1.name )
                       FROM   poz_all_supplier_contacts_v pssv1
                            , poz_supplier_address_v      psav
                            , poz_supplier_contacts       psc
                       WHERE  pssv1.sup_party_id   = psv.party_id
                       AND    psav.party_id        = pssv1.sup_party_id
                       AND    psav.party_site_id   = pssv.party_site_id
                       AND    psav.party_site_name = pssv.party_site_name
                       AND    psav.party_site_id   = psc.party_site_id
                       AND    pssv1.per_party_id   = psc.per_party_id
                       AND    pssv1.attribute2     = 'YES'
                       --and rownum=1
                ) pv_cm_sales_rep
              , (
                       SELECT
                              LISTAGG(DISTINCT hoc.job_title, ', ') WITHIN GROUP( ORDER BY hoc.job_title )
                       FROM   poz_all_supplier_contacts_v pssv1
                            , poz_supplier_address_v      psav
                            , hz_org_contacts             hoc
                            , poz_supplier_contacts       psc
                       WHERE  pssv1.sup_party_id    = psv.party_id
                       AND    psav.party_id         = pssv1.sup_party_id
                       AND    psav.party_site_id    = pssv.party_site_id
                       AND    psav.party_site_name  = pssv.party_site_name
                       AND    pssv1.attribute2      = 'YES'
                       AND    pssv1.relationship_id = hoc.party_relationship_id
                       AND    psav.party_site_id    = psc.party_site_id
                       AND    pssv1.per_party_id    = psc.per_party_id
                       AND    pssv1.email_address IS NOT NULL
                       --and rownum=1
                ) sales_rep_title
              , (
                       SELECT
                              LISTAGG(DISTINCT pssv1.email_address, ', ') WITHIN GROUP( ORDER BY pssv1.email_address )
                       FROM   poz_all_supplier_contacts_v pssv1
                            , poz_supplier_address_v      psav
                            , poz_supplier_contacts       psc
                       WHERE  pssv1.sup_party_id   = psv.party_id
                       AND    psav.party_id        = pssv1.sup_party_id
                       AND    psav.party_site_name = pssv.party_site_name
                       AND    psav.party_site_id   = pssv.party_site_id
                       AND    pssv1.attribute2     = 'YES'
                       AND    pssv1.email_address IS NOT NULL
                       AND    psav.party_site_id = psc.party_site_id
                       AND    pssv1.per_party_id = psc.per_party_id
                       --and rownum=1
                ) sales_rep_email
              , (
                       SELECT
                              LISTAGG(DISTINCT
                              CASE
                              WHEN
                                pssv1.phone_country_code IS NOT NULL
                              THEN
                                '+'
                                ||pssv1.phone_country_code
                                ||' '
                                ||pssv1.phone_area_code
                                ||'-'
                                ||pssv1.phone_number
                              ELSE
                                pssv1.phone_number
                              END
                              ||', ') WITHIN GROUP( ORDER BY pssv1.phone_country_code
                              ||''
                              ||pssv1.phone_area_code
                              ||'-'
                              ||pssv1.phone_number )
                       FROM   poz_all_supplier_contacts_v pssv1
                            , poz_supplier_address_v      psav
                            , poz_supplier_contacts       psc
                       WHERE  pssv1.sup_party_id   = psv.party_id
                       AND    psav.party_id        = pssv1.sup_party_id
                       AND    psav.party_site_name = pssv.party_site_name
                       AND    psav.party_site_id   = pssv.party_site_id
                       AND    pssv1.attribute2     = 'YES'
                       AND    psav.party_site_id   = psc.party_site_id
                       AND    pssv1.per_party_id   = psc.per_party_id
                       AND    pssv1.phone_number IS NOT NULL
                       --and pssv1.PHONE_COUNTRY_CODE is not null
                       --and rownum=1
                ) sales_rep_phone
              , pha.segment1 blanket_po
              , pha.document_status blanket_status
              , pla.line_num blanket_line_num
              , (
                       SELECT
                              ep.ownership_customer_code
                       FROM   customer_code ep
                       WHERE  1                           = 1
                       AND    esiv.inventory_item_id      = ep.inventory_item_id
                       AND    pasl.owning_organization_id = ep.organization_id
                       AND    ROWNUM                      = 1 ) ownership_customer_code
              , (
                       SELECT
                              ep.ownership_customer
                       FROM   customer_code ep
                       WHERE  1                           = 1
                       AND    esiv.inventory_item_id      = ep.inventory_item_id
                       AND    pasl.owning_organization_id = ep.organization_id
                       AND    ROWNUM                      = 1 ) ownership_customer
              , (
                       SELECT
                              ep.vendor_shelf_life
                       FROM   wms_attributes ep
                       WHERE  1                           = 1
                       AND    esiv.inventory_item_id      = ep.inventory_item_id
                       AND    pasl.owning_organization_id = ep.organization_id
                       AND    ep.vendor_shelf_life IS NOT NULL
                       AND    ROWNUM = 1 ) vendor_shelf_life
              , (
                       SELECT
                              ep.shelf_life_days_on_receipt
                       FROM   wms_attributes ep
                       WHERE  1                           = 1
                       AND    esiv.inventory_item_id      = ep.inventory_item_id
                       AND    pasl.owning_organization_id = ep.organization_id
                       AND    ep.shelf_life_days_on_receipt IS NOT NULL
                       AND    ROWNUM = 1 ) shelf_life_days_on_receipt
              , (
                       SELECT
                              ep.receiving_configuration
                       FROM   wms_attributes ep
                       WHERE  1                           = 1
                       AND    esiv.inventory_item_id      = ep.inventory_item_id
                       AND    pasl.owning_organization_id = ep.organization_id
                       AND    ep.shelf_life_days_on_receipt IS NOT NULL
                       AND    ROWNUM = 1 ) receiving_configuration
              , m_plan.organization_code organization_name
              , m_plan.fixed_lead_time lead_time
              , m_plan.primary_supplier
              , pasl.vendor_site_id
              , pasl.primary_vendor_item customer_code1
              ,
                case
                when
                  m_plan.organization_code is not null
                then
                  (
                         SELECT
                                LISTAGG(distinct location_name, ', ') WITHIN GROUP (ORDER BY location_name)
                         FROM   po_asl_attributes asa
                         JOIN   inv_org_parameters mp
                         ON     asa.using_organization_id = mp.organization_id
                         JOIN   hr_all_organization_units_f haou
                         ON     mp.organization_id = haou.organization_id
                         JOIN   hr_locations hl
                         on     haou.location_id = hl.location_id
                         WHERE  asa.asl_id       = pasl.asl_id )
                else
                  null
                end ASL_Ship_to_Org
FROM            po_approved_supplier_list pasl
              , poz_suppliers_v           psv
              , poz_supplier_sites_v      pssv
              , egp_system_items_vl       esiv
              , egp_item_categories       eic
              , egp_categories_tl         ect
              , egp_categories_b          ecb
              , po_asl_attributes         paa
              , po_asl_documents          pad
              , po_headers_all            pha
              , po_lines_all              pla
              , msc_planning              m_plan
              , pv_sites                  pv
              , pm_sites                  pm
WHERE           1                           = 1
AND             pasl.vendor_id              = psv.vendor_id
AND             pasl.vendor_site_id         = pssv.vendor_site_id
AND             psv.vendor_id               = pssv.vendor_id
AND             pasl.item_id                = esiv.inventory_item_id
AND             pasl.owning_organization_id = esiv.organization_id
AND             esiv.inventory_item_id      = eic.inventory_item_id
AND             esiv.organization_id        = eic.organization_id
AND             eic.category_id             = ect.category_id
AND             eic.category_id             = ecb.category_id
AND             ect.language                = 'US'
AND             pasl.asl_id                 = paa.asl_id
AND             paa.vendor_id               = psv.vendor_id
AND             paa.vendor_site_id          = pssv.vendor_site_id
AND             paa.item_id                 = esiv.inventory_item_id
AND             pasl.asl_id                 = pad.asl_id (             +)
AND             pad.document_header_id      = pha.po_header_id (       +)
AND             pad.document_line_id        = pla.po_line_id (         +)
AND             pha.po_header_id            = pla.po_header_id (       +)
AND             esiv.item_number            = m_plan.item_name (       +)
AND             psv.vendor_name             = m_plan.vendor_name (     +)
AND             pssv.vendor_site_code       = m_plan.vendor_site_code (+)
                --and esiv.item_number='405-4000'
AND             category_content_code     = 'ITEM_ONLY'
AND             paa.using_organization_id = - 1
AND             esiv.inventory_item_id    = pv.item_id
AND             psv.vendor_id             = pv.vendor_id
AND             pssv.vendor_site_id       = pv.vendor_site_id
AND             psv.vendor_id             = pm.vendor_id
AND             esiv.inventory_item_id    = pm.item_id
AND             (
                  (
                    m_plan.organization_code ) IN ( :p_organization_code )
                  OR coalesce(:p_organization_code, NULL) IS NULL )
AND             (
                  (
                    esiv.item_number ) IN ( :p_item_number )
                  OR coalesce(:p_item_number, NULL) IS NULL )
AND             (
                  (
                    psv.vendor_name ) IN ( :p_vendor_name )
                  OR coalesce(:p_vendor_name, NULL) IS NULL )
                --and  nvl(pssv.attribute1,'X')<>'Y'
ORDER BY        esiv.item_number
              ,
    psv.vendor_name