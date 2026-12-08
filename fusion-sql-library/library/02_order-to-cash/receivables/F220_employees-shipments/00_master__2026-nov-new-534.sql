-- ============================================================
-- REPORT  : Employees Shipments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_COLLECTORS, HZ_CUST_ACCOUNTS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_PREFERENCES, HZ_PARTY_SITES, IEX_DELINQ_SUMMARIES_ALL, IEX_DUNNINGS, IEX_QUESTIONNAIRE_ITEMS, PER_PERSON_NAMES_F
-- PARAMS  : :P_ORDER_BY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 534.sql (last saved 2026-11-25)
-- FAMILY  : F220 (master)
-- TAGS    : employees, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Collections Send Dunning Letters Data Model                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 20 Nov 2025    		| Uday Bhasker      | Added Cust name and Cust Number 	 				 			|
*===========================================================================================================*
*/
Select
       *
from   (
                SELECT
                         ied.dunning_id                 dunning_id
                       , to_char(sysdate, 'MM/DD/YYYY') currsysdate
                       , nvl (per1.person_first_name, nvl(
                         (
                                SELECT
                                       questionnaire_varchar_value
                                FROM   iex_questionnaire_items
                                WHERE  questionnaire_code ='MISSING_AP_NAME'
                                AND    SET_ID             = NVL(fnd_setid_utility.getSetId('IEX_COLLECTIONS_SETUPS','BU',ied.bu_id),0)),(
                                SELECT
                                       questionnaire_varchar_value
                                FROM   iex_questionnaire_items
                                WHERE  questionnaire_code ='MISSING_AP_NAME'
                                AND    SET_ID             = 0))) first_name
                       , per1.person_last_name                   last_name
                       , per.party_name                          org_name
                       , loc.address1                            address1
                       , loc.address2                            address2
                       , loc.city                                city
                       , loc.state                               state
                       , loc.postal_code                         postal_code
                       , per.person_first_name                   first_name1
                       , per.party_id                            party_id
                       , ieds.total_amount_due                   total_amount_due_remaining
                       , rs.name                                 collector_name
                       , rs.telephone_number                     collector_phone
                       , ied.dunning_method                      delivery_method
                       , ied.contact_destination                 delivery_destination
                       , ieds.PARTY_NUMBER                       Customer_number
                       , ieds.PARTY_NAME                         Customer_name
                       , HCA.ACCOUNT_NUMBER
					   , HCA.ACCOUNT_NAME
                       , PPNF.DISPLAY_NAME
                FROM     iex_dunnings             ied
                       , hz_parties               per
                       , hz_parties               per1
                       , ar_collectors            rs
                       , IEX_DELINQ_SUMMARIES_ALL IEDS
                       , HZ_PARTY_PREFERENCES     hzPartyPref
                       , hz_party_sites           party_site
                       , hz_locations             loc
                       , HZ_CUST_ACCOUNTS         HCA
                       , PER_PERSON_NAMES_F       PPNF
                WHERE    ied.request_id          = iex_dunning.request_id_val
                and      ied.party_id            = per.party_id
                and      ied.contact_party_id    = per1.party_id(+)
                and      per1.party_id           = party_site.party_id
                and      loc.location_id         = party_site.location_id
                and      ieds.collector_id       = rs.collector_id(+)
                AND      IED.PARTY_ID            = IEDS.PARTY_ID
                AND      HZPARTYPREF.PARTY_ID(+) = IED.PARTY_ID
                AND      HCA.PARTY_ID            = IED.PARTY_ID
                AND      RS.EMPLOYEE_ID          = PPNF.PERSON_ID
                AND      ppnf.name_type          = 'GLOBAL'
                AND      Trunc(Sysdate) Between Trunc(ppnf.effective_start_date) and Trunc(ppnf.effective_end_date)
                and      IEDS.BUSINESS_LEVEL         =nvl(HZPARTYPREF.VALUE_VARCHAR2,iex_dunning.Get_Default_Business_Level(IED.bu_id))
                AND      IED.DUNNING_LEVEL           =nvl(HZPARTYPREF.VALUE_VARCHAR2,iex_dunning.Get_Default_Business_Level(IED.bu_id))
                AND      NVL(IED.CUST_ACCOUNT_ID,-1) = DECODE(IEDS.BUSINESS_LEVEL
                                                            , '2_ACCOUNT', NVL(IEDS.CUST_ACCOUNT_ID,-1)
                                                            , NVL(IED.CUST_ACCOUNT_ID,-1))
                AND      NVL(IED.SITE_USE_ID,-1) = DECODE(IEDS.BUSINESS_LEVEL
                                                        , '3_SITE',NVL(IEDS.SITE_USE_ID,-1)
                                                        , NVL(IED.SITE_USE_ID,-1))
                AND      IED.STATUS                                           = 'OPEN'
                AND      iex_dunning.Contact_address_available(per1.party_id) = 1
                AND      IED.bu_id                                            =IEDS.org_id
                order by decode( :p_order_by
                               , 'CUSTOMER',ieds.party_name
                               , per.postal_code))

UNION ALL

Select
       *
from   (
                SELECT
                         ied.dunning_id                 dunning_id
                       , to_char(sysdate, 'MM/DD/YYYY') currsysdate
                       , nvl (per1.person_first_name, nvl(
                         (
                                SELECT
                                       questionnaire_varchar_value
                                FROM   iex_questionnaire_items
                                WHERE  questionnaire_code ='MISSING_AP_NAME'
                                AND    SET_ID             = NVL(fnd_setid_utility.getSetId('IEX_COLLECTIONS_SETUPS','BU',ied.bu_id),0)),(
                                SELECT
                                       questionnaire_varchar_value
                                FROM   iex_questionnaire_items
                                WHERE  questionnaire_code ='MISSING_AP_NAME'
                                AND    SET_ID             = 0))) first_name
                       , per1.person_last_name                   last_name
                       , per.party_name                          org_name
                       , per.address1                            address1
                       , per.address2                            address2
                       , per.city                                city
                       , per.state                               state
                       , per.postal_code                         postal_code
                       , per.person_first_name                   first_name1
                       , per.party_id                            party_id
                       , ieds.total_amount_due                   total_amount_due_remaining
                       , rs.name                                 collector_name
                       , rs.telephone_number                     collector_phone
                       , ied.dunning_method                      delivery_method
                       , ied.contact_destination                 delivery_destination
                       , ieds.PARTY_NUMBER                       Customer_number
                       , ieds.PARTY_NAME                         Customer_name
                       , HCA.ACCOUNT_NUMBER
					   , HCA.ACCOUNT_NAME
                       , PPNF.DISPLAY_NAME
                FROM     iex_dunnings             ied
                       , hz_parties               per
                       , hz_parties               per1
                       , ar_collectors            rs
                       , IEX_DELINQ_SUMMARIES_ALL IEDS
                       , HZ_PARTY_PREFERENCES     hzPartyPref
                       , HZ_CUST_ACCOUNTS         HCA
                       , per_person_names_f       ppnf
                WHERE    ied.request_id          = iex_dunning.request_id_val
                and      ied.party_id            = per.party_id
                and      ied.contact_party_id    = per1.party_id(  +)
                and      ieds.collector_id       = rs.collector_id(+)
                AND      IED.PARTY_ID            = IEDS.PARTY_ID
                AND      HZPARTYPREF.PARTY_ID(+) = IED.PARTY_ID
                AND      HCA.PARTY_ID            = IED.PARTY_ID
                AND      RS.EMPLOYEE_ID          = PPNF.PERSON_ID
                AND      ppnf.name_type          = 'GLOBAL'
                AND      Trunc(Sysdate) Between Trunc(ppnf.effective_start_date) and Trunc(ppnf.effective_end_date)
                and      IEDS.BUSINESS_LEVEL         =nvl(HZPARTYPREF.VALUE_VARCHAR2,iex_dunning.Get_Default_Business_Level(IED.bu_id))
                AND      IED.DUNNING_LEVEL           =nvl(HZPARTYPREF.VALUE_VARCHAR2,iex_dunning.Get_Default_Business_Level(IED.bu_id))
                AND      NVL(IED.CUST_ACCOUNT_ID,-1) = DECODE(IEDS.BUSINESS_LEVEL
                                                            , '2_ACCOUNT', NVL(IEDS.CUST_ACCOUNT_ID,-1)
                                                            , NVL(IED.CUST_ACCOUNT_ID,-1))
                AND      NVL(IED.SITE_USE_ID,-1) = DECODE(IEDS.BUSINESS_LEVEL
                                                        , '3_SITE',NVL(IEDS.SITE_USE_ID,-1)
                                                        , NVL(IED.SITE_USE_ID,-1))
                AND      IED.STATUS                                           = 'OPEN'
                AND      IED.bu_id                                            =IEDS.org_id
                AND      iex_dunning.Contact_address_available(per1.party_id) <> 1
                order by decode( :p_order_by
                               , 'CUSTOMER',ieds.party_name
                               , per.postal_code))