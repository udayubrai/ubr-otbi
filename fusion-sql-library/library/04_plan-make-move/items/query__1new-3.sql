-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_ITEM_RELATIONSHIPS_B, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, HZ_PARTIES, INV_ORG_PARAMETERS
-- PARAMS  : :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_TP_ITEM_STATUS, :SPACE, :TRADING_PARTNER_ITEM, :TRADING_PARTNER_NAME, :TRADING_PARTNER_PARTY_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 1new 3.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Treding_partner as (SELECT
         eb.inventory_item_id
        ,ep.TP_ITEM_NUMBER Tp_number
		,ep.TP_ITEM_DESC
		,ep.tp_type
		,hp.party_name
        ,ep.part_status_code		 part_status_code
		,eb.Status_code   Status_code
        ,eb.PREFERENCE_NUMBER 	
		,hp.PARTY_NUMBER
		,hp.party_id
		,ep.ATTRIBUTE1 Account_number1
		,ep.ATTRIBUTE2 Account_number2
		,ep.ATTRIBUTE3 Account_number3
		,ep.ATTRIBUTE4 Account_number4
		,ep.ATTRIBUTE5 Account_number5
		,ep.ATTRIBUTE6 Account_number6
		,ep.ATTRIBUTE7 Account_number7
		,ep.ATTRIBUTE8 Account_number8
		,ep.ATTRIBUTE9 Account_number9
		,ep.ATTRIBUTE10 Account_number10

        	
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
		, egp_trading_partner_items  ep
		, hz_parties                 hp
		,fnd_lookup_values_vl     flv
        WHERE
          1                             = 1
          AND er.inventory_item_id      = eb.inventory_item_id
         AND er.organization_id        = er.master_org_id
		  
		 AND ep.TP_ITEM_ID=  eb.TP_ITEM_ID
		 and hp.party_id=ep.TRADING_PARTNER_ID
		 and flv.LOOKUP_CODE  =ep.tp_type
		 and flv.lookup_type ='EGP_TP_TYPES')



Select 
  i.item_number                   Product_name
  ,regexp_replace( i.description, '[[:space:]]+', ' ' ) Product_description  --new added by amol 16-Jun-2023
--, i.description                   Product_description 
, i.organization_code             Organization_code 
,isv.inventory_item_status_name   product_status
,tp.Tp_number                     TP_Item       
,tp.TP_ITEM_DESC                  TP_Item_desc
,tp.tp_type                       TP_Type
,tp.party_name                    TP_Name
,tp.status_code                   
,(select  flv.meaning from 
		 fnd_lookup_values_vl     flv
		 where 1=1
		 and flv.LOOKUP_CODE  =tp.status_code
		 and flv.lookup_type ='ORA_ACA_AML_STATUS') Relationship_status
,(select  flv.meaning from 
		 fnd_lookup_values_vl     flv
		 where 1=1
		 and flv.LOOKUP_CODE  =tp.part_status_code
		 and flv.lookup_type ='ORA_IRC_TP_PARTNER_PROV_STATUS') TP_Item_Status
,tp.part_status_code              
,tp.PREFERENCE_NUMBER             Ranks
,tp.PARTY_NUMBER                  PARTY_NUMBER
,tp.party_id                      PARTY_ID
,tp.Account_number1
,tp.Account_number2
,tp.Account_number3
,tp.Account_number4
,tp.Account_number5
,tp.Account_number6
,tp.Account_number7
,tp.Account_number8
,tp.Account_number9
,tp.Account_number10
--,tp.test	


from egp_system_items_vl       i
, egp_item_status_vl          isv
,Treding_partner              tp
,inv_org_parameters     iop
where 1=1
--and i.item_number  ='7200095'
  AND i.inventory_item_status_code = isv.inventory_item_status_code
  and tp.inventory_item_id=i.inventory_item_id
  AND iop.organization_id          = i.organization_id
  AND i.organization_id        = i.master_org_id
  --AND (iop.organization_code IN (:P_WAREHOUSE ) OR 'ALL' IN (:P_WAREHOUSE||'ALL')
         --OR COALESCE(:P_WAREHOUSE, NULL) IS NULL
  
  --)
  -- AND
  -- (
   -- iop.organization_code IN (:P_WAREHOUSE )
    -- OR COALESCE(:P_WAREHOUSE, NULL) IS NULL
  -- )
   AND
  (
    tp.part_status_code   IN (:P_TP_item_status)
    OR COALESCE(:P_TP_item_status, NULL) IS NULL
  )
  AND
  (
    isv.inventory_item_status_name IN (:P_PRODUCT_STATUS )
    OR COALESCE(:P_PRODUCT_STATUS, NULL) IS NULL
  )
  AND
  (
    :P_PRODUCT_NAME IS NULL
    OR
    (
      UPPER( i.item_number) LIKE UPPER('%' ||
        :P_PRODUCT_NAME                    ||
      '%')
    )
  )
 -- and  i.organization_id        = i.master_org_id
   -- AND
  -- (
    -- :Trading_Partner_Name IS NULL
    -- OR
    -- (
      -- UPPER( tp.party_name ) LIKE UPPER('%' ||
        -- :Trading_Partner_Name                    ||
      -- '%')
    -- )
  -- )
  
    AND
  (
    tp.party_name IN (:Trading_Partner_Name )
    OR COALESCE(:Trading_Partner_Name, NULL) IS NULL
  )
    AND
  (
    tp.PARTY_NUMBER IN (:Trading_Partner_Party_number)
    OR COALESCE(:Trading_Partner_Party_number, NULL) IS NULL
  )
  AND (
    :Trading_Partner_Item IS NULL
    OR
    (
      UPPER( tp.Tp_number  ) LIKE UPPER('%' ||
        :Trading_Partner_Item                    ||
      '%')
    )
  )
order by   i.item_number ,
           i.organization_code ,
		   tp.Tp_number  ASC