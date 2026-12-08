-- ============================================================
-- REPORT  : Shipments Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_ITEM_ATTRIBUTES_B, EGP_ITEM_ATTRIBUTES_TL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, WSH_DELIVERY_DETAILS
-- PARAMS  : :P_CALENDAR_YEAR, :P_CORPORATE_CUSTOMER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1082.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ==========================================================================
Report        : RSPO Customer Sales
Client        : Krusteaz
Delivery      : BI Publisher 
Join style    : Oracle legacy outer-join operator (+) ONLY, per FDD
instruction -- no ANSI JOIN / LEFT JOIN syntax used.
Parameters    : :P_CALENDAR_YEAR       (optional, default = All)
:P_CORPORATE_CUSTOMER  (optional, default = All)
==========================================================================

========================================================================== */
WITH
-- ===== CTE: sales_shipment_lines =====
-- Purpose: Shipped and Closed order lines only, Actual Ship Date driven,
--          Source Order Type = SO or Null, excluding RMA/return quantity.
sales_shipment_lines AS
(
       SELECT
              /*+ PARALLEL(wdd,4) PARALLEL(dla,4) */
              dla.header_id AS order_header_id
            , dla.line_id AS order_line_id
            , dla.inventory_item_id AS inventory_item_id
            , dla.ship_to_org_id AS ship_to_customer_id
            , dla.source_order_system AS source_order_type
            , dla.org_id AS org_id
            , wdd.actual_shipment_date AS actual_ship_date
            , TO_CHAR(wdd.actual_shipment_date, 'YYYY') AS ship_year
            ,
              -- Net shipped quantity = shipped qty less any return/RMA qty
              CASE
              WHEN
                NVL(wdd.oe_transaction_type, 'ORDER') = 'RMA'
              THEN
                -1 * NVL(wdd.shipped_quantity, 0)
              ELSE
                NVL(wdd.shipped_quantity, 0)
              END AS net_shipped_qty
       FROM   wsh_delivery_details wdd
            , doo_lines_all dla
            , doo_headers_all dha
       WHERE  wdd.source_line_id = dla.line_id (+) -- delivery detail -> sales order line
       AND    dla.header_id = dha.header_id (+) -- order line -> order header
       AND    dla.open_flag (+) = 'N' -- Closed lines only
       AND    wdd.released_status (+) = 'C' -- Shipped/Confirmed (Closed) status
       AND    NVL(dla.source_order_system, 'SO') IN ('SO') -- Source Order Type = SO or Null
),
-- ===== CTE: customer_data =====
-- Purpose: Resolve the Ship-To Customer name from the party record.
customer_data AS
(
       SELECT
              hca.cust_account_id AS customer_account_id
            , hp.party_name AS customer_name
       FROM   hz_cust_accounts hca
            , hz_parties hp
       WHERE  hca.party_id = hp.party_id (+) -- customer account -> party (name)
),
-- ===== CTE: item_master =====
-- Purpose: FG item number, description, and primary UOM.
item_master AS
(
       SELECT
              esi_b.inventory_item_id
            , esi_b.organization_id
            , esi_tl.item_number AS item_number
            , esi_tl.item_description AS item_description
            , esi_b.primary_uom_code AS primary_uom
       FROM   egp_system_items_b esi_b
            , egp_system_items_tl esi_tl
       WHERE  esi_b.inventory_item_id = esi_tl.inventory_item_id (+) -- item base -> translated item
       AND    esi_b.organization_id = esi_tl.organization_id (+)
       AND    esi_tl.language (+) = 'US' ),
-- ===== CTE: fg_sustainability_attr =====
-- Purpose: Restrict to FG Items where 'Sustainability' Item Attribute
--          is set to "RSPO MB (KCO Mass Balance Required)" -- per
--          Report Specific Assumptions.
fg_sustainability_attr AS
(
       SELECT
              eia_b.inventory_item_id
            , eia_tl.attribute_value AS sustainability_value
       FROM   egp_item_attributes_b eia_b
            , egp_item_attributes_tl eia_tl
       WHERE  eia_b.item_attribute_id = eia_tl.item_attribute_id (+) -- attribute base -> translated value
       AND    eia_tl.language (+) = 'US'
       AND    eia_b.attribute_code (+) = 'SUSTAINABILITY'
       AND    eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)' ),
-- ===== CTE: item_structure_palm_pct =====
-- Purpose: %RSPO -- % value of Palm (SB000665 Palm Oil, or SB010097
--          Palm Fractions) from the Item Structure (Manage Items ->
--          Structure), restricted to Ingredient items flagged with any
--          of the four qualifying Sustainability attribute values.
--  *** PLACEHOLDER - see note at bottom: no BOM/formula structure
--      table exists in the supplied OP_OP tablespace export. ***
item_structure_palm_pct AS
(
       SELECT
              NULL AS fg_inventory_item_id
            , NULL AS organization_id
            , NULL AS pct_rspo
       FROM   dual
       WHERE  1 = 0 ),
-- ===== CTE: item_net_weight =====
-- Purpose: Net Weight per unit from Item Physical Attribute (used to
--          calculate Sum of Net Weight in Pounds / Metric Tonnes).
--  *** PLACEHOLDER - see note at bottom: Item Physical Attribute
--      (Net Weight) source table to be confirmed. ***
item_net_weight AS
(
       SELECT
              NULL AS inventory_item_id
            , NULL AS organization_id
            , NULL AS net_weight_lbs
       FROM   dual
       WHERE  1 = 0 ),
-- ===== CTE: item_consumer_units =====
-- Purpose: Consumer units per Item Primary UOM (e.g. case/box) from
--          the Item Structure (Manage Items -> Structure).
--  *** PLACEHOLDER - see note at bottom: no BOM/formula structure
--      table exists in the supplied OP_OP tablespace export. ***
item_consumer_units AS
(
       SELECT
              NULL AS inventory_item_id
            , NULL AS organization_id
            , NULL AS consumer_units
       FROM   dual
       WHERE  1 = 0 )
-- ===== MAIN SELECT =====
-- Purpose: Join all CTEs to produce one row per Year / FG Item /
--          Customer with shipped, consumer-unit, net-weight and RSPO
--          quantity measures, per the report layout.
SELECT
         ssl.ship_year AS year
       , im.item_number AS cm_item_name
       , im.item_description AS item_description
       , cd.customer_name AS customer
       , SUM(ssl.net_shipped_qty) AS quantity_shipped
       , im.primary_uom AS uom
       , MAX(icu.consumer_units) AS consumer_units
       , SUM(ssl.net_shipped_qty) * MAX(icu.consumer_units) AS consumer_units_shipped
       , SUM(ssl.net_shipped_qty) * MAX(inw.net_weight_lbs) AS sum_net_weight_lbs
       , SUM(ssl.net_shipped_qty) * MAX(inw.net_weight_lbs) * 0.000453592 AS sum_net_weight_mt
       , SUM(ssl.net_shipped_qty) * MAX(inw.net_weight_lbs) * NVL(MAX(isp.pct_rspo), 0) AS rspo_qty_shipped_lbs
       , SUM(ssl.net_shipped_qty) * MAX(inw.net_weight_lbs) * NVL(MAX(isp.pct_rspo), 0) * 0.000453592 AS rspo_qty_shipped_mt
FROM     sales_shipment_lines ssl
       , item_master im
       , fg_sustainability_attr fsa
       , customer_data cd
       , item_structure_palm_pct isp
       , item_net_weight inw
       , item_consumer_units icu
WHERE    ssl.inventory_item_id = im.inventory_item_id (+) -- shipment line -> item master
AND      im.inventory_item_id = fsa.inventory_item_id (+) -- item -> sustainability attribute (FG filter)
AND      fsa.inventory_item_id IS NOT NULL -- enforce FG "RSPO MB Required" assumption
AND      ssl.ship_to_customer_id = cd.customer_account_id (+) -- shipment line -> ship-to customer
AND      im.inventory_item_id = isp.fg_inventory_item_id (+) -- item -> %RSPO from structure
AND      im.organization_id = isp.organization_id (+)
AND      im.inventory_item_id = inw.inventory_item_id (+) -- item -> net weight (physical attribute)
AND      im.organization_id = inw.organization_id (+)
AND      im.inventory_item_id = icu.inventory_item_id (+) -- item -> consumer units (structure)
AND      im.organization_id = icu.organization_id (+)
         -----------------------------------------------------------------------
         -- Parameters (both optional -- default = All)
         -----------------------------------------------------------------------
AND      (
           :P_CALENDAR_YEAR IS NULL
           OR :P_CALENDAR_YEAR = 'All'
           OR ssl.ship_year = :P_CALENDAR_YEAR )
AND      (
           :P_CORPORATE_CUSTOMER IS NULL
           OR :P_CORPORATE_CUSTOMER = 'All'
           OR cd.customer_name = :P_CORPORATE_CUSTOMER )
GROUP BY ssl.ship_year
       , im.item_number
       , im.item_description
       , im.primary_uom
       , cd.customer_name
ORDER BY 1
       , 4
       , 2
/* ==========================================================================
CTE SUMMARY
1. sales_shipment_lines    -- Shipped/Closed order lines, Actual Ship
Date, Source Order Type = SO/Null, RMA
quantity netted out.
2. customer_data           -- Ship-To Customer name from HZ_PARTIES.
3. item_master              -- FG item number/description/primary UOM.
4. fg_sustainability_attr   -- Enforces FG filter: Sustainability =
"RSPO MB (KCO Mass Balance Required)".
5. item_structure_palm_pct  -- %RSPO derived from Item Structure Palm
ingredient (SB000665 / SB010097),
restricted to the 4 qualifying
ingredient Sustainability values.
*** PLACEHOLDER, see open issue below ***
6. item_net_weight          -- Net weight per unit from Item Physical
Attribute.
*** PLACEHOLDER, see open issue below ***
7. item_consumer_units      -- Consumer units per Primary UOM from
Item Structure.
*** PLACEHOLDER, see open issue below ***
ASSUMPTIONS
- "Closed" order line = DOO_LINES_ALL.OPEN_FLAG = 'N'; confirm this is
the correct status flag against the live DOO data model (Fusion Order
Management may expose this via a status lookup code instead).
- "Shipped" = WSH_DELIVERY_DETAILS.RELEASED_STATUS = 'C' (Shipped/
Closed); confirm the exact status code set with the client.
- RMA/return detection uses WSH_DELIVERY_DETAILS.OE_TRANSACTION_TYPE;
confirm the correct column/lookup that flags a return line in this
instance -- Fusion may instead expose this via DOO_LINES_ALL's order
line type or a returns-specific table.
- Source Order Type = SO/Null uses DOO_LINES_ALL.SOURCE_ORDER_SYSTEM;
confirm exact column against the OTBI subject area (this may be
SOURCE_ORDER_SYSTEM, DOCUMENT_TYPE_CODE, or an EFF context column).
*** OPEN ISSUES -- TABLES NOT FOUND IN SUPPLIED OP_OP EXPORT ***
1. Item Structure (Manage Items -> Structure): needed for both
"Consumer units" and "%RSPO" (Palm % from ingredient SB000665 /
SB010097). No BOM_*, GME_*, or other formula/structure table
exists anywhere in the OP_OP tablespace list supplied -- only
MSC_* planning-snapshot BOM tables are present, which are not an
appropriate transactional source. This is the SAME gap flagged in
the RSPO ACOP report.
2. Item Physical Attribute (Net Weight): no EGP/Item Physical
Attributes table was identified in the OP_OP export for net
weight per unit; likely stored as an item attribute (EGP_ITEM_
ATTRIBUTES_B/TL with a different ATTRIBUTE_CODE) or in
EGP_SYSTEM_ITEMS_B directly (e.g. a UNIT_WEIGHT column) -- needs
confirmation against the live data model before this CTE can be
completed.
ACTION NEEDED: confirm with DBA/functional team which schema/
tablespace exposes Item Structure and Item Physical Attribute data
(OP_OP appears to be Procurement/Order Management scoped; Product
Development / PIM data may live in a separate tablespace not
included in this extract).
========================================================================== */