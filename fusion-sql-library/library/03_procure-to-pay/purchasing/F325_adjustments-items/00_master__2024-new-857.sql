-- ============================================================
-- REPORT  : Adjustments Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_V, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 857.sql (last saved 2025-07-28)
-- FAMILY  : F325 (master)
-- TAGS    : adjustments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
  , okl.UOM_CODE
FROM
  OKC_K_HEADERS_ALL_B okh
  , OKC_K_LINES_B okl
  -- , OKC_PRICING_TERMS opt
  , EGP_SYSTEM_ITEMS_V esiv
  , QP_PRICING_TERMS_B optb
WHERE
  1 = 1
 -- and okh.contract_number                                      = '410078'
AND okh.id                                                 = okl.dnz_chr_id
-- AND okl.id                                                 = opt.cle_id
AND okl.object1_id1                                        = esiv.inventory_item_id
AND okl.object1_id2                                        = esiv.organization_id
AND okh.id                                                 = optb.parent_entity_key_column1(                                     +)
AND okh.major_version                                      = optb.parent_entity_key_column3(                                     +)
AND optb.item_level_code(                                                                   +) = 'ITEM'
AND okl.id                                                 = optb.parent_entity_key_column2(+)
AND okl.object1_id1                                        = optb.item_id(                  +)
and okl.MAJOR_VERSION in (Select Max(MAJOR_VERSION) FROM OKC_K_LINES_B okl_1 where okl_1.dnz_chr_id =okl.dnz_chr_id )
and okh.MAJOR_VERSION in (Select Max(MAJOR_VERSION) FROM OKC_K_HEADERS_ALL_B okh_1 where okh_1.id =okh.id )

Order by
  okl.LINE_NUMBER