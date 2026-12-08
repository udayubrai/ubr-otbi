-- ============================================================
-- REPORT  : Tax Bank Statements (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 196.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : tax, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  hca.account_number                                    account_number
  , hca.account_name                                    Account_description
  , to_char(hca.ACCOUNT_ESTABLISHED_DATE,' DD/MM/YYYY') Account_established_date
  , hca.customer_class_code                             Customer_class
  
  --hca.status                                                        Account_status,
  -- flv.meaning             Account_type
  , hp.party_name         Organization_name
  , hps.party_site_number Site_number
  , hps.PARTY_SITE_NAME   Site_name
  ,
  --hps.status                                                        Site_status,
  hl.ADDRESS1   Address_line1
  , hl.ADDRESS2 Address_line2
  , hl.ADDRESS3 Address_line3
  , hl.city
  , hl.country
  , hl.state
  , hl.province
  , decode( hl.country
            , 'US',decode(hl.POSTAL_PLUS4_CODE
                          , null,hl.postal_code
                          , hl.postal_code||'-'||hl.POSTAL_PLUS4_CODE)
            , hl.postal_code)postal_code
  , hl.COUNTY
  , hcsua.site_use_code Site_purpose
  ,
  --hcsua.BILL_TO_SITE_USE_ID Bill_to_site,
  /*(SELECT SITE_USE_id from hz_cust_site_uses_all
  where SITE_USE_CODE='BILL_TO' and SITE_USE_id=hcsua.SITE_USE_id) Bill_to_site,*/
  -----------
  --decode (hcsua.site_use_code,'BILL_TO', hcsua.location)
  hcsua.location Site_Location
  ,
  ---------
  --hcsua.location Location,
  DECODE(hcsua.site_use_code
         , 'SHIP_TO',(
           SELECT
             hzcsa2.LOCATION
           FROM hz_cust_site_uses_all hzcsa2
           WHERE hzcsa2.SITE_USE_id=hcsua.BILL_TO_SITE_USE_ID )) Bill_to_site
  ,
  /*(SELECT LOCATION from hz_cust_site_uses_all
  where SITE_USE_id in (SELECT BILL_TO_SITE_USE_ID from hz_cust_site_uses_all where SITE_USE_CODE='SHIP_TO' and SITE_USE_id=hcsua.SITE_USE_id)) Bill_to_site,*/
  hcsua.primary_flag Site_Purpose_primary_indicator
  ,
  -----------
  fss.set_name      Site_Account_Address_Set
  , hca.ATTRIBUTE1  Master_CustorHockey_Buying_Group
  , hca.ATTRIBUTE2  Market_ClassorHockey_Level
  , hca.ATTRIBUTE3  Custom_Skate_Program_Level
  , hca.ATTRIBUTE4  Email_Invoices
  , hca.ATTRIBUTE5  Email_Statements
  , hca.ATTRIBUTE6  Email_Packing_Slips
  , hca.ATTRIBUTE7  Email_Confirmations
  , hca.ATTRIBUTE8  First_Commission_HOCK_Rate
  , hca.ATTRIBUTE9  Pro_Hockey_Customer
  , hca.ATTRIBUTE10 Custom_Lacrosse_Customer
  , hca.ATTRIBUTE11
  , hca.ATTRIBUTE12 Fit_Center_Y_
  , hca.ATTRIBUTE13 CIA_No_Invoice_Override
  , hca.ATTRIBUTE14
  , hca.ATTRIBUTE15       Split_Commission_Rep
  , hca.ATTRIBUTE16       Split_Commission_Rate
  , hca.ATTRIBUTE17       Skate_Override_Terms
  , hca.ATTRIBUTE18       Special_Handling_Info_OHL
  , hca.ATTRIBUTE19       Skate_Comm_Rate_if_not_5
  , hca.ATTRIBUTE20       PGMC_Customer_Number
  , hca.ATTRIBUTE21       PGMC_Customer
  , hca.ATTRIBUTE22       Price_List
  , hca.ATTRIBUTE_NUMBER1 AR_Insured_Amount
  , hca.ATTRIBUTE23       Warehouse
  , hca.ATTRIBUTE24       Customer_Category
  , hca.ATTRIBUTE25       Freight_Terms
  , hca.ATTRIBUTE26       Sales_Channel
  , hca.ATTRIBUTE27       Ship_Method
  , hca.ATTRIBUTE28       Transaction_Type
  , hca.ATTRIBUTE29       Business_Line
  ,
  --Site DFF'S---
  hcasa.ATTRIBUTE1    Custom_International_Shipping
  , hcasa.ATTRIBUTE2  Customer_Ship_to_Code
  , hcasa.ATTRIBUTE4  Freight_Account
  , hcasa.ATTRIBUTE9  True_Academy_Code
  , hcasa.ATTRIBUTE10 Legacy_Operating_Unit
  , hcasa.ATTRIBUTE11 Solentris_Ship_Via
  ,
  --Siteuse DFF's
  hcsua.ATTRIBUTE1   Sales_Person
  , hcsua.ATTRIBUTE2 Sales_Territory
  , hcsua.ATTRIBUTE3 Demand_Class
  , hcsua.ATTRIBUTE4 Tax_Code
  ,
  --hcsua.status Site_Purpose_Status,
  hp.party_number                        Registry_id
  , to_char(hcsua.start_date,'MM/DD/YY') Start_date
  -- , flv1.meaning                         Account_status
  -- , flv2.meaning                         Site_status
  -- , flv2.meaning                         Site_Purpose_Status
  ,
  ------------------
  hp.ORIG_SYSTEM_REFERENCE    Party_Original_Source_System_Reference
  , hca.ORIG_SYSTEM_REFERENCE Customer_Account_Source_Sytem_Reference

FROM hz_parties      hp
  , hz_cust_accounts hca
  -- fnd_lookup_values flv,
  -- fnd_lookup_values   flv1
  -- , fnd_lookup_values flv2
  , hz_party_sites hps
  , hz_locations   hl
  ,
  ---------------
  HZ_CUST_SITE_USES_ALL    hcsua
  , hz_cust_acct_sites_all hcasa
  , FND_SETID_SETS         fss
  
  ---------------
  -- HZ_ORIG_SYS_REFERENCES hosr
WHERE 1=1

and hp.party_id =hca.party_id
  -- and flv.lookup_type ='CUSTOMER_TYPE'
  -- and flv.lookup_code='R'
  -- and flv.language='US'
and hps.party_id    =hp.party_id
AND hps.location_id = hl.location_id
  --and hps.party_site_number='218141'
  ------------------
  --and hps.party_site_id=hcasa.party_site_id
  ------------------
AND hcsua.cust_acct_site_id = hcasa.cust_acct_site_id
and hcasa.cust_account_id   = hca.cust_account_id
AND hcasa.party_site_id     = hps.party_site_id
and fss.set_id              =hcasa.set_id
and hca.status              ='A'
and hps.status              ='A'
and hcsua.status            ='A'
and hp.status               ='A'
and hl.STATUS_FLAG          ='A'
  --and hp.PARTY_TYPE='ORGANIZATION'
  --AND hcpf.cust_account_id = hca.cust_account_id
  --------
  -- AND flv1.lookup_type ='HZ_STATUS'
  -- and flv1.lookup_code ='A'
  -- AND flv2.lookup_type ='HZ_STATUS'
  -- and flv2.lookup_code ='A'
  ------------
-- and hosr.OWNER_TABLE_ID=hp.PARTY_ID
  --and hosr.OWNER_TABLE_ID=hca.CUST_ACCOUNT_ID
  --and hps.party_site_number='158941'
order by
    hca.account_number