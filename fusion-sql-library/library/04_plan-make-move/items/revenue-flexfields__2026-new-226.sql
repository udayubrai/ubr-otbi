-- ============================================================
-- REPORT  : Revenue Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_DF_CONTEXTS_B, FND_DF_SEGMENTS_B, FND_DF_SEGMENTS_TL
-- PARAMS  : :P_ITEM, :P_ORGCODE, :P_TARIFF_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 226.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*********************************************************************************************************************************************************************
Report Name: SOM009 - Tariff_Code_RPT


Changes:
____________________________________________________________________________________________________________________________________________________________________
Version			Date				DESCRIPTION																		by				Ticket#			Remark
____________________________________________________________________________________________________________________________________________________________________					
1.0				02 Nov 2021			Correct Description and header													Franz Keller	SR626471
2.0				08 Apr 2022			Add Country Of Origin, change Tariff EFF code to Dynamic						KF Pang			SR724521
				
********************************************************************************************************************************************************************
*/
--Author: Nato Samaniego
--Modification Date:08/10/2020
--SR273762

--Author: Ross Mason
--Modification Date: 20-Jul-2020
--SR: SR271426



WITH org AS (
    SELECT DISTINCT
        organization_id AS orgid
    FROM
        "FUSION"."INV_ORG_PARAMETERS" "INV_ORG_PARAMETERS"
    WHERE
        organization_code IN (
            :p_orgcode
        )
), 

-- tariff AS ( (
    -- SELECT
        -- organization_id,
        -- inventory_item_id,
        -- attribute_char1   AS "Tariff_Code",
        -- attribute_char2   AS "Tariff_Code_DE_Description",
        -- attribute_date1   AS "Tariff_Code_Check_Date",
        -- attribute_date2   AS "Tariff_Code_Desc_Check_Date",
        -- ROW_NUMBER() OVER(
            -- PARTITION BY organization_id, inventory_item_id
            -- ORDER BY
                -- organization_id, inventory_item_id
        -- ) AS rownumber
    -- FROM
        -- ego_item_eff_b
    -- WHERE
        -- 1 = 1
        -- AND context_code = 'Cohu_SupplyChain_Common'
        -- AND acd_type = 'PROD'
        -- AND organization_id IN (
            -- SELECT
                -- organization_id
            -- FROM
                -- org
        -- )
         -- AND ( coalesce(:p_tariff_code, NULL) IS NULL
          -- OR attribute_char1 IN (
        -- :p_tariff_code
    -- ) )
-- )),

DynamicItemEFF as 
(
	SELECT
		distinct 
		T.Name,
		ATTR.context_code,
		ATTR.COLUMN_NAME,
		ATTR.SEGMENT_IDENTIFIER,
		(
		case 
			when ATTR.DEFAULT_VALUE is not null				then ATTR.default_value
			when ATTR.DEFAULT_VALUE_NUMBER is not null		then cast(ATTR.DEFAULT_VALUE_NUMBER as varchar(150))
			when ATTR.DEFAULT_VALUE_DATE is not null		then cast(ATTR.DEFAULT_VALUE_DATE as varchar(150))
			when ATTR.DEFAULT_VALUE_TIMESTAMP is not null	then cast(ATTR.DEFAULT_VALUE_TIMESTAMP as varchar(150))
			else null
		end
		) as DefaultValue											
		--ATTR.context_code AS Attribute_Group_Internal_name,
		--ATTR.SEGMENT_CODE AS Attribute_Internal_Name ,
		--ATTR.COLUMN_NAME AS DATA_TYPE ,
		--ATTR.SEGMENT_IDENTIFIER AS APIName
	FROM 
		fusion.FND_DF_CONTEXTS_B AG,
		fusion.FND_DF_SEGMENTS_B ATTR,
		Fusion.FND_DF_SEGMENTS_TL T
	WHERE 
		AG.descriptive_flexfield_code='EGO_ITEM_EFF'
		and AG.context_code =ATTR.context_code
		and AG.ENABLED_FLAG ='Y'
		and ATTR.enabled_flag = 'Y'
		and ATTR.APPLICATION_ID = T.APPLICATION_ID
		AND ATTR.DESCRIPTIVE_FLEXFIELD_CODE = T.DESCRIPTIVE_FLEXFIELD_CODE
		AND ATTR.CONTEXT_CODE = T.CONTEXT_CODE
		AND ATTR.SEGMENT_CODE = T.SEGMENT_CODE
		AND T.LANGUAGE = 'US'
		--and Upper(Trim(ATTR.SEGMENT_IDENTIFIER)) in ('COUNTRYOFORIGIN')
		and Upper(Trim(T.Name)) in (Upper(trim('Country of Origin')),Upper(trim('Tariff Code')),Upper(trim('Tariff Code Check Date')),Upper(trim('Tariff Code German Description')),Upper(trim('Tariff Code Desc. Check Date')))
) -- SR724521


Select 
TC.INVENTORY_ITEM_ID
,TC.ORGANIZATION_ID
,TC.ITEM_TYPE
,TC.ITEM_NUMBER
,TC.ITEM_DESCRIPTION
,TC.Lifecycle_Phase
,TC.Organization_Code
,TC.Item_Status
,TC.REVISION
,TC.item_categories
,TC.item_class
,TC.rev_cogs_category
,TC.Tariff_Code
,TO_Date(TC.Tariff_Code_Check_Date,'DD-MON-YYYY') as Tariff_Code_Check_Date
,TC.Tariff_Code_DE_Description
,TO_Date(TC.Tariff_Code_Desc_Check_Date,'DD-MON-YYYY') as Tariff_Code_Desc_Check_Date
,TC.CountryOfOrigin
from
(
	SELECT
		esiv.inventory_item_id    AS INVENTORY_ITEM_ID,
		esiv.organization_id      AS ORGANIZATION_ID,
		esiv.item_type            AS ITEM_TYPE,
		esiv.item_number          AS ITEM_NUMBER,
		esiv.description          AS ITEM_DESCRIPTION,
		esiv.current_phase_code   AS Lifecycle_Phase,
		(
			SELECT
				organization_code
			FROM
				inv_org_parameters
			WHERE
				organization_id = esiv.organization_id
				AND ROWNUM = 1
		) AS Organization_Code,
		(
			SELECT
				inventory_item_status_name
			FROM
				egp_item_status_vl
			WHERE
				inventory_item_status_code = esiv.inventory_item_status_code
				AND ROWNUM = 1
		) AS Item_Status,
		(
			SELECT
				revision
			FROM
				"EGP_ITEM_REVISIONS_B"
			WHERE
				"EGP_ITEM_REVISIONS_B"."ORGANIZATION_ID" = esiv.organization_id
				AND "EGP_ITEM_REVISIONS_B"."INVENTORY_ITEM_ID" = esiv.inventory_item_id
				AND nvl(TO_CHAR("END_EFFECTIVITY_DATE"), ' ') = ' '
				AND ROWNUM = 1
		) AS REVISION,
		(
			SELECT
				LISTAGG("CATEGORY_CODE", '|') WITHIN GROUP(
					ORDER BY
						"CATEGORY_CODE"
				)
			FROM
				"FUSION"."EGP_ITEM_CATEGORIES"   "EGP_ITEM_CATEGORIES",
				"FUSION"."EGP_CATEGORIES_B"      "EGP_CATEGORIES_B"
			WHERE
				"EGP_ITEM_CATEGORIES"."ORGANIZATION_ID" = esiv.organization_id
				AND "EGP_ITEM_CATEGORIES"."INVENTORY_ITEM_ID" = esiv.inventory_item_id
				AND "EGP_ITEM_CATEGORIES"."CATEGORY_ID" = "EGP_CATEGORIES_B".category_id
		) AS item_categories,
		(
			SELECT
				item_class_code
			FROM
				egp_item_classes_vl
			WHERE
				item_class_id = esiv.item_catalog_group_id
				AND ROWNUM = 1
		) AS item_class,
		esiv.attribute1           AS rev_cogs_category
		
		--tariff."Tariff_Code",
		,NVL(
			(Select distinct Value from 
				(select distinct /*+ MATERIALIZE  FULL PARALLEL(35) */
						-- EIE.CONTEXT_CODE
						-- ,EIE.ORGANIZATION_ID		
						-- ,EIE.INVENTORY_ITEM_ID
						-- ,EIE.EFF_LINE_ID
						Row_number() over (partition by eie.inventory_item_id, eie.organization_id,
										  ATM.SEGMENT_IDENTIFIER, eie.acd_type  
										  order by eie.eff_line_id desc)  therownumber 
						,case	ATM.Column_Name
										   when 'ATTRIBUTE_CHAR1'            then EIE.ATTRIBUTE_CHAR1
										   when 'ATTRIBUTE_CHAR2'            then EIE.ATTRIBUTE_CHAR2
										   when 'ATTRIBUTE_CHAR3'            then EIE.ATTRIBUTE_CHAR3
										   when 'ATTRIBUTE_CHAR4'            then EIE.ATTRIBUTE_CHAR4
										   when 'ATTRIBUTE_CHAR5'            then EIE.ATTRIBUTE_CHAR5
										   when 'ATTRIBUTE_CHAR6'            then EIE.ATTRIBUTE_CHAR6
										   when 'ATTRIBUTE_CHAR7'            then EIE.ATTRIBUTE_CHAR7
										   when 'ATTRIBUTE_CHAR8'            then EIE.ATTRIBUTE_CHAR8
										   when 'ATTRIBUTE_CHAR9'            then EIE.ATTRIBUTE_CHAR9
										   when 'ATTRIBUTE_CHAR10'           then EIE.ATTRIBUTE_CHAR10
										   when 'ATTRIBUTE_CHAR11'           then EIE.ATTRIBUTE_CHAR11
										   when 'ATTRIBUTE_CHAR12'           then EIE.ATTRIBUTE_CHAR12
										   when 'ATTRIBUTE_CHAR13'           then EIE.ATTRIBUTE_CHAR13
										   when 'ATTRIBUTE_CHAR14'           then EIE.ATTRIBUTE_CHAR14
										   when 'ATTRIBUTE_CHAR15'           then EIE.ATTRIBUTE_CHAR15
										   when 'ATTRIBUTE_CHAR16'           then EIE.ATTRIBUTE_CHAR16
										   when 'ATTRIBUTE_CHAR17'           then EIE.ATTRIBUTE_CHAR17
										   when 'ATTRIBUTE_CHAR18'           then EIE.ATTRIBUTE_CHAR18
										   when 'ATTRIBUTE_CHAR19'           then EIE.ATTRIBUTE_CHAR19
										   when 'ATTRIBUTE_NUMBER1'   		 then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
										   when 'ATTRIBUTE_NUMBER2'   		 then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
										   when 'ATTRIBUTE_NUMBER3'   		 then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
										   when 'ATTRIBUTE_NUMBER4'   		 then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
										   when 'ATTRIBUTE_NUMBER5'   		 then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
										   when 'ATTRIBUTE_NUMBER6'   		 then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
										   when 'ATTRIBUTE_NUMBER7'   		 then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
										   when 'ATTRIBUTE_NUMBER8'   		 then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
										   when 'ATTRIBUTE_NUMBER9'   		 then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
										   when 'ATTRIBUTE_DATE1'            then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE2'            then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE3'            then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE4'            then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
										   else null 
						end as Value
						--,EIE.ACD_Type
					from
						EGO_ITEM_EFF_B EIE,
						DynamicItemEFF ATM
					where
						EIE.ORGANIZATION_ID = esiv.organization_id
						AND EIE.INVENTORY_ITEM_ID = esiv.inventory_item_id
						and Upper(Trim(EIE.CONTEXT_CODE (+))) = Upper(Trim(ATM.CONTEXT_CODE))
						
						and Upper(Trim(ATM.Name)) = Upper(trim('Tariff Code'))
						AND EIE.ACD_Type ='PROD'
						AND EIE.IMPLEMENTATION_DATE IS NOT NULL
					)
				where therownumber = 1 fetch first 1 rows only),  
			(
			 (select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.Name))=Upper(trim('Tariff Code')) fetch first 1 row only)
			)
		) as Tariff_Code -- SR724521
		
		--tariff."Tariff_Code_Check_Date",
		,NVL(
			(Select distinct Value from 
				(select distinct /*+ MATERIALIZE  FULL PARALLEL(35) */
						-- EIE.CONTEXT_CODE
						-- ,EIE.ORGANIZATION_ID		
						-- ,EIE.INVENTORY_ITEM_ID
						-- ,EIE.EFF_LINE_ID
						Row_number() over (partition by eie.inventory_item_id, eie.organization_id,
										  ATM.SEGMENT_IDENTIFIER, eie.acd_type  
										  order by eie.eff_line_id desc)  therownumber 
						,case	ATM.Column_Name
										   when 'ATTRIBUTE_CHAR1'            then EIE.ATTRIBUTE_CHAR1
										   when 'ATTRIBUTE_CHAR2'            then EIE.ATTRIBUTE_CHAR2
										   when 'ATTRIBUTE_CHAR3'            then EIE.ATTRIBUTE_CHAR3
										   when 'ATTRIBUTE_CHAR4'            then EIE.ATTRIBUTE_CHAR4
										   when 'ATTRIBUTE_CHAR5'            then EIE.ATTRIBUTE_CHAR5
										   when 'ATTRIBUTE_CHAR6'            then EIE.ATTRIBUTE_CHAR6
										   when 'ATTRIBUTE_CHAR7'            then EIE.ATTRIBUTE_CHAR7
										   when 'ATTRIBUTE_CHAR8'            then EIE.ATTRIBUTE_CHAR8
										   when 'ATTRIBUTE_CHAR9'            then EIE.ATTRIBUTE_CHAR9
										   when 'ATTRIBUTE_CHAR10'           then EIE.ATTRIBUTE_CHAR10
										   when 'ATTRIBUTE_CHAR11'           then EIE.ATTRIBUTE_CHAR11
										   when 'ATTRIBUTE_CHAR12'           then EIE.ATTRIBUTE_CHAR12
										   when 'ATTRIBUTE_CHAR13'           then EIE.ATTRIBUTE_CHAR13
										   when 'ATTRIBUTE_CHAR14'           then EIE.ATTRIBUTE_CHAR14
										   when 'ATTRIBUTE_CHAR15'           then EIE.ATTRIBUTE_CHAR15
										   when 'ATTRIBUTE_CHAR16'           then EIE.ATTRIBUTE_CHAR16
										   when 'ATTRIBUTE_CHAR17'           then EIE.ATTRIBUTE_CHAR17
										   when 'ATTRIBUTE_CHAR18'           then EIE.ATTRIBUTE_CHAR18
										   when 'ATTRIBUTE_CHAR19'           then EIE.ATTRIBUTE_CHAR19
										   when 'ATTRIBUTE_NUMBER1'   		 then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
										   when 'ATTRIBUTE_NUMBER2'   		 then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
										   when 'ATTRIBUTE_NUMBER3'   		 then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
										   when 'ATTRIBUTE_NUMBER4'   		 then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
										   when 'ATTRIBUTE_NUMBER5'   		 then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
										   when 'ATTRIBUTE_NUMBER6'   		 then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
										   when 'ATTRIBUTE_NUMBER7'   		 then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
										   when 'ATTRIBUTE_NUMBER8'   		 then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
										   when 'ATTRIBUTE_NUMBER9'   		 then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
										   when 'ATTRIBUTE_DATE1'            then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE2'            then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE3'            then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE4'            then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
										   else null 
						end as Value
						--,EIE.ACD_Type
					from
						EGO_ITEM_EFF_B EIE,
						DynamicItemEFF ATM
					where
						EIE.ORGANIZATION_ID = esiv.organization_id
						AND EIE.INVENTORY_ITEM_ID = esiv.inventory_item_id
						and Upper(Trim(EIE.CONTEXT_CODE (+))) = Upper(Trim(ATM.CONTEXT_CODE))
						
						and Upper(Trim(ATM.Name)) = Upper(trim('Tariff Code Check Date'))
						AND EIE.ACD_Type ='PROD'
						AND EIE.IMPLEMENTATION_DATE IS NOT NULL
					)
				where therownumber = 1 fetch first 1 rows only),  
			(
			 (select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.Name))=Upper(trim('Tariff Code Check Date')) fetch first 1 row only)
			)
		) as Tariff_Code_Check_Date -- SR724521
		
		
		--tariff."Tariff_Code_DE_Description",
		,NVL(
			(Select distinct Value from 
				(select distinct /*+ MATERIALIZE  FULL PARALLEL(35) */
						-- EIE.CONTEXT_CODE
						-- ,EIE.ORGANIZATION_ID		
						-- ,EIE.INVENTORY_ITEM_ID
						-- ,EIE.EFF_LINE_ID
						Row_number() over (partition by eie.inventory_item_id, eie.organization_id,
										  ATM.SEGMENT_IDENTIFIER, eie.acd_type  
										  order by eie.eff_line_id desc)  therownumber 
						,case	ATM.Column_Name
										   when 'ATTRIBUTE_CHAR1'            then EIE.ATTRIBUTE_CHAR1
										   when 'ATTRIBUTE_CHAR2'            then EIE.ATTRIBUTE_CHAR2
										   when 'ATTRIBUTE_CHAR3'            then EIE.ATTRIBUTE_CHAR3
										   when 'ATTRIBUTE_CHAR4'            then EIE.ATTRIBUTE_CHAR4
										   when 'ATTRIBUTE_CHAR5'            then EIE.ATTRIBUTE_CHAR5
										   when 'ATTRIBUTE_CHAR6'            then EIE.ATTRIBUTE_CHAR6
										   when 'ATTRIBUTE_CHAR7'            then EIE.ATTRIBUTE_CHAR7
										   when 'ATTRIBUTE_CHAR8'            then EIE.ATTRIBUTE_CHAR8
										   when 'ATTRIBUTE_CHAR9'            then EIE.ATTRIBUTE_CHAR9
										   when 'ATTRIBUTE_CHAR10'           then EIE.ATTRIBUTE_CHAR10
										   when 'ATTRIBUTE_CHAR11'           then EIE.ATTRIBUTE_CHAR11
										   when 'ATTRIBUTE_CHAR12'           then EIE.ATTRIBUTE_CHAR12
										   when 'ATTRIBUTE_CHAR13'           then EIE.ATTRIBUTE_CHAR13
										   when 'ATTRIBUTE_CHAR14'           then EIE.ATTRIBUTE_CHAR14
										   when 'ATTRIBUTE_CHAR15'           then EIE.ATTRIBUTE_CHAR15
										   when 'ATTRIBUTE_CHAR16'           then EIE.ATTRIBUTE_CHAR16
										   when 'ATTRIBUTE_CHAR17'           then EIE.ATTRIBUTE_CHAR17
										   when 'ATTRIBUTE_CHAR18'           then EIE.ATTRIBUTE_CHAR18
										   when 'ATTRIBUTE_CHAR19'           then EIE.ATTRIBUTE_CHAR19
										   when 'ATTRIBUTE_NUMBER1'   		 then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
										   when 'ATTRIBUTE_NUMBER2'   		 then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
										   when 'ATTRIBUTE_NUMBER3'   		 then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
										   when 'ATTRIBUTE_NUMBER4'   		 then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
										   when 'ATTRIBUTE_NUMBER5'   		 then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
										   when 'ATTRIBUTE_NUMBER6'   		 then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
										   when 'ATTRIBUTE_NUMBER7'   		 then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
										   when 'ATTRIBUTE_NUMBER8'   		 then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
										   when 'ATTRIBUTE_NUMBER9'   		 then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
										   when 'ATTRIBUTE_DATE1'            then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE2'            then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE3'            then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE4'            then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
										   else null 
						end as Value
						--,EIE.ACD_Type
					from
						EGO_ITEM_EFF_B EIE,
						DynamicItemEFF ATM
					where
						EIE.ORGANIZATION_ID = esiv.organization_id
						AND EIE.INVENTORY_ITEM_ID = esiv.inventory_item_id
						and Upper(Trim(EIE.CONTEXT_CODE (+))) = Upper(Trim(ATM.CONTEXT_CODE))
						
						and Upper(Trim(ATM.Name)) = Upper(trim('Tariff Code German Description'))
						AND EIE.ACD_Type ='PROD'
						AND EIE.IMPLEMENTATION_DATE IS NOT NULL
					)
				where therownumber = 1 fetch first 1 rows only),  
			(
			 (select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.Name))=Upper(trim('Tariff Code German Description')) fetch first 1 row only)
			)
		) as Tariff_Code_DE_Description -- SR724521
		
		
		--tariff."Tariff_Code_Desc_Check_Date"
		,NVL(
			(Select distinct Value from 
				(select distinct /*+ MATERIALIZE  FULL PARALLEL(35) */
						-- EIE.CONTEXT_CODE
						-- ,EIE.ORGANIZATION_ID		
						-- ,EIE.INVENTORY_ITEM_ID
						-- ,EIE.EFF_LINE_ID
						Row_number() over (partition by eie.inventory_item_id, eie.organization_id,
										  ATM.SEGMENT_IDENTIFIER, eie.acd_type  
										  order by eie.eff_line_id desc)  therownumber 
						,case	ATM.Column_Name
										   when 'ATTRIBUTE_CHAR1'            then EIE.ATTRIBUTE_CHAR1
										   when 'ATTRIBUTE_CHAR2'            then EIE.ATTRIBUTE_CHAR2
										   when 'ATTRIBUTE_CHAR3'            then EIE.ATTRIBUTE_CHAR3
										   when 'ATTRIBUTE_CHAR4'            then EIE.ATTRIBUTE_CHAR4
										   when 'ATTRIBUTE_CHAR5'            then EIE.ATTRIBUTE_CHAR5
										   when 'ATTRIBUTE_CHAR6'            then EIE.ATTRIBUTE_CHAR6
										   when 'ATTRIBUTE_CHAR7'            then EIE.ATTRIBUTE_CHAR7
										   when 'ATTRIBUTE_CHAR8'            then EIE.ATTRIBUTE_CHAR8
										   when 'ATTRIBUTE_CHAR9'            then EIE.ATTRIBUTE_CHAR9
										   when 'ATTRIBUTE_CHAR10'           then EIE.ATTRIBUTE_CHAR10
										   when 'ATTRIBUTE_CHAR11'           then EIE.ATTRIBUTE_CHAR11
										   when 'ATTRIBUTE_CHAR12'           then EIE.ATTRIBUTE_CHAR12
										   when 'ATTRIBUTE_CHAR13'           then EIE.ATTRIBUTE_CHAR13
										   when 'ATTRIBUTE_CHAR14'           then EIE.ATTRIBUTE_CHAR14
										   when 'ATTRIBUTE_CHAR15'           then EIE.ATTRIBUTE_CHAR15
										   when 'ATTRIBUTE_CHAR16'           then EIE.ATTRIBUTE_CHAR16
										   when 'ATTRIBUTE_CHAR17'           then EIE.ATTRIBUTE_CHAR17
										   when 'ATTRIBUTE_CHAR18'           then EIE.ATTRIBUTE_CHAR18
										   when 'ATTRIBUTE_CHAR19'           then EIE.ATTRIBUTE_CHAR19
										   when 'ATTRIBUTE_NUMBER1'   		 then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
										   when 'ATTRIBUTE_NUMBER2'   		 then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
										   when 'ATTRIBUTE_NUMBER3'   		 then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
										   when 'ATTRIBUTE_NUMBER4'   		 then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
										   when 'ATTRIBUTE_NUMBER5'   		 then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
										   when 'ATTRIBUTE_NUMBER6'   		 then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
										   when 'ATTRIBUTE_NUMBER7'   		 then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
										   when 'ATTRIBUTE_NUMBER8'   		 then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
										   when 'ATTRIBUTE_NUMBER9'   		 then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
										   when 'ATTRIBUTE_DATE1'            then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE2'            then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE3'            then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE4'            then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
										   else null 
						end as Value
						--,EIE.ACD_Type
					from
						EGO_ITEM_EFF_B EIE,
						DynamicItemEFF ATM
					where
						EIE.ORGANIZATION_ID = esiv.organization_id
						AND EIE.INVENTORY_ITEM_ID = esiv.inventory_item_id
						and Upper(Trim(EIE.CONTEXT_CODE (+))) = Upper(Trim(ATM.CONTEXT_CODE))
						
						and Upper(Trim(ATM.Name)) = Upper(trim('Tariff Code Desc. Check Date'))
						AND EIE.ACD_Type ='PROD'
						AND EIE.IMPLEMENTATION_DATE IS NOT NULL
					)
				where therownumber = 1 fetch first 1 rows only),  
			(
			 (select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.Name))=Upper(trim('Tariff Code Desc. Check Date')) fetch first 1 row only)
			)
		) as Tariff_Code_Desc_Check_Date -- SR724521
		
		,NVL(
			(Select distinct Value from 
				(select distinct /*+ MATERIALIZE  FULL PARALLEL(35) */
						-- EIE.CONTEXT_CODE
						-- ,EIE.ORGANIZATION_ID		
						-- ,EIE.INVENTORY_ITEM_ID
						-- ,EIE.EFF_LINE_ID
						Row_number() over (partition by eie.inventory_item_id, eie.organization_id,
										  ATM.SEGMENT_IDENTIFIER, eie.acd_type  
										  order by eie.eff_line_id desc)  therownumber 
						,case	ATM.Column_Name
										   when 'ATTRIBUTE_CHAR1'            then EIE.ATTRIBUTE_CHAR1
										   when 'ATTRIBUTE_CHAR2'            then EIE.ATTRIBUTE_CHAR2
										   when 'ATTRIBUTE_CHAR3'            then EIE.ATTRIBUTE_CHAR3
										   when 'ATTRIBUTE_CHAR4'            then EIE.ATTRIBUTE_CHAR4
										   when 'ATTRIBUTE_CHAR5'            then EIE.ATTRIBUTE_CHAR5
										   when 'ATTRIBUTE_CHAR6'            then EIE.ATTRIBUTE_CHAR6
										   when 'ATTRIBUTE_CHAR7'            then EIE.ATTRIBUTE_CHAR7
										   when 'ATTRIBUTE_CHAR8'            then EIE.ATTRIBUTE_CHAR8
										   when 'ATTRIBUTE_CHAR9'            then EIE.ATTRIBUTE_CHAR9
										   when 'ATTRIBUTE_CHAR10'           then EIE.ATTRIBUTE_CHAR10
										   when 'ATTRIBUTE_CHAR11'           then EIE.ATTRIBUTE_CHAR11
										   when 'ATTRIBUTE_CHAR12'           then EIE.ATTRIBUTE_CHAR12
										   when 'ATTRIBUTE_CHAR13'           then EIE.ATTRIBUTE_CHAR13
										   when 'ATTRIBUTE_CHAR14'           then EIE.ATTRIBUTE_CHAR14
										   when 'ATTRIBUTE_CHAR15'           then EIE.ATTRIBUTE_CHAR15
										   when 'ATTRIBUTE_CHAR16'           then EIE.ATTRIBUTE_CHAR16
										   when 'ATTRIBUTE_CHAR17'           then EIE.ATTRIBUTE_CHAR17
										   when 'ATTRIBUTE_CHAR18'           then EIE.ATTRIBUTE_CHAR18
										   when 'ATTRIBUTE_CHAR19'           then EIE.ATTRIBUTE_CHAR19
										   when 'ATTRIBUTE_NUMBER1'   		 then cast(EIE.ATTRIBUTE_NUMBER1 as varchar(150))
										   when 'ATTRIBUTE_NUMBER2'   		 then cast(EIE.ATTRIBUTE_NUMBER2 as varchar(150))
										   when 'ATTRIBUTE_NUMBER3'   		 then cast(EIE.ATTRIBUTE_NUMBER3 as varchar(150))
										   when 'ATTRIBUTE_NUMBER4'   		 then cast(EIE.ATTRIBUTE_NUMBER4 as varchar(150))
										   when 'ATTRIBUTE_NUMBER5'   		 then cast(EIE.ATTRIBUTE_NUMBER5 as varchar(150))
										   when 'ATTRIBUTE_NUMBER6'   		 then cast(EIE.ATTRIBUTE_NUMBER6 as varchar(150))
										   when 'ATTRIBUTE_NUMBER7'   		 then cast(EIE.ATTRIBUTE_NUMBER7 as varchar(150))
										   when 'ATTRIBUTE_NUMBER8'   		 then cast(EIE.ATTRIBUTE_NUMBER8 as varchar(150))
										   when 'ATTRIBUTE_NUMBER9'   		 then cast(EIE.ATTRIBUTE_NUMBER9 as varchar(150))
										   when 'ATTRIBUTE_DATE1'            then cast(to_char(EIE.ATTRIBUTE_DATE1, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE2'            then cast(to_char(EIE.ATTRIBUTE_DATE2, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE3'            then cast(to_char(EIE.ATTRIBUTE_DATE3, 'DD-MON-YYYY') as varchar(150))
										   when 'ATTRIBUTE_DATE4'            then cast(to_char(EIE.ATTRIBUTE_DATE4, 'DD-MON-YYYY') as varchar(150))
										   else null 
						end as Value
						--,EIE.ACD_Type
					from
						EGO_ITEM_EFF_B EIE,
						DynamicItemEFF ATM
					where
						EIE.ORGANIZATION_ID = esiv.organization_id
						AND EIE.INVENTORY_ITEM_ID = esiv.inventory_item_id
						and Upper(Trim(EIE.CONTEXT_CODE (+))) = Upper(Trim(ATM.CONTEXT_CODE))
						--and Upper(Trim(ATM.SEGMENT_IDENTIFIER))='COUNTRYOFORIGIN'
						and Upper(Trim(ATM.Name)) = Upper(trim('Country of Origin'))
						AND EIE.ACD_Type ='PROD'
						AND EIE.IMPLEMENTATION_DATE IS NOT NULL
					)
				where therownumber = 1 fetch first 1 rows only),  
			(
			 --(select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.SEGMENT_IDENTIFIER))='COUNTRYOFORIGIN' fetch first 1 row only)
			 (select distinct DefaultValue from DynamicItemEFF where Upper(Trim(DynamicItemEFF.Name))=Upper(trim('Country of Origin')) fetch first 1 row only)
			)
		) as CountryOfOrigin -- SR724521
	FROM
		egp_system_items_vl esiv
		--tariff
	WHERE
		1 = 1
		AND esiv.organization_id IN (
			SELECT DISTINCT
				organization_id AS orgid
			FROM
				"FUSION"."INV_ORG_PARAMETERS" "INV_ORG_PARAMETERS"
			WHERE
				organization_code IN (
					:p_orgcode
				)
		)
		AND (esiv.item_number IN (
			:p_item
		)
			  OR coalesce(:p_item, NULL) IS NULL )
		--AND tariff.organization_id (+) = esiv.organization_id
		--AND tariff.inventory_item_id (+) = esiv.inventory_item_id
		--AND tariff.rownumber  (+) = 1
) TC
where
TC.Tariff_Code IN (:P_TARIFF_CODE) OR coalesce(:P_TARIFF_CODE, NULL) IS NULL