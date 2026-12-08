-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : OKC_K_HEADERS_ALL_B, OKC_K_LINES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 3.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- optb.adjustment_amount
   okh.contract_number
  , okl.agreed_amt
  -- , esiv.item_number
  -- , esiv.description
  , okl.agreed_qty
  , okl.LINE_NUMBER
  , okl.START_DATE
  , okl.END_DATE
  , okh.id
  , okl.dnz_chr_id
FROM
  OKC_K_HEADERS_ALL_B okh
  , OKC_K_LINES_B okl
  -- , OKC_PRICING_TERMS opt
  -- , EGP_SYSTEM_ITEMS_V esiv
  -- , QP_PRICING_TERMS_B optb
WHERE
  1 = 1
  -- and okh.contract_number                                      = '11018'
  AND okh.contract_number LIKE 'GM1-50001'
AND okh.id = okl.dnz_chr_id
-- AND okl.id = opt.cle_id
-- AND okl.object1_id1 = esiv.inventory_item_id
-- AND okl.object1_id2 = esiv.organization_id
-- AND okh.id = optb.parent_entity_key_column1( +)
-- AND okh.major_version = optb.parent_entity_key_column3( +)
-- AND optb.item_level_code( +) = 'ITEM'
-- AND okl.id = optb.parent_entity_key_column2(+)
-- AND okl.object1_id1 = optb.item_id( +)
Order by
  okl.LINE_NUMBER