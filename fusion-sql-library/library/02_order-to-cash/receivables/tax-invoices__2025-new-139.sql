-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, DOO_HEADERS_ALL, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_B, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, OKC_K_HEADERS_ALL_B, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 139@2024-10-07_123339 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT --ORG_ID,
  distinct X.TRX_SOURCE
  ,X.INVOICE_DATE AS_OF_DATE
  ,'Online' Order_Source
  ,
  case
  WHEN
    X.TRX_CLASS = 'CM'
  THEN
    'RETURN'
  ELSE
    'ORDER'
  END ORDER_CATEGORY
  ,
  CASE
  WHEN
    to_char(X.INVOICE_DATE,'DAY') = 5
  THEN
    0
  ELSE
    1
  END is_working_day
  ,X.TRX_CLASS
  ,X.MONTH
  ,x.ORDER_TYPE
  ,X.INVOICE_NO TRX_NO
  ,X.EBS_TRX_NO_REF
  , X.INVOICE_DATE TRX_DATE
  ,X.CT_REFERENCE REFERENCE
  ,X.iNVOICE_CURRENCY_CODE
  ,X.ACCOUNT_NUMBER CUSTOMER_NUMBER
  ,X.CUST_NAME CUSTOMER_NAME
  --    , x.bill_site_use_id
  , (
    SELECT
      TO_CHAR(DUE_DATE,'yyyy-mm-dd')
    FROM
      AR_PAYMENT_SCHEDULES_ALL
    WHERE
      CUSTOMER_TRX_ID = X.CUST_TRX_ID) DUE_DATE
  ,X.ORDER_NUMBER ORDER_NUMBER
  -- ,X.FULFILL_LINE_ID
  ,X.LINE_NUMBER
  -- ,X.INVENTORY_ITEM_ID
  ,(
    SELECT
      ITEM_NUMBER
    FROM
      egp_system_items
    WHERE
      inventory_item_id = X.INVENTORY_ITEM_ID
      --AND language = 'US'
    AND ROWNUM = 1 ) iTEM_CODE
  ,X.DESCRIPTION
  ,X.QUANTITY
  --  ,X.QUANTITY_INVOICED
  --  ,X.QUANTITY_CREDITED
  ,X.uom_CODE
  , X.UNIT_SELLING_PRICE UNIT_PRICE
  , X.DELIVERY_NO DELIVERY_NO
  , X.DELIVERY_DATE DELIVERY_DATE
  ,X.PURCHASE_ORDER CUSTOMER_PO_NO
  , ROUND(NVL(x.excluding_vat,0), 2) TOTAL_without_TAX
  , x.tax_rate TAX_RATE
  , ROUND(NVL(x.vat_amt,0), 2) TAX_AMT
  , ROUND(NVL(x.excluding_vat,0), 2) + ROUND(NVL(x.vat_amt,0), 2) TOTAL_with_TAX
  --***********************************
  --    ,X.ORDER_HEADER_ID
  --    , X.CUST_TRX_ID CUST_TRX_ID
  , X.SHIP_CUST_NAME SHIP_CUST_NAME
  --    , X.ORGANIZATION_NAME_PHONETIC SHIP_CUST_NAME_AR
  --    , X.SHIP_TO_LOC SHIP_TO_LOC
  --    , X.SHIP_TO_ADDR1 SHIP_TO_ADDR1
  --    , X.SHIP_TO_AR_ADDR1 SHIP_TO_AR_ADDR1
  --    , X.SHIP_TO_ADDR2 SHIP_TO_ADDR2
  --    , X.SHIP_TO_AR_ADDR2 SHIP_TO_AR_ADDR2
  --, X.SHIP_TO_ADDR3 SHIP_TO_ADDR3
  --, X.SHIP_TO_ADDR4 SHIP_TO_ADDR4
  --    , X.SHIP_TO_ADDR5 SHIP_TO_ADDR5
  , X.BILL_CUST_NAME BILL_CUST_NAME
  --  , X.PARTY_SITE_ID PARTY_SITE_ID
  --  , X.ORGANIZATION_NAME_PHONETIC BILL_CUST_NAME_AR
  , X.BILL_TO_LOC BILL_TO_LOC
  , X.BILL_TO_ADDR1 BILL_TO_ADDR1
  --  , X.BILL_TO_AR_ADDR1 BILL_TO_AR_ADDR1
  , X.BILL_TO_ADDR2 BILL_TO_ADDR2
  --  , X.BILL_TO_AR_ADDR2 BILL_TO_AR_ADDR2
  , X.BILL_TO_ADDR5 BILL_TO_ADDR5
  , X.SALESREP_NAME SALESREP_NAME
  ,substr(X.IFI_DSR_CATEGORY,0,instr(X.IFI_DSR_CATEGORY,'.',1)-1) Product_Type
  ,substr(X.IFI_DSR_CATEGORY,instr(X.IFI_DSR_CATEGORY,'.',1,1)+1 , (instr(X.IFI_DSR_CATEGORY,'.',1,2)-1 - instr(X.IFI_DSR_CATEGORY,'.',1,1))) Category_level1
  ,substr(X.IFI_DSR_CATEGORY,instr(X.IFI_DSR_CATEGORY,'.',1,2)+1 , 100) Category_level2
  --  , X.CUSTOMER_VAT_REG_NO CUSTOMER_VAT_REG_NO
  ,X.BILL_TO_CUSTOMER_ID
  ,X.BILL_TO_ADDRESS_ID
  --,X.SHIP_TO_CUSTOMER_ID
  --,X.SHIP_TO_ADDRESS_ID
  -- ,X.PRIMARY_RESOURCE_SALESREP_ID
  ,X.INVENTORY_ITEM_ID
  ,X.IFI_DSR_CATEGORY
  ,X.QUANTITY_MT
  ,x.city
  ,x.Rev_account
  ,x.account_CLASS
  ,X.CUSTOMER_TRX_ID
  ,X.agreement_number
  -- ,X.CUSTOMER_TRX_LINE_ID
  --  , x.ship_site_use_id
  --  , x.ship_to_bill_site_use_id
  --  , x.ship_to_location_id
  --  , x.bill_to_location_id
FROM
  (
    SELECT
      RCTA.INTERFACE_HEADER_CONTEXT TRX_SOURCE
      , RCTL.LINE_NUMBER
      ,RCTL.INVENTORY_ITEM_ID
      ,RCTL.DESCRIPTION
      ,HP.PARTY_ID
      , RCTA.ORG_ID
      ,RCTA.PURCHASE_ORDER
      ,RCTA.iNVOICE_CURRENCY_CODE
      ,RCTA.CT_REFERENCE
      ,RCTA.TRX_NUMBER INVOICE_NO
      , rcta.last_update_date
      , HP.PARTY_NAME CUST_NAME
      , HCA.ACCOUNT_NUMBER
      , TO_CHAR(RCTA.TRX_DATE,'YYYY-MM') MONTH
      , RCTA.TRX_DATE INVOICE_DATE
      , RCTA.TRX_CLASS
      , RCTL.INTERFACE_LINE_ATTRIBUTE4 ORDER_TYPE
      , RCTL.INTERFACE_LINE_ATTRIBUTE3 ORDER_NUMBER
      , RCTL.INTERFACE_LINE_ATTRIBUTE5 FULFILL_LINE_ID
      , RCTA.ATTRIBUTE10 ATTRIBUTE10
      ,
      CASE
      WHEN
        RCTA.TRX_CLASS = 'CM'
      THEN
        RCTL.QUANTITY_CREDITED
      ELSE
        RCTL.QUANTITY_INVOICED
      END QUANTITY
      ,RCTL.QUANTITY_INVOICED
      ,RCTL.QUANTITY_CREDITED
      ,RCTL.uom_CODE
      , RCTL.UNIT_SELLING_PRICE
      , RCTA.CUSTOMER_TRX_ID CUST_TRX_ID
      ,
      --------SHIP TO
      HP1.PARTY_NAME SHIP_CUST_NAME
      , hca.account_name ORGANIZATION_NAME_PHONETIC
      , -- HP.ORGANIZATION_NAME_PHONETIC,
      HCS.LOCATION SHIP_TO_LOC
      , hl.location_id ship_to_location_id
      , HL.ADDRESS1 SHIP_TO_ADDR1
      ,
      --HCAS.ATTRIBUTE1 SHIP_TO_AR_ADDR1,
      hl.short_description SHIP_TO_AR_ADDR1
      , HL.ADDRESS2 SHIP_TO_ADDR2
      ,
      --HCAS.ATTRIBUTE2 SHIP_TO_AR_ADDR2,
      hl.description SHIP_TO_AR_ADDR2
        , HL.ADDRESS3 SHIP_TO_ADDR3
        , HL.ADDRESS4 SHIP_TO_ADDR4
        , DECODE (HL.CITY
        ,NULL, NULL
          ,HL.CITY || ', ')|| DECODE (HL.STATE
        ,NULL, HL.PROVINCE || ', '
          ,HL.STATE || ', ')|| DECODE (HL.POSTAL_CODE
        , NULL, NULL
          , HL.POSTAL_CODE || ', ')|| DECODE (HL.COUNTRY
        , NULL, NULL
          , HL.COUNTRY) SHIP_TO_ADDR5
      , HL.CITY
      ,
      ----------BILL TO
      HP.PARTY_NAME BILL_CUST_NAME
      , HPS.PARTY_SITE_ID
      ,
      /*--- New Field added on 22/3/18 to fetch customer vat number from either account or site level---*/
      HCS1.LOCATION BILL_TO_LOC
      , hl1.location_id bill_to_location_id
      , HL1.ADDRESS1 BILL_TO_ADDR1
      ,
      --HCAS1.ATTRIBUTE1 BILL_TO_AR_ADDR1,
      hl.short_description BILL_TO_AR_ADDR1
      , HL1.ADDRESS1 BILL_TO_ADDR2
      --HCAS1.ATTRIBUTE1 BILL_TO_AR_ADDR2,
        ,hl.description BILL_TO_AR_ADDR2
        , DECODE (HL1.CITY
        ,NULL, NULL
          , HL1.CITY || ', ')|| DECODE (HL1.STATE
        , NULL, HL1.PROVINCE || ', '
          ,HL1.STATE || ', ')|| DECODE (HL1.POSTAL_CODE
        , NULL, NULL
          ,HL1.POSTAL_CODE || ', ' ) || DECODE (HL1.COUNTRY
        , NULL, NULL
          , HL1.COUNTRY) BILL_TO_ADDR5
      ,
      ------ DELIVERY DETAILS
      RCTL.INTERFACE_LINE_ATTRIBUTE7 DELIVERY_NO
      , TO_CHAR(RCTA.TRX_DATE,'RRRR-MM-DD') DELIVERY_DATE
      , (
        SELECT Distinct
          JRR.party_name ASE_NAME
        FROM
          --HZ_CUST_SITE_USES_ALL HCSUA,
          JTF_RS_SALESREPS JRS
          , HZ_PARTIES JRR --JTF.JTF_RS_RESOURCE_EXTNS_TL JRR
        WHERE
          RCTA.PRIMARY_RESOURCE_SALESREP_ID = JRS.resource_SALESREP_ID
        AND JRS.RESOURCE_ID                 = JRR.party_id
          --AND JRR.LANGUAGE = 'US'
          --AND SITE_USE_ID = HCS1.SITE_USE_ID
        AND JRS.STATUS = 'A' ) SALESREP_NAME
      --, ' ' CUSTOMER_VAT_REG_NO
      --,ptp.rep_registration_number VAT_GROUP_NUMBER
      , --added for Fusion
      RCTA.PREVIOUS_CUSTOMER_TRX_ID
      , HCS1.site_use_id bill_site_use_id
      , hcs.site_use_id ship_site_use_id
      , hcs.bill_to_site_use_id ship_to_bill_site_use_id
      , RCTL.EXTENDED_AMOUNT excluding_vat
      , RCTL.TAX_RECOVERABLE vat_amt
      , (
        SELECT distinct
          RCTL.tax_rate
        FROM
          RA_CUSTOMER_TRX_LINES_ALL RCTL
        WHERE
          RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
        AND RCTL.LINE_TYPE     = 'TAX'
        AND rownum             = 1) tax_rate
      ,RCTA.BILL_TO_CUSTOMER_ID
      ,RCTA.BILL_TO_ADDRESS_ID
      ,RCTA.SHIP_TO_CUSTOMER_ID
      ,RCTA.SHIP_TO_ADDRESS_ID
      ,RCTA.PRIMARY_RESOURCE_SALESREP_ID
      ,RCTA.ATTRIBUTE1 EBS_TRX_NO_REF-------------------
      , (
        select distinct
          d.category_code
          --instr(d.category_code,'.',1,1)-1,
          --instr(d.category_code,'.',1,2)-1,
          --substr(d.category_code,0,instr(d.category_code,'.',1)-1) Product_Type,
          --substr(d.category_code,instr(d.category_code,'.',1,1)+1 , (instr(d.category_code,'.',1,2)-1 - instr(d.category_code,'.',1,1))) Category_level1,
          --substr(d.category_code,instr(d.category_code,'.',1,2)+1 , 100) Category_level2
        from
          fusion.egp_item_categories a
          , fusion.egp_system_items_b b
          , fusion.inv_org_parameters c
          , fusion.egp_categories_b d
          , fusion.egp_category_sets_b e
        where
          a.inventory_item_id   = b.inventory_item_id
        and a.organization_id   = b.organization_id
        and a.organization_id   = c.organization_id
        and a.category_id       = d.category_id
        and e.category_set_id   = a.category_set_id
        and b.INVENTORY_ITEM_ID = RCTL.INVENTORY_ITEM_ID -- the link
          --and b.item_number = 'CN43M4GREX'
        and e.catalog_code = 'IFI_DSR_CATEGORY'
        and rownum         = 1) IFI_DSR_CATEGORY----------------------
      ,
      CASE
      WHEN
        RCTA.TRX_CLASS = 'ONACC'
      THEN
        NULL
      WHEN
        RCTL.UOM_CODE IS NULL
      THEN
        NULL
      ELSE
        inv_convert.inv_um_convert_no_precision(RCTL.INVENTORY_ITEM_ID,(
          CASE
          WHEN
            RCTA.TRX_CLASS = 'CM'
          THEN
            ABS(RCTL.QUANTITY_CREDITED)*-1
          ELSE
            RCTL.QUANTITY_INVOICED
          END),RCTL.uom_CODE,'MT' ,NULL,NULL)
      END QUANTITY_MT
      ,RCTL.CUSTOMER_TRX_ID
      ,RCTL.CUSTOMER_TRX_LINE_ID
      ,(
        SELECT
          GL.SEGMENT1||'-'||GL.SEGMENT2||'-'||GL.SEGMENT3||'-'||GL.SEGMENT4||'-'||GL.SEGMENT5||'-'||GL.SEGMENT6||'-'||GL.SEGMENT7||'-'||GL.SEGMENT8||'-'||GL.SEGMENT9 REV_CHARGE_ACCOUNT
        FROM
          RA_CUST_TRX_LINE_GL_DIST_ALL RCTLG
          , GL_CODE_COMBINATIONS GL
        WHERE
          RCTLG.CODE_COMBINATION_ID = GL.CODE_COMBINATION_ID
          --AND   CUSTOMER_TRX_ID = 36751958
        AND RCTLG.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
          -- AND   RCTLG.CUSTOMER_TRX_LINE_ID = 60131 --X.CUSTOMER_TRX_ID
          --                AND   ACCOUNT_SET_FLAG = 'N'
        AND ACCOUNT_CLASS IN ('REV'
                             ,'UNEARN')
        AND ROWNUM = 1 ) Rev_account
      ,(
        SELECT
          GL.SEGMENT3--ACCOUNT_CLASS
        FROM
          RA_CUST_TRX_LINE_GL_DIST_ALL RCTLG
          , GL_CODE_COMBINATIONS GL
        WHERE
          RCTLG.CODE_COMBINATION_ID = GL.CODE_COMBINATION_ID
          --AND   CUSTOMER_TRX_ID = 36751958
        AND RCTLG.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
          -- AND   RCTLG.CUSTOMER_TRX_LINE_ID = 60131 --X.CUSTOMER_TRX_ID
          --                AND   ACCOUNT_SET_FLAG = 'N'
        AND ACCOUNT_CLASS IN ('REV'
                             ,'UNEARN')
        AND ROWNUM = 1 ) account_CLASS
      ,(
        SELECT
          okh.contract_number
        FROM
          doo_headers_all dha
          ,OKC_K_HEADERS_ALL_B okh
          ,RA_CUSTOMER_TRX_LINES_ALL RCTL
        WHERE
          RCTL.CUSTOMER_TRX_ID      = RCTA.CUSTOMER_TRX_ID
        AND RCTL.LINE_TYPE          = 'LINE'
        AND dha.order_number        = RCTL.INTERFACE_LINE_ATTRIBUTE3
        AND dha.ORG_ID              = RCTL.ORG_ID
        AND dha.submitted_flag      = 'Y'
        AND dha.agreement_header_id = okh.id
        AND okh.major_version       =
          (
            SELECT
              MAX(okh1.major_version)
            FROM
              OKC_K_HEADERS_ALL_B okh1
            WHERE
              okh1.contract_number = okh.contract_number )
        and rownum                 =1 )agreement_number
    FROM
      RA_CUSTOMER_TRX_ALL RCTA
      , RA_CUSTOMER_TRX_LINES_ALL RCTL
      , HZ_PARTIES HP
      , HZ_CUST_ACCOUNTS HCA
      , zx_party_tax_profile ptp       --------------------
      ,HZ_CUST_SITE_USES_ALL HCS
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_LOCATIONS HL
      , HZ_PARTY_SITES HPS
      , hz_party_site_uses hpsu
      --added for Fusion
      , HZ_PARTIES HP1
      , HZ_CUST_ACCOUNTS HCA1       --------------------
      , HZ_CUST_SITE_USES_ALL HCS1
      , HZ_CUST_ACCT_SITES_ALL HCAS1
      , HZ_LOCATIONS HL1
      , HZ_PARTY_SITES HPS1
      , HZ_PARTIES HP2
      , HZ_CUST_ACCOUNTS HCA2
    WHERE
      1                      =1
    AND rcta.customer_trx_id = rctl.customer_trx_id
    AND RCTL.LINE_TYPE       = 'LINE'
    AND RCTA.ORG_ID          = 300000004662556
      --:P_ORG_ID
      --AND RCTA.SOLD_TO_CUSTOMER_ID = HCA.CUST_ACCOUNT_ID --commented for Fusion
    AND rcta.sold_to_party_id = hp.party_id --added for Fusion
    AND HCA.PARTY_ID          = HP.PARTY_ID
    AND hp.party_id           = ptp.party_id (+) ----------------------------------------------
      --AND RCTA.SHIP_TO_CUSTOMER_ID = HCA1.CUST_ACCOUNT_ID(+) --commented for Fusion
    AND RCTA.ship_to_party_id                   = HP1.PARTY_ID(+) --added for Fusion
    AND HCA1.PARTY_ID(                       +) = HP1.PARTY_ID
      --AND RCTA.SHIP_TO_SITE_USE_ID = HCS.SITE_USE_ID(+) --commented for Fusion
    AND rcta.ship_to_party_site_use_id                               = hpsu.party_site_use_id(                     +) --added for Fusion
    AND hpsu.party_site_id                                           = hps.party_site_id (                         +) --added for Fusion
    AND HCS.CUST_ACCT_SITE_ID                                        = HCAS.CUST_ACCT_SITE_ID (                    +)
    AND hcs.bill_to_site_use_id (                                                    +) = rcta.bill_to_site_use_id --added for Fusion
    AND HCAS.PARTY_SITE_ID (                                                         +) = HPS.PARTY_SITE_ID
    AND HPS.LOCATION_ID                                              =HL.LOCATION_ID(+) ---------------------------------
    AND RCTA.BILL_TO_CUSTOMER_ID                                     = HCA2.CUST_ACCOUNT_ID
    AND HCA2.PARTY_ID                                                = HP2.PARTY_ID
    AND RCTA.BILL_TO_SITE_USE_ID                                     = HCS1.SITE_USE_ID
    AND HCS1.CUST_ACCT_SITE_ID                                       = HCAS1.CUST_ACCT_SITE_ID
    AND RCTA.BILL_TO_SITE_USE_ID                                     = HCS1.SITE_USE_ID
    AND HCS1.CUST_ACCT_SITE_ID                                       = HCAS1.CUST_ACCT_SITE_ID
    AND HCAS1.PARTY_SITE_ID                                          = HPS1.PARTY_SITE_ID
    AND HPS1.LOCATION_ID                                             = HL1.LOCATION_ID
    AND trunc(RCTA.TRX_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
    --AND trunc(RCTA.TRX_DATE) BETWEEN to_date('01-04-2024','DD-MM-YYYY') AND to_date('30-04-2024','DD-MM-YYYY')
    --AND HP.PARTY_NAME = nvl(:P_ACCOUNT_NO,HP.PARTY_NAME)
    --AND TRX_NUMBER = '24107011'----'2410300033'--
  ) X
where
  x.account_CLASS = '511001' -- revenue account
order by
  trx_date
  ,trx_no
  --WHERE x.cust_trx_id = 5021