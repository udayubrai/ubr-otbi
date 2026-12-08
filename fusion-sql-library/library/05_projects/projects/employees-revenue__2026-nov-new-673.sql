-- ============================================================
-- REPORT  : Employees Revenue (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : EGO_ITEM_EFF_B, PER_PERSON_NAMES_F, PJF_CLASS_CATEGORIES_TL, PJF_CLASS_CODES_TL, PJF_PROJ_ELEMENTS_VL, PJF_PROJ_ROLE_TYPES_TL, PJF_PROJECT_CLASSES, PJF_PROJECT_STATUSES_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL
-- PARAMS  : :P_CATEGORY, :P_FINANCIAL_RISK_STATUS, :P_FORM, :P_FROM_END_DATE, :P_FROM_START_DATE, :P_ITEM, :P_ITEM_STATUS, :P_PROJECT_NUMBER, :P_PROJECT_RISK_STATUS, :P_REVENUE_TYPE, :P_STATUS, :P_TO_END_DATE, :P_TO_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 673.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

select distinct
                a.*
              , to_char(a.launch_dt,'YYYY') fiscal_year
              , to_char(a.launch_dt,'MM/DD/YYYY') launch_date
              , to_char(a.launch_dt,'MM/DD/YYYY') Intial_launch_date
from            (
                       select
                              PPAB.segment1 Project_number
                            , ppab.project_id
                            , PPAT.Name Project_Name
                            , to_char(PPAB.START_DATE,'MM/DD/YYYY') START_DATE
                            , to_char(PPAB.COMPLETION_DATE,'MM/DD/YYYY') COMPLETION_DATE
                            , PPAB.ATTRIBUTE10 Financial_Risk_Status
                            , PPAB.ATTRIBUTE8 Project_Risk_Status
                            , (
                                     select
                                            PROJECT_STATUS_NAME
                                     from   PJF_PROJECT_STATUSES_TL
                                     where  PROJECT_STATUS_CODE = PPAB.PROJECT_STATUS_CODE
                                     and    rownum=1) PROJECT_STATUS_CODE
                            , PPAB.ATTRIBUTE2 Class_Code
                            , PPAB.ATTRIBUTE6 Form
                            , PPAB.ATTRIBUTE1 Category
                            , PPAB.ATTRIBUTE7 Revenue_Type
                            , Item.ITEM_NUMBER
                            , item.description
                            , item.item_type
                            , (
                                     select
                                            eieb.attribute_char10
                                     from   EGO_ITEM_EFF_B EIEB
                                     where  1 = 1
                                     AND    Item.INVENTORY_ITEM_ID = eieb.INVENTORY_ITEM_ID
                                     AND    Item.ORGANIZATION_ID = eieb.ORGANIZATION_ID
                                     and    CONTEXT_CODE = 'WMS Attributes'
                                     and    rownum = 1
                                     and    eieb.attribute_char10 is not null ) pack_Size
                            , (
                                     select
                                            eieb.attribute_char3
                                     from   EGO_ITEM_EFF_B EIEB
                                     where  1 = 1
                                     AND    Item.INVENTORY_ITEM_ID = eieb.INVENTORY_ITEM_ID
                                     AND    Item.ORGANIZATION_ID = eieb.ORGANIZATION_ID
                                     and    CONTEXT_CODE = 'Sales Attributes'
                                     and    rownum = 1
                                     and    eieb.attribute_char3 is not null ) Channel
                            , item.CURRENT_PHASE_CODE life_cycle
                            , (
                                              SELECT DISTINCT
                                                              ppn.full_name
                                              FROM            PJT_PROJECT_RESOURCE proj_dir
                                                            , pjf_proj_role_types_tl prt
                                                            , per_person_names_f ppn
                                              WHERE           proj_dir.project_id = PPAB.project_id
                                              AND             proj_dir.project_role_id = prt.project_role_id
                                              AND             prt.PROJECT_ROLE_NAME = 'Project Manager'
                                              AND             ppn.name_type='GLOBAL'
                                              AND             proj_dir.person_id = ppn.person_id
                                              AND             TRUNC (SYSDATE) BETWEEN proj_dir.start_date_active AND NVL( proj_dir.end_date_active, SYSDATE + 1 )
                                              AND             TRUNC (SYSDATE) BETWEEN ppn.effective_start_date AND NVL ( ppn.effective_end_date, SYSDATE + 1 )
                                              AND             ROWNUM < 2 ) Manager
                            , (
                                              SELECT DISTINCT
                                                              ppn.full_name
                                              FROM            PJT_PROJECT_RESOURCE proj_dir
                                                            , pjf_proj_role_types_tl prt
                                                            , per_person_names_f ppn
                                              WHERE           proj_dir.project_id = PPAB.project_id
                                              AND             proj_dir.project_role_id = prt.project_role_id
                                              AND             prt.PROJECT_ROLE_NAME = 'Marketing'
                                              AND             ppn.name_type='GLOBAL'
                                              AND             proj_dir.person_id = ppn.person_id
                                              AND             TRUNC (SYSDATE) BETWEEN proj_dir.start_date_active AND NVL( proj_dir.end_date_active, SYSDATE + 1 )
                                              AND             TRUNC (SYSDATE) BETWEEN ppn.effective_start_date AND NVL ( ppn.effective_end_date, SYSDATE + 1 )
                                              AND             ROWNUM < 2 ) Marketing
                            , (
                                              SELECT DISTINCT
                                                              ppn.full_name
                                              FROM            PJT_PROJECT_RESOURCE proj_dir
                                                            , pjf_proj_role_types_tl prt
                                                            , per_person_names_f ppn
                                              WHERE           proj_dir.project_id = PPAB.project_id
                                              AND             proj_dir.project_role_id = prt.project_role_id
                                              AND             ppn.name_type='GLOBAL'
                                              AND             prt.PROJECT_ROLE_NAME = 'Creative Services'
                                              AND             proj_dir.person_id = ppn.person_id
                                              AND             TRUNC (SYSDATE) BETWEEN proj_dir.start_date_active AND NVL( proj_dir.end_date_active, SYSDATE + 1 )
                                              AND             TRUNC (SYSDATE) BETWEEN ppn.effective_start_date AND NVL ( ppn.effective_end_date, SYSDATE + 1 )
                                              AND             ROWNUM < 2 ) Brand_Creative
                            , (
                                              SELECT DISTINCT
                                                              ppn.full_name
                                              FROM            PJT_PROJECT_RESOURCE proj_dir
                                                            , pjf_proj_role_types_tl prt
                                                            , per_person_names_f ppn
                                              WHERE           proj_dir.project_id = PPAB.project_id
                                              AND             proj_dir.project_role_id = prt.project_role_id
                                              AND             prt.PROJECT_ROLE_NAME = 'R&D Developers'
                                              AND             proj_dir.person_id = ppn.person_id
                                              AND             ppn.name_type='GLOBAL'
                                              AND             TRUNC (SYSDATE) BETWEEN proj_dir.start_date_active AND NVL( proj_dir.end_date_active, SYSDATE + 1 )
                                              AND             TRUNC (SYSDATE) BETWEEN ppn.effective_start_date AND NVL ( ppn.effective_end_date, SYSDATE + 1 )
                                              AND             ROWNUM < 2 ) R_D_Developer
                            , (
                                              SELECT DISTINCT
                                                              ppn.full_name
                                              FROM            PJT_PROJECT_RESOURCE proj_dir
                                                            , pjf_proj_role_types_tl prt
                                                            , per_person_names_f ppn
                                              WHERE           proj_dir.project_id = PPAB.project_id
                                              AND             proj_dir.project_role_id = prt.project_role_id
                                              AND             prt.PROJECT_ROLE_NAME = 'Finance'
                                              AND             proj_dir.person_id = ppn.person_id
                                              AND             ppn.name_type='GLOBAL'
                                              AND             TRUNC (SYSDATE) BETWEEN proj_dir.start_date_active AND NVL( proj_dir.end_date_active, SYSDATE + 1 )
                                              AND             TRUNC (SYSDATE) BETWEEN ppn.effective_start_date AND NVL ( ppn.effective_end_date, SYSDATE + 1 )
                                              AND             ROWNUM < 2 ) FINANCE
                            , (
                                     select
                                            pcc.class_code
                                     from   PJF_CLASS_CATEGORIES_TL PCCT
                                          , PJF_PROJECT_CLASSES ppc
                                          , PJF_CLASS_CODES_TL PCC
                                     where  1 = 1
                                     and    pcct.CLASS_CATEGORY_ID = ppc.CLASS_CATEGORY_ID
                                     and    ppc.CLASS_CODE_ID = PCC.CLASS_CODE_ID
                                     and    CLASS_CATEGORY = 'Brand'
                                     and    ppc.project_id = PPAB.project_id
                                     and    rownum = 1 ) Brand
                            ,
                              /*(
                              	SELECT
                              to_char(a.start_date,'MM/DD/YYYY')
                              FROM
                              PJF_PROJ_ELEMENTS_B TaskStructureBasePEO,
                              PJF_PROJ_ELEMENTS_TL TaskStructureTranslationPEO,
                              PJT_PROJ_PLAN_LINES  a
                              WHERE
                              TaskStructureBasePEO.PROJECT_ID = TaskStructureTranslationPEO.PROJECT_ID
                              AND TaskStructureBasePEO.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
                              and TaskStructureTranslationPEO.PROJECT_ID  =PPAB.project_id
                              AND a.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
                              and TaskStructureTranslationPEO.name = 'Presentation Ready'
                              and rownum=1
                              ) */
                              to_char(PPAB.ATTRIBUTE2_DATE,'MM/DD/YYYY') presentation_ready
                            , PPAB.ATTRIBUTE1_DATE launch_dt
                            ,
                              /*(
                              	SELECT
                              a.start_date
                              FROM
                              PJF_PROJ_ELEMENTS_B TaskStructureBasePEO,
                              PJF_PROJ_ELEMENTS_TL TaskStructureTranslationPEO,
                              PJT_PROJ_PLAN_LINES  a
                              WHERE
                              TaskStructureBasePEO.PROJECT_ID = TaskStructureTranslationPEO.PROJECT_ID
                              AND TaskStructureBasePEO.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
                              and TaskStructureTranslationPEO.PROJECT_ID  =PPAB.project_id
                              AND a.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
                              and TaskStructureTranslationPEO.name = 'Launch Date'
                              and rownum=1
                              )  */
                              item.INVENTORY_ITEM_STATUS_CODE Product_status
                            , item.primary_uom_code
                            , PPAB.attribute4 Primary_brand
                            , ppab.attribute5 brand_group
                       from   PJF_PROJECTS_ALL_B PPAB
                            , PJF_PROJECTS_ALL_TL PPAT
                            , PJF_PROJ_ELEMENTS_VL PPE
                            , (
                                     SELECT
                                            *
                                     FROM   PJE_OBJECT_ASSOCIATIONS
                                     where  OBJECT_TYPE = 'TASK' ) POA
                            , EGP_SYSTEM_ITEMS_VL Item
                            , EGP_SYSTEM_ITEMS_TL_V ItemTranslation
                            , EGP_ITEM_REVISIONS_B_V ItemRevision
                       Where  1 = 1
                       and    PPAB.project_id = ppat.project_id
                       and    PPAT.LANGUAGE = 'US'
                              --and ppab.segment1 = '240000090'
                       AND    PPE.PROJECT_ID = PPAB.project_id
                       AND    PPE.PROJ_ELEMENT_ID = POA.OBJECT_ID (+)
                       AND    Item.INVENTORY_ITEM_ID = ItemTranslation.INVENTORY_ITEM_ID(+)
                       AND    Item.ORGANIZATION_ID = ItemTranslation.ORGANIZATION_ID (+)
                       AND    Item.INVENTORY_ITEM_ID (+) = ItemRevision.INVENTORY_ITEM_ID
                       AND    Item.ORGANIZATION_ID (+) = ItemRevision.ORGANIZATION_ID
                       AND    REVISION_ID(+) = POA.ASSOCIATED_OBJECT_ID
                       and    ppab.segment1 = nvl(:p_project_number, ppab.segment1)
                       and    PPAB.PROJECT_STATUS_CODE = nvl(:p_Status, PPAB.PROJECT_STATUS_CODE)
                       and    nvl(PPAB.ATTRIBUTE1, 'X') = nvl(:p_category, nvl(PPAB.ATTRIBUTE1, 'X'))
                       and    nvl(PPAB.ATTRIBUTE10, 'X') = nvl(:p_Financial_Risk_Status, nvl(PPAB.ATTRIBUTE10, 'X'))
                       and    nvl(PPAB.ATTRIBUTE8, 'X') = nvl(:p_Project_Risk_Status, nvl(PPAB.ATTRIBUTE8, 'X'))
                       and    nvl(PPAB.ATTRIBUTE6, 'X') = nvl(:P_FORM, nvl(PPAB.ATTRIBUTE6, 'X'))
                       and    nvl(PPAB.ATTRIBUTE7, 'X') = nvl(:P_Revenue_Type, nvl(PPAB.ATTRIBUTE7, 'X'))
                       and    trunc(PPAB.START_DATE) >= nvl(:p_from_start_date, trunc(PPAB.START_DATE))
                       and    trunc(PPAB.START_DATE) <= nvl(:p_to_start_date, trunc(PPAB.START_DATE))
                       and    trunc(nvl(PPAB.COMPLETION_DATE,sysdate)) >= nvl(:p_from_end_date, trunc(nvl(PPAB.COMPLETION_DATE,sysdate)))
                       and    trunc(nvl(PPAB.COMPLETION_DATE,sysdate)) <= nvl(:p_to_end_date, trunc(nvl(PPAB.COMPLETION_DATE,sysdate)))
                       and    nvl(Item.ITEM_NUMBER,'X') = nvl(:p_item, nvl(Item.ITEM_NUMBER,'X'))
                       and    nvl(item.INVENTORY_ITEM_STATUS_CODE,'X') = nvl(:p_item_status,nvl(item.INVENTORY_ITEM_STATUS_CODE,'X')) ) a