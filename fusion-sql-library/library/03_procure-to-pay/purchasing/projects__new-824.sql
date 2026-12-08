-- ============================================================
-- REPORT  : Projects (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : OKC_CONTRACT_TYPES_TL, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PJB_CNTRCT_PROJ_LINKS, PJF_PROJECTS_ALL_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 824.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
(select distinct 
  OKCH.contract_number
, PPA.project_id
from
  okc_k_headers_all_b   OKCH
, okc_k_lines_b         OKCL
, okc_contract_types_tl OTYPE
, pjb_cntrct_proj_links LINK
, pjf_projects_all_vl   PPA
where
  1                     =1
  AND OKCH.id           = OKCL.chr_id
  AND OKCH.version_type = 'C'
  AND OKCL.version_type = 'C'
  AND OKCH.id           = LINK.contract_id
  AND OKCL.id           = LINK.contract_line_id
  AND LINK.version_type = 'C'
  AND LINK.project_id   = PPA.project_id
)