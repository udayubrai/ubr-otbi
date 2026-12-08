-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_INVOICE_COUNT_TERMS_V, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_REMIT_TO_LOCS_ALL, CE_BANK_ACCOUNTS, CE_BANK_BRANCHES_V, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_ORDER_ADDRESSES, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS, RA_TERMS_LINES, XLE_FIRSTPARTY_INFORMATION_V, ZX_PARTY_TAX_PROFILE, ZX_RATES_B, ZX_REPORT_CODES_ASSOC, ZX_REPORTING_TYPES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 707.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Print Transaction Data Model	                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 24 Oct 2025    		| Uday Bhasker      | Added Remit Bank Account Details 	 				 			|
| 05 Feb 2026    		| Uday Bhasker      | Added Remit Bank Account Details-VRRM_REMIT_BANK_ARREPORT		|
| 25 Feb 2026    		| Uday Bhasker      | Added RMA Details												|
*===========================================================================================================*
*/
WITH BANK_ACCOUNT_DETAILS AS
     (
            SELECT
                   CBBV. BANK_NAME
                 , CBBV.BANK_BRANCH_NAME
                 , CBBV.BRANCH_NUMBER
                 , CBBV.EFT_SWIFT_CODE
                 , CBA. BANK_ACCOUNT_NAME
                 , CBA.BANK_ACCOUNT_NUM
            FROM   ce_bank_branches_v CBBV
                 , CE_BANK_ACCOUNTS CBA
            WHERE  CBBV.BANK_PARTY_ID=CBA.BANK_ID
            AND    CBA.BANK_BRANCH_ID= CBBV.BRANCH_PARTY_ID)
   , BANK_ACCOUNT_DFF AS
     (
            SELECT
                   TAG AS Currency_Code
                 , TRIM(DESCRIPTION) AS BU_Name
                 , ATTRIBUTE1 AS Bank_Name
                 , ATTRIBUTE2 AS Branch
                 , ATTRIBUTE3 AS BSB_Number
                 , ATTRIBUTE4 AS Account_Number
                 , ATTRIBUTE5 AS Account_Name
                 , ATTRIBUTE6 AS SWIFT
                 , ATTRIBUTE7 AS IBAN
            FROM   FND_LOOKUP_VALUES_VL
            WHERE  1 =1
            AND    LOOKUP_TYPE ='VRRM_ARREPORT_BANK_DETAIL'
            AND    ATTRIBUTE_CATEGORY='VRRM_REMIT_BANK_ARREPORT')
   , SF_Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 SF_Order_number
                 , DHE.ATTRIBUTE_CHAR2 SF_Quote_Number
                 , DHE.ATTRIBUTE_CHAR3 SF_Repair_Number
                 , DHE.ATTRIBUTE_CHAR4 SF_IRIS_PROFILE
                 , DHE.ATTRIBUTE_CHAR5 SF_Sales_Rep
                 , DHE.ATTRIBUTE_CHAR6 SF_Opportunity
                 , DHE.ATTRIBUTE_CHAR7 SF_External_doc
                 , DHE.ATTRIBUTE_CHAR8 SF_End_User
                 , DHA.ORDER_NUMBER
            FROM   DOO_HEADERS_EFF_B DHE
                 , DOO_HEADERS_ALL DHA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='SALES FORCE INFO'
            AND    DHA.HEADER_ID = DHE.HEADER_ID
            AND    DHA.SUBMITTED_FLAG='Y')
   , RMA_Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 RMA_Reference
                 , DHE.ATTRIBUTE_CHAR2 RMA_TYPE
                 , DHE.ATTRIBUTE_CHAR3 Case_Number
                 , DHE.ATTRIBUTE_CHAR4 HELPDESK_NUMBER
                 , DHE.ATTRIBUTE_CHAR5 End_user
                 , DHE.ATTRIBUTE_CHAR6 RMA_REQUESTED_BY
                 , DHE.ATTRIBUTE_CHAR7 T2_CONTACT
                 , DHE.ATTRIBUTE_CHAR11 RMA_External_doc
                 , DHA.ORDER_NUMBER
                 , DHA.ORDER_NUMBER RMA_Number
            FROM   DOO_HEADERS_EFF_B DHE
                 , DOO_HEADERS_ALL DHA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='RMA INFO'
            AND    DHA.HEADER_ID = DHE.HEADER_ID
            AND    DHA.SUBMITTED_FLAG='Y' )
   , SHIP_CONT AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 shipto_ein
                 , DHE.ATTRIBUTE_CHAR2 PARTY_NAME
                 , DHE.ATTRIBUTE_CHAR3 PRIMARY_PHONE_NUMBER
                 , DHE.ATTRIBUTE_CHAR4 EMAIL_ADDRESS
                 , DHE.HEADER_ID
                 , DHA.ORDER_NUMBER
            FROM   DOO_HEADERS_EFF_B DHE
                 , DOO_HEADERS_ALL DHA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='SHIPPING INFO'
            AND    DHA.HEADER_ID = DHE.HEADER_ID
            AND    DHA.SUBMITTED_FLAG='Y')
   , SHIP_TO_SITE_CONT AS
     (
            SELECT
                   *
            FROM   (
                          SELECT
                                 ORDERADDRESSBILLTO.HEADER_ID
                               , ContactPersonParty.PERSON_FIRST_NAME
                               , ContactPersonParty.PERSON_LAST_NAME
                                 -- , ContactPoint.CONTACT_POINT_TYPE
                               , DECODE(ContactPoint_EM.CONTACT_POINT_TYPE
                                      , 'EMAIL' , ContactPoint_EM.EMAIL_ADDRESS
                                      , NULL) AS EMAIL_POINT_VALUE
                               , DECODE(ContactPoint.CONTACT_POINT_TYPE
                                      , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
                                      , NULL) AS Phone_POINT_VALUE
                               , CustomerAccountContact.CUST_ACCT_SITE_ID
                               , HCSU.PRIMARY_FLAG HCSU_PRIMARY_FLAG
                               , HCA.ACCOUNT_NUMBER
                               , HCA.CUST_ACCOUNT_ID
                               , ContactPersonParty.PARTY_ID
                               , HPS_SHIP.PARTY_SITE_ID
                               , ContactPoint.PRIMARY_FLAG Con_PRIMARY_FLAG
                               , CustomerAccountContact.PRIMARY_FLAG Cust_PRIMARY_FLAG
                               , ROW_NUMBER () Over
                                                    (
                                                      PARTITION BY ORDERADDRESSBILLTO.HEADER_ID
                                                      order by ContactPersonParty.PERSON_FIRST_NAME
                                                    )
                                 Rownumber
                               , DHA.ORDER_NUMBER
                          FROM   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                               , HZ_PARTIES ContactPersonParty
                               , HZ_CONTACT_POINTS ContactPoint
                               , HZ_CONTACT_POINTS ContactPoint_EM
                               , HZ_CUST_SITE_USES_ALL HCSU
                               , HZ_CUST_ACCT_SITES_ALL HCAS
                               , HZ_CUST_ACCOUNTS HCA
                               , HZ_PARTY_SITES HPS_SHIP
                               , DOO_ORDER_ADDRESSES ORDERADDRESSBILLTO
                               , DOO_HEADERS_ALL DHA
                          WHERE  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                          AND    CustomerAccountContact.STATUS = 'A'
                          AND    ContactPoint.OWNER_TABLE_NAME = 'HZ_PARTIES'
                          AND    ContactPoint.RELATIONSHIP_ID IS NOT NULL
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID( +)
                          AND    ContactPoint_EM.OWNER_TABLE_NAME (+)= 'HZ_PARTIES'
                          AND    CustomerAccountContact.RELATIONSHIP_ID = ContactPoint_EM.RELATIONSHIP_ID( +)
                          AND    CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint_EM.OWNER_TABLE_ID( +)
                          AND    HCAS.CUST_ACCT_SITE_ID = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
                          AND    HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
                          AND    HCAS.CUST_ACCOUNT_ID = HCA.CUST_ACCOUNT_ID
                          AND    HCAS.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
                          AND    ORDERADDRESSBILLTO.PARTY_SITE_ID = HPS_SHIP.PARTY_SITE_ID
                          AND    ORDERADDRESSBILLTO.ADDRESS_USE_TYPE = 'SHIP_TO'
                          AND    NVL(HCSU.STATUS,'A') ='A'
                          AND    NVL(HCA.STATUS,'A') ='A'
                          and    HCSU.SITE_USE_CODE ='SHIP_TO'
                          and    ContactPoint.CONTACT_POINT_TYPE(+)='PHONE'
                          and    ContactPoint_EM.CONTACT_POINT_TYPE(+)='EMAIL'
                          AND    (
                                   ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_INV%'
                                   AND ContactPersonParty.PERSON_FIRST_NAME NOT LIKE '%_DUNN%')
                          AND    ContactPoint.PRIMARY_FLAG ='Y'
                          AND    DHA.HEADER_ID = ORDERADDRESSBILLTO.HEADER_ID
                          AND    DHA.SUBMITTED_FLAG='Y'
                          -- AND    HCSU.PRIMARY_FLAG ='Y'
                          -- AND    CustomerAccountContact.PRIMARY_FLAG ='Y'
                          -- AND    ORDERADDRESSBILLTO.HEADER_ID=300000054369885
                          -- and    HCA.ACCOUNT_NUMBER                    ='T2ZZ014386'
                   )
            WHERE  Rownumber=1 )
SELECT
       main.*
     , (
         CASE
         WHEN
           main.legal_entity_name = 'Redflex Traffic Systems Pty Ltd'
         THEN
           CASE
           WHEN
             main.bill_to_country = 'AU'
           THEN
             'Australian Business Number (ABN): 74006403925'
           WHEN
             main.bill_to_country = 'NZ'
           THEN
             'New Zealand GST: 115822705'
           WHEN
             main.bill_to_country = 'IE'
           THEN
             'Ireland VAT Registration Number: 9755160N'
           WHEN
             main.bill_to_country = 'NL'
           THEN
             'Netherland VAT: NL822102742B01'
           WHEN
             main.bill_to_country = 'GB'
           THEN
             'Australian Business Number (ABN): 74006403925'
           WHEN
             main.bill_to_country = 'IN'
           THEN
             'Australian Business Number (ABN): 74006403925'
           ELSE
             'Australian Business Number (ABN): 74006403925'
           END
         WHEN
           main.legal_entity_name = 'Redflex Traffic Systems Limited'
         THEN
           CASE
           WHEN
             main.bill_to_country = 'AU'
           THEN
             'UK VAT Registration Number: GB903873811'
           WHEN
             main.bill_to_country = 'NZ'
           THEN
             'UK VAT Registration Number: GB903873811'
           WHEN
             main.bill_to_country = 'IE'
           THEN
             'UK VAT Registration Number: GB903873811'
           WHEN
             main.bill_to_country = 'NL'
           THEN
             'UK VAT Registration Number: GB903873811'
           WHEN
             main.bill_to_country = 'GB'
           THEN
             'UK VAT Registration Number: GB903873811'
           WHEN
             main.bill_to_country = 'IN'
           THEN
             'UK VAT Registration Number: GB903873811'
           ELSE
             'UK VAT Registration Number: GB903873811'
           END
         WHEN
           main.legal_entity_name = 'Redflex Holdings Pty Ltd'
         THEN
           CASE
           WHEN
             main.bill_to_country = 'AU'
           THEN
             'Australian Business Number (ABN): 96069306216'
           WHEN
             main.bill_to_country = 'NZ'
           THEN
             'Australian Business Number (ABN): 96069306216'
           WHEN
             main.bill_to_country = 'IE'
           THEN
             'Australian Business Number (ABN): 96069306216'
           WHEN
             main.bill_to_country = 'NL'
           THEN
             'Australian Business Number (ABN): 96069306216'
           WHEN
             main.bill_to_country = 'GB'
           THEN
             'Australian Business Number (ABN): 96069306216'
           WHEN
             main.bill_to_country = 'IN'
           THEN
             'Australian Business Number (ABN): 96069306216'
           ELSE
             'Australian Business Number (ABN): 96069306216'
           END
         WHEN
           main.legal_entity_name = 'Redflex Traffic Systems India Private Limited'
         THEN
           CASE
           WHEN
             main.bill_to_country = 'AU'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           WHEN
             main.bill_to_country = 'NZ'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           WHEN
             main.bill_to_country = 'IE'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           WHEN
             main.bill_to_country = 'NL'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           WHEN
             main.bill_to_country = 'GB'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           WHEN
             main.bill_to_country = 'IN'
           THEN
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           ELSE
             'Indian GST Identification Number: 33AAJCR8317D1ZH'
           END
         WHEN
           main.legal_entity_name = 'RTS R&D Pty Ltd'
         THEN
           CASE
           WHEN
             main.bill_to_country = 'AU'
           THEN
             'Australian Business Number (ABN): 62118339861'
           WHEN
             main.bill_to_country = 'NZ'
           THEN
             'Australian Business Number (ABN): 62118339861'
           WHEN
             main.bill_to_country = 'IE'
           THEN
             'Australian Business Number (ABN): 62118339861'
           WHEN
             main.bill_to_country = 'NL'
           THEN
             'Australian Business Number (ABN): 62118339861'
           WHEN
             main.bill_to_country = 'GB'
           THEN
             'Australian Business Number (ABN): 62118339861'
           WHEN
             main.bill_to_country = 'IN'
           THEN
             'Australian Business Number (ABN): 62118339861'
           ELSE
             'Australian Business Number (ABN): 62118339861'
           END
         END ) footer3
FROM   (
              SELECT
                     trx.customer_trx_id
                     ||'_'
                     ||ps.payment_schedule_id split_key_attr
                   , trx.customer_trx_id customer_trx_id
                   , (
                                  SELECT
                                               'Y'
                                  FROM         dual
                                  WHERE EXISTS
                                               (
                                                      SELECT
                                                             'X'
                                                      FROM   ra_customer_trx_lines_all lines
                                                      WHERE  lines.billing_period_start_date IS NOT NULL
                                                      AND    lines.customer_trx_id = trx.customer_trx_id ) ) billing_period_exist
                   , (
                            SELECT
                                   COUNT(DISTINCT(sales_order))
                            FROM   ra_customer_trx_lines_all lines
                            WHERE  lines.customer_trx_id = trx.customer_trx_id ) total_sales_order
                   , (
                            SELECT
                                   lines.sales_order
                            FROM   ra_customer_trx_lines_all lines
                            WHERE  lines.customer_trx_id = trx.customer_trx_id
                            AND    lines.sales_order IS NOT NULL
                            AND    ROWNUM = 1 ) header_sales_order
                   , nvl(ps.terms_sequence_number, 1) term_sequence_number
                   , trx.trx_number trx_number
                   , to_char(trx.trx_date, 'MM/dd/YYYY') trx_date
                   , trx.invoice_currency_code invoice_currency_code
                   , t.name term_name
                   , trx.waybill_number waybill_number
                   , trx.ship_via ship_via
                   , to_char(trx.ship_date_actual, 'YYYY-MM-DD') ship_date_actual
                   , trx.purchase_order purchase_order_number
                   , to_char(trx.purchase_order_date, 'YYYY-MM-DD') purchase_order_date
                   , to_char(ps.due_date, 'MM/dd/YYYY') term_due_date_from_ps
                   , b_bill.account_number bill_to_customer_number
                   , b_bill.account_name bill_to_customer_Desc
                   , b_bill_party.party_name bill_to_customer_name
                   , a_bill_loc.address1 bill_to_address1
                   , a_bill_loc.address2 bill_to_address2
                   , a_bill_loc.address3 bill_to_address3
                   , a_bill_loc.address4 bill_to_address4
                   , a_bill_loc.city bill_to_city
                   , a_bill_loc.state bill_to_state
                   , a_bill_loc.province bill_to_province
                   , a_bill_loc.postal_code bill_to_postal_code
                   , a_bill_loc.country bill_to_country
                   , b_ship_party.party_name ship_to_customer_name
                   , u_ship.party_site_id ship_to_site_number
                   , a_ship_loc.address1 ship_to_address1
                   , a_ship_loc.address2 ship_to_address2
                   , a_ship_loc.address3 ship_to_address3
                   , a_ship_loc.address4 ship_to_address4
                   , a_ship_loc.city ship_to_city
                   , a_ship_loc.postal_code ship_to_postal_code
                   , a_ship_loc.country ship_to_country
                   , a_ship_loc.state ship_to_state
                   , a_ship_loc.province ship_to_province
                   , a_remit_loc.address1 remit_to_address1
                   , a_remit_loc.address2 remit_to_address2
                   , a_remit_loc.address3 remit_to_address3
                   , a_remit_loc.address4 remit_to_address4
                   , a_remit_loc.city remit_to_city
                   , a_remit_loc.state remit_to_state
                   , a_remit_loc.postal_code remit_to_postal_code
                   , a_remit_loc.country remit_to_country
                   , u_bill.location bill_to_location
                   , (
                            SELECT
                                   party.party_name
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) primary_salesrep_name
                   , (
                            SELECT
                                   MAX(cp.url)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'WEB'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_web_url
                   , --Bug: 18705899
                     (
                            SELECT
                                   MAX(cp.raw_phone_number)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'PHONE'
                            AND    cp.phone_line_type = 'MOBILE'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_mobile_ph_number
                   , --Bug: 18705899
                     (
                            SELECT
                                   MAX(cp.email_address)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'EMAIL'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_email
                   , --Bug: 18705899
                     (
                            SELECT
                                   party.primary_phone_number
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) primary_salesrep_phone
                   , (
                            SELECT
                                   party.primary_phone_area_code
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) salesrep_phone_areacode
                   , (
                            SELECT
                                   party.primary_phone_country_code
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) salesrep_phone_countrycode
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.amount_line_items_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'LINE' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) line_amount
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.tax_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'TAX' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) tax_amount
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.freight_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'FREIGHT' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) freight_amount
                   , to_char( nvl(decode(types.accounting_affect_flag
                                       , 'Y', ps.amount_due_original
                                       , 'N', (
                                                SELECT
                                                       SUM(extended_amount)
                                                FROM   ra_customer_trx_lines_all lines
                                                WHERE  lines.customer_trx_id = trx.customer_trx_id )) + nvl(ps.amount_adjusted, TO_NUMBER(0)), TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) total_amount
                   , (
                            SELECT
                                   nvl( sum(nvl(adj.receivables_charges_adjusted, 0)), 0 )
                            FROM   ar_adjustments_all adj
                            WHERE  adj.customer_trx_id = trx.customer_trx_id
                            AND    adj.status = 'A'
                            AND    adj.receivables_trx_id <> - 15 ) finance_charges
                   , ar_bpa_utils_pkg.fn_get_contact_name(trx.bill_to_contact_id) customer_contact_name
                   , ar_bpa_utils_pkg.fn_get_phone(trx.bill_to_contact_id) customer_phone
                   , ar_bpa_utils_pkg.fn_get_fax(trx.bill_to_contact_id) customer_fax
                   , ar_bpa_utils_pkg.fn_get_header_level_so(trx.customer_trx_id) sales_order
                   , ar_bpa_utils_pkg.fn_trx_has_groups(trx.customer_trx_id) trx_has_groups
                   , ar_bpa_utils_pkg.fn_get_billing_line_level(trx.customer_trx_id) billing_line_level
                   , hz_format_pub.format_address(a_bill_loc.location_id) formatted_bill_to_address
                   , hz_format_pub.format_address(a_ship_loc.location_id) formatted_ship_to_address
                   , hz_format_pub.format_address(a_remit_loc.location_id) formatted_remit_to_address
                   , hz_format_pub.format_address(a_bill_loc.location_id, NULL, NULL, chr(13)) formatted_bill_to_address1
                   , hz_format_pub.format_address(a_ship_loc.location_id, NULL, NULL, chr(13)) formatted_ship_to_address1
                   , hz_format_pub.format_address(a_remit_loc.location_id, NULL, NULL, chr(13)) formatted_remit_to_address1
                   , to_char( trunc(sysdate), 'YYYY-MM-DD' ) current_date
                   , ar_bpa_utils_pkg.fn_get_header_level_co(trx.customer_trx_id) contract_number
                   , ar_bpa_utils_pkg.fn_get_profile_class_name(trx.customer_trx_id) profile_class_name
                   , trx.interface_header_context
                   , ar_bpa_utils_pkg.fn_get_tax_printing_option(trx.bill_to_site_use_id, trx.bill_to_customer_id) tax_printing_option
                   , trx.interface_header_attribute1
                   , trx.interface_header_attribute2
                   , trx.interface_header_attribute3
                   , trx.interface_header_attribute4
                   , trx.interface_header_attribute5
                   , trx.interface_header_attribute6
                   , trx.interface_header_attribute7
                   , trx.interface_header_attribute8
                   , trx.interface_header_attribute9
                   , trx.interface_header_attribute10
                   , trx.interface_header_attribute11
                   , trx.interface_header_attribute12
                   , trx.interface_header_attribute13
                   , trx.interface_header_attribute14
                   , trx.interface_header_attribute15
                   , a_ship_ps.party_site_number ship_to_location
                   , a_ship_ps.party_site_name ship_to_Name
                   , t_count.number_of_terms number_of_terms
                   , ps.terms_sequence_number terms_sequence_number
                   , trx.org_id
                   , to_char( trunc(trx.creation_date), 'YYYY-MM-DD' ) creation_date
                   , trx.internal_notes
                   , to_char( nvl(ps.amount_due_original, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_due_original
                   , to_char( nvl(ps.amount_applied, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_applied
                   , nvl(ps.amount_due_remaining, TO_NUMBER(0)) outstanding_balance
                   , to_char( nvl(ps.amount_due_remaining, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_due_remaining
                   , to_char(nvl(ps.amount_applied, TO_NUMBER(0)) - nvl(ps.amount_credited, TO_NUMBER(0)) + nvl(ps.discount_taken_earned, TO_NUMBER (0)) + nvl(ps.discount_taken_unearned, TO_NUMBER(0)) + nvl(ps.receivables_charges_charged, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) payments_and_credits
                   , to_char(-nvl(ps.amount_applied, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) payments
                   , to_char( nvl(ps.amount_credited, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) credits
                   , to_char( nvl(ps.receivables_charges_charged, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_charges
                   , to_char( nvl(ps.amount_adjusted, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_adjusted
                   , ps.amount_due_original total_amounts
                   , ps.class trx_type
                   , t.term_id
                   , ps.payment_schedule_id
                   , trx.comments
                   , to_char( trunc(trx.start_date_commitment), 'YYYY-MM-DD' ) start_date_commitment
                   , to_char( trunc(trx.end_date_commitment), 'YYYY-MM-DD' ) end_date_commitment
                   , reason_lookup.meaning credit_memo_reason
                   , trx.previous_customer_trx_id
                   , decode(trx.trx_class
                          , 'CM',(
                                   SELECT
                                          applied_trx.trx_number
                                   FROM   ra_customer_trx_all applied_trx
                                   WHERE  applied_trx.customer_trx_id = trx.previous_customer_trx_id )
                          , 'CB',(
                                   SELECT
                                          ct.trx_number
                                   FROM   ra_customer_trx_all ct
                                        , ar_adjustments_all adj
                                   WHERE  adj.chargeback_customer_trx_id = trx.customer_trx_id
                                   AND    ct.customer_trx_id = adj.customer_trx_id
                                   AND    trx.trx_class = 'CB' )
                          , NULL) AS previous_trx_number
                   ,
                     --FND_ACCESS_CONTROL_UTIL.Get_Org_Name(trx.org_id) org_name,
                     NULL org_name
                   , trx.legal_entity_id
                   , (
                            SELECT
                                   xle.name
                            FROM   xle_firstparty_information_v xle
                            WHERE  xle.legal_entity_id = trx.legal_entity_id ) AS legal_entity_name
                   , trx.ct_reference
                   , trx.cust_trx_type_seq_id
                   , types.name cust_trx_type_name
                   , trx.batch_source_seq_id
                   , batch.name batch_source_name
                   , trx.attribute1
                   , trx.attribute2
                   , trx.attribute3
                   , trx.attribute4
                   , trx.attribute5
                   , trx.attribute6
                   , trx.attribute7
                   , trx.attribute8
                   , trx.attribute9
                   , trx.attribute10
                   , trx.attribute11
                   , trx.attribute12
                   , trx.attribute13
                   , trx.attribute14
                   , trx.attribute15
                   , trx.set_of_books_id
                   , trx.reason_code
                   , trx.purchase_order_revision
                   , trx.customer_reference
                   , to_char(trx.customer_reference_date, 'YYYY-MM-DD')
                   , trx.exchange_rate_type
                   , to_char(trx.exchange_date, 'YYYY-MM-DD')
                   , trx.exchange_rate
                   , trx.attribute_category
                   , trx.orig_system_batch_name
                   , trx.finance_charges AS finance_charge_indicator
                   , trx.credit_method_for_rules
                   , trx.credit_method_for_installments
                   , trx.fob_point
                   , trx.default_ussgl_trx_code_context
                   , trx.default_ussgl_transaction_code
                   , trx.recurred_from_trx_number
                   , trx.status_trx
                   , trx.doc_sequence_value
                   , trx.global_attribute1
                   , trx.global_attribute2
                   , trx.global_attribute3
                   , trx.global_attribute4
                   , trx.global_attribute5
                   , trx.global_attribute6
                   , trx.global_attribute7
                   , trx.global_attribute8
                   , trx.global_attribute9
                   , trx.global_attribute10
                   , trx.global_attribute11
                   , trx.global_attribute12
                   , trx.global_attribute13
                   , trx.global_attribute14
                   , trx.global_attribute15
                   , trx.global_attribute16
                   , trx.global_attribute17
                   , trx.global_attribute18
                   , trx.global_attribute19
                   , trx.global_attribute20
                   , trx.global_attribute_category
                   , trx.edi_processed_flag
                   , trx.edi_processed_status
                   , trx.mrc_exchange_rate_type
                   , trx.mrc_exchange_date
                   , trx.mrc_exchange_rate
                   , trx.payment_server_order_num
                   , trx.approval_code
                   , trx.address_verification_code
                   , ps.number_of_due_dates
                   , ps.status
                   , to_char(ps.gl_date_closed, 'YYYY-MM-DD')
                   , to_char(ps.actual_date_closed, 'YYYY-MM-DD')
                   , ps.amount_line_items_remaining
                   , ps.amount_in_dispute
                   , ps.amount_credited
                   , ps.receivables_charges_remaining
                   , ps.freight_remaining
                   , ps.tax_remaining
                   , ps.discount_taken_earned
                   , ps.discount_taken_unearned
                   , ps.acctd_amount_due_remaining
                   , trx.special_instructions
                   , a_bill_loc.county bill_to_county
                   , a_ship_loc.county ship_to_county
                   , a_remit_loc.county remit_to_county
                   , (
                            SELECT
                                   territory_short_name
                            FROM   fnd_territories_vl
                            WHERE  territory_code = a_bill_loc.country ) AS bill_to_country_name
                   , (
                            SELECT
                                   territory_short_name
                            FROM   fnd_territories_vl
                            WHERE  territory_code = a_ship_loc.country ) AS ship_to_country_name
                   , rep_registration_number cust_tax_regn_no
                   , (
                       CASE
                       WHEN
                         EXISTS
                         (
                                SELECT
                                       1
                                FROM   ra_customer_trx_lines_all lines
                                     , zx_rates_b rates
                                     , zx_reporting_types_b reporting_types
                                     , zx_report_codes_assoc assoc
                                WHERE  customer_trx_id = trx.customer_trx_id
                                       AND lines.vat_tax_id = rates.tax_rate_id
                                       AND reporting_types.tax_regime_code = rates.tax_regime_code
                                       AND assoc.entity_id = rates.tax_rate_id
                                       AND assoc.entity_code = 'ZX_RATES'
                                       AND reporting_types.reporting_type_code = 'REVERSE_CHARGE_VAT'
                                       AND assoc.reporting_type_id = reporting_types.reporting_type_id )
                       THEN
                         'Y'
                       ELSE
                         'N'
                       END ) reverse_charge_vat_invoice
                   , ar_bpa_utils_pkg.fn_get_contact_name_party(trx.ship_to_party_contact_id) ship_to_contact_name
                   , ar_bpa_utils_pkg.fn_get_phone_party(trx.ship_to_party_contact_id) ship_to_phone
                   , ar_bpa_utils_pkg.fn_get_fax_party(trx.ship_to_party_contact_id) ship_to_fax
                   , (
                            SELECT
                                   to_char( sum(nvl(adj.line_adjusted, 0) + nvl(adj.tax_adjusted, 0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) )
                            FROM   ar_adjustments_all adj
                            WHERE  ps.payment_schedule_id = adj.payment_schedule_id
                            AND    adj.status = 'A'
                            AND    adj.receivables_trx_id <> - 15 ) AS line_tax_adjustment
                   , (
                            SELECT
                                   to_char( sum(nvl(adj.freight_adjusted, 0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) )
                            FROM   ar_adjustments_all adj
                            WHERE  ps.payment_schedule_id = adj.payment_schedule_id
                            AND    adj.status = 'A'
                            AND    adj.receivables_trx_id <> - 15 ) AS freight_adjustment
                   , trx.structured_payment_reference
                   , (
                            SELECT
                                   xle.address_line_1
                                   ||CHR(10)
                                   ||xle.town_or_city
                                   ||', '
                                   ||xle.region_2
                                   ||' '
                                   ||xle.postal_code
                                   ||CHR(10)
                                   ||FT.territory_short_name
                            FROM   xle_firstparty_information_v xle
                                 , fnd_territories_vl FT
                            WHERE  xle.legal_entity_id = trx.legal_entity_id
                            AND    territory_code = xle.country ) AS legal_entity_address
                   , b_bill_party.jgzz_fiscal_code tax_identification_no
                   , BADFF.Currency_Code
                   , BADFF.BU_Name
                   , BADFF.Bank_Name
                   , BADFF.Branch
                   , BADFF.BSB_Number
                   , BADFF.Account_Number
                   , BADFF.Account_Name
                   , BADFF.SWIFT
                   , BADFF.IBAN
                   , houft.Bu_name BUSINESS_UNIT
                   ,
                     CASE
                     WHEN
                       houft.Bu_name = 'US Parking Solutions'
                     then
                       'PO Box 936599'
                     WHEN
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE='USD'
                     THEN
                       'PO Box 936615'
                     when
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE!='USD'
                     then
                       '3480, Gilmore Way, Suite 300'
                     END XX_REMIT_Address1
                   ,
                     CASE
                     WHEN
                       houft.Bu_name = 'US Parking Solutions'
                     then
                       'Atlanta, GA 31193-6599'
                     WHEN
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE='USD'
                     THEN
                       'Atlanta, GA 31193-6615'
                     when
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE!='USD'
                     then
                       'Burnaby, BC V5G 4Y1'
                     END XX_REMIT_Address2
                     -- , SHD.SF_External_doc
                   , RHD.HELPDESK_NUMBER
                   , RHD.RMA_External_doc
                   , RHD.RMA_Number
                   , RHD.RMA_REQUESTED_BY
                   , RHD.End_user
                   , RHD.T2_CONTACT
                   , NVL(SHIP_CONT.PARTY_NAME, SHIP_TO_SITE_CONT.PERSON_FIRST_NAME) SHIP_TO_FIRST_NAME
              FROM   ar_invoice_count_terms_v t_count
                   , ar_payment_schedules_all ps
                   , ra_terms_lines tl
                   , ra_terms t
                   , ra_cust_trx_types_all types
                   , ra_batch_sources_all batch
                   , ra_customer_trx_all trx
                   , hz_cust_accounts b_bill
                   , hz_parties b_bill_party
                   , hz_cust_acct_sites_all a_bill
                   , hz_party_sites a_bill_ps
                   , hz_locations a_bill_loc
                   , hz_parties b_ship_party
                   , hz_party_sites a_ship_ps
                   , hz_locations a_ship_loc
                   , ar_remit_to_locs_all a_remit
                   , hz_locations a_remit_loc
                   , hz_cust_site_uses_all u_bill
                   , hz_party_site_uses u_ship
                   , ar_lookups reason_lookup
                   , zx_party_tax_profile tax
                   , fun_all_business_units_v houft
                     -- , BANK_ACCOUNT_DETAILS BAD
                   , BANK_ACCOUNT_DFF BADFF
                   , SF_Header_DFF SHD
                   , RMA_Header_DFF RHD
                   , SHIP_TO_SITE_CONT
                   , SHIP_CONT
                     &P_DYNAMIC_FROM_CLAUSE
              WHERE
                     &P_DYNAMIC_WHERE_CLAUSE trx.cust_trx_type_seq_id = types.cust_trx_type_seq_id
              AND    trx.batch_source_seq_id = batch.batch_source_seq_id
              AND    trx.term_id = tl.term_id (+)
              AND    trx.term_id = t.term_id (+)
              AND    trx.customer_trx_id = ps.customer_trx_id
                     /*AND NVL(ps.terms_sequence_number,
                     NVL(tl.sequence_num,0))             = NVL(tl.sequence_num,
                     NVL(ps.terms_sequence_number,0))*/
              AND    reason_lookup.lookup_type (+) = 'CREDIT_MEMO_REASON'
              AND    reason_lookup.lookup_code (+) = trx.reason_code
              AND    nvl(trx.term_id, -1) = t_count.term_id
              AND    trx.bill_to_customer_id = b_bill.cust_account_id
              AND    b_bill.party_id = b_bill_party.party_id
              AND    trx.ship_to_party_id = b_ship_party.party_id (+)
              AND    trx.bill_to_site_use_id = u_bill.site_use_id
              AND    trx.ship_to_party_site_use_id = u_ship.party_site_use_id (+)
              AND    u_bill.cust_acct_site_id = a_bill.cust_acct_site_id (+)
              AND    a_bill.party_site_id = a_bill_ps.party_site_id (+)
              AND    a_bill_loc.location_id (+) = a_bill_ps.location_id
              AND    u_ship.party_site_id = a_ship_ps.party_site_id (+)
              AND    a_ship_loc.location_id (+) = a_ship_ps.location_id
              AND    trx.remit_to_address_seq_id = a_remit.address_loc_seq_id (+)
              AND    a_remit.location_id = a_remit_loc.location_id (+)
              AND    tax.party_id (+) = b_bill_party.party_id
              AND    tax.party_type_code (+) = 'THIRD_PARTY'
                     -- AND trx.attribute3= BAD.BANK_ACCOUNT_NUM(+)
              AND    TRX.INVOICE_CURRENCY_CODE= BADFF.Currency_Code(+)
              AND    houft.Bu_name= BADFF.BU_Name(+)
              AND    trx.ORG_ID = houft.BU_ID
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHD.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = RHD.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHIP_TO_SITE_CONT.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHIP_CONT.ORDER_NUMBER(+)
              
              UNION
              
              SELECT
                     trx.customer_trx_id
                     ||'_'
                     ||ps.payment_schedule_id split_key_attr
                   , trx.customer_trx_id customer_trx_id
                   , (
                                  SELECT
                                               'Y'
                                  FROM         dual
                                  WHERE EXISTS
                                               (
                                                      SELECT
                                                             'X'
                                                      FROM   ra_customer_trx_lines_all lines
                                                      WHERE  lines.billing_period_start_date IS NOT NULL
                                                      AND    lines.customer_trx_id = trx.customer_trx_id ) ) billing_period_exist
                   , (
                            SELECT
                                   COUNT(DISTINCT(sales_order))
                            FROM   ra_customer_trx_lines_all lines
                            WHERE  lines.customer_trx_id = trx.customer_trx_id ) total_sales_order
                   , (
                            SELECT
                                   lines.sales_order
                            FROM   ra_customer_trx_lines_all lines
                            WHERE  lines.customer_trx_id = trx.customer_trx_id
                            AND    lines.sales_order IS NOT NULL
                            AND    ROWNUM = 1 ) header_sales_order
                   , 1 term_sequence_number
                   , trx.trx_number trx_number
                   , to_char(trx.trx_date, 'MM/dd/YYYY') trx_date
                   , trx.invoice_currency_code invoice_currency_code
                   , t.name term_name
                   , trx.waybill_number waybill_number
                   , trx.ship_via ship_via
                   , to_char(trx.ship_date_actual, 'YYYY-MM-DD') ship_date_actual
                   , trx.purchase_order purchase_order_number
                   , to_char(trx.purchase_order_date, 'YYYY-MM-DD') purchase_order_date
                   , to_char(ps.due_date, 'MM/dd/YYYY') term_due_date_from_ps
                   , b_bill.account_number bill_to_customer_number
                   , b_bill.account_name bill_to_customer_Desc
                   , b_bill_party.party_name bill_to_customer_name
                   , a_bill_loc.address1 bill_to_address1
                   , a_bill_loc.address2 bill_to_address2
                   , a_bill_loc.address3 bill_to_address3
                   , a_bill_loc.address4 bill_to_address4
                   , a_bill_loc.city bill_to_city
                   , a_bill_loc.state bill_to_state
                   , a_bill_loc.province bill_to_province
                   , a_bill_loc.postal_code bill_to_postal_code
                   , a_bill_loc.country bill_to_country
                   , b_ship_party.party_name ship_to_customer_name
                   , u_ship.party_site_id ship_to_site_number
                   , a_ship_loc.address1 ship_to_address1
                   , a_ship_loc.address2 ship_to_address2
                   , a_ship_loc.address3 ship_to_address3
                   , a_ship_loc.address4 ship_to_address4
                   , a_ship_loc.city ship_to_city
                   , a_ship_loc.postal_code ship_to_postal_code
                   , a_ship_loc.country ship_to_country
                   , a_ship_loc.state ship_to_state
                   , a_ship_loc.province ship_to_province
                   , a_remit_loc.address1 remit_to_address1
                   , a_remit_loc.address2 remit_to_address2
                   , a_remit_loc.address3 remit_to_address3
                   , a_remit_loc.address4 remit_to_address4
                   , a_remit_loc.city remit_to_city
                   , a_remit_loc.state remit_to_state
                   , a_remit_loc.postal_code remit_to_postal_code
                   , a_remit_loc.country remit_to_country
                   , u_bill.location bill_to_location
                   , (
                            SELECT
                                   party.party_name
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) primary_salesrep_name
                   , (
                            SELECT
                                   MAX(cp.url)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'WEB'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_web_url
                   , --Bug: 18705899
                     (
                            SELECT
                                   MAX(cp.raw_phone_number)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'PHONE'
                            AND    cp.phone_line_type = 'MOBILE'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_mobile_ph_number
                   , --Bug: 18705899
                     (
                            SELECT
                                   MAX(cp.email_address)
                            FROM   hz_contact_points cp
                                 , hz_cust_account_roles acct_role
                            WHERE  acct_role.cust_account_role_id = trx.bill_to_contact_id
                            AND    acct_role.relationship_id = cp.relationship_id
                            AND    cp.owner_table_name = 'HZ_PARTIES'
                            AND    cp.contact_point_type = 'EMAIL'
                            AND    cp.status = 'A'
                            AND    cp.primary_flag = 'Y' ) contact_email
                   , --Bug: 18705899
                     (
                            SELECT
                                   party.primary_phone_number
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) primary_salesrep_phone
                   , (
                            SELECT
                                   party.primary_phone_area_code
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) salesrep_phone_areacode
                   , (
                            SELECT
                                   party.primary_phone_country_code
                            FROM   jtf_rs_salesreps sales
                                 , hz_parties party
                            WHERE  sales.resource_salesrep_id = trx.primary_resource_salesrep_id
                            AND    sales.resource_id = party.party_id ) salesrep_phone_countrycode
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.amount_line_items_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'LINE' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) line_amount
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.tax_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'TAX' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) tax_amount
                   , to_char( nvl( decode(types.accounting_affect_flag
                                        , 'Y', ps.freight_original
                                        , 'N', (
                                                 SELECT
                                                        SUM(extended_amount)
                                                 FROM   ra_customer_trx_lines_all lines
                                                 WHERE  lines.customer_trx_id = trx.customer_trx_id
                                                 AND    lines.line_type = 'FREIGHT' )), TO_NUMBER(0) ), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) freight_amount
                   , to_char( nvl(decode(types.accounting_affect_flag
                                       , 'Y', ps.amount_due_original
                                       , 'N', (
                                                SELECT
                                                       SUM(extended_amount)
                                                FROM   ra_customer_trx_lines_all lines
                                                WHERE  lines.customer_trx_id = trx.customer_trx_id )) + nvl(ps.amount_adjusted, TO_NUMBER(0)), TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) total_amount
                   , (
                            SELECT
                                   nvl( sum(nvl(adj.receivables_charges_adjusted, 0)), 0 )
                            FROM   ar_adjustments_all adj
                            WHERE  adj.customer_trx_id = trx.customer_trx_id
                            AND    adj.status = 'A'
                            AND    adj.receivables_trx_id <> - 15 ) finance_charges
                   , ar_bpa_utils_pkg.fn_get_contact_name(trx.bill_to_contact_id) customer_contact_name
                   , ar_bpa_utils_pkg.fn_get_phone(trx.bill_to_contact_id) customer_phone
                   , ar_bpa_utils_pkg.fn_get_fax(trx.bill_to_contact_id) customer_fax
                   , ar_bpa_utils_pkg.fn_get_header_level_so(trx.customer_trx_id) sales_order
                   , ar_bpa_utils_pkg.fn_trx_has_groups(trx.customer_trx_id) trx_has_groups
                   , ar_bpa_utils_pkg.fn_get_billing_line_level(trx.customer_trx_id) billing_line_level
                   , hz_format_pub.format_address(a_bill_loc.location_id) formatted_bill_to_address
                   , hz_format_pub.format_address(a_ship_loc.location_id) formatted_ship_to_address
                   , hz_format_pub.format_address(a_remit_loc.location_id) formatted_remit_to_address
                   , hz_format_pub.format_address(a_bill_loc.location_id, NULL, NULL, chr(13)) formatted_bill_to_address1
                   , hz_format_pub.format_address(a_ship_loc.location_id, NULL, NULL, chr(13)) formatted_ship_to_address1
                   , hz_format_pub.format_address(a_remit_loc.location_id, NULL, NULL, chr(13)) formatted_remit_to_address1
                   , to_char( trunc(sysdate), 'YYYY-MM-DD' ) current_date
                   , ar_bpa_utils_pkg.fn_get_header_level_co(trx.customer_trx_id) contract_number
                   , ar_bpa_utils_pkg.fn_get_profile_class_name(trx.customer_trx_id) profile_class_name
                   , trx.interface_header_context
                   , ar_bpa_utils_pkg.fn_get_tax_printing_option(trx.bill_to_site_use_id, trx.bill_to_customer_id) tax_printing_option
                   , trx.interface_header_attribute1
                   , trx.interface_header_attribute2
                   , trx.interface_header_attribute3
                   , trx.interface_header_attribute4
                   , trx.interface_header_attribute5
                   , trx.interface_header_attribute6
                   , trx.interface_header_attribute7
                   , trx.interface_header_attribute8
                   , trx.interface_header_attribute9
                   , trx.interface_header_attribute10
                   , trx.interface_header_attribute11
                   , trx.interface_header_attribute12
                   , trx.interface_header_attribute13
                   , trx.interface_header_attribute14
                   , trx.interface_header_attribute15
                   , a_ship_ps.party_site_number ship_to_location
                   , a_ship_ps.party_site_name ship_to_Name
                   , t_count.number_of_terms number_of_terms
                   , ps.terms_sequence_number terms_sequence_number
                   , trx.org_id
                   , to_char( trunc(trx.creation_date), 'YYYY-MM-DD' ) creation_date
                   , trx.internal_notes
                   , to_char( nvl(ps.amount_due_original, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_due_original
                   , to_char( nvl(ps.amount_applied, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_applied
                   , nvl(ps.amount_due_remaining, TO_NUMBER(0)) outstanding_balance
                   , to_char( nvl(ps.amount_due_remaining, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_due_remaining
                   , to_char(nvl(ps.amount_applied, TO_NUMBER(0)) - nvl(ps.amount_credited, TO_NUMBER(0)) + nvl(ps.discount_taken_earned, TO_NUMBER (0)) + nvl(ps.discount_taken_unearned, TO_NUMBER(0)) + nvl(ps.receivables_charges_charged, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) payments_and_credits
                   , to_char(-nvl(ps.amount_applied, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) payments
                   , to_char( nvl(ps.amount_credited, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) credits
                   , to_char( nvl(ps.receivables_charges_charged, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_charges
                   , to_char( nvl(ps.amount_adjusted, TO_NUMBER(0)), fnd_currency.get_format_mask(trx.invoice_currency_code, 40) ) amount_adjusted
                   , ps.amount_due_original total_amounts
                   , ps.class trx_type
                   , t.term_id
                   , ps.payment_schedule_id
                   , trx.comments
                   , to_char( trunc(trx.start_date_commitment), 'YYYY-MM-DD' ) start_date_commitment
                   , to_char( trunc(trx.end_date_commitment), 'YYYY-MM-DD' ) end_date_commitment
                   , reason_lookup.meaning credit_memo_reason
                   , trx.previous_customer_trx_id
                   , decode(trx.trx_class
                          , 'CM',(
                                   SELECT
                                          applied_trx.trx_number
                                   FROM   ra_customer_trx_all applied_trx
                                   WHERE  applied_trx.customer_trx_id = trx.previous_customer_trx_id )
                          , 'CB',(
                                   SELECT
                                          ct.trx_number
                                   FROM   ra_customer_trx_all ct
                                        , ar_adjustments_all adj
                                   WHERE  adj.chargeback_customer_trx_id = trx.customer_trx_id
                                   AND    ct.customer_trx_id = adj.customer_trx_id
                                   AND    trx.trx_class = 'CB' )
                          , NULL) AS previous_trx_number
                   ,
                     --FND_ACCESS_CONTROL_UTIL.Get_Org_Name(trx.org_id) org_name,
                     NULL org_name
                   , trx.legal_entity_id
                   , (
                            SELECT
                                   xle.name
                            FROM   xle_firstparty_information_v xle
                            WHERE  xle.legal_entity_id = trx.legal_entity_id ) AS legal_entity_name
                   , trx.ct_reference
                   , trx.cust_trx_type_seq_id
                   , types.name cust_trx_type_name
                   , trx.batch_source_seq_id
                   , batch.name batch_source_name
                   , trx.attribute1
                   , trx.attribute2
                   , trx.attribute3
                   , trx.attribute4
                   , trx.attribute5
                   , trx.attribute6
                   , trx.attribute7
                   , trx.attribute8
                   , trx.attribute9
                   , trx.attribute10
                   , trx.attribute11
                   , trx.attribute12
                   , trx.attribute13
                   , trx.attribute14
                   , trx.attribute15
                   , trx.set_of_books_id
                   , trx.reason_code
                   , trx.purchase_order_revision
                   , trx.customer_reference
                   , to_char(trx.customer_reference_date, 'YYYY-MM-DD')
                   , trx.exchange_rate_type
                   , to_char(trx.exchange_date, 'YYYY-MM-DD')
                   , trx.exchange_rate
                   , trx.attribute_category
                   , trx.orig_system_batch_name
                   , trx.finance_charges AS finance_charge_indicator
                   , trx.credit_method_for_rules
                   , trx.credit_method_for_installments
                   , trx.fob_point
                   , trx.default_ussgl_trx_code_context
                   , trx.default_ussgl_transaction_code
                   , trx.recurred_from_trx_number
                   , trx.status_trx
                   , trx.doc_sequence_value
                   , trx.global_attribute1
                   , trx.global_attribute2
                   , trx.global_attribute3
                   , trx.global_attribute4
                   , trx.global_attribute5
                   , trx.global_attribute6
                   , trx.global_attribute7
                   , trx.global_attribute8
                   , trx.global_attribute9
                   , trx.global_attribute10
                   , trx.global_attribute11
                   , trx.global_attribute12
                   , trx.global_attribute13
                   , trx.global_attribute14
                   , trx.global_attribute15
                   , trx.global_attribute16
                   , trx.global_attribute17
                   , trx.global_attribute18
                   , trx.global_attribute19
                   , trx.global_attribute20
                   , trx.global_attribute_category
                   , trx.edi_processed_flag
                   , trx.edi_processed_status
                   , trx.mrc_exchange_rate_type
                   , trx.mrc_exchange_date
                   , trx.mrc_exchange_rate
                   , trx.payment_server_order_num
                   , trx.approval_code
                   , trx.address_verification_code
                   , ps.number_of_due_dates
                   , ps.status
                   , to_char(ps.gl_date_closed, 'YYYY-MM-DD')
                   , to_char(ps.actual_date_closed, 'YYYY-MM-DD')
                   , ps.amount_line_items_remaining
                   , ps.amount_in_dispute
                   , ps.amount_credited
                   , ps.receivables_charges_remaining
                   , ps.freight_remaining
                   , ps.tax_remaining
                   , ps.discount_taken_earned
                   , ps.discount_taken_unearned
                   , ps.acctd_amount_due_remaining
                   , trx.special_instructions
                   , a_bill_loc.county bill_to_county
                   , a_ship_loc.county ship_to_county
                   , a_remit_loc.county remit_to_county
                   , (
                            SELECT
                                   territory_short_name
                            FROM   fnd_territories_vl
                            WHERE  territory_code = a_bill_loc.country ) AS bill_to_country_name
                   , (
                            SELECT
                                   territory_short_name
                            FROM   fnd_territories_vl
                            WHERE  territory_code = a_ship_loc.country ) AS ship_to_country_name
                   , rep_registration_number cust_tax_regn_no
                   , (
                       CASE
                       WHEN
                         EXISTS
                         (
                                SELECT
                                       1
                                FROM   ra_customer_trx_lines_all lines
                                     , zx_rates_b rates
                                     , zx_reporting_types_b reporting_types
                                     , zx_report_codes_assoc assoc
                                WHERE  customer_trx_id = trx.customer_trx_id
                                       AND lines.vat_tax_id = rates.tax_rate_id
                                       AND reporting_types.tax_regime_code = rates.tax_regime_code
                                       AND assoc.entity_id = rates.tax_rate_id
                                       AND assoc.entity_code = 'ZX_RATES'
                                       AND reporting_types.reporting_type_code = 'REVERSE_CHARGE_VAT'
                                       AND assoc.reporting_type_id = reporting_types.reporting_type_id )
                       THEN
                         'Y'
                       ELSE
                         'N'
                       END ) reverse_charge_vat_invoice
                   , ar_bpa_utils_pkg.fn_get_contact_name_party(trx.ship_to_party_contact_id) ship_to_contact_name
                   , ar_bpa_utils_pkg.fn_get_phone_party(trx.ship_to_party_contact_id) ship_to_phone
                   , ar_bpa_utils_pkg.fn_get_fax_party(trx.ship_to_party_contact_id) ship_to_fax
                   , to_char(TO_NUMBER(0), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) AS line_tax_adjustment
                   , to_char(TO_NUMBER(0), fnd_currency.get_format_mask(trx.invoice_currency_code, 40)) AS freight_adjustment
                   , trx.structured_payment_reference
                   , (
                            SELECT
                                   xle.address_line_1
                                   ||CHR(10)
                                   ||xle.town_or_city
                                   ||', '
                                   ||xle.region_2
                                   ||' '
                                   ||xle.postal_code
                                   ||CHR(10)
                                   ||FT.territory_short_name
                            FROM   xle_firstparty_information_v xle
                                 , fnd_territories_vl FT
                            WHERE  xle.legal_entity_id = trx.legal_entity_id
                            AND    territory_code = xle.country ) AS legal_entity_address
                   , b_bill_party.jgzz_fiscal_code tax_identification_no
                   , BADFF.Currency_Code
                   , BADFF.BU_Name
                   , BADFF.Bank_Name
                   , BADFF.Branch
                   , BADFF.BSB_Number
                   , BADFF.Account_Number
                   , BADFF.Account_Name
                   , BADFF.SWIFT
                   , BADFF.IBAN
                   , houft.Bu_name BUSINESS_UNIT
                   ,
                     CASE
                     WHEN
                       houft.Bu_name = 'US Parking Solutions'
                     then
                       'PO Box 936599'
                     WHEN
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE='USD'
                     THEN
                       'PO Box 936615'
                     when
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE!='USD'
                     then
                       '3480, Gilmore Way, Suite 300'
                     END XX_REMIT_Address1
                   ,
                     CASE
                     WHEN
                       houft.Bu_name = 'US Parking Solutions'
                     then
                       'Atlanta, GA 31193-6599'
                     WHEN
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE='USD'
                     THEN
                       'Atlanta, GA 31193-6615'
                     when
                       houft.Bu_name ='CA Parking Solutions'
                       AND TRX.INVOICE_CURRENCY_CODE!='USD'
                     then
                       'Burnaby, BC V5G 4Y1'
                     END XX_REMIT_Address2
                   , RHD.RMA_External_doc
                   , RHD.HELPDESK_NUMBER
                   , RHD.RMA_Number
                   , RHD.RMA_REQUESTED_BY
                   , RHD.End_user
                   , RHD.T2_CONTACT
				   , NVL(SHIP_CONT.PARTY_NAME, SHIP_TO_SITE_CONT.PERSON_FIRST_NAME) SHIP_TO_FIRST_NAME
              FROM   ar_invoice_count_terms_v t_count
                   , ar_payment_schedules_all ps
                   , ra_terms t
                   , ra_cust_trx_types_all types
                   , ra_batch_sources_all batch
                   , ra_customer_trx_all trx
                   , hz_cust_accounts b_bill
                   , hz_parties b_bill_party
                   , hz_cust_acct_sites_all a_bill
                   , hz_party_sites a_bill_ps
                   , hz_locations a_bill_loc
                   , hz_parties b_ship_party
                   , hz_party_sites a_ship_ps
                   , hz_locations a_ship_loc
                   , ar_remit_to_locs_all a_remit
                   , hz_locations a_remit_loc
                   , hz_cust_site_uses_all u_bill
                   , hz_party_site_uses u_ship
                   , ar_lookups reason_lookup
                   , zx_party_tax_profile tax
                     -- , BANK_ACCOUNT_DETAILS BAD
                   , BANK_ACCOUNT_DFF BADFF
                   , fun_all_business_units_v houft
                   , SF_Header_DFF SHD
                   , RMA_Header_DFF RHD
                   , SHIP_TO_SITE_CONT
                   , SHIP_CONT
                     &P_DYNAMIC_FROM_CLAUSE
              WHERE
                     &P_DYNAMIC_WHERE_CLAUSE1 trx.cust_trx_type_seq_id = types.cust_trx_type_seq_id
              AND    trx.batch_source_seq_id = batch.batch_source_seq_id
              AND    trx.term_id = t.term_id (+)
              AND    reason_lookup.lookup_type (+) = 'CREDIT_MEMO_REASON'
              AND    reason_lookup.lookup_code (+) = trx.reason_code
              AND    nvl(trx.term_id, -1) = t_count.term_id
              AND    trx.bill_to_customer_id = b_bill.cust_account_id
              AND    b_bill.party_id = b_bill_party.party_id
              AND    trx.ship_to_party_id = b_ship_party.party_id (+)
              AND    trx.bill_to_site_use_id = u_bill.site_use_id
              AND    trx.ship_to_party_site_use_id = u_ship.party_site_use_id (+)
              AND    u_bill.cust_acct_site_id = a_bill.cust_acct_site_id (+)
              AND    a_bill.party_site_id = a_bill_ps.party_site_id (+)
              AND    a_bill_loc.location_id (+) = a_bill_ps.location_id
              AND    u_ship.party_site_id = a_ship_ps.party_site_id (+)
              AND    a_ship_loc.location_id (+) = a_ship_ps.location_id
              AND    trx.remit_to_address_seq_id = a_remit.address_loc_seq_id (+)
              AND    a_remit.location_id = a_remit_loc.location_id (+)
              AND    tax.party_id (+) = b_bill_party.party_id
              AND    tax.party_type_code (+) = 'THIRD_PARTY'
                     -- AND trx.attribute3= BAD.BANK_ACCOUNT_NUM(+)
              AND    TRX.INVOICE_CURRENCY_CODE= BADFF.Currency_Code(+)
              AND    HOUFT.Bu_name= BADFF.BU_Name(+)
              AND    TRX.ORG_ID = HOUFT.BU_ID
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHD.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = RHD.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHIP_TO_SITE_CONT.ORDER_NUMBER(+)
              AND    trx.INTERFACE_HEADER_ATTRIBUTE1 = SHIP_CONT.ORDER_NUMBER(+)
                     &P_DYNAMIC_ORDER_BY_CLAUSE ) main