-- ============================================================
-- REPORT  : Receipts Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, POZ_SUPPLIER_SITES_ALL_M, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_CALENDAR_YEAR, :P_CERTIFICATION, :P_ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1174.sql (last saved 2026-11-25)
-- FAMILY  : F286 (master)
-- TAGS    : receipts, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   REPORT  : RSPO ACOP Report
   MODEL   : Oracle Fusion 26C.
   BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
             :P_ITEM_NUMBER  (NULL = all Items)
             :P_CERTIFICATION (Respo Type :NULL = all Respo Types)
=======================================================================================
Change History:
Ver     Date           Author        Description
--     --------       -------        -------------------------------
1      09/21/26         AI          Initial Version 1.0
1.1    10/08/26        Siva        	Include only RSPO ingredients --Items
										or RSPO Site - the site name needs to end with %RSPO - not contain it.
2.0    10/10/26        Uday 		-Generated (review required)
										1) Gross_MT_of_SKU now taken from rs.gross_mt_sku (split by RSPO Type)
										2) Sustainability lookup restricted to the current (PROD) record per item
										3) Site-name split (Non-RSPO / RSPO MB) applied only to Bulk items
											(WMS attribute in PDH); non-bulk "MB Required" items = RSPO MB
										4) All ANSI joins rewritten in Oracle (+) syntax
======================================================================================== */

/* PLACEHOLDERS TO RESOLVE BEFORE RUNNING (verify in Oracle Fusion Tables and Views for SCM / PDH setup):
   <PROD_STATUS_COLUMN>  : EGO_ITEM_EFF_B column that identifies PROD vs. non-PROD revision rows
   <WMS_CONTEXT_CODE>    : EFF context code of the WMS attributes group
   <BULK_ATTR_COLUMN>    : ATTRIBUTE_* column holding the Bulk Item flag
   <BULK_TRUE_VALUE>     : stored value meaning "bulk" (e.g. Y / Yes / value set code)          */

WITH imo_org AS (
    SELECT
        INV_ORG_PARAMETERS.organization_id,
        INV_ORG_PARAMETERS.organization_code,
        INV_ORG_PARAMETERS.master_organization_id
    FROM INV_ORG_PARAMETERS
    WHERE INV_ORG_PARAMETERS.organization_code = 'IMO'
    FETCH FIRST 1 ROW ONLY
),
sustainability_items AS (
    SELECT
        s.inventory_item_id,
        s.organization_id,
        s.sustainability_claim,
        NVL(b.is_bulk, 'N') AS is_bulk
    FROM (
        SELECT
            e.inventory_item_id,
            e.organization_id,
            e.attribute_char3 AS sustainability_claim,
            ROW_NUMBER() OVER (
                PARTITION BY e.inventory_item_id, e.organization_id
                ORDER BY e.last_update_date DESC          -- fallback; replace/augment with PROD filter below
            ) AS rn
        FROM EGO_ITEM_EFF_B e
        WHERE e.context_code    = 'RegulatoryClaims'
          AND e.attribute_char1 = 'Sustainability'
          AND e.ACD_TYPE               = 'PROD'
    ) s,
    (
        SELECT DISTINCT
            w.inventory_item_id,
            w.organization_id,
            w.ATTRIBUTE_CHAR11 AS is_bulk
        FROM EGO_ITEM_EFF_B w
        WHERE w.context_code = 'WMS Attributes'
		AND w.acd_type               = 'PROD'
          -- AND w.<BULK_ATTR_COLUMN> = '<BULK_TRUE_VALUE>'
          -- AND w.<PROD_STATUS_COLUMN> = 'PROD'
    ) b
    WHERE b.inventory_item_id(+) = s.inventory_item_id
      AND b.organization_id(+)   = s.organization_id
      AND s.rn = 1
      AND s.sustainability_claim IN (
              'RSPO MB (KCO Mass Balance Required)',
              'RSPO MB (KCO Mass Balance Not Required)',
              'RSPO Segregated',
              'Conventional Palm'
          )
),
bom_rel AS (
    SELECT
        CASE
            WHEN REGEXP_LIKE(EGP_STRUCTURES_B.pk1_value, '^\d+$')
            THEN TO_NUMBER(EGP_STRUCTURES_B.pk1_value)
            ELSE NULL
        END AS parent_item_id,
        CASE
            WHEN REGEXP_LIKE(EGP_STRUCTURES_B.pk2_value, '^\d+$')
            THEN TO_NUMBER(EGP_STRUCTURES_B.pk2_value)
            ELSE NULL
        END AS parent_org_id,
        CASE
            WHEN REGEXP_LIKE(EGP_COMPONENTS_B.pk1_value, '^\d+$')
            THEN TO_NUMBER(EGP_COMPONENTS_B.pk1_value)
            ELSE NULL
        END AS child_item_id,
        CASE
            WHEN REGEXP_LIKE(EGP_COMPONENTS_B.pk2_value, '^\d+$')
            THEN TO_NUMBER(EGP_COMPONENTS_B.pk2_value)
            ELSE NULL
        END AS child_org_id,
        EGP_STRUCTURES_B.bill_sequence_id,
        EGP_COMPONENTS_B.component_quantity,
        EGP_COMPONENTS_B.component_yield_factor,
        EGP_COMPONENTS_B.implementation_date
    FROM EGP_STRUCTURES_B,
         EGP_COMPONENTS_B
    WHERE EGP_COMPONENTS_B.bill_sequence_id(+) = EGP_STRUCTURES_B.bill_sequence_id
      AND EGP_STRUCTURES_B.obj_name = 'EGO_ITEM'
      AND EGP_COMPONENTS_B.implementation_date IS NOT NULL
      AND REGEXP_LIKE(EGP_STRUCTURES_B.pk1_value, '^\d+$')
      AND REGEXP_LIKE(EGP_STRUCTURES_B.pk2_value, '^\d+$')
      AND REGEXP_LIKE(EGP_COMPONENTS_B.pk1_value, '^\d+$')
      AND REGEXP_LIKE(EGP_COMPONENTS_B.pk2_value, '^\d+$')
),
palm_item_ids AS (
    SELECT
        EGP_SYSTEM_ITEMS_VL_PALM.inventory_item_id,
        EGP_SYSTEM_ITEMS_VL_PALM.organization_id
    FROM EGP_SYSTEM_ITEMS_VL EGP_SYSTEM_ITEMS_VL_PALM
    WHERE 1=1
      AND EGP_SYSTEM_ITEMS_VL_PALM.item_number IN ('SB000665', 'SB010097')
),
bom_rel_with_palm_flag AS (
    SELECT
        bom_rel.parent_item_id,
        bom_rel.parent_org_id,
        bom_rel.child_item_id,
        bom_rel.child_org_id,
        bom_rel.bill_sequence_id,
        bom_rel.component_quantity,
        bom_rel.component_yield_factor,
        bom_rel.implementation_date,
        CASE
            WHEN palm_item_ids.inventory_item_id IS NOT NULL
            THEN (bom_rel.component_quantity / 100)
                 / NULLIF(NVL(bom_rel.component_yield_factor, 1), 0)
            ELSE bom_rel.component_quantity
                 / NULLIF(NVL(bom_rel.component_yield_factor, 1), 0)
        END AS effective_component_factor
    FROM bom_rel,
         palm_item_ids
    WHERE palm_item_ids.inventory_item_id(+) = bom_rel.child_item_id
      AND palm_item_ids.organization_id(+)   = bom_rel.child_org_id
),
ingredient_roots AS (
    SELECT DISTINCT
        sustainability_items.inventory_item_id AS root_ingredient_item_id,
        imo_org.organization_id                AS root_bom_org_id,
        sustainability_items.sustainability_claim
    FROM sustainability_items,
         imo_org
    WHERE EXISTS (
        SELECT 1
        FROM bom_rel_with_palm_flag br_check
        WHERE br_check.parent_item_id = sustainability_items.inventory_item_id
          AND br_check.parent_org_id  = imo_org.organization_id
    )
),
ingredient_bom_explosion (
    root_ingredient_item_id,
    root_bom_org_id,
    sustainability_claim,
    parent_item_id,
    parent_org_id,
    child_item_id,
    child_org_id,
    bom_level,
    cumulative_factor,
    bom_path
) AS (
    SELECT
        ingredient_roots.root_ingredient_item_id,
        ingredient_roots.root_bom_org_id,
        ingredient_roots.sustainability_claim,
        bom_rel_with_palm_flag.parent_item_id,
        bom_rel_with_palm_flag.parent_org_id,
        bom_rel_with_palm_flag.child_item_id,
        bom_rel_with_palm_flag.child_org_id,
        1 AS bom_level,
        bom_rel_with_palm_flag.effective_component_factor AS cumulative_factor,
        '/' || TO_CHAR(bom_rel_with_palm_flag.parent_item_id)
            || ':' || TO_CHAR(bom_rel_with_palm_flag.parent_org_id)
            || '/' || TO_CHAR(bom_rel_with_palm_flag.child_item_id)
            || ':' || TO_CHAR(bom_rel_with_palm_flag.child_org_id)
            || '/' AS bom_path
    FROM ingredient_roots,
         bom_rel_with_palm_flag
    WHERE bom_rel_with_palm_flag.parent_item_id(+) = ingredient_roots.root_ingredient_item_id
      AND bom_rel_with_palm_flag.parent_org_id(+)  = ingredient_roots.root_bom_org_id
      AND bom_rel_with_palm_flag.child_item_id IS NOT NULL
    UNION ALL
    SELECT
        ibe.root_ingredient_item_id,
        ibe.root_bom_org_id,
        ibe.sustainability_claim,
        bom_rel_with_palm_flag.parent_item_id,
        bom_rel_with_palm_flag.parent_org_id,
        bom_rel_with_palm_flag.child_item_id,
        bom_rel_with_palm_flag.child_org_id,
        ibe.bom_level + 1,
        ibe.cumulative_factor * bom_rel_with_palm_flag.effective_component_factor,
        ibe.bom_path
            || TO_CHAR(bom_rel_with_palm_flag.child_item_id)
            || ':' || TO_CHAR(bom_rel_with_palm_flag.child_org_id)
            || '/'
    FROM ingredient_bom_explosion ibe,
         bom_rel_with_palm_flag
    WHERE bom_rel_with_palm_flag.parent_item_id(+) = ibe.child_item_id
      AND bom_rel_with_palm_flag.parent_org_id(+)  = ibe.child_org_id
      AND ibe.bom_level < 25
      AND bom_rel_with_palm_flag.child_item_id IS NOT NULL
      AND INSTR(
              ibe.bom_path,
              '/' || TO_CHAR(bom_rel_with_palm_flag.child_item_id)
                  || ':' || TO_CHAR(bom_rel_with_palm_flag.child_org_id)
                  || '/'
          ) = 0
),
ingredient_palm_factor AS (
    SELECT
        ibe.root_ingredient_item_id AS ingredient_item_id,
        SUM(ibe.cumulative_factor)  AS palm_factor
    FROM ingredient_bom_explosion ibe
    WHERE EXISTS (
        SELECT 1
        FROM palm_item_ids
        WHERE palm_item_ids.inventory_item_id = ibe.child_item_id
          AND palm_item_ids.organization_id   = ibe.child_org_id
    )
    GROUP BY
        ibe.root_ingredient_item_id
),
receipt_base AS (
    SELECT
        RCV_TRANSACTIONS.transaction_id,
        RCV_TRANSACTIONS.transaction_type,
        RCV_TRANSACTIONS.transaction_date,
        RCV_TRANSACTIONS.primary_quantity,
        RCV_TRANSACTIONS.quantity,
        RCV_TRANSACTIONS.primary_uom_code                    AS txn_primary_uom_code,
        RCV_TRANSACTIONS.vendor_site_id,
        RCV_SHIPMENT_LINES.item_id                           AS ingredient_item_id,
        RCV_SHIPMENT_LINES.to_organization_id,
        RCV_SHIPMENT_LINES.primary_uom_code                  AS line_primary_uom_code,
        POZ_SUPPLIER_SITES_ALL_M.vendor_site_code,
        sustainability_items.sustainability_claim,
        sustainability_items.is_bulk,
        TO_CHAR(RCV_TRANSACTIONS.transaction_date, 'YYYY')   AS calendar_year
    FROM RCV_TRANSACTIONS,
         RCV_SHIPMENT_LINES,
         sustainability_items,
         POZ_SUPPLIER_SITES_ALL_M
    WHERE RCV_SHIPMENT_LINES.shipment_line_id(+)          = RCV_TRANSACTIONS.shipment_line_id
      AND sustainability_items.inventory_item_id(+)       = RCV_SHIPMENT_LINES.item_id
      AND POZ_SUPPLIER_SITES_ALL_M.vendor_site_id(+)      = RCV_TRANSACTIONS.vendor_site_id
      AND RCV_TRANSACTIONS.transaction_type IN (
              'RECEIVE',
              'RETURN TO VENDOR',
              'CORRECT'
              --'RETURN TO RECEIVING'
          )
      AND sustainability_items.inventory_item_id IS NOT NULL
      AND (
              :P_CALENDAR_YEAR IS NULL
           OR TO_CHAR(RCV_TRANSACTIONS.transaction_date, 'YYYY') = :P_CALENDAR_YEAR
          )
),
receipt_with_rspo AS (
    SELECT
        receipt_base.transaction_id,
        receipt_base.transaction_type,
        receipt_base.ingredient_item_id,
        receipt_base.to_organization_id,
        receipt_base.calendar_year,
        receipt_base.sustainability_claim,
        receipt_base.is_bulk,
        CASE
            WHEN receipt_base.sustainability_claim = 'RSPO MB (KCO Mass Balance Required)'
            THEN
                CASE
                    WHEN receipt_base.is_bulk = 'Y'
                    THEN
                        CASE
                            WHEN UPPER(RTRIM(NVL(receipt_base.vendor_site_code, ' '))) LIKE '%RSPO'
                            THEN 'RSPO MB'
                            ELSE 'Non-RSPO'
                        END
                    ELSE 'RSPO MB'      -- non-bulk: all sites roll into RSPO MB
                END
            WHEN receipt_base.sustainability_claim = 'RSPO MB (KCO Mass Balance Not Required)'
            THEN 'RSPO MB'
            WHEN receipt_base.sustainability_claim = 'Conventional Palm'
            THEN 'RSPO'
            WHEN receipt_base.sustainability_claim IN ('RSPO Segregated')
            THEN 'RSPO Segregated'
            ELSE receipt_base.sustainability_claim
        END AS rspo_type,
        CASE
            WHEN receipt_base.transaction_type = 'RECEIVE'
            THEN
                CASE UPPER(NVL(receipt_base.txn_primary_uom_code, receipt_base.line_primary_uom_code))
                    WHEN 'LB'  THEN NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                    WHEN 'LBS' THEN NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                    WHEN 'KG'  THEN NVL(receipt_base.primary_quantity, receipt_base.quantity) / 1000
                    WHEN 'MT'  THEN NVL(receipt_base.primary_quantity, receipt_base.quantity)
                    ELSE            NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                END
            WHEN receipt_base.transaction_type IN ('RETURN TO VENDOR', 'CORRECT')
            THEN
                CASE UPPER(NVL(receipt_base.txn_primary_uom_code, receipt_base.line_primary_uom_code))
                    WHEN 'LB'  THEN -1 * NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                    WHEN 'LBS' THEN -1 * NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                    WHEN 'KG'  THEN -1 * NVL(receipt_base.primary_quantity, receipt_base.quantity) / 1000
                    WHEN 'MT'  THEN -1 * NVL(receipt_base.primary_quantity, receipt_base.quantity)
                    ELSE            -1 * NVL(receipt_base.primary_quantity, receipt_base.quantity) / 2204.623
                END
            ELSE 0
        END AS net_qty_mt
    FROM receipt_base
),
receipt_summary AS (
    SELECT
        receipt_with_rspo.ingredient_item_id,
        receipt_with_rspo.calendar_year,
        receipt_with_rspo.rspo_type,
        SUM(receipt_with_rspo.net_qty_mt) AS gross_mt_sku
    FROM receipt_with_rspo
    GROUP BY
        receipt_with_rspo.ingredient_item_id,
        receipt_with_rspo.calendar_year,
        receipt_with_rspo.rspo_type
)
SELECT
    rs.calendar_year                                                                AS Calendar_Year,
    rs.rspo_type                                                                    AS RSPO_Type,
    EGP_SYSTEM_ITEMS_VL.item_number                                                 AS Item_Name_SKU,
    EGP_SYSTEM_ITEMS_VL.description                                                 AS Item_Description,
    ROUND(rs.gross_mt_sku, 6)                                                       AS Gross_MT_of_SKU,
    ROUND(rs.gross_mt_sku * NVL(ingredient_palm_factor.palm_factor, 0), 6)          AS SKU_Palm_MT,
    ROUND(
        SUM(rs.gross_mt_sku * NVL(ingredient_palm_factor.palm_factor, 0))
            OVER (PARTITION BY rs.calendar_year),
        6
    )                                                                               AS Total_MT_of_Palm,
    ROUND(
        SUM(rs.gross_mt_sku * NVL(ingredient_palm_factor.palm_factor, 0))
            OVER (PARTITION BY rs.calendar_year, rs.rspo_type),
        6
    )                                                                               AS Total_MT_by_RSPO_Type
FROM receipt_summary rs,
     ingredient_palm_factor,
     imo_org,
     EGP_SYSTEM_ITEMS_VL
WHERE 1=1
  AND ingredient_palm_factor.ingredient_item_id(+)   = rs.ingredient_item_id
  AND EGP_SYSTEM_ITEMS_VL.inventory_item_id(+)       = rs.ingredient_item_id
  AND EGP_SYSTEM_ITEMS_VL.organization_id(+)         = imo_org.master_organization_id
  AND EGP_SYSTEM_ITEMS_VL.ITEM_TYPE NOT IN ('FG')
  AND (
          :P_ITEM_NUMBER IS NULL
       OR EGP_SYSTEM_ITEMS_VL.item_number = :P_ITEM_NUMBER
      )
  AND (
          :P_CERTIFICATION IS NULL
       OR rs.rspo_type = :P_CERTIFICATION
      )
ORDER BY
    rs.calendar_year,
    EGP_SYSTEM_ITEMS_VL.item_number,
    rs.rspo_type