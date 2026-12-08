-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : EGP_CUSTOMER_ITEM_XREFS, EGP_CUSTOMER_ITEMS, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 77@2024-09-18_111306 (last saved 2025-07-28)
-- FAMILY  : F216 (variant)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  RCTA.CUSTOMER_TRX_ID
  , (
    SELECT
      TYPE
    FROM
      RA_CUST_TRX_TYPES_ALL
    WHERE
      CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID ) trx_type
  , RCTL.LINE_NUMBER
  , rctl.customer_trx_line_id
  , MSIB.item_number ITEM_CODE
  , (
    SELECT
      eci.CUSTOMER_ITEM_NUMBER
    FROM
      EGP_CUSTOMER_ITEM_XREFS ecix
      , EGP_CUSTOMER_ITEMS eci
    WHERE
      eci.CUSTOMER_ID          = HCA1.cust_account_id
    AND ecix.INVENTORY_ITEM_ID = MSIB.INVENTORY_ITEM_ID
    AND ecix.customer_item_id  = eci.customer_item_id) CUST_ITEM_REF
  ,
  CASE
  WHEN
    MSIB.item_number IS NOT NULL
  THEN
    (
      SELECT
        description
      FROM
        egp_system_items_tl
      WHERE
        inventory_item_id = msib.inventory_item_id
      AND language        = 'US'
      AND ROWNUM          = 1 )
  WHEN
    MSIB.item_number IS NULL
  THEN
    RCTL.DESCRIPTION
  END ITEM_CODE_EN
  , (
    SELECT
      long_description
    FROM
      egp_system_items_tl
    WHERE
      inventory_item_id = msib.inventory_item_id
    AND language        = 'US'
    AND ROWNUM          = 1 ) CF_ITEM_DESC_AR
  , RCTL.UOM_CODE
  ,
  CASE
  WHEN
    (
      SELECT
        TYPE
      FROM
        RA_CUST_TRX_TYPES_ALL
      WHERE
        CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID) IN ('INV'
                                                             ,'DM')
  THEN
    RCTL.QUANTITY_INVOICED
  WHEN
    (
      SELECT
        TYPE
      FROM
        RA_CUST_TRX_TYPES_ALL
      WHERE
        CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID) = 'CM'
  THEN
    nvl(RCTL.QUANTITY_CREDITED, RCTL.QUANTITY_INVOICED)
  END QUANTITY_INVOICED
  , RCTL.UNIT_SELLING_PRICE
  , RCTL.LINE_TYPE
  , TO_CHAR(
  (
    SELECT
      TAX_RATE
    FROM
      RA_CUSTOMER_TRX_LINES_ALL RACTL
    WHERE
      LINK_TO_CUST_TRX_LINE_ID = RCTL.CUSTOMER_TRX_LINE_ID
    AND RACTL.ORG_ID           = RCTL.ORG_ID ) ) ||'%' RATE_PERCENT
  ,
  /*--- Change on 26/12/2019 ---*/
  (
    SELECT
      TAX_RATE
    FROM
      RA_CUSTOMER_TRX_LINES_ALL RACTL
    WHERE
      LINK_TO_CUST_TRX_LINE_ID = RCTL.CUSTOMER_TRX_LINE_ID
    AND RACTL.ORG_ID           = RCTL.ORG_ID) TAX_RATE
  ,
  /*--- Change on 27/11/2019 ---*/
  CASE
  WHEN
    HL.COUNTRY <> 'SA'
  Then
    '??? ????? ??????? ?? ??????? ?????? ?????? ??????? ????? ??? ??????? ???? ?????? 32'
  END VAT_REASON
  , ROUND(
    (
      CASE
      WHEN
        (
          SELECT
            TYPE
          FROM
            RA_CUST_TRX_TYPES_ALL
          WHERE
            CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID ) IN ('INV'
                                                                  ,'DM')
      THEN
        (RCTL.QUANTITY_INVOICED * RCTL.UNIT_SELLING_PRICE)
      WHEN
        (
          SELECT
            TYPE
          FROM
            RA_CUST_TRX_TYPES_ALL
          WHERE
            CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID ) = 'CM'
      THEN
        (nvl(RCTL.QUANTITY_CREDITED, RCTL.QUANTITY_INVOICED) * RCTL.UNIT_SELLING_PRICE)
      END), 2 ) CF_LINE_NET_AMT
  , 0 DISCOUNT
  , (
    CASE
    WHEN
      (
        SELECT
          TAX_RATE
        FROM
          RA_CUSTOMER_TRX_LINES_ALL RACTL
        WHERE
          LINK_TO_CUST_TRX_LINE_ID = RCTL.CUSTOMER_TRX_LINE_ID
        AND RACTL.ORG_ID           = RCTL.ORG_ID) <> 0
    THEN
      ROUND(NVL(RCTL.TAX_RECOVERABLE, 0), 2)
    ELSE
      0
    END) CF_VAT_AMT
  , ROUND(
    (
      CASE
      WHEN
        (
          SELECT
            TYPE
          FROM
            RA_CUST_TRX_TYPES_ALL
          WHERE
            CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID ) IN ('INV'
                                                                  ,'DM')
      THEN
        ((RCTL.QUANTITY_INVOICED * RCTL.UNIT_SELLING_PRICE) + NVL(RCTL.TAX_RECOVERABLE,0))
      WHEN
        (
          SELECT
            TYPE
          FROM
            RA_CUST_TRX_TYPES_ALL
          WHERE
            CUST_TRX_TYPE_SEQ_ID = RCTA.CUST_TRX_TYPE_SEQ_ID ) = 'CM'
      THEN
        ((nvl(RCTL.QUANTITY_CREDITED, RCTL.QUANTITY_INVOICED) * RCTL.UNIT_SELLING_PRICE) + NVL(RCTL.TAX_RECOVERABLE,0))
      END), 2 ) CF_INCL_VAT_AMT
  , RCTL.DESCRIPTION RA_DESCRIPTION
FROM
  RA_CUSTOMER_TRX_LINES_ALL RCTL
  , RA_CUSTOMER_TRX_ALL RCTA
  , EGP_SYSTEM_ITEMS_B MSIB
  , HZ_CUST_SITE_USES_ALL HCS
  , HZ_CUST_ACCT_SITES_ALL HCAS
  , HZ_LOCATIONS HL
  , HZ_PARTY_SITES HPS
  , hz_party_site_uses hpsu
  , --added for Fusion
  HZ_PARTIES HP1
  , HZ_CUST_ACCOUNTS HCA1
WHERE
  1                                                    = 1
AND rcta.customer_trx_id                               = rctl.customer_trx_id
AND RCTL.INVENTORY_ITEM_ID                             = MSIB.INVENTORY_ITEM_ID(+)
AND RCTL.WAREHOUSE_ID                                  = MSIB.ORGANIZATION_ID(  +)
AND RCTA.ship_to_party_id                              = HP1.PARTY_ID(          +) --added for Fusion
AND HCA1.PARTY_ID(                                  +) = HP1.PARTY_ID
  --AND RCTA.SHIP_TO_SITE_USE_ID = HCS.SITE_USE_ID(+) --commented for Fusion
AND rcta.ship_to_party_site_use_id                              = hpsu.party_site_use_id(                     +) --added for Fusion
AND hpsu.party_site_id                                          = hps.party_site_id (                         +) --added for Fusion
AND HCS.CUST_ACCT_SITE_ID                                       = HCAS.CUST_ACCT_SITE_ID (                    +)
AND hcs.bill_to_site_use_id (                                                    +) = rcta.bill_to_site_use_id --added for Fusion
AND HCAS.PARTY_SITE_ID (                                                         +) = HPS.PARTY_SITE_ID
AND HPS.LOCATION_ID                                             = HL.LOCATION_ID(+)
AND RCTL.LINE_TYPE                                              = 'LINE'