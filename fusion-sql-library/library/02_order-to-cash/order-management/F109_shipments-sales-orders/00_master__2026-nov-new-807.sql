-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, FND_LOOKUPS, GL_CODE_COMBINATIONS, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGER_LE_V, GL_LEDGERS, GL_PERIODS, HR_ORGANIZATION_UNITS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BRAND, :P_CARRIER, :P_CORPORATE_CUSTOMER, :P_FISCAL_YEAR, :P_FREIGHT_TERMS, :P_PERIOD, :P_PRODUCT_LINE, :P_SALES_CHANNEL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 807.sql (last saved 2026-11-25)
-- FAMILY  : F109 (master)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--FS Service Braket Query
SELECT
         X.*
       , NVL((X.Freight_Expense_Line_Haul + X.Freight_Expense_Fuel_Surcharge), 0) Freight_Expense_Total
       , NVL((X.FREIGHT_UPCHARGE - (X.Freight_Expense_Line_Haul + X.Freight_Expense_Fuel_Surcharge)), 0) Freight_Net
FROM     (
                SELECT
                       NVL(MAIN.BASE_SALES + MAIN.FREIGHT_UPCHARGE, 0) SALES
                     , NVL( GL_AGG.Freight_Expense_Line_Haul * (MAIN.SHIPPED_UNITS / NULLIF(ORDER_TOT.TOTAL_SHIPPED_UNITS, 0)) , 0) Freight_Expense_Line_Haul
                     , NVL( GL_AGG.Freight_Expense_Fuel_Surcharge * (MAIN.SHIPPED_UNITS / NULLIF(ORDER_TOT.TOTAL_SHIPPED_UNITS, 0)) , 0) Freight_Expense_Fuel_Surcharge
                     , MAIN.*
                FROM   (
                              SELECT
                                     INV_AGG.QUANTITY_INVOICED SHIPPED_UNITS
                                   , (
                                       CASE
                                       WHEN
                                         DLA.ORDERED_UOM = 'PL'
                                       THEN
                                         ESIB.UNIT_WEIGHT * (EIE_PC.ATTRIBUTE_NUMBER1 * EIE_PC.ATTRIBUTE_NUMBER2)
                                       ELSE
                                         ESIB.UNIT_WEIGHT * INV_AGG.QUANTITY_INVOICED
                                       END) GROSS_WEIGHT
                                     -- , (INV_AGG.QUANTITY_INVOICED * DFLA.UNIT_LIST_PRICE) BASE_SALES
                                   , INV_AGG.EXTENDED_AMOUNT BASE_SALES
                                   , NVL(INV_AGG.QUANTITY_INVOICED * DOC_AGG.CHARGE_CURRENCY_UNIT_PRICE, 0) FREIGHT_UPCHARGE
                                   , DFLA.FULFILL_LINE_ID
                                   , DLA.INVENTORY_ITEM_ID
                                   , DLA.INVENTORY_ORGANIZATION_ID
                                   , ESIB.ITEM_NUMBER
                                   , ESIB.DESCRIPTION ITEM_DESCRIPTION
                                   , FND.MEANING FREIGHT_TERMS
                                   , NVL(iop.ORGANIZATION_CODE, 'N/A')
                                     ||'-'
                                     ||NVL(HOU.NAME, 'N/A') WAREHOUSE
                                   , SHIP.CARRIER
                                   , INV_AGG.INVOICE_NUMBER
                                   , INV_AGG.INVOICE_DATE
                                   , GLP.PERIOD_NAME FISCAL_PERIOD
                                   , GLP.PERIOD_YEAR FISCAL_YEAR
                                   , GLP.PERIOD_NUM FISCAL_MONTH
                                   , (
                                            SELECT
                                                   EIE.ATTRIBUTE_CHAR4
                                            FROM   EGO_ITEM_EFF_B EIE
                                            WHERE  ESIB.INVENTORY_ITEM_ID = EIE.INVENTORY_ITEM_ID(+)
                                            AND    ESIB.ORGANIZATION_ID = EIE.ORGANIZATION_ID(+)
                                            AND    EIE.CONTEXT_CODE(+) = 'Sales Attributes'
                                            AND    ROWNUM = 1 ) BRAND
                                   , (
                                            SELECT
                                                   EIE.ATTRIBUTE_CHAR2
                                            FROM   EGO_ITEM_EFF_B EIE
                                            WHERE  ESIB.INVENTORY_ITEM_ID = EIE.INVENTORY_ITEM_ID(+)
                                            AND    ESIB.ORGANIZATION_ID = EIE.ORGANIZATION_ID(+)
                                            AND    EIE.CONTEXT_CODE(+) = 'Planning Attributes'
                                            AND    ROWNUM = 1 ) PRODUCT_LINE
                                   , DHA.ORDER_NUMBER
                                   , DHA.LEGAL_ENTITY_ID
                                   , HP.PARTY_NAME CUSTOMER_NAME
                                   , DOA_SHIP.ADDRESS_USE_TYPE
                                   , HCSUA.ATTRIBUTE_NUMBER2 CORPORATE_CUSTOMER_CODE
                                   , TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2)
                                     ||' - '
                                     ||NVL(
                                     (
                                            SELECT
                                                   FFVL1.DESCRIPTION
                                            FROM   FND_FLEX_VALUE_SETS FFVS1
                                                 , FND_FLEX_VALUES_VL FFVL1
                                            WHERE  FFVS1.FLEX_VALUE_SET_NAME = 'CORPORATE_CUSTOMER'
                                            AND    FFVL1.FLEX_VALUE_SET_ID = FFVS1.FLEX_VALUE_SET_ID
                                            AND    FFVL1.FLEX_VALUE = TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2) ), 'Not Assigned' ) CORPORATE_CUSTOMER
                                   , HCSUA.ATTRIBUTE16 SALES_CHANNEL_CODE
                                   , HCSUA.ATTRIBUTE16
                                     ||' - '
                                     ||NVL(
                                     (
                                            SELECT
                                                   FFVL.DESCRIPTION
                                            FROM   FND_FLEX_VALUE_SETS FFVS
                                                 , FND_FLEX_VALUES_VL FFVL
                                            WHERE  FFVS.FLEX_VALUE_SET_NAME = 'SALES_CHANNEL'
                                            AND    FFVL.FLEX_VALUE_SET_ID = FFVS.FLEX_VALUE_SET_ID
                                            AND    FFVL.FLEX_VALUE = HCSUA.ATTRIBUTE16 ), 'Not Assigned' ) SALES_CHANNEL
                                   , HL.CITY
                                     ||', '
                                     ||HL.STATE SHIP_TO_CITY
                                   , HPS.PARTY_SITE_NUMBER SHIP_TO_NUMBER
                                   , HPS.PARTY_SITE_NAME SHIP_TO_NAME
                                   , GLL.LEDGER_ID
                              FROM   DOO_HEADERS_ALL DHA
                                   , DOO_LINES_ALL DLA
                                   , DOO_FULFILL_LINES_ALL DFLA
                                   , EGP_SYSTEM_ITEMS_VL ESIB
                                   , FND_LOOKUPS FND
                                   , HR_ORGANIZATION_UNITS HOU
                                   , GL_LEDGER_LE_V GLLEV
                                   , GL_LEDGERS GLL
                                   , GL_PERIODS GLP
                                   , inv_org_parameters iop
                                   , DOO_ORDER_ADDRESSES DOA_SHIP
                                   , HZ_PARTIES HP
                                   , HZ_PARTY_SITES HPS
                                   , HZ_CUST_ACCT_SITES_ALL HCASA
                                   , HZ_CUST_SITE_USES_ALL HCSUA
                                   , HZ_LOCATIONS HL
                                   , (
                                              SELECT
                                                       INVENTORY_ITEM_ID
                                                     , ORGANIZATION_ID
                                                     , MAX(ATTRIBUTE_NUMBER1) ATTRIBUTE_NUMBER1
                                                     , MAX(ATTRIBUTE_NUMBER2) ATTRIBUTE_NUMBER2
                                              FROM     EGO_ITEM_EFF_B
                                              WHERE    CONTEXT_CODE = 'PalletConfiguration'
                                              GROUP BY INVENTORY_ITEM_ID
                                                     , ORGANIZATION_ID ) EIE_PC
                                   , (
                                              SELECT
                                                       DOO.PARENT_ENTITY_ID FULFILL_LINE_ID
                                                     , SUM(DOC.CHARGE_CURRENCY_UNIT_PRICE) CHARGE_CURRENCY_UNIT_PRICE
                                              FROM     DOO_ORDER_CHARGES DOO
                                                     , DOO_ORDER_CHARGE_COMPONENTS DOC
                                              WHERE    DOO.ORDER_CHARGE_ID = DOC.ORDER_CHARGE_ID
                                              AND      (
                                                         DOC.EXPLANATION LIKE '%Freight Upcharge%'
                                                         OR DOC.EXPLANATION LIKE '%UPCHRG%' )
                                              GROUP BY DOO.PARENT_ENTITY_ID ) DOC_AGG
                                   , (
                                              SELECT
                                                       DD.SOURCE_SHIPMENT_ID
                                                     , MAX(ND.ATTRIBUTE3) CARRIER
                                              FROM     WSH_DELIVERY_DETAILS DD
                                                     , WSH_DELIVERY_ASSIGNMENTS DA
                                                     , WSH_NEW_DELIVERIES ND
                                              WHERE    DD.DELIVERY_DETAIL_ID = DA.DELIVERY_DETAIL_ID
                                              AND      ND.DELIVERY_ID = DA.DELIVERY_ID
                                              GROUP BY DD.SOURCE_SHIPMENT_ID ) SHIP
                                   , (
                                              SELECT
                                                       TO_NUMBER(RL.INTERFACE_LINE_ATTRIBUTE5) FULFILL_LINE_ID
                                                     , MIN(RCT.TRX_DATE) INVOICE_DATE
                                                     , MIN(RCT.TRX_NUMBER) INVOICE_NUMBER
                                                       -- , SUM(RL.QUANTITY_INVOICED) QUANTITY_INVOICED Removed on 2/06/2026 as this will sum when discount is applied
                                                     , RL.QUANTITY_INVOICED QUANTITY_INVOICED
                                                     , SUM(RL.extended_amount) EXTENDED_AMOUNT-- Added on 2/06/2026 to get the right amt for an item
                                              FROM     RA_CUSTOMER_TRX_ALL RCT
                                                     , RA_CUSTOMER_TRX_LINES_ALL RL
                                              WHERE    RCT.CUSTOMER_TRX_ID = RL.CUSTOMER_TRX_ID
                                              AND      RCT.COMPLETE_FLAG = 'Y'
                                              AND      RCT.TRX_CLASS IN ('INV'
                                                                       , 'CM'
                                                                       , 'ONACC')
                                              AND      RL.LINE_TYPE = 'LINE'
                                              AND      RL.INTERFACE_LINE_ATTRIBUTE5 IS NOT NULL
                                              GROUP BY TO_NUMBER(RL.INTERFACE_LINE_ATTRIBUTE5)
                                                     , RL.QUANTITY_INVOICED ) INV_AGG
                              WHERE  1=1
                              AND    DHA.HEADER_ID = DLA.HEADER_ID
                              AND    DLA.LINE_ID = DFLA.LINE_ID
                              AND    DFLA.FREIGHT_TERMS_CODE_F = FND.LOOKUP_CODE
                              AND    FND.LOOKUP_TYPE = 'WSH_FREIGHT_CHARGE_TERMS'
                              AND    DFLA.FULFILL_ORG_ID = HOU.ORGANIZATION_ID(+)
                              AND    DLA.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                              AND    DLA.INVENTORY_ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                              AND    DHA.LEGAL_ENTITY_ID = GLLEV.LEGAL_ENTITY_ID
                              AND    GLLEV.LEDGER_ID = GLL.LEDGER_ID
                              AND    GLP.PERIOD_SET_NAME = GLL.PERIOD_SET_NAME
                              AND    GLP.PERIOD_TYPE = GLL.ACCOUNTED_PERIOD_TYPE
                              AND    TRUNC(INV_AGG.INVOICE_DATE) BETWEEN GLP.START_DATE AND GLP.END_DATE
                              AND    DFLA.FULFILL_ORG_ID = iop.ORGANIZATION_ID(+)
                              AND    (
                                       GLP.PERIOD_YEAR IN ( :P_FISCAL_YEAR )
                                       OR LEAST(:P_FISCAL_YEAR) IS NULL )
                              AND    GLP.PERIOD_NAME = NVL(:P_Period, GLP.PERIOD_NAME)
                              AND    HCSUA.ATTRIBUTE16 IN ('DT'
                                                         , 'NA')
                              AND    (
                                       COALESCE(:P_Sales_Channel, NULL) IS NULL
                                       OR HCSUA.ATTRIBUTE16 IN (:P_Sales_Channel))
                              AND    (
                                       COALESCE(:P_Freight_Terms, NULL) IS NULL
                                       OR FND.MEANING IN (:P_Freight_Terms))
                              AND    (
                                       COALESCE(:P_Carrier, NULL) IS NULL
                                       OR SHIP.CARRIER IN (:P_Carrier))
                              AND    (
                                       COALESCE(:P_Corporate_Customer, NULL) IS NULL
                                       OR TO_CHAR(HCSUA.ATTRIBUTE_NUMBER2) IN (:P_Corporate_Customer))
                              AND    (
                                       COALESCE(:P_Product_Line, NULL) IS NULL
                                       OR EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   EGO_ITEM_EFF_B EIE_PL
                                              WHERE  EIE_PL.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                                              AND    EIE_PL.ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                                              AND    EIE_PL.CONTEXT_CODE = 'Planning Attributes'
                                              AND    EIE_PL.ATTRIBUTE_CHAR2 IN (:P_Product_Line) ) )
                              AND    (
                                       COALESCE(:P_Brand, NULL) IS NULL
                                       OR EXISTS
                                       (
                                              SELECT
                                                     1
                                              FROM   EGO_ITEM_EFF_B EIE_BR
                                              WHERE  EIE_BR.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
                                              AND    EIE_BR.ORGANIZATION_ID = ESIB.ORGANIZATION_ID
                                              AND    EIE_BR.CONTEXT_CODE = 'Sales Attributes'
                                              AND    EIE_BR.ATTRIBUTE_CHAR4 IN (:P_Brand) ) )
                              AND    DFLA.FULFILL_LINE_ID = SHIP.SOURCE_SHIPMENT_ID(+)
                              AND    DHA.HEADER_ID = DOA_SHIP.HEADER_ID
                              AND    DOA_SHIP.ADDRESS_USE_TYPE = 'SHIP_TO'
                              AND    DHA.SOLD_TO_PARTY_ID = HP.PARTY_ID
                              AND    HPS.PARTY_SITE_ID = DOA_SHIP.PARTY_SITE_ID
                              AND    HPS.PARTY_SITE_ID = HCASA.PARTY_SITE_ID
                              AND    HCASA.CUST_ACCT_SITE_ID = HCSUA.CUST_ACCT_SITE_ID
                              AND    HPS.LOCATION_ID = HL.LOCATION_ID
                              AND    ESIB.INVENTORY_ITEM_ID = EIE_PC.INVENTORY_ITEM_ID(+)
                              AND    ESIB.ORGANIZATION_ID = EIE_PC.ORGANIZATION_ID(+)
                              AND    DFLA.FULFILL_LINE_ID = DOC_AGG.FULFILL_LINE_ID(+)
                              AND    DHA.STATUS_CODE IN ('OPEN'
                                                       , 'CLOSED'
                                                       , 'PARTIAL_CLOSE') -- fixed
                              AND    ESIB.ITEM_CLASS_CODE = 'Finished_Good'
                              AND    DFLA.FULFILL_LINE_ID = INV_AGG.FULFILL_LINE_ID ) MAIN
                     , (
                                SELECT
                                         GJL.ATTRIBUTE2 ORDER_NUMBER
                                       , GJL.ATTRIBUTE3 ITEM_NUMBER
                                       , GLLEV2.LEGAL_ENTITY_ID
                                       , SUM(
                                           CASE
                                           WHEN
                                             GCC.SEGMENT3 = '72105'
                                           THEN
                                             NVL(GJL.ENTERED_DR, 0) - NVL(GJL.ENTERED_CR, 0)
                                           ELSE
                                             0
                                           END) Freight_Expense_Line_Haul
                                       , SUM(
                                           CASE
                                           WHEN
                                             GCC.SEGMENT3 = '72110'
                                           THEN
                                             NVL(GJL.ENTERED_DR, 0) - NVL(GJL.ENTERED_CR, 0)
                                           ELSE
                                             0
                                           END) Freight_Expense_Fuel_Surcharge
                                FROM     GL_JE_BATCHES GJB
                                       , GL_JE_HEADERS GJH
                                       , GL_JE_LINES GJL
                                       , GL_CODE_COMBINATIONS GCC
                                       , GL_LEDGER_LE_V GLLEV2
                                       , GL_LEDGERS GLL2
                                WHERE    GJB.JE_BATCH_ID = GJH.JE_BATCH_ID
                                AND      GJH.JE_HEADER_ID = GJL.JE_HEADER_ID
                                AND      GJL.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
                                AND      GJH.LEDGER_ID = GLL2.LEDGER_ID
                                AND      GLL2.LEDGER_ID = GLLEV2.LEDGER_ID
                                AND      GJL.ATTRIBUTE_CATEGORY = 'TMC'
                                AND      GCC.SEGMENT3 IN ('72105'
                                                        , '72110')
                                GROUP BY GJL.ATTRIBUTE2
                                       , GJL.ATTRIBUTE3
                                       , GLLEV2.LEGAL_ENTITY_ID ) GL_AGG
                     , (
                                SELECT
                                         TO_NUMBER(RL2.INTERFACE_LINE_ATTRIBUTE5) FULFILL_LINE_ID
                                       , DHA2.ORDER_NUMBER
                                       , DLA2.INVENTORY_ITEM_ID
                                       , DLA2.INVENTORY_ORGANIZATION_ID
                                       , RL2.QUANTITY_INVOICED TOTAL_SHIPPED_UNITS
                                       , SUM(DFLA2.extended_amount) TOTAL_EXTENDED_AMOUNT
                                FROM     DOO_HEADERS_ALL DHA2
                                       , DOO_LINES_ALL DLA2
                                       , DOO_FULFILL_LINES_ALL DFLA2
                                       , RA_CUSTOMER_TRX_ALL RCT2
                                       , RA_CUSTOMER_TRX_LINES_ALL RL2
                                WHERE    DHA2.HEADER_ID = DLA2.HEADER_ID
                                AND      DLA2.LINE_ID = DFLA2.LINE_ID
                                AND      DHA2.STATUS_CODE IN ('OPEN'
                                                            , 'CLOSED'
                                                            , 'PARTIAL_CLOSE') -- fixed
                                AND      RCT2.CUSTOMER_TRX_ID = RL2.CUSTOMER_TRX_ID
                                AND      RCT2.COMPLETE_FLAG = 'Y'
                                AND      RCT2.TRX_CLASS IN ('INV'
                                                          , 'CM'
                                                          , 'ONACC')
                                AND      RL2.LINE_TYPE = 'LINE'
                                AND      RL2.INTERFACE_LINE_ATTRIBUTE5 IS NOT NULL
                                AND      DFLA2.FULFILL_LINE_ID = TO_NUMBER(RL2.INTERFACE_LINE_ATTRIBUTE5)
                                GROUP BY TO_NUMBER(RL2.INTERFACE_LINE_ATTRIBUTE5)
                                       , DHA2.ORDER_NUMBER
                                       , DLA2.INVENTORY_ITEM_ID
                                       , DLA2.INVENTORY_ORGANIZATION_ID
                                       , RL2.QUANTITY_INVOICED ) ORDER_TOT
                WHERE  TO_CHAR(MAIN.ORDER_NUMBER) = GL_AGG.ORDER_NUMBER(+)
                AND    GL_AGG.ITEM_NUMBER(+) = MAIN.ITEM_NUMBER
                AND    GL_AGG.LEGAL_ENTITY_ID(+) = MAIN.LEGAL_ENTITY_ID
                AND    MAIN.FULFILL_LINE_ID = ORDER_TOT.FULFILL_LINE_ID(+)
                AND    TO_CHAR(MAIN.ORDER_NUMBER) = ORDER_TOT.ORDER_NUMBER(+)
                AND    MAIN.INVENTORY_ITEM_ID = ORDER_TOT.INVENTORY_ITEM_ID(+)
                AND    MAIN.INVENTORY_ORGANIZATION_ID = ORDER_TOT.INVENTORY_ORGANIZATION_ID(+) ) X
ORDER BY X.FISCAL_YEAR ASC
       , X.FISCAL_MONTH ASC
       , X.CORPORATE_CUSTOMER ASC
       , X.ORDER_NUMBER ASC
       , X.ITEM_NUMBER       ASC