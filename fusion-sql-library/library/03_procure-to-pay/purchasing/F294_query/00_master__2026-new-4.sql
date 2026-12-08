-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_PARTIES, OKC_CONTRACT_TYPES_TL, OKC_K_HEADERS_VL, OKC_K_PARTY_ROLES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 4.sql (last saved 2026-11-13)
-- FAMILY  : F294 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  bu.name bu_name
  , header.CONTRACT_NUMBER
  , header.COGNOMEN
  , types.name contract_type
  , hz.party_name
  , header.START_DATE
  , header.END_DATE
  , header.ESTIMATED_AMOUNT
  , header.CURRENCY_CODE
  , header.id
FROM
  OKC_K_HEADERS_VL                 header
  , okc_contract_types_tl          types
  , hz_parties                     hz
  , okc_k_party_roles_b            pb
  , hr_all_organization_units_f_vl bu
WHERE
  1                        = 1
AND types.contract_type_id = header.contract_type_id
AND types.language         = USERENV('LANG')
AND pb.dnz_chr_id          = header.id
AND pb.major_version       = header.major_version
AND pb.primary_yn          = 'Y'
AND hz.party_id            = pb.object1_id1
AND bu.organization_id     = header.org_id
AND header.version_type    = 'C'
AND header.CONTRACT_NUMBER LIKE 'GM1-50001'