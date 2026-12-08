-- ============================================================
-- REPORT  : Items Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, GL_PERIODS, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINES_ALL, RCV_TRANSACTIONS
-- PARAMS  : :P_CALENDAR_PERIOD, :P_CALENDAR_YEAR, :P_ITEM_NUMBER, :P_ORGANIZATION_CODE, :P_PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 893.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH master AS
     (
            SELECT
                   master_organization_id
            FROM   inv_org_parameters
            WHERE  ROWNUM = 1 )
--------------Main Select----------------
SELECT
         (
                select
                       nvl (
                       (
                              SELECT
                                     LISTAGG(distinct SUBSTR(gp.period_name,1,3)
                                     ||'-'
                                     ||SUBSTR(:P_CALENDAR_YEAR,3,4), ',') WITHIN GROUP (ORDER BY gp.period_num)
                              FROM   gl_periods gp
                              WHERE  SUBSTR(gp.period_name,1,3) in (:P_CALENDAR_PERIOD)) , TO_CHAR(rt.TRANSACTION_DATE, 'Mon-YY', 'NLS_DATE_LANGUAGE=ENGLISH')) AS calperiod
                FROM   Dual) P_CAL_PERIOD
       , ph.SEGMENT1         AS po_number
       ,
         -- L4: Ingredient
         ing_item.ITEM_NUMBER AS item_name
       , ing_item.DESCRIPTION AS item_desc
       , SUM(
           CASE
           WHEN
             rt.TRANSACTION_TYPE = 'RECEIVE'
           THEN
             rt.quantity
           WHEN
             rt.TRANSACTION_TYPE = 'RETURN TO VENDOR'
           THEN
             -rt.quantity
           ELSE
             0
           END ) AS PO_LBs
       , SUM(
           CASE
           WHEN
             rt.TRANSACTION_TYPE = 'RECEIVE'
           THEN
             rt.quantity
           WHEN
             rt.TRANSACTION_TYPE = 'RETURN TO VENDOR'
           THEN
             -rt.quantity
           ELSE
             0
           END ) * 0.453592    AS PO_KGs
       , iop.organization_code AS organization_code
FROM     PO_HEADERS_ALL        ph
       , PO_LINES_ALL          pl
       ,
         -- L4: Ingredient
         EGP_SYSTEM_ITEMS_VL ing_item
       , master              mas
       , RCV_TRANSACTIONS    rt
       , ego_item_eff_b      eie
       , inv_org_parameters  iop
WHERE    1 = 1
AND      (
           COALESCE(:P_PO_NUMBER, NULL) IS NULL
           OR ph.SEGMENT1 IN (:P_PO_NUMBER) )
AND      (
           COALESCE(:P_ITEM_NUMBER, NULL) IS NULL
           OR ing_item.ITEM_NUMBER IN (:P_ITEM_NUMBER) )
         -- ── Calendar Period / Month (optional, default All) ──
AND      (
           COALESCE(:P_CALENDAR_PERIOD, NULL) IS NULL
           OR TO_CHAR(rt.TRANSACTION_DATE, 'Mon', 'NLS_DATE_LANGUAGE=ENGLISH') IN (:P_CALENDAR_PERIOD) )
         -- ── Calendar Year (optional, default All) ───
AND      (
           COALESCE(:P_CALENDAR_YEAR, NULL) IS NULL
           OR TO_CHAR(rt.TRANSACTION_DATE, 'YYYY') IN (:P_CALENDAR_YEAR) )
AND      (
           COALESCE(:P_ORGANIZATION_CODE, NULL) IS NULL
           OR iop.ORGANIZATION_CODE IN (:P_ORGANIZATION_CODE) )
         -- ── PO anchor filter ─────────────────────────────────────
         --AND ph.SEGMENT1                             = 'KR100129'
         -- ── PO Header → PO Lines ──────────────────────────────────
AND      pl.PO_HEADER_ID = ph.PO_HEADER_ID
         -- ── PO Line → L4 Ingredient item ─────────────────────────
AND      ing_item.INVENTORY_ITEM_ID = pl.ITEM_ID
AND      ing_item.ITEM_TYPE         = 'ING'
AND      ing_item.ITEM_CLASS_CODE   = 'Ingredient'
AND      ing_item.organization_id   = mas.master_organization_id
         -- ── Receipts → PO Lines ───────────────────────────────────
AND      rt.PO_HEADER_ID = ph.PO_HEADER_ID
AND      rt.PO_LINE_ID   = pl.PO_LINE_ID
AND      rt.TRANSACTION_TYPE IN ('RECEIVE'
                               , 'RETURN TO VENDOR')
AND      eie.inventory_item_id = ing_item.INVENTORY_ITEM_ID
AND      eie.organization_id   = ing_item.organization_id
AND      eie.category_code     = 'Ingredient'
AND      eie.context_code      = 'RegulatoryClaims'
AND      eie.attribute_char1   = 'Sustainability'
AND      eie.attribute_char3 IN ('Rainforest Alliance (Segregated)'
                               , 'Rainforest Alliance (Mass Balance)')
AND      iop.organization_id = rt.organization_id
GROUP BY ph.SEGMENT1
       , ing_item.ITEM_NUMBER
       , ing_item.DESCRIPTION
       , iop.organization_code
       , rt.TRANSACTION_DATE
ORDER BY rt.TRANSACTION_DATE
       ,
 ph.SEGMENT1