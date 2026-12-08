-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_PARTIES, OKC_CONTRACT_TYPES_TL, OKC_K_HEADERS_VL, OKC_K_PARTY_ROLES_B
-- PARAMS  : :BINDID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 846.sql (last saved 2025-07-28)
-- FAMILY  : F294 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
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
from
  OKC_K_HEADERS_VL header
  , okc_contract_types_tl types
  , hz_parties hz
  , okc_k_party_roles_b pb
  , hr_all_organization_units_f_vl bu
where
  header.id                = :bindId
and types.contract_type_id = header.contract_type_id
and types.language         = USERENV('LANG')
and pb.dnz_chr_id          = header.id
and pb.major_version       = header.major_version
and pb.primary_yn          = 'Y'
and hz.party_id            = pb.object1_id1
and bu.organization_id     = header.org_id
and header.version_type    = 'C'
and 