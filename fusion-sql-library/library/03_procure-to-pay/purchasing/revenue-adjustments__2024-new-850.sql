-- ============================================================
-- REPORT  : Revenue Adjustments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_V, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, OKC_K_PARTY_ROLES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 850.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with current_contract as
  (
    SELECT
      optb.adjustment_amount
      , okh.contract_number
      , okl.agreed_amt
      , esiv.item_number
      , esiv.description
      , okl.LINE_NUMBER
      , okl.START_DATE L_START_DATE
      , okl.END_DATE L_END_DATE
      , hz.party_name
      , okh.CREATION_DATE
      , hz.party_id CURR_party_id
      , okl.object1_id1
      , okl.agreed_qty
      , okh.id
      , okl.dnz_chr_id
      , okl.MAJOR_VERSION
      ,okl.UOM_CODE
      ,okl.STS_CODE
    FROM
      OKC_K_HEADERS_ALL_B okh
      , OKC_K_LINES_B okl
      -- , OKC_PRICING_TERMS opt
      , EGP_SYSTEM_ITEMS_V esiv
      , QP_PRICING_TERMS_B optb
      ,hz_parties hz
      , okc_k_party_roles_b pb
    WHERE
      1 = 1
      -- and okh.contract_number                                      = '11018'
    AND okh.id = okl.dnz_chr_id
      -- AND okl.id                                                 = opt.cle_id
    AND okl.object1_id1                                        = esiv.inventory_item_id
    AND okl.object1_id2                                        = esiv.organization_id
    AND okh.id                                                 = optb.parent_entity_key_column1(                                     +)
    AND okh.major_version                                      = optb.parent_entity_key_column3(                                     +)
    AND optb.item_level_code(                                                                   +) = 'ITEM'
    AND okl.id                                                 = optb.parent_entity_key_column2(+)
    AND okl.object1_id1                                        = optb.item_id(                  +)
    and pb.dnz_chr_id                                          = okh.id
    and pb.major_version                                       = okh.major_version
    and pb.primary_yn                                          = 'Y'
    and hz.party_id                                            = pb.object1_id1
      -- and okl.STS_CODE not in('DRAFT','PENDING_APPROVAL','UNDER_AMENDMENT')
    and okl.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_LINES_B okl_1
        where
          okl_1.dnz_chr_id =okl.dnz_chr_id )
    and okh.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_HEADERS_ALL_B okh_1
        where
          okh_1.id =okh.id )
      -- and okh.contract_number in('11004')
    Order by
      okl.LINE_NUMBER)
  , previous_contract as
  (
    SELECT
      optb.adjustment_amount PREV_adjustment_amount
      , okh.contract_number PREV_contract_number
      , hz.party_name PREV_party_name
      ,okh.CREATION_DATE PREV_CREATION_DATE
      ,okl.LINE_NUMBER PREV_LINE_NUMBER
      , esiv.item_number PREV_item_number
      , esiv.description PREV_description
      , hz.party_id PREV_party_id
      ,okl.object1_id1 PREV_object1_id1
      , okl.UOM_CODE prev_UOM_CODE
      ,okl.STS_CODE prev_STS_CODE
      , CURR.contract_number
      , CURR.id
    FROM
      OKC_K_HEADERS_ALL_B okh
      , OKC_K_LINES_B okl
      , EGP_SYSTEM_ITEMS_V esiv
      , QP_PRICING_TERMS_B optb
      , hz_parties hz
      , okc_k_party_roles_b pb
      , current_contract CURR
    WHERE
      1                                                           = 1
    AND CURR.CURR_party_id                                        =hz.party_id
    AND CURR.object1_id1                                          =okl.object1_id1
    AND CURR.UOM_CODE                                             =okl.UOM_CODE
    AND CURR.contract_number                                      !=okh.contract_number
    AND okh.CREATION_DATE                                         <=CURR.CREATION_DATE
    AND okh.id                                                    = okl.dnz_chr_id
    AND okl.object1_id1                                           = esiv.inventory_item_id
    AND okl.object1_id2                                           = esiv.organization_id
    AND okh.id                                                    = optb.parent_entity_key_column1(                                     +)
    AND okh.major_version                                         = optb.parent_entity_key_column3(                                     +)
    AND optb.item_level_code(                                                                      +) = 'ITEM'
    AND okl.id                                                    = optb.parent_entity_key_column2(+)
    AND okl.object1_id1                                           = optb.item_id(                  +)
    and pb.dnz_chr_id                                             = okh.id
    and pb.major_version                                          = okh.major_version
    and pb.primary_yn                                             = 'Y'
    and hz.party_id                                               = pb.object1_id1
    and okl.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_LINES_B okl_1
        where
          okl_1.dnz_chr_id =okl.dnz_chr_id )
    and okh.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_HEADERS_ALL_B okh_1
        where
          okh_1.id =okh.id )
    and okl.STS_CODE not in('DRAFT'
                            ,'PENDING_APPROVAL'
                            ,'UNDER_AMENDMENT')
      -- and okh.contract_number in('11003')
    Order by
      okl.LINE_NUMBER)
  ,Main as
  (
    SELECT
      *
    FROM
      (
        select
          ROW_NUMBER() OVER
                            (
                              PARTITION BY PREV.PREV_party_id
                                , PREV.id
                              ORDER BY PREV.PREV_CREATION_DATE DESC
                            )
          AS row_num
          , PREV.PREV_party_id
          , PREV.id Current_ID
          , PREV.contract_number Cuurent_contract_number
          , PREV.PREV_CREATION_DATE
          , PREV.PREV_party_name
          , PREV.PREV_adjustment_amount
          , PREV.prev_UOM_CODE
        FROM
          previous_contract PREV
        ORDER BY
          PREV.PREV_CREATION_DATE DESC)
    WHERE
      row_num=1 )
SELECT
  optb.adjustment_amount
  , okh.contract_number
  , okl.agreed_amt
  , esiv.item_number
  , esiv.description
  , okl.agreed_qty
  , okl.LINE_NUMBER
  , okl.START_DATE L_START_DATE
  , okl.END_DATE L_END_DATE
  , okh.id
  , okl.dnz_chr_id
  , okl.MAJOR_VERSION
  , main.PREV_adjustment_amount
  , main.prev_UOM_CODE 
FROM
  OKC_K_HEADERS_ALL_B okh
  , OKC_K_LINES_B okl
  , EGP_SYSTEM_ITEMS_V esiv
  , QP_PRICING_TERMS_B optb
  , Main
WHERE
  1                     = 1
-- and okh.contract_number IN( '11004', '11003', '11002', '11001')
AND okh.id              = okl.dnz_chr_id
  -- AND okl.id                                                 = opt.cle_id
AND okl.object1_id1                                        = esiv.inventory_item_id
AND okl.object1_id2                                        = esiv.organization_id
AND okh.id                                                 = optb.parent_entity_key_column1(                                     +)
AND okh.major_version                                      = optb.parent_entity_key_column3(                                     +)
AND optb.item_level_code(                                                                   +) = 'ITEM'
AND okl.id                                                 = optb.parent_entity_key_column2(+)
AND okl.object1_id1                                        = optb.item_id(                  +)
and okl.MAJOR_VERSION                                                                       in
  (
    Select
      Max(MAJOR_VERSION)
    FROM
      OKC_K_LINES_B okl_1
    where
      okl_1.dnz_chr_id =okl.dnz_chr_id )
and okh.MAJOR_VERSION in
  (
    Select
      Max(MAJOR_VERSION)
    FROM
      OKC_K_HEADERS_ALL_B okh_1
    where
      okh_1.id =okh.id )
  and okh.contract_number=main.Cuurent_contract_number(+)
Order by
  okl.LINE_NUMBER