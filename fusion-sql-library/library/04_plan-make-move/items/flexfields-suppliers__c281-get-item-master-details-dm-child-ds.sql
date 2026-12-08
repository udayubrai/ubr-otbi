-- ============================================================
-- REPORT  : Flexfields Suppliers (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_ASSOCIATIONS, EGO_ITEM_EFF_B, EGO_VERSIONS_B, EGP_ITEM_CLASSES_B_V, EGP_ITEM_CLASSES_TL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_FROM_DATE, :P_ORG, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : C281- Get Item Master Details DM-child DS.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    DISTINCT '1'                             key,
    esiv.dimension_uom_code,
    esiv.hazardous_material_flag,
    eict.item_class_name,
    esiv.description                item_description,
    esiv.item_number,
    eisv.inventory_item_status_name item_status,
    psav.party_site_name            address_name,
    psav.party_site_name            site_number,
    eia.primary_flag,
    psv.party_id                    supplier_id,
    psv.vendor_name                 supplier_name,
    eia.status_code                 association_status,
    cat_tab.brand,
    cat_tab.master_cat,
    cat_tab.sub_cat,
    cat_tab.subsub_cat,
    cust_tab.custom_code_type,
    cust_tab.custom_code,
    cust_tab.destination_country,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimheight,
    dim_tab.mddimheight)            mddimheight,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimlength,
    dim_tab.mddimlength)            mddimlength,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimmduomforweight,
    dim_tab.mddimmduomforweight)    mddimmduomforweight,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimpacktype,
    dim_tab.mddimpacktype)          mddimpacktype,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimquantity,
    dim_tab.mddimquantity)          mddimquantity,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimunitvolume,
    dim_tab.mddimunitvolume)        mddimunitvolume,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimunitweight,
    dim_tab.mddimunitweight)        mddimunitweight,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimuomfordimension,
    dim_tab.mddimuomfordimension)   mddimuomfordimension,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimuomforvolume,
    dim_tab.mddimuomforvolume)      mddimuomforvolume,
    decode(dim_tab.gtinnumber,
    NULL,
    dimen_tab.mddimwidth,
    dim_tab.mddimwidth)             mddimwidth,
    decode(dim_tab.gtinnumber,
    NULL,
    esiv.item_number,
    dim_tab.gtinnumber )            gtinnumber,
    dim_tab.height,
    dim_tab.lengths,
    dim_tab.mduomforvolume,
    dim_tab.mduomforweight,
    dim_tab.tiersperpallet,
    dim_tab.unitvolume,
    dim_tab.unitweight,
    dim_tab.uomfordimension,
    dim_tab.width,
    pack_tab.consumper_pack_type,
    pack_tab.fscindicator,
    null                            regional_pack_type,
    source_tab.metaldetectionrequired,
    wms_tab.conveyableflag,
    wms_tab.fragileindicator,
    wms_tab.plushindicator,
    wms_tab.productexpirationdays,
    iop.organization_code,
    esiv.primary_uom_code,
    esiv.unit_height,
    esiv.unit_length,
    esiv.unit_volume,
    esiv.unit_weight,
    esiv.unit_width,
    flv.meaning                     user_item_type,
    iumtv.unit_of_measure           volume_uom_code,
    iumtw.unit_of_measure           weight_uom_code,
 -----------------------new columns added ------
    wms_tab.lpnpertier,
    wms_tab.tierperpallet,
    pack_tab.regional_pack_indicator,
    dim_tab.gtin_volume_quantity,
    dim_tab.gtin_weight_quantity,
    esib1.item_number               component_item_number,
    ecb.component_quantity          component_item_qty,
    esiv.item_number                fg_item_number,
    DECODE(eia.primary_flag, 'Y', 'true', 'false')    association_primary_flag,
    DECODE(eia.status_code, '1', 'Active', 'Inactive')   site_association_status,
    null                            vendor_site_code,
    hps.party_site_number,
    new_item.attribute_char3        base_item_value,
    upc.attribute_char2             item_upc
FROM
    egp_system_items_v      esiv,
    inv_org_parameters      iop,
    egp_item_classes_b_v    eic,
    egp_item_classes_tl     eict,
    egp_item_status_vl      eisv,
    ego_item_associations   eia,
    poz_suppliers_v         psv,
    hz_party_sites          hps,
    fnd_lookup_values       flv,
 --poz_supplier_sites_v pssv,
    poz_supplier_address_v  psav,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char6 brand,
            attribute_char1 master_cat,
            attribute_char2 sub_cat,
            attribute_char3 subsub_cat
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Category'
            AND change_line_id = -1
            AND version_id = -1 UNION
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char6 brand,
            attribute_char1 master_cat,
            attribute_char2 sub_cat,
            attribute_char3 subsub_cat
        FROM
            ego_item_eff_b eieb,
            ego_versions_b egvb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Category'
            AND egvb.version_id = eieb.version_id
            AND egvb.change_line_id = eieb.change_line_id
            AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
            sysdate-1)
            AND nvl(egvb.end_effectivity_date,
            sysdate+1)
            AND egvb.status_code = 'COMPLETED'
    )              cat_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char3 custom_code_type,
            attribute_char4 custom_code,
            attribute_char2 destination_country
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Customs_Info'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_char3 custom_code_type,
                attribute_char4 custom_code,
                attribute_char2 destination_country
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code = 'MD_Customs_Info'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              cust_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_number5  mddimheight,
            attribute_number7  mddimlength,
            attribute_char7    mddimmduomforweight,
            attribute_char2    mddimpacktype,
            attribute_number4  mddimquantity,
            attribute_number8  mddimunitvolume,
            attribute_number9  mddimunitweight,
            attribute_char5    mddimuomfordimension,
            attribute_char6    mddimuomforvolume,
            attribute_number6  mddimwidth,
            attribute_char1    gtinnumber,
            attribute_number12 height,
            attribute_number11 lengths,
            attribute_char9    mduomforvolume,
            attribute_char10   mduomforweight,
            attribute_number17 tiersperpallet,
            attribute_number14 unitvolume,
            attribute_number15 unitweight,
            attribute_char8    uomfordimension,
            attribute_number13 width,
            attribute_number8  gtin_volume_quantity,
            attribute_number9  gtin_weight_quantity
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_GTIN_Dimensions'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_number5  mddimheight,
                attribute_number7  mddimlength,
                attribute_char7    mddimmduomforweight,
                attribute_char2    mddimpacktype,
                attribute_number4  mddimquantity,
                attribute_number8  mddimunitvolume,
                attribute_number9  mddimunitweight,
                attribute_char5    mddimuomfordimension,
                attribute_char6    mddimuomforvolume,
                attribute_number6  mddimwidth,
                attribute_char1    gtinnumber,
                attribute_number12 height,
                attribute_number11 lengths,
                attribute_char9    mduomforvolume,
                attribute_char10   mduomforweight,
                attribute_number17 tiersperpallet,
                attribute_number14 unitvolume,
                attribute_number15 unitweight,
                attribute_char8    uomfordimension,
                attribute_number13 width,
                attribute_number8  gtin_volume_quantity,
                attribute_number9  gtin_weight_quantity
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_GTIN_Dimensions'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              dim_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_number1 mddimsno,
            attribute_char1   mddimpacktype,
            attribute_number2 mddimquantity,
            attribute_number3 mddimheight,
            attribute_number4 mddimwidth,
            attribute_number5 mddimlength,
            attribute_char2   mddimuomfordimension,
            attribute_number6 mddimunitvolume,
            attribute_char3   mddimuomforvolume,
            attribute_number7 mddimunitweight,
            attribute_char4   mddimmduomforweight
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Dimensions'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_number1 mddimsno,
                attribute_char1   mddimpacktype,
                attribute_number2 mddimquantity,
                attribute_number3 mddimheight,
                attribute_number4 mddimwidth,
                attribute_number5 mddimlength,
                attribute_char2   mddimuomfordimension,
                attribute_number6 mddimunitvolume,
                attribute_char3   mddimuomforvolume,
                attribute_number7 mddimunitweight,
                attribute_char4   mddimmduomforweight
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_Dimensions'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              dimen_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char4 consumper_pack_type,
            attribute_char1 fscindicator,
            attribute_char3 regional_pack_indicator
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Packaging_Attributes'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_char4 consumper_pack_type,
                attribute_char1 fscindicator,
                attribute_char3 regional_pack_indicator
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_Packaging_Attributes'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              pack_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char1 metaldetectionrequired
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Sourcing_Packaging_Attributes'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_char1 metaldetectionrequired
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_Sourcing_Packaging_Attributes'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              source_tab,
    (
        SELECT
            inventory_item_id,
            organization_id,
            attribute_char2   conveyableflag,
            attribute_char3   fragileindicator,
            attribute_char1   plushindicator,
            attribute_number1 productexpirationdays,
            attribute_char4   lpnpertier,
            attribute_char5   tierperpallet
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_Additional_WMS_Attributes'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                inventory_item_id,
                organization_id,
                attribute_char2   conveyableflag,
                attribute_char3   fragileindicator,
                attribute_char1   plushindicator,
                attribute_number1 productexpirationdays,
                attribute_char4   lpnpertier,
                attribute_char5   tierperpallet
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_Additional_WMS_Attributes'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              wms_tab,
    (
        SELECT
            attribute_char3,
            inventory_item_id,
            organization_id
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_New_Item_Request_Workflow'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                attribute_char3,
                inventory_item_id,
                organization_id
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_New_Item_Request_Workflow'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              new_item,
    (
        SELECT
            attribute_char2,
            inventory_item_id,
            organization_id
        FROM
            ego_item_eff_b eieb
        WHERE
            1=1
            AND eieb.context_code = 'MD_UPC_Generation'
            AND change_line_id = -1
            AND version_id = -1 UNION
            SELECT
                attribute_char2,
                inventory_item_id,
                organization_id
            FROM
                ego_item_eff_b eieb,
                ego_versions_b egvb
            WHERE
                1=1
                AND eieb.context_code ='MD_UPC_Generation'
                AND egvb.version_id = eieb.version_id
                AND egvb.change_line_id = eieb.change_line_id
                AND trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date,
                sysdate-1)
                AND nvl(egvb.end_effectivity_date,
                sysdate+1)
                AND egvb.status_code = 'COMPLETED'
    )              upc,
    egp_structures_b esb,
    egp_components_b ecb,
    egp_system_items_b esib1,
    inv_units_of_measure_vl iumtv,
    inv_units_of_measure_vl iumtw
WHERE
    1=1
 --and esiv.item_number ='7292016'
 --'27185'
 --and iop.organization_code = 'IMO'
    AND esiv.organization_id = iop.organization_id
    AND esiv.item_catalog_group_id = eic.item_class_id
    AND eic.item_class_id =eict.item_class_id
    AND eict.language = 'US'
    AND flv.lookup_type = 'EGP_ITEM_TYPE'
    AND flv.lookup_code = esiv.item_type
    AND iumtv.uom_code = esiv.volume_uom_code
    AND iumtw.uom_code = esiv.weight_uom_code
    AND esiv.inventory_item_status_code =eisv.inventory_item_status_code(+)
    AND esiv.inventory_item_id = eia.inventory_item_id(+)
    AND esiv.organization_id = eia.organization_id(+)
    AND eia.supplier_id = psv.party_id(+)
 --and psv.vendor_id = pssv.vendor_id(+)
 --and eia.SUPPLIER_SITE_ID = pssv.vendor_site_id(+)
    AND psv.vendor_id = psav.vendor_id(+)
 --and pssv.party_site_id  =  hps.party_site_id (+)
    AND psav.party_site_id = hps.party_site_id (+)
    AND eia.supplier_site_id = psav.party_site_id(+)
    AND esiv.inventory_item_id = cat_tab.inventory_item_id(+)
    AND esiv.organization_id = cat_tab.organization_id(+)
    AND esiv.inventory_item_id = cust_tab.inventory_item_id(+)
    AND esiv.organization_id = cust_tab.organization_id(+)
    AND esiv.inventory_item_id = dim_tab.inventory_item_id(+)
    AND esiv.organization_id = dim_tab.organization_id(+)
    AND esiv.inventory_item_id = dimen_tab.inventory_item_id(+)
    AND esiv.organization_id = dimen_tab.organization_id(+)
    AND esiv.inventory_item_id = pack_tab.inventory_item_id(+)
    AND esiv.organization_id = pack_tab.organization_id(+)
    AND esiv.inventory_item_id = source_tab.inventory_item_id(+)
    AND esiv.organization_id = source_tab.organization_id(+)
    AND esiv.inventory_item_id = wms_tab.inventory_item_id(+)
    AND esiv.organization_id = wms_tab.organization_id(+)
    AND esiv.inventory_item_id = new_item.inventory_item_id(+)
    AND esiv.organization_id = new_item.organization_id(+)
    AND esiv.inventory_item_id = upc.inventory_item_id(+)
    AND esiv.organization_id = upc.organization_id(+)
    AND esiv.inventory_item_id = esb.pk1_value(+)
    AND esb.common_bill_sequence_id=ecb.bill_sequence_id(+)
 --and ecb.BILL_SEQUENCE_ID = '300000029015962'
    AND ecb.pk1_value=esib1.inventory_item_id(+)
    AND esib1.organization_id(+) = esiv.organization_id
    AND esiv.inventory_item_status_code NOT IN ('InProcess',
    'NonTrans',
    'Inactive')
    AND esiv.item_type NOT IN ('EXP',
    'P',
    'STYLE')
    AND iop.organization_code IN (:p_org)
    AND esiv.last_update_date BETWEEN nvl(:p_from_date,
    esiv.last_update_date)
    AND nvl(:p_to_date,
    esiv.last_update_date)