-- ============================================================
-- REPORT  : Invoices Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, HR_ORGANIZATION_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_CUST_NAME, :P_CUST_NUM, :P_INVOICE_NUMBER, :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 501.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH INVOICE_DETAILS AS
  (
    SELECT
      RCT.TRX_NUMBER                   AS Invoice_Number
      , HP.PARTY_NAME                  AS CUSTOMER_NAME
      , HC.ACCOUNT_NUMBER              AS CUSTOMER_NUMBER
      , RT.NAME                        AS INVOICE_TYPE
      , RCT.TRX_DATE                   AS INVOICE_DATE
      , RCTL.QUANTITY_INVOICED         AS INVOICED_QUANTITY
      , RCTL.UOM_CODE                  AS INVOICE_LINE_UOM
      , RCTL.INTERFACE_LINE_ATTRIBUTE7 AS SHIPMENT_INVENTORY
      , RCTL.INTERFACE_LINE_ATTRIBUTE5
      ,rctl.LINE_NUMBER AS INVOICE_LINE_NUMBER
      ,hl.CITY
      ,HCSU.ATTRIBUTE1 REGION
      ,NVL(RCTL.EXTENDED_AMOUNT,0)INVOICE_LINE_AMOUNT
    FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTL
      , RA_CUST_TRX_TYPES_ALL RT
      , HZ_CUST_ACCOUNTS HC
      , HZ_PARTIES HP
      , HZ_PARTY_SITES HPS
      , HZ_LOCATIONS hl
      ,HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
    WHERE
      1                          = 1
    AND RCT.CUSTOMER_TRX_ID      =RCTL.CUSTOMER_TRX_ID
    AND RCT.BILL_TO_CUSTOMER_ID  = HC.CUST_ACCOUNT_ID(+)
    AND HC.STATUS                = 'A'
    AND HP.PARTY_ID              = HC.PARTY_ID
    AND RCT.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
    AND HP.PARTY_ID              = HPS.PARTY_ID
    AND hl.LOCATION_ID           = HPS.LOCATION_ID
    AND HCAS.PARTY_SITE_ID       = HPS.PARTY_SITE_ID
    AND HCAS.CUST_ACCT_SITE_ID   = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID     = hc.CUST_ACCOUNT_ID
    AND HP.PARTY_TYPE            = 'ORGANIZATION'
    AND RCT.bill_to_site_use_id  = HCSU.site_use_id(+)
    -- and RCT.TRX_NUMBER ='24101000012'
  )
  , SALES_ORDER_DETAILS AS
  (
    SELECT
      DHA.ORDER_NUMBER         AS SO_ORDER_NUMBER
      , LPS.MEANING            AS SO_ORDER_TYPE
      , ESIV.ITEM_NUMBER       AS SO_ITEM_NUMBER
      , ESIV.DESCRIPTION       AS SO_ITEM_DESCRIPTION
      , ESIV.ITEM_TYPE         AS SO_ITEM_TYPE
      , HP_BILL.PARTY_NUMBER   AS SO_CUSTOMER_NUMBER
      , HP_BILL.PARTY_NAME     AS SO_CUSTOMER_NAME
      , DFLA.STATUS_CODE       AS SO_LINE_STATUS_CODE
      , HRU.NAME               AS SO_Order_Business_Unit
      , DFLA.fulfill_line_id   AS fulfill_line_id
      , ID.Invoice_Number      AS Invoice_Number
      , ID.CUSTOMER_NAME       AS CUSTOMER_NAME
      , ID.CUSTOMER_NUMBER     AS CUSTOMER_NUMBER
      , ID.INVOICE_TYPE        AS INVOICE_TYPE
      , ID.Invoice_Date        AS Invoice_Date
      , ID.Invoiced_Quantity   AS Invoiced_Quantity
      , ID.Invoice_Line_Uom    AS Invoice_Line_Uom
      , ID.Shipment_Inventory  AS Shipment_Inventory
      , ID.INVOICE_LINE_NUMBER AS INVOICE_LINE_NUMBER
      , ID.CITY                AS Customer_City
      ,dfla.fulfill_line_number
      ,dla.line_number
      ,DHE.ATTRIBUTE_CHAR2    AS Order_Region_Code
      ,ID.REGION              AS Customer_Region
      ,ID.INVOICE_LINE_AMOUNT AS Amount_SAR
      ,INV.ORGANIZATION_CODE  AS Org_Name
      ,NULL                   AS Order_Region
      -- ,NULL                   AS Order_Country
      ,NULL AS Item_Principle
      ,NULL AS Customer_Channel
      ,NULL AS Customer_Sub_Channel
      ,NULL AS Qty_Ctn
      ,NULL AS Qty_Mt
      ,NULL AS Invoice_Line_Discount_Amo
      ,(
        SELECT
          bl_loc.country
        FROM
          ---bill-to
          hz_locations bl_loc
          , hz_party_sites blpty_site
          , hz_cust_acct_sites_all blcasa
          , hz_cust_site_uses_all blcsua
          , hz_cust_accounts blacct
          , hz_parties bl_party
          , doo_order_addresses bill_doa
        WHERE
          1 = 1
          ---bill_to-----
        AND bl_party.party_id                                       = blacct.party_id
        AND blacct.cust_account_id                                  = blcasa.cust_account_id
        AND blpty_site.location_id                                  = bl_loc.location_id (      +)
        AND blcasa.party_site_id                                    = blpty_site.party_site_id (+)
        AND blcsua.cust_acct_site_id                                = blcasa.cust_acct_site_id
        AND bill_doa.cust_acct_site_use_id                          = blcsua.site_use_id (+)
        AND dha.header_id                                           = bill_doa.header_id (+)
        AND bill_doa.address_use_type (                          +) = 'BILL_TO'
        AND bill_doa.fulfill_line_id (                           +) IS NULL
        AND ROWNUM = 1 ) AS Order_Country
    FROM
      DOO_HEADERS_ALL DHA
      , DOO_LINES_ALL DLA
      , DOO_FULFILL_LINES_ALL DFLA
      , FND_LOOKUPS LPS
      , EGP_SYSTEM_ITEMS_VL ESIV
      , HR_ORGANIZATION_UNITS HRU
      , HZ_PARTIES HP_BILL
      , INVOICE_DETAILS ID
      , DOO_HEADERS_EFF_B DHE
      ,INV_ORG_PARAMETERS INV
    WHERE
      1                               =1
    AND DHA.SUBMITTED_FLAG            = 'Y'
    AND DHA.SOLD_TO_PARTY_ID          = HP_BILL.PARTY_ID(+)
    AND DHA.HEADER_ID                 = DLA.HEADER_ID
    AND DLA.LINE_ID                   = DFLA.LINE_ID
    AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
    AND DHA.order_type_code           = lps.lookup_code
    AND UPPER(LPS.LOOKUP_TYPE)        = 'ORA_DOO_ORDER_TYPES'
    AND DHA.ORG_ID                    = HRU.ORGANIZATION_ID (+)
    AND ID.interface_line_attribute5  = DFLA.fulfill_line_id
    AND DHE.HEADER_ID                 =DHA.HEADER_ID
    AND DHE.CONTEXT_CODE              ='Additional Information'
    AND DFLA.FULFILL_ORG_ID           =INV.ORGANIZATION_ID
    -- AND DHA.ORDER_NUMBER              ='50000059'
  )
SELECT
  *
FROM
  SALES_ORDER_DETAILS SO
  where 1=1
  AND (
    SO.SO_ORDER_NUMBER IN (:P_ORDER )
  OR COALESCE(:P_ORDER, NULL) IS NULL )
  AND (
    SO.SO_CUSTOMER_NUMBER IN (:P_CUST_NUM )
  OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
AND (
    SO.SO_CUSTOMER_NAME IN (:P_CUST_NAME )
  OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
  AND (
    SO.Invoice_Number IN (:P_INVOICE_NUMBER )
  OR COALESCE(:P_INVOICE_NUMBER, NULL) IS NULL )
  order by SO.SO_ORDER_NUMBER, SO.Invoice_Number