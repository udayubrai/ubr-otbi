-- ============================================================
-- REPORT  : Accounting Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_CURRENCIES_B, HR_ORGANIZATION_UNITS_F_TL, PER_PERSON_NAMES_F_V, PJC_COMMITMENT_TXNS, PJC_COST_DIST_LINES_ALL, PJC_EXP_ITEMS_ALL, PJF_CLASS_CATEGORIES_TL, PJF_CLASS_CODES_TL, PJF_LATESTPROJECTMANAGER_V, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECT_CLASSES, PJF_PROJECT_STATUSES_VL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL
-- PARAMS  : :P_BUSINESS_UNIT, :P_CLASS_CATEGORY, :P_CLASS_CATEGORY2, :P_END_DATE, :P_PROJECT_MANAGER, :P_START_DATE, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 25.sql (last saved 2025-07-28)
-- FAMILY  : F417 (variant)
-- TAGS    : accounting, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select 
                   /*+ inline */
                   Main.COMPLETION_DATE  
                 , Main.ELEMENT_NUMBER 
                 , Main.START_DATE 
                 , Main.CURRENCY_CODE 
                 , Main.LIST_NAME 
                 , Main.PROJECT_STATUS_NAME 
                 , Main.NAME12
                 , Main.NAME 
                 , Main.SEGMENT2  
                 , Main.NAME11 
                 , Main.CAL_YEAR 
                 , Main.PROJ_ELEMENT_ID 
                 , Main.PC_BRDND_COST 
				 , Main.DESCRIPTION_1
				 , Main.DESCRIPTION_2
				 , main.PROJECT_BURDENED_COST
				 , Main.PROJECT_ID
				 -- , Main.Comment_cost
            from
                   (
                          SELECT
                                 Project_details.COMPLETION_DATE              
                               , cal_Yr.ELEMENT_NUMBER              
                               , Project_details.START_DATE                 
                               , Cur.CURRENCY_CODE               
                               , Project_details.LIST_NAME                    
                               , Project_details.PROJECT_STATUS_NAME          
                               , Project_details.NAME12                       
                               , Project_details.NAME                        
                               , Project_details.SEGMENT2  
							   , Project_details.PROJECT_ID
							   , Project_details.CAL_YEAR
                               , cal_Yr.NAME  AS NAME11
                               -- , cal_Ya.CAL_YEAR                   
                               , cal_Yr.PROJ_ELEMENT_ID            
                               , Brnd.PC_BRDND_COST               
                               -- , Report.REPORT_DATE                  AS C627917
                               -- , Cal_Qa.CAL_QUARTER                  AS C234454978
                               -- , CAL.CAL_MONTH                    AS C459372734
                               , Pla_Vr.PLAN_STATUS_CODE             AS C36918426
                               , Pla_Vr.CURRENT_PLAN_STATUS_FLAG     AS C141346438
                               , Pla_Vr.APPROVED_COST_PLAN_TYPE_FLAG AS C372474058
							   , Class_categ.DESCRIPTION_1
							   ,Class_categ2.DESCRIPTION_2
							   -- , cost.Comment_cost
							 

					 ,    ( SELECT
                                          sum(PCDLA.PROJECT_BURDENED_COST)PROJECT_BURDENED_COST
 
                                        FROM
                                               PJC_COST_DIST_LINES_ALL PCDLA
                                             , PJC_EXP_ITEMS_ALL       PEIA
                                        WHERE 1=1
                                               
                                            AND PCDLA.EXPENDITURE_ITEM_ID = PEIA.EXPENDITURE_ITEM_ID
											AND  Cur.CURRENCY_CODE = PCDLA.PROJECT_CURRENCY_CODE
                                        AND  cal_Yr.PROJ_ELEMENT_ID = PCDLA.TASK_ID(+)            
                                        AND  Project_details.PROJECT_ID = PCDLA.PROJECT_ID(+)         
										-- AND  Report.REPORT_DATE = PCDLA.PRVDR_GL_DATE(+)           
                                               )PROJECT_BURDENED_COST
											
                          FROM
                                 (
                                        SELECT
                                               PPPD.PC_BRDND_COST
                                             , PPPD.PC_CODE
                                             , PPPD.PLAN_LINE_DETAIL_ID
                                             , PPPD.PLAN_VERSION_ID AS PLAN_LINE_PLAN_VERSION_ID
                                             , PPPD.START_DATE
                                             , PPE.TASK_ID
                                             , PPVB.PROJECT_ID AS PROJECT_ID1
											 , PPB.ATTRIBUTE5 
                                        FROM
                                               PJO_PLAN_LINE_DETAILS PPPD
                                             , PJO_PLANNING_ELEMENTS PPE 
                                             , PJO_PLAN_VERSIONS_B   PPVB
                                             , PJF_PROJECTS_ALL_B    PPB
                                             , PJO_PLANNING_OPTIONS  PPO
                                             , PJF_PROJ_ELEMENTS_VL  PPEL
                                        WHERE
                                               (
                                                      PPPD.PLANNING_ELEMENT_ID   = PPE.PLANNING_ELEMENT_ID
                                                      AND PPPD.PLAN_VERSION_ID   = PPVB.PLAN_VERSION_ID
                                                      AND PPVB.PROJECT_ID       = PPB.PROJECT_ID
                                                      AND PPVB.PLAN_VERSION_ID  = PPO.PLAN_VERSION_ID
                                                      AND PPVB.PROJECT_ID       = PPO.PROJECT_ID
                                                      AND PPVB.OBJECT_ID1       = PPO.OBJECT_ID1
                                                      AND PPVB.PLAN_TYPE_ID     = PPO.PLAN_TYPE_ID
                                                      AND PPVB.PLANNED_FOR_CODE = PPO.PLANNED_FOR_CODE
                                                      AND PPE.TASK_ID          = PPEL.PROJ_ELEMENT_ID
                                               )
                                 )
                                  Brnd
                               , (
                                        SELECT
                                               PPAB.PROJECT_ID
                                             , PPAB.COMPLETION_DATE
                                             , PPAB.SEGMENT1 AS SEGMENT2
                                             , PPAB.START_DATE
											 , PPAB.ATTRIBUTE5 CAL_YEAR 
                                             , PPAT.LANGUAGE
                                             , PPAT.NAME
                                             , PPAT.PROJECT_ID AS PROJECT_ID3
                                             , PPSV.PROJECT_STATUS_NAME
                                             , PPSV.PROJECT_STATUS_CODE AS PROJECT_STATUS_CODE1
                                             , PPVFV.LIST_NAME
                                             , PPVFV.PERSON_NAME_ID
                                             , PPVFV.EFFECTIVE_START_DATE                 AS EFFECTIVE_START_DATE2
                                             , PPVFV.EFFECTIVE_END_DATE                   AS EFFECTIVE_END_DATE2
                                             , HOUFT.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE3
                                             , HOUFT.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE3
                                             , HOUFT.ORGANIZATION_ID      AS ORGANIZATION_ID2
                                             , HOUFT.NAME                 AS NAME12
                                             , HOUFT.LANGUAGE             AS LANGUAGE2
                                        FROM
                                               PJF_PROJECTS_ALL_B         PPAB 
                                             , PJF_LATESTPROJECTMANAGER_V  PLV
                                             , PJF_PROJECTS_ALL_TL        PPAT 
                                             , PJF_PROJECT_STATUSES_VL    PPSV
                                             , PER_PERSON_NAMES_F_V       PPVFV 
                                             , HR_ORGANIZATION_UNITS_F_TL HOUFT 
                                        WHERE
                                               PPAB.PROJECT_ID     = PLV.PROJECT_ID(+)
                                               AND PPAB.PROJECT_ID = PPAT.PROJECT_ID
                                               AND
                                               (
                                                      USERENV('LANG')
                                               )
                                                                                             = PPAT.LANGUAGE
                                               AND PPAB.PROJECT_STATUS_CODE        = PPSV.PROJECT_STATUS_CODE
                                               AND PLV.RESOURCE_SOURCE_ID = PPVFV.PERSON_ID(+)
                                               AND PPAB.ORG_ID                     = HOUFT.ORGANIZATION_ID(+)
                                               AND
                                               (
                                                      USERENV('LANG')
                                               )
                                               = HOUFT.LANGUAGE(+)
                                               AND
                                               (
                                                      DATE'2024-08-08' BETWEEN PPVFV.EFFECTIVE_START_DATE(+) AND PPVFV.EFFECTIVE_END_DATE(+)
                                               )
                                               AND
                                               (
                                                      DATE'2024-08-08' BETWEEN HOUFT.EFFECTIVE_START_DATE(+) AND HOUFT.EFFECTIVE_END_DATE(+)
                                               )
                                 )
                                 Project_details  
                              /*  , (
                                        SELECT
                                               FCD.REPORT_DATE
                                             , FCD.LAST_UPDATE_DATE
                                             , FCD.LAST_UPDATED_BY
                                             , FCD.CREATION_DATE
                                             , FCD.CREATED_BY
                                             , FCD.LAST_UPDATE_LOGIN
                                             , FCD.PARENT_MONTH
                                        FROM
                                               FND_CAL_DAY FCD
                                 )
                                 Report 
                               , (
                                        SELECT
                                               FCM.CAL_MONTH
                                             , FCM.LAST_UPDATE_DATE
                                             , FCM.LAST_UPDATED_BY
                                             , FCM.CREATION_DATE
                                             , FCM.CREATED_BY
                                             , FCM.LAST_UPDATE_LOGIN
                                             , FCM.PARENT_QUARTER
                                        FROM
                                               FND_CAL_MONTH FCM
                                 )
                                 cal
                               , (
                                        SELECT
                                               FCQ.CAL_QUARTER
                                             , FCQ.LAST_UPDATE_DATE
                                             , FCQ.LAST_UPDATED_BY
                                             , FCQ.CREATION_DATE
                                             , FCQ.CREATED_BY
                                             , FCQ.LAST_UPDATE_LOGIN
                                             , FCQ.PARENT_YEAR
                                        FROM
                                               FND_CAL_QUARTER FCQ
                                 )
                                 Cal_Qa 
                               , (
                                        SELECT
                                               FCY.CAL_YEAR
                                             , FCY.LAST_UPDATE_DATE
                                             , FCY.LAST_UPDATED_BY
                                             , FCY.CREATION_DATE
                                             , FCY.CREATED_BY
                                             , FCY.LAST_UPDATE_LOGIN
                                        FROM
                                               FND_CAL_YEAR FCY
                                 )
                                 cal_Ya  */
                               , (
                                        SELECT
                                               FCB.CURRENCY_CODE
                                             , FCB.DIGITAL_CURRENCY_CODE
                                        FROM
                                               FND_CURRENCIES_B FCB
                                 )
                                 Cur 
                               , (
                                        SELECT 
                                               PPB.ELEMENT_NUMBER
                                             , PPB.PROJ_ELEMENT_ID
                                             , PPET.NAME
                                             , PPET.PROJ_ELEMENT_ID AS PROJ_ELEMENT_ID1
											 -- , PEIA.PROJFUNC_BURDENED_COST
                                             , PPET.LANGUAGE
                                        FROM
                                               PJF_PROJ_ELEMENTS_B  PPB
                                             , PJF_PROJ_ELEMENTS_TL PPET
                                             , PJF_PROJECTS_ALL_B   PPAB 
                                        WHERE
                                               (
                                                      PPB.PROJECT_ID          = PPET.PROJECT_ID
                                                      AND PPB.PROJ_ELEMENT_ID = PPET.PROJ_ELEMENT_ID
                                                      AND
                                                      (
                                                             USERENV('LANG')
                                                      )
                                                                                          = PPET.LANGUAGE
                                                      AND PPB.PROJECT_ID = PPAB.PROJECT_ID
                                               )
                                               AND
                                               (
                                                                           (
                                                                                  PPAB.PROJECT_CATEGORY = 'FIN_EXEC'
                                                                           )
                                                                    OR
                                                                           (
                                                                                  PPAB.PROJECT_CATEGORY = 'TODO'
                                                                           )
                                               )
                                 )
                                  cal_Yr
                               , (
                                        SELECT
                                               PPVB.CURRENT_PLAN_STATUS_FLAG
                                             , PPVB.PLAN_STATUS_CODE
                                             , PPVB.PLAN_VERSION_ID
                                             , PPO.APPROVED_COST_PLAN_TYPE_FLAG
                                             , PPO.PLANNING_OPTION_ID
                                        FROM
                                               PJO_PLAN_VERSIONS_B  PPVB 
                                             , PJF_PROJECTS_ALL_B   PPAB
                                             , PJO_PLANNING_OPTIONS PPO
                                        WHERE
                                               (
                                                      PPVB.PROJECT_ID           = PPAB.PROJECT_ID
                                                      AND PPVB.PLAN_VERSION_ID  = PPO.PLAN_VERSION_ID
                                                      AND PPVB.PROJECT_ID       = PPO.PROJECT_ID
                                                      AND PPVB.OBJECT_ID1       = PPO.OBJECT_ID1
                                                      AND PPVB.PLAN_TYPE_ID     = PPO.PLAN_TYPE_ID
                                                      AND PPVB.PLANNED_FOR_CODE = PPO.PLANNED_FOR_CODE
                                               )
											                      AND
                                                      (
                                                             (
                                                                    (
                                                                           (
                                                                                  (
                                                                                         PPAB.PROJECT_CATEGORY = 'FINANCIAL'
                                                                                  )
                                                                           )
                                                                           OR
                                                                           (
                                                                                  (
                                                                                         PPAB.PROJECT_CATEGORY = 'FIN_EXEC'
                                                                                  )
                                                                           )
                                                                    )
                                                             )
                                                      )
                                              AND
                                                      (
                                                             (
                                                                    (
                                                                           PPVB.PLAN_CLASS_CODE = 'BUDGET'
                                                                    )
                                                                    AND
                                                                    (
                                                                           PPVB.PLAN_STATUS_CODE <> 'COD'
                                                                    )
                                                                    AND
                                                                    (
                                                                           PPO.PLAN_TYPE_CODE = 'FINANCIAL_PLAN'
                                                                    )
                                                             )
                                                      )
                                               )
                                             
                                 
                                  Pla_Vr
,
(SELECT Distinct  
              LISTAGG(pcc.class_code,',') WITHIN GROUP (Order by pcc.class_code) as DESCRIPTION_1,
			  ppc.project_id
       FROM
              PJF_CLASS_CATEGORIES_TL pcct
            ,PJF_CLASS_CODES_TL      pcc
             ,pjf_project_classes     ppc
       WHERE 1=1
              AND pcc.class_code_id      = ppc.class_code_id
              AND pcc.LANGUAGE           = 'US'
              AND pcct.LANGUAGE          = 'US'
              AND pcct.class_category_id = ppc.class_category_id  
			  and pcct.DESCRIPTION='Capex Type'
			  group BY
			   ppc.project_id
			   )Class_categ
,(SELECT Distinct  
              LISTAGG(pcc1.class_code,',') WITHIN GROUP (Order by pcc1.class_code) as DESCRIPTION_2,
			  ppc1.project_id
       FROM
              PJF_CLASS_CATEGORIES_TL pcct1
            ,PJF_CLASS_CODES_TL      pcc1
             ,pjf_project_classes     ppc1
       WHERE 1=1
              AND pcc1.class_code_id      = ppc1.class_code_id
              AND pcc1.LANGUAGE           = 'US'
              AND pcct1.LANGUAGE          = 'US'
              AND pcct1.class_category_id = ppc1.class_category_id  
			  and pcct1.DESCRIPTION='Capex Category'
			  group BY
			   ppc1.project_id
			   )Class_categ2

                          WHERE
                                 (
                                        Brnd.PROJECT_ID1                   = Project_details.PROJECT_ID 
										and Project_details.PROJECT_ID  = Class_categ.PROJECT_ID 
										and Project_details.PROJECT_ID =Class_categ2.PROJECT_ID
                                        -- AND Brnd.START_DATE                = Report.REPORT_DATE
                                        -- AND Report.PARENT_MONTH              = cal.CAL_MONTH(+)
                                        -- AND cal.PARENT_QUARTER            = Cal_Qa.CAL_QUARTER(+)
                                        -- AND Cal_Qa.PARENT_YEAR               = cal_Ya.CAL_YEAR(+)
                                        AND Brnd.PC_CODE                   = Cur.CURRENCY_CODE
                                        AND Brnd.TASK_ID                   = cal_Yr.PROJ_ELEMENT_ID
                                        AND Brnd.PLAN_LINE_PLAN_VERSION_ID = Pla_Vr.PLAN_VERSION_ID
										-- and Brnd.PROJECT_ID1 =cost.PROJECT_ID (+) 
										
										-- and Brnd.TASK_ID  = cost.task_id(+)
								
                                 )
										          
                                 
                                
                                        AND
                                        (
                                               (
                                                      Pla_Vr.CURRENT_PLAN_STATUS_FLAG = 'Y'
                                               )
                                        )
                                        AND
                                        (
                                               (
                                                      Pla_Vr.PLAN_STATUS_CODE = 'B'
                                               )
                                        )
                                        AND
                                        (
                                               (
                                                      Pla_Vr.APPROVED_COST_PLAN_TYPE_FLAG = 'Y'
                                               )
                                        )
                                 
                   )
                   Main
				   where 1=1
				   -- order by Main.SEGMENT2
     )
select 
         D1.NAME12      
       , D1.START_DATE      
       , D1.PROJECT_STATUS_NAME       
       , D1.SEGMENT2     
       , D1.COMPLETION_DATE      
       , D1.LIST_NAME
       , D1.CURRENCY_CODE       
       , D1.PROJ_ELEMENT_ID      
       , D1.CAL_YEAR      
       , sum(nvl(D1.PC_BRDND_COST,0)) as PC_BRDND_COST
       , D1.ELEMENT_NUMBER       
       , D1.NAME       
       , D1.Name11
	   , D1.DESCRIPTION_1
       , D1.DESCRIPTION_2
	   , nvl(D1.PROJECT_BURDENED_COST,0)PROJECT_BURDENED_COST
	   , D1.PROJECT_ID
	   , cost.Comment_cost
	
from
         SAWITH0 D1,
		 		   ( select
       sum(A.PROJFUNC_BRDND_COST) as Comment_cost,A.TASK_ID,A.PROJECT_ID
from
       PJC_COMMITMENT_TXNS A
     -- , PJF_PROJECTS_ALL_B  B
where
       1                =1
       -- and A.PROJECT_ID = B.PROJECT_ID
	   -- and SEGMENT1 ='AICA UAT 2'
	   group BY
	   A.PROJECT_ID,
	   A.TASK_ID
	   )cost
		 where 1=1
		    -- order by D1.SEGMENT2
		 -- and D1.SEGMENT2 ='AICA UAT 2'
		 and d1.PROJECT_ID = cost.PROJECT_ID(+)
		 and d1.PROJ_ELEMENT_ID = cost.task_id(+)
		 AND (
           D1.NAME12  IN (:P_BUSINESS_UNIT)
         OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
		AND (
           D1.LIST_NAME  IN (:P_PROJECT_MANAGER)
         OR COALESCE (:P_PROJECT_MANAGER,NULL) IS NULL )
		 AND (
           D1.DESCRIPTION_1  IN (:P_CLASS_CATEGORY)
         OR COALESCE (:P_CLASS_CATEGORY,NULL) IS NULL )
          AND (
           D1.DESCRIPTION_2  IN (:P_CLASS_CATEGORY2)
         OR COALESCE (:P_CLASS_CATEGORY2,NULL) IS NULL )
		 		 AND (
           D1.START_DATE >= (:P_START_DATE)
         OR :P_START_DATE IS NULL )
		  AND (
           D1.COMPLETION_DATE  <= (:P_END_DATE)
         OR :P_END_DATE IS NULL )
		 		  AND (
           D1.PROJECT_STATUS_NAME  IN (:P_STATUS)
         OR COALESCE (:P_STATUS,NULL) IS NULL )
		 
		 
group by
         D1.COMPLETION_DATE
       , D1.ELEMENT_NUMBER
       , D1.START_DATE
       , D1.CURRENCY_CODE
       , D1.LIST_NAME
       , D1.PROJECT_STATUS_NAME
       , D1.NAME12
       , D1.NAME
       , D1.SEGMENT2
       , D1.Name11
       , D1.CAL_YEAR
       , D1.PROJ_ELEMENT_ID
	   , D1.DESCRIPTION_1
	   , D1.DESCRIPTION_2
	   , D1.PROJECT_BURDENED_COST
	   , D1.PROJECT_ID
	   ,cost.Comment_cost
	   order by D1.SEGMENT2,D1.ELEMENT_NUMBER