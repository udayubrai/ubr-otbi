-- ============================================================
-- REPORT  : Revenue Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HZ_CUST_ACCOUNTS, OKC_K_HEADERS_ALL_B, OKC_K_HEADERS_TL, OKC_K_LINES_B, PJB_BILL_PLANS_B, PJB_BILL_TRXS, PJB_CLIN_INTERNAL_ATTRIBUTES, PJB_CNTRCT_PROJ_LINKS, PJC_EXP_ITEMS_ALL, PJF_PROJ_ELEMENTS_B, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 821.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with ContractID as
  (
    SELECT
      btrx.transaction_id   expenditure_item_id
    , btrx.contract_id      contract_id
    , btrx.contract_line_id contract_line_id
    , btrx.bill_trx_id
    , btrx.invoice_active_flag
    , btrx.revenue_active_flag
    , btrx.inv_adj_eligibility_flag
    , btrx.last_inv_line_dist_num
    , btrx.contract_project_linkage_id link_id
    , pcl.percent_complete             percent_complete
    , pcl.last_rev_recog_date          last_rev_recog_date
    , pcl.active_flag                  active_flag
    from
      pjb_bill_trxs         btrx
    , pjb_cntrct_proj_links pcl
    WHERE
      btrx.contract_project_linkage_id    = pcl.link_id(+)
      AND btrx.bill_transaction_type_code = 'EI'
      and pcl.version_type(+)             = 'C'
    UNION ALL
    SELECT
      ei.expenditure_item_id
    , pcl.contract_id
    , pcl.contract_line_id
    , NULL bill_trx_id
    , NULL invoice_active_flag
    , NULL revenue_active_flag
    , NULL inv_adj_eligibility_flag
    , NULL last_inv_line_dist_num
    , pcl.link_id
    , pcl.percent_complete
    , pcl.last_rev_recog_date
    , pcl.active_flag
    FROM
      pjc_exp_items_all     ei
    , pjb_cntrct_proj_links pcl
    , pjf_projects_all_b    pa
    , pjf_proj_elements_b   pt
    WHERE
      pa.project_id         = pcl.project_id
      AND pa.project_id     = ei.project_id
      AND ei.task_id        = pt.proj_element_id
      AND pt.project_id     = ei.project_id
      AND pt.leaf_node_flag = 'Y'
      AND
      (
        (
          pa.clin_linked_code = 'P'
        )
        OR
        (
          pa.clin_linked_code    = 'T'
          AND pt.clin_element_id = pcl.proj_element_id
        )
      )
      AND pcl.billing_type_code IN ( 'EX'
                                  ,'IP')
      AND pcl.version_type = 'C'
      and not exists
      (
        select
          1
        from
          pjb_bill_trxs btrx
        WHERE
          BTRX.TRANSACTION_ID                  = EI.EXPENDITURE_ITEM_ID
          AND BTRX.BILL_TRANSACTION_TYPE_CODE  = 'EI'
          AND btrx.contract_project_linkage_id = PCL.link_id
      )
    UNION ALL
    select
      ei.expenditure_item_id
    , pcl.contract_id
    , pcl.contract_line_id
    , NULL bill_trx_id
    , NULL invoice_active_flag
    , NULL revenue_active_flag
    , NULL inv_adj_eligibility_flag
    , NULL last_inv_line_dist_num
    , pcl.link_id
    , pcl.percent_complete
    , pcl.last_rev_recog_date
    , pcl.active_flag
    from
      pjc_exp_items_all            ei
    , pjb_cntrct_proj_links        pcl
    , pjf_proj_elements_b          pt
    , pjf_projects_all_b           pa
    , pjb_clin_internal_attributes pcia
    WHERE
      ei.project_id         = pcl.project_id
      AND ei.task_id        = pt.proj_element_id
      AND pt.project_id     = pcl.project_id
      AND pa.project_id     = ei.project_id
      AND pt.leaf_node_flag = 'Y'
      AND
      (
        (
          pa.ic_clin_linked_code = 'P'
        )
        OR
        (
          pa.ic_clin_linked_code    = 'T'
          AND pt.ic_clin_element_id = pcl.proj_element_id
        )
      )
      AND pcl.billing_type_code                     = 'IC'
      AND pcia.provider_business_unit_id            = ei.org_id
      AND NVL(pcia.rcvr_setup_code,'IC_NON_GLOBAL') = 'IC_NON_GLOBAL'
      AND pcia.contract_id                          = pcl.contract_id
      AND pcia.contract_line_id                     = pcl.contract_line_id
      AND pcia.major_version                        = pcl.major_version
      and pcl.version_type                          = 'C'
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          PJB_BILL_TRXS BTRX
        WHERE
          BTRX.TRANSACTION_ID                  = EI.EXPENDITURE_ITEM_ID
          AND BTRX.BILL_TRANSACTION_TYPE_CODE  = 'EI'
          AND btrx.contract_project_linkage_id = PCL.link_id
      )
    UNION ALL
    select
      ei.expenditure_item_id
    , chdr.id  contract_id
    , cline.id contract_line_id
    , NULL     bill_trx_id
    , NULL     invoice_active_flag
    , NULL     revenue_active_flag
    , NULL     inv_adj_eligibility_flag
    , NULL     last_inv_line_dist_num
    , NULL
    , NULL
    , NULL
    , NULL
    from
      pjc_exp_items_all            ei
    , pjf_projects_all_b           pa
    , pjb_clin_internal_attributes pcia
    , okc_k_headers_all_b          chdr
    , okc_k_lines_b                cline
    WHERE
      pa.project_id                      = ei.project_id
      AND pcia.provider_business_unit_id = ei.org_id
      AND pcia.rcvr_setup_code           = 'IC_GLOBAL'
      AND pcia.RCVR_BUSINESS_UNIT_ID     = pa.org_id
      AND pcia.contract_line_id          = cline.id
      and pcia.contract_id               = chdr.id
      AND chdr.version_type              = 'C'
      AND cline.major_version            = chdr.major_Version
      AND pa.legal_entity_id             =
      (
        select
          bp.bill_to_customer_le_id
        from
          pjb_bill_plans_b bp
        where
          bp.bill_plan_id      = cline.bill_plan_id
          and bp.major_version = cline.major_version
      )
      AND chdr.legal_entity_id = ei.prvdr_legal_entity_id
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          PJB_BILL_TRXS BTRX
        WHERE
          BTRX.TRANSACTION_ID                 = EI.EXPENDITURE_ITEM_ID
          AND BTRX.BILL_TRANSACTION_TYPE_CODE = 'EI'
          AND btrx.contract_id                = chdr.id
          AND btrx.contract_line_id           = cline.id
      )
  )
  -- select * from ContractID
, HDRPEO as
  (
    SELECT
      ContractHeaderBasePEO.ID            AS HDRPEO_ID
    , ContractHeaderBasePEO.MAJOR_VERSION AS HDRB_MAJOR_VERSION
    , ContractHeaderBasePEO.VERSION_TYPE  AS HDRB_VERSION_TYPE
    , ContractHeaderBasePEO.CONTRACT_NUMBER
    , okht.COGNOMEN
    , CustomerAccountPEO.ACCOUNT_NAME
    FROM
      OKC_K_HEADERS_ALL_B ContractHeaderBasePEO
    , OKC_K_HEADERS_TL    okht
    , HZ_CUST_ACCOUNTS    CustomerAccountPEO
    WHERE
      ContractHeaderBasePEO.id                 =okht.ID
      and ContractHeaderBasePEO.BILL_TO_ACCT_ID=CustomerAccountPEO.CUST_ACCOUNT_ID
      and okht.language                        ='US'
  )
, ContractNumber as
  (
    select  distinct
      PEI.EXPENDITURE_ITEM_ID
      -- , HDRPEO.CONTRACT_NUMBER
    , LISTAGG(distinct HDRPEO.CONTRACT_NUMBER,',' ON OVERFLOW TRUNCATE '~~~') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID) CONTRACT_NUMBER
    , LISTAGG(distinct HDRPEO.COGNOMEN,',' ON OVERFLOW TRUNCATE '~~~') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID)        CONTRACT_NAME
    , LISTAGG(distinct HDRPEO.ACCOUNT_NAME ,',' ON OVERFLOW TRUNCATE '~~~') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID)   ACCOUNT_NAME
    from
      ContractID
    , HDRPEO
    , PJC_EXP_ITEMS_ALL PEI
    where
      PEI.EXPENDITURE_ITEM_ID    = ContractID.EXPENDITURE_ITEM_ID
      AND ContractID.CONTRACT_ID = HDRPEO.HDRPEO_ID
      -- and PEI.EXPENDITURE_ITEM_ID = 13122
      AND
      (
        (
          HDRPEO.HDRB_VERSION_TYPE = 'C'
        )
        OR
        (
          HDRPEO.HDRB_VERSION_TYPE IS NULL
        )
      )
  )

select
  CN.*
from
  pjf_projects_all_B PPA
, pjc_exp_items_all  PEI
, ContractNumber     CN
where
  1                           =1
  AND PEI.PROJECT_ID          = PPA.PROJECT_ID
  AND PEI.EXPENDITURE_ITEM_ID = CN.EXPENDITURE_ITEM_ID(+)
  and PPA.SEGMENT1            ='PRJFR100011'