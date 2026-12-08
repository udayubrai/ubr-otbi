-- ============================================================
-- REPORT  : Shipments Sales Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 101@2024-09-27_143152 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH load_management_eff as
        (
                SELECT
                        *
                from
                        xxsn_ego_item_eff_b_sync_stg otr
                WHERE
                        context_code          = 'Load Management'
                AND     object_version_number =
                        (
                                SELECT
                                        MAX(object_version_number)
                                FROM
                                        xxsn_ego_item_eff_b_sync_stg inr
                                WHERE
                                        inr.Inventory_Item_Id = otr.INVENTORY_ITEM_ID
                                AND     inr.organization_id   = otr.organization_id
                                AND     inr.context_code      = 'Load Management'
                                AND     inr.attribute_number1 = otr.attribute_number1 ) )
        , product_development_eff as
        (
                SELECT
                        *
                from
                        xxsn_ego_item_eff_b_sync_stg otr
                WHERE
                        context_code          = 'Product Development'
                AND     object_version_number =
                        (
                                SELECT
                                        MAX(object_version_number)
                                FROM
                                        xxsn_ego_item_eff_b_sync_stg inr
                                WHERE
                                        inr.Inventory_Item_Id = otr.INVENTORY_ITEM_ID
                                AND     inr.organization_id   = otr.organization_id
                                AND     inr.context_code      = 'Product Development' ) )
        , compliance_eff as
        (
                SELECT
                        *
                from
                        xxsn_ego_item_eff_b_sync_stg otr
                WHERE
                        context_code          = 'Compliance'
                AND     object_version_number =
                        (
                                SELECT
                                        MAX(object_version_number)
                                FROM
                                        xxsn_ego_item_eff_b_sync_stg inr
                                WHERE
                                        inr.Inventory_Item_Id = otr.INVENTORY_ITEM_ID
                                AND     inr.organization_id   = otr.organization_id
                                AND     inr.context_code      = 'Compliance' ) )
SELECT DISTINCT
        det.delivery_detail_id                               AS delivery_detail_id
        , shp.ancestor_delivery_detail_id                    AS ancestor_delivery_detail_id
        , dh.order_number                                    AS order_number
        , dh.order_type_code                                 AS order_type_code
        , dl.line_number                                     AS line_number
        , wdd.cust_po_number                                 AS cust_po_number
        , hps.party_site_number                              AS ship_to_locn
        , wdd.date_requested                                 AS ship_wnd_start_date
        , NVL(wdd.converted_quantity,wdd.requested_quantity) AS requested_qty
        ,
        --NVL((sum(res.primary_reservation_quantity) over( partition BY (wdd.delivery_detail_id))),0) AS reserved_qty,
        shp.res_qty                                                                                           as reserved_qty
        , ROUND(shp.res_qty/(NVL(lma.attribute_number7,lma_def.attribute_number7) * pda.attribute_number9),2) AS pallet_qty
        , NULL                                                                                                AS mod_pallet_qty
        , ha.attribute_number1                                                                                AS truck_capacity
        , (NVL(lma.attribute_number7,lma_def.attribute_number7) * pda.attribute_number9)                      AS pallet_capacity
        , pda.attribute_number9                                                                               AS units_per_master
        , nvl( shp.pick_number, wdd.attribute1 )                                                              AS pick_number
        , nvl( to_char( shp.ship_date, 'MM/DD/YYYY' ), wdd.attribute_date2 )                                  AS ship_date
        , pick_id
        , NULL AS split_id
        ,
        -- This is needed only for newly generated lines that are created due to split
        nvl( ha.attribute5, 'N' ) AS club_customer_flg
        , ha.account_number
        , nvl( shp.small_parcel_flag, 'N' ) AS small_parcel_flag
        , cmp.attribute_number3             AS carton_weight
        , pda.attribute_number4             AS carton_volume
        , itm.item_number                   AS item_number
        , flef.attribute_char1              as ship_to_code
        , NVL(rp.FLG_PICK_BY_CARTONS,'N')   as flg_pick_by_cartons
FROM
        (
                SELECT
                        column_value AS delivery_detail_id
                FROM
                        TABLE(CAST(p_delv_detail_id_list AS xxsn_ship_line_id_list_type)) ) det
        , xxsn_wsh_delivery_details_sync_stg wdd
        , xxsn_doo_fulfill_lines_sync_stg dfl
        , xxsn_doo_lines_sync_stg dl
        , xxsn_doo_headers_sync_stg dh
        , product_development_eff pda
        , -- Product Development Attributes
        compliance_eff cmp
        , -- Compliance Attributes
        xxsn_inv_shipment_ui_stg shp
        , xxsn_hz_party_sites_sync_stg hps
        , xxsn_hz_cust_accounts_sync_stg ha
        ,
        -- xxsn_hz_cust_acct_sites_sync_stg  hcas,
        xxsn_doo_order_addresses_sync_stg doa
        , xxsn_egp_system_items_b_sync_stg itm
        , XXSN_DOO_FULFILL_LINES_EFF_B_SYNC_STG flef
        , load_management_eff lma
        , -- Load Management Attributes
        load_management_eff lma_def
        , xxsn_retailer_preferences_sync_stg rp
WHERE
        1                            = 1
AND     dh.open_flag                 = 'Y'
AND     dh.status_code               = 'OPEN'
AND     ha.attribute_category        = 'BU_NA'
AND     det.delivery_detail_id       = wdd.delivery_detail_id
AND     dfl.fulfill_line_id          = wdd.source_shipment_id
AND     dfl.open_flag                = 'Y'
AND     flef.fulfill_line_id (+)     = dfl.fulfill_line_id
AND     flef.context_code (   +)     = 'SN_NA_ADD_LN_INFO'
AND     dl.header_id                 = dh.header_id
AND     dl.header_id                 = dfl.header_id
AND     dl.open_flag                 = 'Y'
AND     dl.line_id                   = dfl.line_id
AND     dl.inventory_item_id         = itm.inventory_item_id
AND     dl.inventory_organization_id = itm.organization_id
AND     pda.inventory_item_id(    +)     = dl.inventory_item_id
AND     pda.organization_id(      +)     = dl.inventory_organization_id
AND     cmp.inventory_item_id(    +)     = dfl.inventory_item_id
AND     cmp.organization_id(      +)     = dfl.inventory_organization_id
AND     lma.inventory_item_id(    +)     = dfl.inventory_item_id
AND     lma.organization_id(      +)     = dfl.inventory_organization_id
AND     lma.attribute_number1(    +)     = ha.party_id
AND     lma_def.inventory_item_id(+)     = dfl.inventory_item_id
AND     lma_def.organization_id(  +)     = dfl.inventory_organization_id
AND     lma_def.attribute_number1(+)     = -1
AND     shp.delivery_detail_id(   +)     = wdd.delivery_detail_id
AND     nvl( shp.pick_number, wdd.attribute1 )IS NULL
AND     nvl( shp.status, 'DRAFT' )IN('DRAFT'
                                     ,
                                     --v1.9 - Allow pick generation for unreserved lines created through 'Pick Gen before reservation' flow
                                     'UNRESERVED'
                                     ,
                                     --v1.9 end
                                     'ERROR')
AND     hps.party_site_id                         = wdd.ship_to_party_site_id
AND     doa.header_id(                                +)                          = dh.header_id
AND     doa.address_use_type(                         +)                          = 'BILL_TO'
AND     doa.cust_acct_id                                 = ha.cust_account_id(+)
AND     rp.account_number (                           +) = ha.account_number
ORDER BY
        wdd.cust_po_number
        , hps.party_site_number
        , flef.attribute_char1
        , --Ship to code (Store/DC code)
        -- NAERP-1188
        nvl( to_char( shp.ship_date, 'MM/DD/YYYY' ), wdd.attribute_date2 )
        , --Ship date
        -- NAERP-1188
        nvl( shp.small_parcel_flag, 'N' )
        , round( (shp.res_qty/(NVL(lma.attribute_number7,lma_def.attribute_number7) * pda.attribute_number9)), 2 )DESC