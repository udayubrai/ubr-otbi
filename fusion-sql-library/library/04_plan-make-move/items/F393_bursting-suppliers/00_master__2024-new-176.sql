-- ============================================================
-- REPORT  : Bursting Suppliers (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_ASSOCIATIONS, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, HZ_PARTY_SITES, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_FROM_DATE, :P_INSTNAME, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 176.sql (last saved 2026-11-13)
-- FAMILY  : F393 (master)
-- TAGS    : bursting, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH email_name as
     (
            select
                   'user@example.com,
user@example.com,
user@example.com,
						 user@example.com,
						 user@example.com,
						 user@example.com' email_id
            from   dual)
   , Instance_name as
     (
            select
                   decode(Inname
                        , 'dev1' ,'UAT'
                        , 'dev2' ,'SIT'
                        , 'test' ,'Test') instname
            from   (
                          SELECT
                                 SUBSTR(EXTERNAL_VIRTUAL_HOST,12,4) Inname
                          FROM   ASK_DEPLOYED_DOMAINS
                          where  ROWNUM=1))
   , GTIN_N_Dim_dtls AS
     (
            SELECT -- Union for Finished Goods  item class
                   e.inventory_item_id
                 , e.organization_id
                 , e.attribute_number1 sl_no
                 , e.attribute_char1   GTIN_No
                 , e.attribute_char2   pack_type
                 , e.attribute_char3   base_item
                 , e.attribute_number4 quantity
                 , e.attribute_number5 height_old
                 , e.attribute_number6 width_old
                 , e.attribute_number7 Depth_old
                 , e.attribute_char5   uom_for_dimension_old
                 , e.attribute_char6   uom_for_volume_old
                 , e.attribute_char7   uom_for_weight_old
                 , e.attribute_number8 Volume_old
                 , e.attribute_number9 Weight_old
                 , e.category_code
                 , e.LAST_UPDATE_DATE
            FROM   EGO_ITEM_EFF_B e
            WHERE  1 =1
                   --AND e.category_code in ('MD_Finished_Goods','MD_POD')
            AND    UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
            AND    implementation_date IS NOT NULL
            AND    acd_type = 'PROD'
            AND    SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
SELECT
       common                     as key
     , 'New_Item_Creation_report' AS template
     , 'en-US'                    locale
     , 'PDF'                      output_format
     , 'EMAIL'                    del_channel
     , decode(common
            , 1,email_id
            ,--'user@example.com
            , user@example.com
            , user@example.com ,user@example.com
            , user@example.com')                                                                
,                                                                        
'user@example.com') parameter1        
, --TO        
'user@example.com' PARAMETER3        
, --from        
:P_instname||decode(:P_instname                
,null,''                        
,'-')||'New Transactional Items Created
              and Made Active Between'||' '||To_char(:P_From_Date,'DD                                                                                                                                                                                                                                                                                                                                            -MON-YYYY','nls_date_language=english')||' '||'and'||' '||To_char(:P_To_Date,'DD-MON-YYYY','nls_date_language=english') parameter4        
, --Subject        
'please find Attached file' parameter5        
, --Body        
'true' parameter6
FROM        
(                
SELECT                        
1 AS common                        
, em.email_id                
FROM                        
egp_system_items_vl item_b                        
, GTIN_N_Dim_dtls item_atr                        
, egp_item_classes_vl icv                        
, egp_item_status_vl isv                        
, EGO_ITEM_ASSOCIATIONS item_sup                        
, hz_parties hp                        
, hz_party_sites hps                        
, INV_UNITS_OF_MEASURE_VL invuom                        
, email_name em                
WHERE                        
1                        =1                
AND     item_b.inventory_item_id = item_atr.inventory_item_id(+)                        
--  GTIN_N_Dim_dtls---                        
--AND item_b.organization_id              = item_atr.organization_id(+)                
AND     item_b.master_org_id                                                   = item_atr.organization_id(+) --Added master ORGANIZATION_id                
AND     icv.item_class_code                                                    = item_atr.category_code ( +)                
AND     item_b.master_org_id                                                   = item_b.organization_id                
AND     item_b.inventory_item_status_code                                      = isv.inventory_item_status_code (+)                
AND     item_atr.pack_type(                                                 +) ='
              Case
                '                
AND     item_b.item_catalog_group_id                                           = icv.item_class_id                
AND     isv.inventory_item_status_name                                         ='Active'                
AND     item_sup.inventory_item_id(                                                                +)                                          = item_b.inventory_item_id                
AND     item_sup.organization_id(                                                                  +)                                          = item_b.organization_id                
AND     item_sup.supplier_id                                                   = hp.party_id(      +)                
AND     item_sup.SUPPLIER_SITE_ID                                              = hps.party_SITE_ID(+)                
AND     invuom.uom_code                                                        = item_b.PRIMARY_UOM_CODE                        
--AND  item_sup.primary_flag(+)='Y'                
and     (                                
item_b.CREATION_DATE BETWEEN :P_From_Date AND :P_To_Date+1 )                
--OR (trunc(item_b.CREATION_DATE) Between nvl(:P_From_Date,sysdate-1) and nvl(:P_To_Date,sysdate))                

union                

select                        
2 AS common                        
, em.email_id                
FROM                        
dual                        
, email_name em                
where  NOT EXISTS                        
(                                
select                                        
2                                
FROM                                        
egp_system_items_vl item_b                                        
, GTIN_N_Dim_dtls item_atr                                        
, egp_item_classes_vl icv                                        
, egp_item_status_vl isv                                        
, EGO_ITEM_ASSOCIATIONS item_sup                                        
, hz_parties hp                                        
, hz_party_sites hps                                        
, INV_UNITS_OF_MEASURE_VL invuom                                
WHERE                                        
1                        =1                                
AND     item_b.inventory_item_id = item_atr.inventory_item_id(+)                                        
--  GTIN_N_Dim_dtls---                                        
--AND item_b.organization_id              = item_atr.organization_id(+)                                
AND     item_b.master_org_id                                                   = item_atr.organization_id(+) --Added master ORGANIZATION_id                                
AND     icv.item_class_code                                                    = item_atr.category_code ( +)                                
AND     item_b.master_org_id                                                   = item_b.organization_id                                
AND     item_b.inventory_item_status_code                                      = isv.inventory_item_status_code (+)                                
AND     item_atr.pack_type(                                                 +) ='
                Case
                  '                                
AND     item_b.item_catalog_group_id                                           = icv.item_class_id                                
AND     isv.inventory_item_status_name                                         ='Active'                                
AND     item_sup.inventory_item_id(                                                                +)                                          = item_b.inventory_item_id                                
AND     item_sup.organization_id(                                                                  +)                                          = item_b.organization_id                                
AND     item_sup.supplier_id                                                   = hp.party_id(      +)                                
AND     item_sup.SUPPLIER_SITE_ID                                              = hps.party_SITE_ID(+)                                
AND     invuom.uom_code                                                        = item_b.PRIMARY_UOM_CODE                                        
--AND  item_sup.primary_flag(+)='Y'                                
and     (                                                
item_b.CREATION_DATE BETWEEN :P_From_Date AND :P_To_Date+1 ) ) )