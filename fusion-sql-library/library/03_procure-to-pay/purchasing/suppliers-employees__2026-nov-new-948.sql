-- ============================================================
-- REPORT  : Suppliers Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, INV_UOM_CONVERSIONS, PER_PERSON_NAMES_F_V, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_AGREEMENT_NUMBER, :P_BUYER_ID, :P_SUPPLIER_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 948.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH UOM_Comversion AS
     (
              SELECT
                       from_uom.uom_code AS from_uom_code
                     , from_uom.unit_of_measure AS from_uom_description
                     , from_uom.uom_class AS uom_class
                     , base_uom.uom_code AS primary_uom_code
                     , base_uom.unit_of_measure AS primary_uom_description
                     ,
                       CASE
                       WHEN
                         from_uom.base_uom_flag = 'Y'
                       THEN
                         1
                       ELSE
                         NVL(uc.conversion_rate, 1)
                       END AS conversion_rate_to_primary
              FROM     inv_units_of_measure_vl from_uom
                     , inv_units_of_measure_vl base_uom
                     , inv_uom_conversions uc
              WHERE    base_uom.uom_class = from_uom.uom_class
              AND      base_uom.base_uom_flag = 'Y'
              AND      uc.uom_code( +) = from_uom.uom_code
              AND      uc.inventory_item_id( +) = 0
              AND      NVL(uc.disable_date(+), SYSDATE + 1) > SYSDATE
              ORDER BY from_uom.uom_class
                     , from_uom.uom_code)
   , bpa_headers AS
     (
            SELECT
                   pha.PO_HEADER_ID AS PoHeaderId
                 , pha.SEGMENT1 AS AgreementNumber
                 , pha.PRC_BU_ID AS OrgId
                 , pha.AGENT_ID AS AgentId
                 , pha.VENDOR_ID AS VendorId
                 , pha.VENDOR_SITE_ID AS VendorSiteId
                 , pha.START_DATE AS StartDate
                 , pha.END_DATE AS EndDate
                 , pha.DOCUMENT_STATUS AS HeaderStatus
                 , pha.ATTRIBUTE1 AS AgreementUom
                 , pha.ATTRIBUTE_NUMBER1 AS AgreementQuantity
                 , pha.ATTRIBUTE_NUMBER2 AS ReleasedQuantityHdr
                 , pha.ATTRIBUTE_NUMBER3 AS OpenQuantityHdr
                 , pha.BLANKET_TOTAL_AMOUNT AS AgreementAmount
                 , pha.AMOUNT_RELEASED AS ReleasedAmount
                 , pha.ENCUMBRANCE_REQUIRED_FLAG AS AutoGenerateOrders
                 , pha.ACCEPTANCE_REQUIRED_FLAG AS AutoSubmitApproval
                 , pha.PAY_ON_CODE AS GroupReqLines
                 , ppa.FULL_NAME AS PlannerBuyer
                 , hzp.PARTY_NAME AS SupplierName
                 , apss.VENDOR_SITE_CODE AS SupplierSite
            FROM   PO_HEADERS_ALL pha
                 , PER_PERSON_NAMES_F_V ppa
                 , POZ_SUPPLIERS aps
                 , HZ_PARTIES hzp
                 , POZ_SUPPLIER_SITES_ALL_M apss
            WHERE  pha.AGENT_ID = ppa.PERSON_ID(+)
            AND    ppa.NAME_TYPE(+) = 'GLOBAL'
            AND    TRUNC(SYSDATE) BETWEEN ppa.EFFECTIVE_START_DATE(+) AND ppa.EFFECTIVE_END_DATE(+)
            AND    pha.VENDOR_ID = aps.VENDOR_ID(+)
            AND    aps.PARTY_ID = hzp.PARTY_ID(+)
            AND    pha.VENDOR_SITE_ID = apss.VENDOR_SITE_ID(+)
            AND    pha.TYPE_LOOKUP_CODE = 'BLANKET'
            AND    pha.DOCUMENT_STATUS = 'OPEN'
                   -- and    pha.ATTRIBUTE_NUMBER3 is not null
                   -- AND    pha.PRC_BU_ID = :P_ORG_ID
            AND    (
                     pha.VENDOR_ID IN (:P_SUPPLIER_ID)
                     OR COALESCE(:P_SUPPLIER_ID, NULL) IS NULL )
            AND    (
                     pha.AGENT_ID IN (:P_BUYER_ID)
                     OR COALESCE(:P_BUYER_ID, NULL) IS NULL )
            AND    (
                     pha.SEGMENT1 IN (:P_AGREEMENT_NUMBER)
                     OR COALESCE(:P_AGREEMENT_NUMBER, NULL) IS NULL ) )
   , bpa_lines AS
     (
            SELECT
                   pol.PO_HEADER_ID AS PoHeaderId
                 , pol.PO_LINE_ID AS PoLineId
                 , pol.LINE_NUM AS LineNumber
                 , pol.LINE_START_DATE AS LineStartDate
                 , pol.EXPIRATION_DATE AS LineEndDate
                 , pol.LINE_STATUS AS LineStatus
                 , pol.ITEM_DESCRIPTION AS ItemDescription
                 , pol.UOM_CODE AS AgreementUomLine
                 , pol.QUANTITY_COMMITTED AS AgreementQtyLine
                 , NVL(PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID),0) AS ReleasedQtyLine
                 , (NVL(pol.QUANTITY_COMMITTED, 0) - NVL((PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID)), 0)) AS OpenQtyLine
                 , pol.UNIT_PRICE AS Price
                 , pol.ATTRIBUTE1 AS ShippingMethod
                 , pol.ATTRIBUTE2 AS ShipToOrg
                 , pol.AMOUNT_RELEASED LINE_AMOUNT_RELEASED
                 ,
                   Case
                   WHEN
                     pol.UOM_CODE = ESIV.PRIMARY_UOM_CODE
                   THEN
                     pol.QUANTITY_COMMITTED
                   ELSE
                     pol.QUANTITY_COMMITTED*uc.conversion_rate_to_primary
                   END AS AgreementQtyPrimaryUom
				   , uc.conversion_rate_to_primary
				   , UC.primary_uom_code UC_primary_uom_code
				   , UC.from_uom_code UC_from_uom_code
                 , CAST(NULL AS NUMBER) AS ReleasedQtyPrimaryUom
                 , ESIV.Item_Number AS ItemNumber
                 , ESIV.PRIMARY_UOM_CODE AS ItemPrimaryUom
                 , mcv.CATEGORY_NAME AS CategoryName
            FROM   PO_LINES_ALL pol
                 , EGP_SYSTEM_ITEMS_VL ESIV
                 , PO_SYSTEM_PARAMETERS_ALL POSP
                 , EGP_CATEGORIES_VL mcv
                 , UOM_Comversion UC
            WHERE  1 = 1
            AND    pol.CATEGORY_ID = mcv.CATEGORY_ID(+)
            -- AND    NVL(pol.LINE_STATUS, 'OPEN') != 'FINALLY_CLOSED'
            AND    pol.ITEM_ID = ESIV.INVENTORY_ITEM_ID(+)
            AND    POSP.INVENTORY_ORGANIZATION_ID = ESIV.organization_id
            AND    POL.PRC_BU_ID = POSP.PRC_BU_ID
            AND    ESIV.PRIMARY_UOM_CODE=UC.primary_uom_code(+)
            AND    pol.UOM_CODE = UC.from_uom_code(+)
            AND    pol.UOM_CODE!=ESIV.PRIMARY_UOM_CODE )
SELECT
       *
FROM bpa_lines