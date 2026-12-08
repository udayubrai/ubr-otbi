-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, INV_UOM_CONVERSIONS, PER_PERSON_NAMES_F_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_AGREEMENT_NUMBER, :P_BUYER_ID, :P_HEADERSTATUS, :P_LINESTATUS, :P_NEW_STATUS, :P_PCT_REM_AMT, :P_PCT_REM_LINE_QTY, :P_PCT_REM_QTY, :P_SUPPLIER_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 968.sql (last saved 2026-11-25)
-- FAMILY  : F265 (variant)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =======================*********=============================================
-- REPORT  : Contract View Report (Blanket Purchase Agreements)
-- CLIENT  : Krusteaz / Continental Mills, Inc.
-- MODULE  : Procurement
-- TABLES  : PO_HEADERS_ALL, PO_LINES_ALL, PO_LINE_LOCATIONS_ALL,POZ_SUPPLIERS, POZ_SUPPLIER_SITES_ALL_M,
--           EGP_SYSTEM_ITEMS_VL, INV_UNITS_OF_MEASURE_VL,PER_PERSON_NAMES_F_V, PO_AGENTS,EGP_CATEGORIES_VL
-- PARAMS  : :P_SUPPLIER_ID, :P_BUYER_ID, :P_AGREEMENT_NUMBER,:P_PCT_REM_QTY, :P_PCT_REM_AMT, :P_ORG_ID
-- VERSION : Oracle Fusion 26A
-- AUTHOR  : Uday Bhaskar (Oracle Fusion 26A Expert)
-- DATE    : 2026-06-09
-- OUTPUT  : HTML, PDF, EXCEL, INETRACTIVE
-- Path    : /Custom/Procurement/Purchasing/Contract View Report
/*************************************************************************
Change History:
************************************************************************
** Ver   Date           Author        Description
** --   --------       -------        -------------------------------
** 1    09/06/26        Uday        Initial Version 1.0
** 2	14/07/26		Uday		Added UOM conversion, Additional Parameter(Status)
**************************************************************************
*/
-- ========================*********============================================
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
                 , NVL(pha.ATTRIBUTE_NUMBER1,0) AS AgreementQuantity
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
                 , NVL(pol.QUANTITY_COMMITTED,0) AS AgreementQtyLine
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
                     nvl(pol.QUANTITY_COMMITTED,0)
                   ELSE
                     pol.QUANTITY_COMMITTED*uc.conversion_rate_to_primary
                   END AS AgreementQtyPrimaryUom
                 ,
                   Case
                   WHEN
                     pol.UOM_CODE = ESIV.PRIMARY_UOM_CODE
                   THEN
                     NVL(PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID),0)
                   ELSE
                     NVL(PO_CORE_S.get_ga_line_quantity_released(pol.PO_LINE_ID),0)*uc.conversion_rate_to_primary
                   END AS ReleasedQtyPrimaryUom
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
            AND    NVL(pol.LINE_STATUS, 'OPEN') != 'FINALLY_CLOSED'
            AND    pol.ITEM_ID = ESIV.INVENTORY_ITEM_ID(+)
            AND    POSP.INVENTORY_ORGANIZATION_ID = ESIV.organization_id
            AND    POL.PRC_BU_ID = POSP.PRC_BU_ID
            AND    ESIV.PRIMARY_UOM_CODE=UC.primary_uom_code(+)
            AND    pol.UOM_CODE = UC.from_uom_code(+) )
   , incomplete_po AS
     (
              SELECT
                       pll.FROM_HEADER_ID AS BpaHeaderId
                     , pll.FROM_LINE_ID AS BpaLineId
                     , LISTAGG(distinct pih.SEGMENT1, ', ') WITHIN GROUP (ORDER BY pih.SEGMENT1) AS IncompletePONumbers
                     , LISTAGG( distinct NVL(pih.DOCUMENT_STATUS,'')
                       ||': '
                       ||NVL( pih.NOTE_TO_VENDOR,'') , ' | ' ) WITHIN GROUP (ORDER BY pih.SEGMENT1) AS PoAgreementErrors
                       ---------
                       -- pll.*
              FROM     PO_LINE_LOCATIONS_ALL pll
                     , PO_HEADERS_ALL pih
              WHERE    pih.PO_HEADER_ID = pll.PO_HEADER_ID
              AND      pll.FROM_HEADER_ID IS NOT NULL
              AND      pih.DOCUMENT_STATUS = 'INCOMPLETE'
              AND      pih.TYPE_LOOKUP_CODE = 'STANDARD'
                       -- AND    pll.FROM_HEADER_ID   = 1011
                       -- AND      pih.PRC_BU_ID = :P_ORG_ID
              GROUP BY pll.FROM_HEADER_ID
                     , pll.FROM_LINE_ID )
   , bpa_analytics AS
     (
            SELECT
                   h.PoHeaderId
                 , h.AgreementNumber
                 , h.PlannerBuyer
                 , h.SupplierName
                 , h.SupplierSite
                 , h.StartDate
                 , h.EndDate
                 , h.HeaderStatus
                 , h.AgreementUom
                 , h.AgreementQuantity
                 , h.ReleasedQuantityHdr
                 , h.OpenQuantityHdr
                 , h.AgreementAmount
                 , h.ReleasedAmount
                 ,
                   CASE
                   WHEN
                     NVL(h.AgreementQuantity, 0) = 0
                   THEN
                     100
                   WHEN
                     NVL(h.OpenQuantityHdr, 0) = 0
                   THEN
                     100
                   ELSE
                     ROUND((NVL(h.OpenQuantityHdr,0) / h.AgreementQuantity) * 100, 2)
                   END AS PctRemainingHdrQty
                 ,
                   CASE
                   WHEN
                     NVL(h.AgreementAmount, 0) = 0
                   THEN
                     100
                   WHEN
                     NVL(h.ReleasedAmount, 0) = 0
                   THEN
                     100
                   ELSE
                     ROUND(((NVL(h.AgreementAmount,0) - NVL(h.ReleasedAmount,0)) / h.AgreementAmount) * 100, 2)
                   END AS PctRemainingHdrAmt
                 , h.AutoGenerateOrders
                 , h.AutoSubmitApproval
                 , h.GroupReqLines
                 , l.PoLineId
                 , l.LineNumber
                 , l.LineStartDate
                 , l.LineEndDate
                 , l.LineStatus
                 , l.ItemNumber
                 , l.ItemDescription
                 , l.CategoryName
                 , l.Price
                 , l.AgreementUomLine
                 , l.AgreementQtyLine
                 , l.ReleasedQtyLine
                 , l.OpenQtyLine
                 , l.ItemPrimaryUom
                 , l.AgreementQtyPrimaryUom
                 , l.ReleasedQtyPrimaryUom
                 , (NVL(l.AgreementQtyPrimaryUom,0) - NVL(l.ReleasedQtyPrimaryUom,0)) AS OpenQtyPrimaryUom
                 , l.ShippingMethod
                 , l.ShipToOrg
                 ,
                   CASE
                   WHEN
                     NVL(l.AgreementQtyLine, 0) = 0
                   THEN
                     NULL
                   ELSE
                     ROUND((NVL(l.OpenQtyLine,0) / l.AgreementQtyLine) * 100, 2)
                   END AS PctRemainingLineQty
                 , RANK() OVER
                               (
                                 PARTITION BY h.PoHeaderId
                                 ORDER BY l.LineNumber ASC
                               )
                   AS LineRank
            FROM   bpa_headers h
                 , bpa_lines l
            WHERE  l.PoHeaderId = h.PoHeaderId
            AND    (
                     H.HeaderStatus IN (:P_HeaderStatus)
                     OR COALESCE(:P_HeaderStatus, NULL) IS NULL )
            AND    (
                     L.LineStatus IN (:P_LineStatus)
                     OR COALESCE(:P_LineStatus, NULL) IS NULL ) )
SELECT
         *
FROM     (
                SELECT
                       CASE
                         -- WHEN
                         -- U.END_DATE<=sysdate
                         -- OR U.Line_End_Date <=sysdate
                         -- or U.OPEN_QUANTITY_HEADER is null
                         -- or U.OPEN_QUANTITY_HEADER is not null
                         -- THEN
                         -- 'ALL'
                       WHEN
                         U.OPEN_QUANTITY_HEADER is not null
                         or U.OPEN_QUANTITY_LINE >0
                       THEN
                         'Open Qty'
                       WHEN
                         U.END_DATE>sysdate
                         OR U.Line_End_Date >sysdate
                       THEN
                         'Active BPA'
                       END New_Status
                     , U.*
                     , sysdate
                FROM   (
                              SELECT
                                     a.PlannerBuyer AS "PLANNER (BUYER)"
                                   , a.AgreementNumber AS "AGREEMENT NUMBER"
                                   , a.SupplierName AS "SUPPLIER NAME"
                                   , a.SupplierSite AS "SUPPLIER SITE"
                                   , a.StartDate AS "START DATE"
                                   , a.EndDate AS END_DATE
                                   , a.HeaderStatus AS "STATUS"
                                   , a.AgreementUom AS "AGREEMENT UOM (HEADER)"
                                   , a.AgreementQuantity AS "AGREEMENT QUANTITY (HEADER)"
                                   ,
                                     CASE
                                     WHEN
                                       a.AgreementQuantity = 0
                                     THEN
                                       NULL
                                     ELSE
                                       a.OpenQuantityHdr
                                     END AS OPEN_QUANTITY_HEADER
                                   , a.ReleasedQuantityHdr AS "RELEASED QUANTITY (HEADER)"
                                   , a.AgreementAmount AS "AGREEMENT AMOUNT"
                                   , a.ReleasedAmount AS "RELEASED AMOUNT"
                                   , a.PctRemainingHdrQty AS "% REMAINING AGREEMENT QUANTITY (HEADER)"
                                   , a.PctRemainingHdrAmt AS "% REMAINING AGREEMENT AMOUNT"
                                   ,
                                     CASE
                                       a.AutoGenerateOrders
                                     WHEN
                                       'Y'
                                     THEN
                                       'Yes'
                                     ELSE
                                       'No'
                                     END AS "AUTOMATICALLY GENERATE ORDERS"
                                   ,
                                     CASE
                                       a.AutoSubmitApproval
                                     WHEN
                                       'Y'
                                     THEN
                                       'Yes'
                                     ELSE
                                       'No'
                                     END AS "AUTOMATICALLY SUBMIT FOR APPROVAL"
                                   ,
                                     CASE
                                       a.GroupReqLines
                                     WHEN
                                       'Y'
                                     THEN
                                       'Yes'
                                     ELSE
                                       'No'
                                     END AS "GROUP REQUISITION LINES"
                                   , a.LineNumber AS "LINE NUMBER"
                                   , a.ShipToOrg AS "SHIP-TO-ORGANIZATION"
                                   , a.ItemNumber AS "ITEM NUMBER"
                                   , a.ItemDescription AS "ITEM DESCRIPTION"
                                   , a.CategoryName AS "CATEGORY"
                                   , a.Price AS "PRICE"
                                   , a.LineStatus AS "LINE STATUS"
                                   , a.AgreementUomLine AS "AGREEMENT UOM (LINE)"
                                   , a.AgreementQtyLine AS "AGREEMENT QUANTITY (LINE)"
                                   ,
                                     CASE
                                     WHEN
                                       a.AgreementQtyLine = 0
                                     THEN
                                       0
                                     ELSE
                                       a.OpenQtyLine
                                     END AS OPEN_QUANTITY_LINE
                                   , a.ReleasedQtyLine AS "RELEASED QUANTITY (LINE)"
                                   , a.ItemPrimaryUom AS "ITEM PRIMARY UOM"
                                   , a.LineStartDate AS "Line Start Date"
                                   , a.LineEndDate AS Line_End_Date
                                   , a.AgreementQtyPrimaryUom AS "AGREEMENT QUANTITY IN ITEM PRIMARY UOM"
                                   ,
                                     CASE
                                     WHEN
                                       a.AgreementQtyPrimaryUom = 0
                                     THEN
                                       0
                                     ELSE
                                       a.OpenQtyPrimaryUom
                                     END AS "OPEN QUANTITY IN ITEM PRIMARY UOM"
                                   , a.ReleasedQtyPrimaryUom AS "RELEASED QUANTITY IN ITEM PRIMARY UOM"
                                   , a.ShippingMethod AS "SHIPPING METHOD"
                                   , a.PctRemainingLineQty AS "% REMAINING AGREEMENT QUANTITY (LINE)"
                                   , NVL(ip.IncompletePONumbers, 'None') AS "INCOMPLETE PO WITH AGREEMENT ERROR"
                                   , NVL(ip.PoAgreementErrors, 'None') AS "PO AGREEMENT ERROR"
                                   , a.AgreementNumber AS SortAgreement
                                   , a.LineNumber AS SortLine
                                   , a.PoHeaderId
                              FROM   bpa_analytics a
                                   , incomplete_po ip
                              WHERE  a.PoHeaderId = ip.BpaHeaderId(+)
                              AND    a.PoLineId = ip.BpaLineId(+)
                                     -- AND    a.LineRank = 1
                              AND    a.AgreementNumber='10698'
                              AND    (
                                       :P_PCT_REM_QTY IS NULL
                                       OR a.PctRemainingHdrQty <= TO_NUMBER(:P_PCT_REM_QTY) )
                              AND    (
                                       :P_PCT_REM_AMT IS NULL
                                       OR a.PctRemainingHdrAmt <= TO_NUMBER(:P_PCT_REM_AMT) )
                              AND    (
                                       :P_PCT_REM_LINE_QTY IS NULL
                                       OR a.PctRemainingLineQty <= TO_NUMBER(:P_PCT_REM_LINE_QTY) )
                              /*  UNION ALL
                              SELECT
                              CAST(NULL AS VARCHAR2(200)) AS "PLANNER (BUYER)"
                              , CAST( ( a.AgreementNumber
                              ||'_'
                              ||a.LineNumber) AS VARCHAR2(200)) AS "AGREEMENT NUMBER"
                              , CAST(NULL AS VARCHAR2(200)) AS "SUPPLIER NAME"
                              , CAST(NULL AS VARCHAR2(200)) AS "SUPPLIER SITE"
                              , CAST(NULL AS DATE) AS "START DATE"
                              , CAST(NULL AS DATE) AS END_DATE
                              , CAST(NULL AS VARCHAR2(50)) AS "STATUS"
                              , CAST(NULL AS VARCHAR2(50)) AS "AGREEMENT UOM (HEADER)"
                              , CAST(NULL AS NUMBER) AS "AGREEMENT QUANTITY (HEADER)"
                              , CAST(NULL AS NUMBER) AS OPEN_QUANTITY_HEADER
                              , CAST(NULL AS NUMBER) AS "RELEASED QUANTITY (HEADER)"
                              , CAST(NULL AS NUMBER) AS "AGREEMENT AMOUNT"
                              , CAST(NULL AS NUMBER) AS "RELEASED AMOUNT"
                              , CAST(NULL AS NUMBER) AS "% REMAINING AGREEMENT QUANTITY (HEADER)"
                              , CAST(NULL AS NUMBER) AS "% REMAINING AGREEMENT AMOUNT"
                              , CAST(NULL AS VARCHAR2(10)) AS "AUTOMATICALLY GENERATE ORDERS"
                              , CAST(NULL AS VARCHAR2(10)) AS "AUTOMATICALLY SUBMIT FOR APPROVAL"
                              , CAST(NULL AS VARCHAR2(10)) AS "GROUP REQUISITION LINES"
                              , a.LineNumber 			AS "LINE NUMBER"
                              , a.ShipToOrg 			AS "SHIP-TO-ORGANIZATION"
                              , a.ItemNumber 			AS "ITEM NUMBER"
                              , a.ItemDescription 		AS "ITEM DESCRIPTION"
                              , a.CategoryName 		AS "CATEGORY"
                              , a.Price 				AS "PRICE"
                              , a.LineStatus 			AS "LINE STATUS"
                              , a.AgreementUomLine 	AS "AGREEMENT UOM (LINE)"
                              , a.AgreementQtyLine 	AS AGREEMENT_QUANTITY_LINE
                              ,
                              CASE
                              WHEN
                              a.AgreementQtyLine = 0
                              THEN
                              a.ReleasedQtyLine
                              ELSE
                              a.OpenQtyLine
                              END AS "OPEN QUANTITY (LINE)"
                              , a.ReleasedQtyLine 				AS "RELEASED QUANTITY (LINE)"
                              , a.ItemPrimaryUom 				AS "ITEM PRIMARY UOM"
                              , a.LineStartDate 				AS "Line Start Date"
                              , a.LineEndDate 					AS Line_End_Date
                              , a.AgreementQtyPrimaryUom 		AS "AGREEMENT QUANTITY IN ITEM PRIMARY UOM"
                              ,
                              CASE
                              WHEN
                              a.AgreementQtyPrimaryUom = 0
                              THEN
                              a.ReleasedQtyPrimaryUom
                              ELSE
                              a.OpenQtyPrimaryUom
                              END AS "OPEN QUANTITY IN ITEM PRIMARY UOM"
                              , a.ReleasedQtyPrimaryUom 		AS "RELEASED QUANTITY IN ITEM PRIMARY UOM"
                              , a.ShippingMethod 				AS "SHIPPING METHOD"
                              , a.PctRemainingLineQty 			AS "% REMAINING AGREEMENT QUANTITY (LINE)"
                              , NVL(ip.IncompletePONumbers, 'None') AS "INCOMPLETE PO WITH AGREEMENT ERROR"
                              , NVL(ip.PoAgreementErrors, 'None') AS "PO AGREEMENT ERROR"
                              , 2 AS SortOrder
                              , a.AgreementNumber AS SortAgreement
                              , a.LineNumber AS SortLine
                              FROM   bpa_analytics a
                              , incomplete_po ip
                              WHERE  ip.BpaHeaderId(+) = a.PoHeaderId
                              AND    (
                              :P_PCT_REM_QTY IS NULL
                              OR a.PctRemainingHdrQty <= TO_NUMBER(:P_PCT_REM_QTY) )
                              AND    (
                              :P_PCT_REM_AMT IS NULL
                              OR a.PctRemainingHdrAmt <= TO_NUMBER(:P_PCT_REM_AMT) )
                              AND    (
                              :P_PCT_REM_LINE_QTY IS NULL
                              OR a.PctRemainingLineQty <= TO_NUMBER(:P_PCT_REM_LINE_QTY) ) */
                       )U)
WHERE    1=1
AND      (
           New_Status IN (:P_New_Status)
           OR COALESCE(:P_New_Status, NULL) IS NULL )
         -- AND AgreementNumber='10614'
ORDER BY SortAgreement
       , SortLine