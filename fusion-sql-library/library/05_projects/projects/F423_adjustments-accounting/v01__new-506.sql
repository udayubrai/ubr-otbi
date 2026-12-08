-- ============================================================
-- REPORT  : Adjustments Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, PJC_COST_DIST_LINES_ALL, PJC_EXP_COMMENTS, PJC_EXP_GROUPS_ALL, PJC_EXP_ITEMS_ALL, PJF_BU_IMPL_ALL_V, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TXN_DOC_ENTRY_VL, PJF_TXN_DOCUMENT_VL, PJF_TXN_SOURCES_VL, PJF_UNITS_OF_MEASURE_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 506.sql (last saved 2025-07-28)
-- FAMILY  : F423 (variant)
-- TAGS    : adjustments, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         prj_num      
, prj_name      
, TASK_NUMBER      
, TASK_NAME      
, ITEM_NAME      
, expenditure_item_date      
, QTY      
, acct_burdened_cost        as COST      
, (acct_burdened_cost /QTY)    UNIT_COST      
, acct_currency_code      
, denom_raw_cost      
, expenditure_num      
  -- , (' Item  -  ' a               ||
  -- ITEM_NAME                   ||
  -- ' Qty   '                     ||
  -- QTY                         ||
  -- ' @  '                        ||
  -- CAST((acct_burdened_cost /QTY) AS CHAR(40))) AS EVENT_DESC
FROM
         (              
SELECT
                       projectcostdistributionpeo.acct_burdened_cost AS acct_burdened_cost                    
, projectcostdistributionpeo.acct_currency_code                      AS acct_currency_code                    
, projectcostdistributionpeo.burden_cost_cr_ccid                    
, projectcostdistributionpeo.burden_cost_dr_ccid                    
, projectcostdistributionpeo.denom_raw_cost      as denom_raw_cost                    
, projectcostdistributionpeo.expenditure_item_id AS expenditure_num                    
, projectcostdistributionpeo.line_num                    
, projectcostdistributionpeo.org_id                    
, projectcostdistributionpeo.project_id                    
, projectcostdistributionpeo.prvdr_gl_date                    
, projectcostdistributionpeo.quantity AS QTY                    
, projectcostdistributionpeo.raw_cost_cr_ccid                    
, projectcostdistributionpeo.raw_cost_dr_ccid                    
, projectcostdistributionpeo.task_id                    
, ( 'N' )                                  AS adjustment_period_flag                    
, expenditureitempeo.expenditure_item_id   AS expenditure_item_id1                    
, expenditureitempeo.expenditure_item_date AS expenditure_item_date                    
, expenditureitempeo.orig_transaction_reference                    
, expenditureitempeo.expenditure_organization_id                    
, expenditureitempeo.inventory_item_id                    
, expenditureitempeo.expenditure_type_id                    
, expenditureitempeo.original_header_id                    
, expenditureitempeo.parent_header_id                    
, transactiondocentrypeo.doc_entry_id AS doc_entry_id1                    
, transactiondocentrypeo.doc_entry_name                    
, transactiondocumentpeo.document_id AS document_id1                    
, transactiondocumentpeo.document_code                    
, transactiondocumentpeo.document_name                    
, transactionsourcepeo.transaction_source_id AS transaction_source_id1                    
, transactionsourcepeo.transaction_source                    
, transactionsourcepeo.user_transaction_source                    
, projectexpendituregrouppeo.exp_group_id AS exp_group_id1                    
, unitofmeasurepeo.uom_code                    
, unitofmeasurepeo.unit_of_measure AS unit_of_measure1                    
, projectexpendituregrouppeo.expenditure_group                    
, (                            
SELECT
                                     glledgers.chart_of_accounts_id                            
FROM
                                     pjf_bu_impl_all_v bu                                  
, gl_ledgers        glledgers                            
WHERE
                                     bu.primary_ledger_id = glledgers.ledger_id                                    AND bu.org_id        = projectcostdistributionpeo.org_id                      )                                                                        AS kff_structure_instance_number                    
, expenditurebupeo.org_information3                 AS org_information31                    
, projectexpenditurecommentspeo.expenditure_item_id AS expenditure_item_id2                    
, projectexpenditurecommentspeo.line_number                    
, projectexpenditurecommentspeo.expenditure_comment                    
, expenditureitempeo.source_txn_quantity                    
, projectbasepeo.segment1              AS prj_num                    
, projecttranslationpeo.language          prj_lang                    
, projecttranslationpeo.name              prj_name                    
, taskstructurebasepeo.element_number  AS TASK_NUMBER                    
, taskstructurebasepeo.proj_element_id AS TASK_ID1                    
, taskstructuretranslationpeo.name     AS TASK_NAME                    
, (                            
SELECT
                                                                                                  --    itembasepeo.inventory_item_id,
                                                                                                  --    itembasepeo.organization_id                AS organization_id295,
                                       itembasepeo.item_number                                    --     itembasepeo.unit_of_issue,
                                                                                                  --    organizationunittlpeo.organization_id      AS organization_id13231,
                                                                                                  --    organizationunittlpeo.effective_start_date AS effective_start_date1,
                                                                                                  --    organizationunittlpeo.effective_end_date   AS effective_end_date1,
                                                                                                  --    organizationunittlpeo.language             AS language3257,
                                                                                                  --   organizationunittlpeo.name                 AS name3265,
                                                                                                  --    masterorgunittlpeo.organization_id,
                                                                                                  --    masterorgunittlpeo.effective_start_date    AS effective_start_date3488,
                                                                                                  --    masterorgunittlpeo.effective_end_date      AS effective_end_date3497,
                                                                                                  --    masterorgunittlpeo.language,
                                                                                                  --    masterorgunittlpeo.name
                             
FROM
                                     egp_system_items_b_v        itembasepeo                                  
, inv_org_parameters          itemorganizationparameterpeo                                  
, hr_all_organization_units_f organizationunitpeo                                  
, hr_organization_units_f_tl  organizationunittlpeo                                  
, hr_organization_units_f_tl  masterorgunittlpeo                            
WHERE
                                     (                                           itembasepeo.organization_id                                                                                                                                                     = itemorganizationparameterpeo.organization_id                                          
  AND itembasepeo.organization_id                                                                                                                                                                                                                                = itemorganizationparameterpeo.master_organization_id                                          
  AND itembasepeo.organization_id                                                                                                                                                                                                                                = organizationunitpeo.organization_id                                          
  AND organizationunitpeo.organization_id                                                                                                                                                                                                                        = organizationunittlpeo.organization_id                                          
  AND organizationunitpeo.effective_start_date                                                                                                                                                                                                                   = organizationunittlpeo.effective_start_date                                          
  AND organizationunitpeo.effective_end_date                                                                                                                                                                                                                     = organizationunittlpeo.effective_end_date                                          
  AND                                           (                                                  userenv('LANG')                                           )                                                                                                   = organizationunittlpeo.language                                          
  AND itemorganizationparameterpeo.master_organization_id                                                                                                                                                                                                        = masterorgunittlpeo.organization_id                                          
  AND                                           (                                                  userenv('LANG')                                           )                                                                                                   = masterorgunittlpeo.language                                          
  AND                                           (                                                  SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date                                           )                                          
  AND                                           (                                                  SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date                                           )                                          
  AND                                           (                                                  SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date                                           )                                    )                                    AND                                    (                                           (                                                  (                                                         itembasepeo.template_item_flag = 'N'                                                  )                                           )                                    )                                    AND itembasepeo.inventory_item_id = expenditureitempeo.inventory_item_id                                    --       AND itembasepeo.inventory_item_id=100000000935630
                       )                      AS ITEM_NAME              
FROM
                       pjc_cost_dist_lines_all       projectcostdistributionpeo                    
, pjc_exp_items_all             expenditureitempeo                    
, pjf_txn_doc_entry_vl          transactiondocentrypeo                    
, pjf_txn_document_vl           transactiondocumentpeo                    
, pjf_txn_sources_vl            transactionsourcepeo                    
, pjc_exp_groups_all            projectexpendituregrouppeo                    
, pjf_units_of_measure_v        unitofmeasurepeo                    
, hr_organization_information_f expenditurebupeo                    
, pjc_exp_comments              projectexpenditurecommentspeo                    
, pjf_projects_all_b            projectbasepeo                    
, pjf_projects_all_tl           projecttranslationpeo                    
, pjf_proj_elements_b           taskstructurebasepeo                    
, pjf_proj_elements_tl          taskstructuretranslationpeo              
WHERE
                       (                             projectcostdistributionpeo.expenditure_item_id                                                                                                     = expenditureitempeo.expenditure_item_id                            
  AND expenditureitempeo.doc_entry_id                                                                                                                                                                   = transactiondocentrypeo.doc_entry_id                            
  AND expenditureitempeo.document_id                                                                                                                                                                    = transactiondocumentpeo.document_id                            
  AND expenditureitempeo.transaction_source_id                                                                                                                                                          = transactionsourcepeo.transaction_source_id                            
  AND expenditureitempeo.exp_group_id                                                                                                                                                                   = projectexpendituregrouppeo.exp_group_id                            
  AND expenditureitempeo.unit_of_measure                                                                                                                                                                = unitofmeasurepeo.uom_code (+)                            
  AND projectcostdistributionpeo.org_id                                                                                                                                                                 = expenditurebupeo.organization_id                            
  AND                             (                                    'FUN_BUSINESS_UNIT'                             )                                                                                = expenditurebupeo.org_information_context                            
  AND projectcostdistributionpeo.expenditure_item_id                                                                                                                                                    = projectexpenditurecommentspeo.expenditure_item_id (+)                           
  AND                             (                                    SYSDATE BETWEEN expenditurebupeo.effective_start_date AND expenditurebupeo.effective_end_date                             )                            
  AND projectbasepeo.project_id             = projecttranslationpeo.project_id -- YK
                             
  AND projectcostdistributionpeo.project_id = projectbasepeo.project_id        -- YK
                             
  AND projecttranslationpeo.language        =( userenv('LANG') )               -- YK
                             
  AND taskstructurebasepeo.project_id       = taskstructuretranslationpeo.project_id                            
  AND taskstructurebasepeo.proj_element_id  = taskstructuretranslationpeo.proj_element_id                            
  AND taskstructuretranslationpeo.language  =( userenv('LANG') )                            
  AND taskstructurebasepeo.project_id       = projectcostdistributionpeo.project_id                            
  AND projectcostdistributionpeo.task_id    = taskstructurebasepeo.proj_element_id                            
  AND projectbasepeo.segment1               = 'PRJSV100498'                             -- AND
                                                                                        -- (
                                                                                        -- trunc(expenditureitempeo.expenditure_item_date ) > :P_Expenditure_Date_From
                                                                                        -- )
                                                                                        -- AND
                                                                                        -- (
                                                                                        -- trunc(expenditureitempeo.expenditure_item_date ) < :P_Expenditure_Date_To
                                                                                        -- )
                                                                                        --  AND  projectcostdistributionpeo.project_id=300000004239978
                                                                                        --   AND expenditureitempeo.expenditure_item_id=52157
                       )        )