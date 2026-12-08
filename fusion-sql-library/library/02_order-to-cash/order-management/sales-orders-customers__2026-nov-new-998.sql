-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 998.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**=======================================****=====================================================*
|                        Sugar Exports Credit Report                                  |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                         		 |
|---------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |--------------------------------------------------------|
| 04 Jun 2026    		| Samuel            | Creation of the report as per the specification document	 |
| 23 Jul 2026    		| Satyanarayana     | Bug fixes and high level issues	 |
**======================================****======================================================**/
WITH master AS
     (
            SELECT
                   master_organization_id
            FROM   inv_org_parameters
            WHERE  master_organization_id=organization_id )
   , returned_fulfill_lines AS
     (
                     SELECT DISTINCT
                                     dcr.doc_id
                                   , dcr.DOC_SUBLINE_ID      AS original_fulfill_line_id
                     FROM            doo_document_references dcr
                     WHERE           dcr.DOC_REF_TYPE = 'ORIGINAL_SALES_ORDER' )
   , shipto AS
     (
               SELECT
                         ship_site.party_site_id
                       , ship_party.party_name
                       , hca.account_number
                       , ship_party.party_number
                       , hcsu.site_use_id
                       , hcsu.cust_acct_site_id
                       , ship_site.party_site_name AS ship_to_site_name
                       , ship_site.party_site_number
                       , ship_loc.address1    AS ship_to_address1
                       , ship_loc.address2    AS ship_to_address2
                       , ship_loc.address3    AS ship_to_address3
                       , ship_loc.city        AS ship_to_city
                       , ship_loc.state       AS ship_to_state
                       , ship_loc.postal_code AS ship_to_postal_code
                       , ship_loc.country
                       , hcsu.attribute3  AS region_name
                       , hcsu.attribute16 AS sales_channel
               FROM      hz_party_sites   ship_site
               JOIN      hz_parties ship_party
               ON        ship_party.party_id = ship_site.party_id
               JOIN      hz_cust_accounts hca
               ON        ship_party.party_id = hca.party_id
               LEFT JOIN hz_locations ship_loc
               ON        ship_loc.location_id = ship_site.location_id
               JOIN      hz_cust_acct_sites_all hcas
               ON        hca.cust_account_id = hcas.cust_account_id
               AND       hcas.party_site_id  = ship_site.party_site_id
               JOIN      hz_cust_site_uses_all hcsu
               ON        hcsu.cust_acct_site_id = hcas.cust_acct_site_id
               AND       hcsu.site_use_code     = 'SHIP_TO' )
SELECT
       su.ship_from
     , su.order_number
       -- , TO_CHAR(MAX(su.date_shipped),'MM/DD/YYYY') date_shipped
	   , su.date_shipped
     , su.customer_name
     , su.country
     , su.SOURCE_DOCUMENT_TYPE_CODE
     , su.shipped_qty
     , su.address_use_type

       -- , SUM(su.sum_of_ing_sugar) sum_of_total_sugar
FROM   (
              SELECT
                     iop.organization_code AS ship_from
                   , dha.order_number
                   , dfla.FULFILLMENT_DATE AS date_shipped
                   , shipto.party_name     AS customer_name
                   , shipto.country
                   , dha.SOURCE_DOCUMENT_TYPE_CODE
                   , dfla.shipped_qty
                   , doa.address_use_type
                     -- , ing_comp.COMPONENT_QUANTITY * frm_comp.COMPONENT_QUANTITY * cu_comp.COMPONENT_QUANTITY AS sum_of_ing_sugar
                     ------------
              FROM   doo_headers_all       dha
                   , doo_lines_all         dla
                   , doo_fulfill_lines_all dfla
                   , doo_order_addresses   doa
                   , shipto                shipto
                   , inv_org_parameters    iop
                   , egp_system_items_v    esiv
                     -- , master                mas
                     -- , EGP_STRUCTURES_B      main_bs
                     -- , EGP_SYSTEM_ITEMS_VL   main_item
                     -- , EGP_COMPONENTS_B      cu_comp
                     -- , EGP_SYSTEM_ITEMS_VL   cu_item
                     -- , EGP_STRUCTURES_B      cu_bs
                     -- , EGP_COMPONENTS_B      frm_comp
                     -- , EGP_SYSTEM_ITEMS_VL   frm_item
                     -- , EGP_STRUCTURES_B      frm_bs
                     -- , EGP_COMPONENTS_B      ing_comp
                     -- , EGP_SYSTEM_ITEMS_VL   ing_item
                     -- , EGP_ITEM_CATEGORIES   eic
                     -- , EGP_CATEGORY_SETS_TL  ecst
                     -- , EGP_CATEGORIES_TL     ect
              WHERE  1                    = 1
              AND    dha.header_id        = dla.header_id
              AND    dla.line_id          = dfla.line_id
              AND    dha.header_id        = doa.header_id
              AND    doa.party_site_id    = shipto.party_site_id(+)
              AND    doa.address_use_type = 'SHIP_TO'
              -- AND    dfla.shipped_qty IS NOT NULL
              AND    iop.organization_id    = dfla.FULFILL_ORG_ID
              AND    esiv.inventory_item_id = dfla.inventory_item_id
              AND    esiv.organization_id   = dfla.fulfill_org_id
              AND    dha.submitted_flag     ='Y'
                     -- AND    dha.STATUS_CODE IN ('OPEN'
                     -- , 'CLOSED'
                     -- , 'AWAIT_BILLING')
                     -- and    dfla.status_code IN ('SHIPPED'
                     -- , 'CLOSED')
              AND    nvl(dha.SOURCE_DOCUMENT_TYPE_CODE,'SO')='SO'
              -- AND    dha.order_number                       ='60035229'
              -- AND    (
              -- COALESCE(:P_ORDER_NUMBER, NULL) IS NULL
              -- OR dha.order_number IN (:P_ORDER_NUMBER) )
              -- AND    (
              -- TRUNC(dfla.FULFILLMENT_DATE) >= TRUNC(:P_DATE_SHIPPED_FROM))
              -- AND    (
              -- TRUNC(dfla.FULFILLMENT_DATE) <= TRUNC(:P_DATE_SHIPPED_TO))
              /*  AND    (
              shipto.country != 'US'
              OR EXISTS
              (
              SELECT
              1
              FROM   fnd_lookup_values flv
              WHERE  flv.LOOKUP_TYPE                       = 'CUST_INTERIM_STOP_SUGAR_EXPORT'
              AND    flv.ENABLED_FLAG                      = 'Y'
              AND    NVL(flv.END_DATE_ACTIVE, SYSDATE + 1) > SYSDATE
              AND    flv.LANGUAGE                          = USERENV('LANG')
              AND    flv.LOOKUP_CODE                       = shipto.party_site_number ) )
              -- AND dha.order_number                    = '60020050' -- in  ('8003124','8003294','8003621','3791528','8003421','8003564')
              AND    NOT EXISTS
              (
              SELECT
              1
              FROM   returned_fulfill_lines rfl
              WHERE  1                            = 1
              and    rfl.doc_id                   = to_char(dha.header_id)
              AND    rfl.original_fulfill_line_id = to_char(dfla.fulfill_line_id) )
              AND    main_item.INVENTORY_ITEM_ID      = esiv.inventory_item_id
              AND    main_item.ORGANIZATION_ID        = esiv.organization_id
              AND    TO_NUMBER(main_bs.PK1_VALUE)     = main_item.INVENTORY_ITEM_ID
              AND    main_bs.ALTERNATE_BOM_DESIGNATOR = 'Primary'
              AND    main_bs.EFFECTIVITY_CONTROL      = 1
              AND    TO_NUMBER(main_bs.PK2_VALUE)     =
              CASE
              WHEN
              EXISTS
              (
              SELECT
              1
              FROM   EGP_STRUCTURES_B x
              WHERE  TO_NUMBER(x.PK1_VALUE)         = main_item.INVENTORY_ITEM_ID
              AND TO_NUMBER(x.PK2_VALUE)     = main_item.ORGANIZATION_ID
              AND x.ALTERNATE_BOM_DESIGNATOR = 'Primary'
              AND x.EFFECTIVITY_CONTROL      = 1 )
              THEN
              main_item.ORGANIZATION_ID
              ELSE
              mas.master_organization_id
              END
              AND    cu_comp.BILL_SEQUENCE_ID               = main_bs.COMMON_BILL_SEQUENCE_ID
              AND    TO_NUMBER(cu_comp.PK1_VALUE)           = cu_item.INVENTORY_ITEM_ID
              AND    TO_NUMBER(cu_comp.PK2_VALUE)           = mas.master_organization_id --cu_item.ORGANIZATION_ID
              AND    cu_comp.EFFECTIVITY_DATE               <= SYSDATE
              AND    NVL(cu_comp.DISABLE_DATE, SYSDATE + 1) > SYSDATE
              AND    cu_item.ITEM_TYPE                      = 'CU'
              AND    cu_item.ITEM_CLASS_CODE                = 'Finished_Good'
              AND    TO_NUMBER(cu_bs.PK1_VALUE)             = cu_item.INVENTORY_ITEM_ID
              -- AND TO_NUMBER(cu_bs.PK2_VALUE)          = cu_item.ORGANIZATION_ID
              AND    cu_bs.ALTERNATE_BOM_DESIGNATOR = 'Primary'
              AND    cu_bs.EFFECTIVITY_CONTROL      = 1
              AND    TO_NUMBER(cu_bs.PK2_VALUE)     =
              CASE
              WHEN
              EXISTS
              (
              SELECT
              1
              FROM   EGP_STRUCTURES_B x
              WHERE  TO_NUMBER(x.PK1_VALUE)         = cu_item.INVENTORY_ITEM_ID
              AND TO_NUMBER(x.PK2_VALUE)     = cu_item.ORGANIZATION_ID
              AND x.ALTERNATE_BOM_DESIGNATOR = 'Primary'
              AND x.EFFECTIVITY_CONTROL      = 1 )
              THEN
              cu_item.ORGANIZATION_ID
              ELSE
              mas.master_organization_id
              END
              AND    frm_comp.BILL_SEQUENCE_ID               = cu_bs.COMMON_BILL_SEQUENCE_ID
              AND    TO_NUMBER(frm_comp.PK1_VALUE)           = frm_item.INVENTORY_ITEM_ID
              AND    TO_NUMBER(frm_comp.PK2_VALUE)           = mas.master_organization_id --frm_item.ORGANIZATION_ID
              AND    frm_comp.EFFECTIVITY_DATE               <= SYSDATE
              AND    NVL(frm_comp.DISABLE_DATE, SYSDATE + 1) > SYSDATE
              AND    frm_item.ITEM_TYPE                      = 'ORA_ITEM_TYPE_FORMULA'
              AND    frm_item.ITEM_CLASS_CODE                = 'Formula'
              AND    TO_NUMBER(frm_bs.PK1_VALUE)             = frm_item.INVENTORY_ITEM_ID
              AND    TO_NUMBER(frm_bs.PK2_VALUE)             = mas.master_organization_id --frm_item.ORGANIZATION_ID
              AND    frm_bs.ALTERNATE_BOM_DESIGNATOR         = 'Primary'
              AND    frm_bs.EFFECTIVITY_CONTROL              = 1
              AND    ing_comp.BILL_SEQUENCE_ID               = frm_bs.COMMON_BILL_SEQUENCE_ID
              AND    TO_NUMBER(ing_comp.PK1_VALUE)           = ing_item.INVENTORY_ITEM_ID
              AND    TO_NUMBER(ing_comp.PK2_VALUE)           = mas.master_organization_id --ing_item.ORGANIZATION_ID
              AND    ing_item.ORGANIZATION_ID                = mas.master_organization_id
              AND    ing_comp.EFFECTIVITY_DATE               <= SYSDATE
              AND    NVL(ing_comp.DISABLE_DATE, SYSDATE + 1) > SYSDATE
              AND    ing_item.ITEM_TYPE                      = 'ING'
              AND    ing_item.ITEM_CLASS_CODE                = 'Ingredient'
              -- ── L4: Category filter – Sugar ──────────────────────────
              AND    eic.INVENTORY_ITEM_ID  = ing_item.INVENTORY_ITEM_ID
              AND    eic.ORGANIZATION_ID    = ing_item.ORGANIZATION_ID
              AND    ecst.CATEGORY_SET_ID   = eic.CATEGORY_SET_ID
              AND    ecst.LANGUAGE          = USERENV('LANG')
              AND    ect.CATEGORY_ID        = eic.CATEGORY_ID
              AND    ect.LANGUAGE           = USERENV('LANG')
              AND    ecst.CATEGORY_SET_NAME = 'Enterprise Product Catalog'
              AND    ect.CATEGORY_NAME      = 'Sugar' */
       ) su
       /* GROUP BY su.ship_from
       , su.order_number
       ,
       --su.date_shipped,
       su.customer_name
       , su.country
       ORDER BY su.order_number
       ,
       -- dfla.FULFILLMENT_DATE,
       su.ship_from */