-- ============================================================
-- REPORT  : Sales Orders Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 884.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ORG_NAMES AS
     (
            SELECT
                   IOP.ORGANIZATION_ID
                 , HOUF.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE
                 , HOUF.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE
                 , HOUF.LANGUAGE             AS LANGUAGE
                 , HOUF.NAME                 AS NAME
                 , IOP.ORGANIZATION_CODE
                 , IOP.ORGANIZATION_CODE
                   ||' - '
                   ||HOUF.NAME                CODE_NAME
            FROM   INV_ORG_PARAMETERS         IOP
                 , HR_ORGANIZATION_UNITS_F_TL HOUF
            WHERE  IOP.ORGANIZATION_ID = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')     = HOUF.LANGUAGE(       +)
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+)
            AND    (
                     IOP.organization_code
                     ||' - '
                     ||HOUF.name IN ( :p_org_name )
                     OR least(:p_org_name) IS NULL ) )
SELECT
         item_number
		 , dfla.CANCELED_QTY
		 , dfla.actual_ship_date
		 , ICV.ITEM_CLASS_CODE
FROM     egp_system_items_b    esiv
       , ORG_NAMES             iop
       , DOO_FULFILL_LINES_ALL DFLA
       , doo_headers_all       dha
       , egp_item_classes_vl   ICV
WHERE    iop.CODE_NAME              = (:p_org_name)
AND      esiv.organization_id       = iop.organization_id
AND      dfla.inventory_item_id     = esiv.inventory_item_id
AND      dfla.fulfill_org_id        = esiv.organization_id
AND      ICV.ITEM_CLASS_CODE        ='Finished_Good'
AND      esiv.item_catalog_group_id = icv.item_class_id
AND      dha.header_id              = dfla.header_id
and      dha.submitted_flag         ='Y'
AND      dfla.actual_ship_date IS NULL
and      dfla.CANCELED_QTY is null
AND      item_number='201-056806'
-- group by item_number
order by 1