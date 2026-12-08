-- ============================================================
-- REPORT  : Revenue Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, OKC_K_HEADERS_ALL_B, OKC_K_HEADERS_TL, OKC_K_LINES_B, PER_ROLES_DN, PJB_BILL_PLANS_B, PJB_BILL_TRXS, PJB_CLIN_INTERNAL_ATTRIBUTES, PJB_CNTRCT_PROJ_LINKS, PJC_EXP_ITEMS_ALL, PJF_PROJ_ELEMENTS_B, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 511.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2149587.C528943703 as c3
    , T2149587.C207302120 as c4
    , T2149587.C10378082  as c5
    , T2149587.C335000009 as c6
    , T2149587.C195472121 as c7
    from
      (
        SELECT
          V280373598.COGNOMEN            AS C528943703
        , V280373598.CONTRACT_NUMBER     AS C207302120
        , V225332622.SEGMENT2            AS C10378082
        , V280373598.HDRPEO_ID           AS C335000009
        , V170614900.EXPENDITURE_ITEM_ID AS C195472121
        , V251181854.EXPENDITURE_ITEM_ID AS C522460332
        , V251181854.CONTRACT_ID         AS C317591023
        , V251181854.CONTRACT_LINE_ID    AS C300594995
        , V251181854.LINK_ID             AS C400958944
        , V280373598.HDRB_VERSION_TYPE   AS C507199846
        , V225332622.PROJECT_ID          AS PKA_ProjectId0
        , V280373598.HDRB_MAJOR_VERSION  AS PKA_MajorVersion0
        , V280373598.HDRTL_ID            AS PKA_ContractHeaderTranslation0
        , V280373598.HDRTL_MAJOR_VERSION AS PKA_ContractHeaderTranslation1
        , V280373598.LANGUAGE            AS PKA_ContractHeaderTranslation2
        FROM
          (
            SELECT
              ExpenditureItemPEO.EXPENDITURE_ITEM_ID
            , ExpenditureItemPEO.PROJECT_ID
            FROM
              PJC_EXP_ITEMS_ALL ExpenditureItemPEO
            WHERE
              (
                EXISTS
                (
                  SELECT
                    NULL
                  FROM
                    fnd_grants gnt
                  WHERE
                    exists
                    (
                      SELECT
                        /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                        null
                      FROM
                        fnd_session_role_sets
                      WHERE
                        session_role_set_key = fnd_global.session_role_set_key
                        and role_guid        = gnt.grantee_key
                      UNION ALL
                      SELECT
                        fnd_global.user_guid AS path
                      FROM
                        dual
                      WHERE
                        fnd_global.user_guid = gnt.grantee_key
                    )
                    AND exists
                    (
                      select
                        /*+ no_unnest */
                        null
                      from
                        fnd_compiled_menu_functions cmf
                      where
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date   <= SYSDATE
                    and
                    (
                      gnt.end_date is null
                      or gnt.end_date   >= sysdate
                    )
                    AND
                    (
                      (
                        gnt.CONTEXT_NAME is NULL
                      )
                      or
                      (
                        gnt.context_name is not null
                        and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                      )
                    )
                    AND
                    (
                      gnt.instance_set_id = 300000000021483
                      AND ExpenditureItemPEO.ORG_ID IN
                      (
                        SELECT
                          ORG_ID
                        FROM
                          FUN_USER_ROLE_DATA_ASGNMNTS
                        WHERE
                          USER_GUID       = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME   = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N'
                      )
                    )
                )
                OR EXISTS
                (
                  SELECT
                    NULL
                  FROM
                    fnd_grants gnt
                  WHERE
                    exists
                    (
                      SELECT
                        /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                        null
                      FROM
                        fnd_session_role_sets
                      WHERE
                        session_role_set_key = fnd_global.session_role_set_key
                        and role_guid        = gnt.grantee_key
                      UNION ALL
                      SELECT
                        fnd_global.user_guid AS path
                      FROM
                        dual
                      WHERE
                        fnd_global.user_guid = gnt.grantee_key
                    )
                    AND exists
                    (
                      select
                        /*+ no_unnest */
                        null
                      from
                        fnd_compiled_menu_functions cmf
                      where
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date   <= SYSDATE
                    and
                    (
                      gnt.end_date is null
                      or gnt.end_date   >= sysdate
                    )
                    AND
                    (
                      (
                        gnt.CONTEXT_NAME is NULL
                      )
                      or
                      (
                        gnt.context_name is not null
                        and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                      )
                    )
                    AND
                    (
                      gnt.instance_set_id = 300000000021484
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        select
                          a.project_id
                        from
                          pjf_projects_all_b          a
                        , FUN_USER_ROLE_DATA_ASGNMNTS B
                        where
                          A.ORG_ID                    = B.ORG_ID
                          and B.USER_GUID             = FND_GLOBAL.USER_GUID
                          AND NVL(B.ACTIVE_FLAG,'N') != 'N'
                          AND B.ROLE_NAME             = GNT.ROLE_NAME
                      )
                    )
                )
                OR EXISTS
                (
                  SELECT
                    NULL
                  FROM
                    fnd_grants gnt
                  WHERE
                    exists
                    (
                      SELECT
                        /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                        null
                      FROM
                        fnd_session_role_sets
                      WHERE
                        session_role_set_key = fnd_global.session_role_set_key
                        and role_guid        = gnt.grantee_key
                      UNION ALL
                      SELECT
                        fnd_global.user_guid AS path
                      FROM
                        dual
                      WHERE
                        fnd_global.user_guid = gnt.grantee_key
                    )
                    AND exists
                    (
                      select
                        /*+ no_unnest */
                        null
                      from
                        fnd_compiled_menu_functions cmf
                      where
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date   <= SYSDATE
                    and
                    (
                      gnt.end_date is null
                      or gnt.end_date   >= sysdate
                    )
                    AND
                    (
                      (
                        gnt.CONTEXT_NAME is NULL
                      )
                      or
                      (
                        gnt.context_name is not null
                        and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                      )
                    )
                    AND
                    (
                      gnt.instance_set_id = 300000000021485
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        select
                          a.project_id
                        from
                          pjf_projects_all_b          a
                        , FUN_USER_ROLE_DATA_ASGNMNTS B
                        where
                          a.CARRYING_OUT_ORGANIZATION_ID = b.PRJ_ORGANIZATION_ID
                          and B.USER_GUID                = FND_GLOBAL.USER_GUID
                          AND NVL(B.ACTIVE_FLAG,'N')    != 'N'
                          AND B.ROLE_NAME                = GNT.ROLE_NAME
                      )
                    )
                )
                OR EXISTS
                (
                  SELECT
                    NULL
                  FROM
                    fnd_grants gnt
                  WHERE
                    exists
                    (
                      SELECT
                        /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                        null
                      FROM
                        fnd_session_role_sets
                      WHERE
                        session_role_set_key = fnd_global.session_role_set_key
                        and role_guid        = gnt.grantee_key
                      UNION ALL
                      SELECT
                        fnd_global.user_guid AS path
                      FROM
                        dual
                      WHERE
                        fnd_global.user_guid = gnt.grantee_key
                    )
                    AND exists
                    (
                      select
                        /*+ no_unnest */
                        null
                      from
                        fnd_compiled_menu_functions cmf
                      where
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date   <= SYSDATE
                    and
                    (
                      gnt.end_date is null
                      or gnt.end_date   >= sysdate
                    )
                    AND
                    (
                      (
                        gnt.CONTEXT_NAME is NULL
                      )
                      or
                      (
                        gnt.context_name is not null
                        and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                      )
                    )
                    AND
                    (
                      gnt.instance_set_id = 300000000021486
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        SELECT
                          PROJECT_ID
                        FROM
                          PJF_PROJECT_PARTIES PPP
                        , (
                            select
                              PROJECT_ROLE_ID
                            , ROLE_ID
                            from
                              PJF_PROJ_ROLE_TYPES_B
                            UNION ALL
                            select
                              1 PROJECT_ROLE_ID
                            , b.ROLE_ID
                            from
                              PER_ROLES_DN b
                            where
                              b.ROLE_COMMON_NAME = 'ORA_PJF_PROJECT_MANAGEMENT_DUTY_ABSTRACT'
                          )
                                            PRT
                        , PER_ROLES_DN      PRD
                        , FND_SESSION_ROLES SROLE
                        WHERE
                          PPP.PROJECT_ID          = ExpenditureItemPEO.PROJECT_ID
                          AND PPP.PROJECT_ROLE_ID = PRT.PROJECT_ROLE_ID
                          AND PRT.ROLE_ID         = PRD.ROLE_ID
                          AND SYSDATE BETWEEN PPP.START_DATE_ACTIVE AND NVL(PPP.END_DATE_ACTIVE, SYSDATE+1)
                          AND SROLE.SESSION_ID                   = fnd_global.session_id
                          AND SROLE.ROLE_NAME                    = PRD.ROLE_COMMON_NAME
                          AND SROLE.ROLE_GUID                    = GNT.GRANTEE_KEY
                          AND hrc_session_util.get_user_personid = PPP.RESOURCE_SOURCE_ID
                          AND PPP.PROJECT_PARTY_TYPE             = 'IN'
                      )
                    )
                )
              )
          )
          V170614900
        , (
            SELECT
              ProjectBasePEO.PROJECT_ID
            , ProjectBasePEO.SEGMENT1 AS SEGMENT2
            FROM
              PJF_PROJECTS_ALL_B ProjectBasePEO
          )
          V225332622
        , (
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
          V251181854
        , (
            SELECT
              ContractHeaderBasePEO.ID            AS HDRPEO_ID
            , ContractHeaderBasePEO.MAJOR_VERSION AS HDRB_MAJOR_VERSION
            , ContractHeaderBasePEO.VERSION_TYPE  AS HDRB_VERSION_TYPE
            , ContractHeaderBasePEO.CONTRACT_NUMBER
            , ContractHeaderTranslationPEO.COGNOMEN
            , ContractHeaderTranslationPEO.ID AS HDRTL_ID
            , ContractHeaderTranslationPEO.LANGUAGE
            , ContractHeaderTranslationPEO.MAJOR_VERSION AS HDRTL_MAJOR_VERSION
            FROM
              OKC_K_HEADERS_ALL_B ContractHeaderBasePEO
            , OKC_K_HEADERS_TL    ContractHeaderTranslationPEO
            WHERE
              ContractHeaderBasePEO.ID                = ContractHeaderTranslationPEO.ID
              AND ContractHeaderBasePEO.MAJOR_VERSION = ContractHeaderTranslationPEO.MAJOR_VERSION
              AND
              (
                USERENV('LANG')
              )
              = ContractHeaderTranslationPEO.LANGUAGE
          )
          V280373598
        WHERE
          (
            V170614900.PROJECT_ID              = V225332622.PROJECT_ID
            AND V170614900.EXPENDITURE_ITEM_ID = V251181854.EXPENDITURE_ITEM_ID(+)
            AND V251181854.CONTRACT_ID         = V280373598.HDRPEO_ID
          )
          AND
          (
            (
              (
                V280373598.HDRB_VERSION_TYPE = 'C'
              )
            )
            OR
            (
              (
                V280373598.HDRB_VERSION_TYPE IS NULL
              )
            )
          )
      )
      T2149587
  )
, SAWITH1 AS
  (
    select
      cast(D1.c7 as CHARACTER ( 30 ) ) as c2
    , D1.c3                            as c3
    , D1.c4                            as c4
    , D1.c5                            as c5
    , D1.c6                            as c6
    from
      SAWITH0 D1
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    from
      SAWITH1 D1
    order by
      c5
    , c3
    , c6
    , c4
    , c2
  )
  D1
where
  rownum <= 75001