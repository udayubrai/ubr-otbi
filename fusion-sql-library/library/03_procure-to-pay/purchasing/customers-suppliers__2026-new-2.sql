-- ============================================================
-- REPORT  : Customers Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FND_LOOKUPS, FND_TERRITORIES_B, FUN_ALL_BUSINESS_UNITS_V, HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_CUST_ACCOUNTS, HZ_PARTIES, OKC_CONTACTS, OKC_CONTRACT_TYPES_TL, OKC_K_HEADERS_ALL_B, OKC_K_HEADERS_VL, OKC_K_LINES_B, OKC_K_PARTY_ROLES_B, OKC_K_PARTY_ROLES_VL, OKC_SIGNER_CONTACTS_V, ZMM_NOTES
-- PARAMS  : :P_BUSINESS_UNIT, :P_CONTRACT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 2.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CUSTOMER AS
  (
    SELECT
      ContractParty.ID                  AS ConParty_ID
      , ContractParty.MAJOR_VERSION     AS ConParty_MAJOR_VERSION
      , ContractParty.DNZ_CHR_ID        AS ConParty_DNZ_CHR_ID
      , ContractParty.JTOT_OBJECT1_CODE AS ConParty_JTOT_OBJECT1_CODE
      , ContractParty.OBJECT1_ID1       AS ConParty_OBJECT1_ID1
      , ContractParty.RLE_CODE          AS ConParty_RLE_CODE
      , Party.PARTY_ID                  AS Pty_PARTY_ID
      , Party.PARTY_NUMBER              AS Pty_PARTY_NUMBER
      , Party.PARTY_NAME                AS Pty_PARTY_NAME
      , BusinessUnit.BU_ID              AS BusUnit_BU_ID
      , BusinessUnit.BU_NAME
      , Party.ADDRESS1 --Added
      , Party.ADDRESS2 --Added
      , Party.CITY     --Added
      , Party.COUNTRY  --Added
    FROM
      OKC_K_PARTY_ROLES_VL ContractParty
      , HZ_PARTIES Party
      , FUN_ALL_BUSINESS_UNITS_V BusinessUnit
    WHERE
      (
        (
          decode ( ContractParty.JTOT_OBJECT1_CODE
            , 'OKX_OPERUNIT', NULL
              , ContractParty.OBJECT1_ID1 )) = Party.PARTY_ID(+)
      AND (
          decode ( ContractParty.JTOT_OBJECT1_CODE
            , 'OKX_OPERUNIT', ContractParty.OBJECT1_ID1
              , NULL )) = BusinessUnit.BU_ID(+)
        -- AND UPPER(ContractParty.JTOT_OBJECT1_CODE)='CUSTOMER'
      ))
  ,SUPPLIER AS
  (
    SELECT
      ContractParty.ID                  AS ConParty_ID
      , ContractParty.MAJOR_VERSION     AS ConParty_MAJOR_VERSION
      , ContractParty.DNZ_CHR_ID        AS ConParty_DNZ_CHR_ID
      , ContractParty.JTOT_OBJECT1_CODE AS ConParty_JTOT_OBJECT1_CODE
      , ContractParty.OBJECT1_ID1       AS ConParty_OBJECT1_ID1
      , ContractParty.RLE_CODE          AS ConParty_RLE_CODE
      , Party.PARTY_ID                  AS Pty_PARTY_ID
      , Party.PARTY_NUMBER              AS Pty_PARTY_NUMBER
      , Party.PARTY_NAME                AS Pty_PARTY_NAME
      , BusinessUnit.BU_ID              AS BusUnit_BU_ID
      , BusinessUnit.BU_NAME
    FROM
      OKC_K_PARTY_ROLES_VL ContractParty
      , HZ_PARTIES Party
      , FUN_ALL_BUSINESS_UNITS_V BusinessUnit
    WHERE
      (
        (
          decode ( ContractParty.JTOT_OBJECT1_CODE
            , 'OKX_OPERUNIT', NULL
              , ContractParty.OBJECT1_ID1 )) = Party.PARTY_ID(+)
      AND (
          decode ( ContractParty.JTOT_OBJECT1_CODE
            , 'OKX_OPERUNIT', ContractParty.OBJECT1_ID1
              , NULL )) = BusinessUnit.BU_ID(+)
        -- AND UPPER(ContractParty.JTOT_OBJECT1_CODE)='CUSTOMER'
      ))
SELECT
  bu.name bu_name
  , header.CONTRACT_NUMBER
  , header.COGNOMEN
  , types.name contract_type
  ,to_char(header.START_DATE,'Day,MonthDD,YYYY','NLS_DATE_LANGUAGE =ENGLISH')START_DATE
  , header.START_DATE ORG_START_DATE
  , header.END_DATE
  , header.ESTIMATED_AMOUNT
  , header.CURRENCY_CODE
  , TO_CHAR(header.ATTRIBUTE_DATE2,'DD-MON-YYYY','NLS_DATE_LANGUAGE =ENGLISH') AS Shipment_Period_From
  , TO_CHAR(header.ATTRIBUTE_DATE3,'DD-MON-YYYY','NLS_DATE_LANGUAGE =ENGLISH') AS Shipment_Period_To
  , header.id
  , Lines.agreed_qty
  , Lines.LINE_NUMBER
  , Lines.agreed_amt
  , Lines.UOM_CODE
  , esiv.item_number
  , esiv.description
  ,CUSTOMER.Pty_PARTY_NAME    AS CUSTOMER
  ,CUSTOMER.ConParty_RLE_CODE AS CUSTOMER_CODE
  ,SUPPLIER.ConParty_RLE_CODE AS SUPPLIER_CODE
  ,SUPPLIER.BU_NAME           AS SUPPLIER
  -- ,SUPPLIER.PTY_PARTY_NAME  AS SUPPLIER
  ,header.ATTRIBUTE12 As Landing_Port --Added
  ,(
    select
      MEANING
    from
      fnd_lookups
    where
      lookup_type  ='SFC_CONTRACT_DOCUMENT'
    and lookup_code='USCA_ADDRESS') Seller_Address                                                         --Added
  ,(CUSTOMER.ADDRESS1||' '|| CUSTOMER.ADDRESS2||' '||CUSTOMER.CITY||' '||CUSTOMER.COUNTRY) Customer_Address--Added
  ,(
    select
      MEANING
    from
      fnd_lookups
    where
      lookup_type  ='SFC_CONTRACT_DOCUMENT'
    and lookup_code='USCA_COMM_REG') Seller_Comm_Reg--Added
  ,(
    select
      ATTRIBUTE4
    from
      HZ_Cust_accounts
    where
      party_id=CUSTOMER.Pty_PARTY_ID) Cstmr_Comm_Reg--Added
  ,(
    select
      MEANING
    from
      fnd_lookups
    where
      lookup_type  ='SFC_CONTRACT_DOCUMENT'
    and lookup_code='USCA_SHIPMENT_PRICE') SHPM_PRC--Added
  ,(
    select
      MEANING
    from
      fnd_lookups
    where
      lookup_type  ='SFC_CONTRACT_DOCUMENT'
    and lookup_code='USCA_POLICY_NUMBER') Seller_PLCY_NUM--Added
  ,(
    select
      MEANING
    from
      fnd_lookups
    where
      lookup_type  ='SFC_CONTRACT_DOCUMENT'
    and lookup_code='USCA_MONTH_DIFFERENCE') Mont_Diff--Added
  ,(
    SELECT
      OSCV.CONTACT_NAME
    FROM
      OKC_K_PARTY_ROLES_B OKPRB
      , OKC_CONTACTS OKC
      , okc_signer_contacts_v OSCV
    WHERE
      OKPRB.DNZ_CHR_ID =header.id
    and OKPRB.RLE_CODE ='SUPPLIER'
    AND OKPRB.ID       =OKC.CPL_ID
    AND OKC.CRO_CODE in ('RESOURCE')
    and OKC.OBJECT1_ID1 =OSCV.PARTY_ID
    AND OKPRB.DNZ_CHR_ID=OKC.DNZ_CHR_ID
    AND OSCV.contract_id=OKC.DNZ_CHR_ID) Seller_Contact
  ,(
    select
      OSCV.CONTACT_NAME
    from
      OKC_K_PARTY_ROLES_B OKPRB
      , OKC_CONTACTS OKC
      , okc_signer_contacts_v OSCV
    where
      OKPRB.ID          =OKC.CPL_ID
    and OKC.OBJECT1_ID1 =OSCV.CONTACT_ID
    and OKC.CRO_CODE    ='PARTY_CONTACT'
    and OKPRB.RLE_CODE  ='CUSTOMER'
    AND OKPRB.DNZ_CHR_ID=OKC.DNZ_CHR_ID
    and OKPRB.DNZ_CHR_ID=header.id ) Customer_Contact
  ,(
    select
      NOTE_TXT
    from
      ZMM_NOTES
    where
      SOURCE_OBJECT_UID=header.id
    and NOTE_TYPE_CODE ='SFC_PRICE_SCHEDULE') Price_Schd_Note--Added
  ,(
    select
      NOTE_TXT
    from
      ZMM_NOTES zmm
    where
      zmm.SOURCE_OBJECT_UID=header.id
    and zmm.NOTE_TYPE_CODE ='SFC_CONTRACT_SCHEDULE') Contract_Schd_Note
  ,(
    select
      NOTE_TXT
    from
      ZMM_NOTES zmm1
    where
      zmm1.SOURCE_OBJECT_UID=header.id
    and zmm1.NOTE_TYPE_CODE ='PAYMENT_TERMS') Payment_Term
  ,INITCAP(FTB.NLS_TERRITORY) Country_Name
FROM
  OKC_K_HEADERS_VL header
  , okc_contract_types_tl types
  , hr_all_organization_units_f_vl bu
  ,OKC_K_LINES_B Lines
  , EGP_SYSTEM_ITEMS_V esiv
  ,CUSTOMER CUSTOMER
  ,SUPPLIER SUPPLIER
  ,FND_TERRITORIES_B FTB
WHERE
  1                        =1
and types.contract_type_id = header.contract_type_id
and types.language         = USERENV('LANG')
and bu.organization_id     = header.org_id
and header.version_type    = 'C'
AND header.id              = Lines.dnz_chr_id
AND Lines.object1_id1      = esiv.inventory_item_id
AND Lines.object1_id2      = esiv.organization_id
  -- and header.CONTRACT_NUMBER ='100593'
AND Lines.DNZ_CHR_ID          = CUSTOMER.ConParty_DNZ_CHR_ID(   +)
AND Lines.MAJOR_VERSION       = CUSTOMER.ConParty_MAJOR_VERSION(+)
AND Lines.DNZ_CHR_ID          = SUPPLIER.ConParty_DNZ_CHR_ID(   +)
AND Lines.MAJOR_VERSION       = SUPPLIER.ConParty_MAJOR_VERSION(+)
AND CUSTOMER.ConParty_RLE_CODE='CUSTOMER'
AND SUPPLIER.ConParty_RLE_CODE='SUPPLIER'
AND CUSTOMER.COUNTRY          =FTB.TERRITORY_CODE(+)
and Lines.MAJOR_VERSION                           in
  (
    Select
      Max(MAJOR_VERSION)
    FROM
      OKC_K_LINES_B okl_1
    where
      okl_1.dnz_chr_id =Lines.dnz_chr_id )
and header.MAJOR_VERSION in
  (
    Select
      Max(MAJOR_VERSION)
    FROM
      OKC_K_HEADERS_ALL_B okh_1
    where
      okh_1.id =header.id )
AND (
    bu.NAME IN (:P_BUSINESS_UNIT)
  OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
AND (
    (
      header.CONTRACT_NUMBER ) IN (:P_CONTRACT_NUMBER)
  OR COALESCE (:P_CONTRACT_NUMBER,NULL) IS NULL )
order by
  header.CONTRACT_NUMBER