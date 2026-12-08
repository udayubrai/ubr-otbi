-- ============================================================
-- REPORT  : Invoices Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, DOO_HEADERS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, PER_ALL_PEOPLE_F, PER_EMAIL_ADDRESSES, PER_USERS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_ACCOUNT_NO, :P_DELIVERY_NO, :P_FROM_SALES_ORDER, :P_ORG_ID, :P_SEND_TO_CUSTOMER, :P_TO_SALES_ORDER, :P_TRX_DATE_FROM, :P_TRX_DATE_TO, :P_TRX_NO_HIGH, :P_TRX_NO_LOW
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 81@2024-09-18_152818 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Contact as
  (
    SELECT
      ContactPersonParty.PERSON_FIRST_NAME
                                   , ContactPersonParty.PERSON_LAST_NAME
                                   , ContactPoint.CONTACT_POINT_TYPE
                                   , (DECODE(ContactPoint.CONTACT_POINT_TYPE
                                   , 'EMAIL', ContactPoint.EMAIL_ADDRESS
          , 'WEB'                  , ContactPoint.URL
            , 'PHONE'              , ContactPoint.RAW_PHONE_NUMBER
              , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
                , NULL)) AS CONTACT_POINT_VALUE
      , CustomerAccountContact.CUST_ACCT_SITE_ID
      ,HCSU.PRIMARY_FLAG
      ,HCA.ACCOUNT_NUMBER
      ,HCA.CUST_ACCOUNT_ID
    FROM
      HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
      , HZ_PARTIES ContactPersonParty
      ,HZ_CONTACT_POINTS ContactPoint
      , HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
    WHERE
      CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
    AND CustomerAccountContact.STATUS          = 'A'
    AND ContactPoint.OWNER_TABLE_NAME          = 'HZ_PARTIES'
    AND ContactPoint.RELATIONSHIP_ID IS NOT NULL
    AND CustomerAccountContact.RELATIONSHIP_ID   = ContactPoint.RELATIONSHIP_ID(            +)
    AND CustomerAccountContact.CONTACT_PERSON_ID = ContactPoint.OWNER_TABLE_ID(             +)
    AND HCAS.CUST_ACCT_SITE_ID                   = CustomerAccountContact.CUST_ACCT_SITE_ID(+)
    AND HCAS.CUST_ACCT_SITE_ID                   = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID                     = HCA.CUST_ACCOUNT_ID
      -- and HCA.ACCOUNT_NUMBER           ='<ACCOUNT_NUMBER>'
    AND NVL(HCSU.STATUS,'A')                  ='A'
    AND NVL(HCA.STATUS,'A')                   ='A'
    and HCSU.SITE_USE_CODE                    ='BILL_TO'
    and upper(ContactPoint.CONTACT_POINT_TYPE)='EMAIL'
    AND HCSU.PRIMARY_FLAG                     ='Y' )
--------------------------***BURSTING***---------------------------------------------------------------
SELECT
  ACCOUNT_NUMBER AS KEY
  ,
  CASE
  WHEN
    BUSINESS_UNIT= 'IFI'
  THEN
    'IFI Invoice'
  WHEN
    BUSINESS_UNIT='AICA'
  THEN
    'AIC Invoice'
  END             AS TEMPLATE

  , 'EN-US' LOCALE
  , 'PDF' OUTPUT_FORMAT
  , 'EMAIL' DEL_CHANNEL
  ,BILL_CUST_NAME||'_'||'SFC AR Invoice for ZATCA' OUTPUT_NAME
  ,
  CASE
  WHEN
    :P_SEND_TO_CUSTOMER ='Yes - Through Email'
  THEN
    email_address
  ELSE
    'user@example.com'
  END PARAMETER1
   ,CASE
  WHEN
    :P_SEND_TO_CUSTOMER ='Yes - Through Email'
  THEN
    SALESREP_Email_Address
  ELSE
    'user@example.com'
  END PARAMETER2  
  ,'BIPUBLISHER-REPORT@person' PARAMETER3
  ,'SFC AR Invoice for ZATCA'||' '||TRUNC(SYSDATE) PARAMETER4
  ,'Dear'||' '||PERSON_FIRST_NAME||' '||PERSON_LAST_NAME ||chr(10)||'Please find the attached invoices.'||chr(10)||'Regards,' PARAMETER5
  , 'TRUE' PARAMETER6
From
  (
    SELECT distinct
      x.INVOICE_CURRENCY_CODE Currency
        , X.PARTY_ID
        , VAT_GROUP_NUMBER
        , DECODE(X.ORG_ID
        ,0,NULL
          ,X.ORG_ID) ORG_ID
      ,
      -- DECODE(X.ORGANIZATION_ID,0,NULL,X.ORGANIZATION_ID)  ORGANIZATION_ID,
      DECODE(X.TRX_CLASS
        ,'X',NULL
          ,TRX_CLASS) TRX_CLASS
      , (
        CASE
        WHEN
          X.TRX_CLASS = 'INV'
        THEN
          NULL
        WHEN
          X.TRX_CLASS = 'CM'
        THEN
          'CREDIT NOTE' || CHR(10) || '????? ????'
        WHEN
          X.TRX_CLASS = 'DM'
        THEN
          'DEBIT NOTE' || CHR(10) || '????? ????'
        END) CF_TRX_CLASS_DESC
      , (
        CASE
        WHEN
          X.PREVIOUS_CUSTOMER_TRX_ID IS NOT NULL
          AND X.TRX_CLASS = 'CM'
        THEN
          (
            SELECT
              TRX_NUMBER
            FROM
              RA_CUSTOMER_TRX_ALL
            WHERE
              CUSTOMER_TRX_ID = X.PREVIOUS_CUSTOMER_TRX_ID
            and org_id        = x.org_id)
        ELSE
          NULL
        END) CF_ORIGINAL_INVOICE_NUMBER
      , (
        CASE
        WHEN
          X.BILL_TO_ADDR5 LIKE '%SA%'
        THEN
          NULL
        ELSE
          'EXPORT' || CHR(10) || '?????'
        END) CF_LOCAL_EXPORT
      , NVL(
      (
        select
          Purchase_order
        from
          RA_CUSTOMER_TRX_ALL
        where
          CUSTOMER_TRX_ID = x.cust_trx_id), (
        SELECT
          customer_po_number
        FROM
          doo_headers_all
        WHERE
          header_id = x.order_header_id) )CF_CUSTOMER_PO
      , 'x' CF_TRX_CLASS
      , UTL_RAW.CAST_TO_VARCHAR2( UTL_ENCODE.BASE64_ENCODE( '01' || TRIM(TO_CHAR(LENGTH('International Foods Industry Co'),'0X')) || RAWTOHEX(UTL_RAW.CAST_TO_RAW('International Foods Industry Co')) || '02' || TRIM(TO_CHAR(LENGTH('300739121600003'),'0X')) || RAWTOHEX(UTL_RAW.CAST_TO_RAW('300739121600003')) || '03' || TRIM(TO_CHAR(LENGTH('x.last_update_date'),'0X')) || RAWTOHEX(UTL_RAW.CAST_TO_RAW('x.last_update_date')) || '04' || TRIM(TO_CHAR(LENGTH(TRIM(TO_CHAR(x.excluding_vat,'99999999.99'))),'0X')) || RAWTOHEX(UTL_RAW.CAST_TO_RAW(TRIM(TO_CHAR(x.excluding_vat,'99999999.99')))) || '05' || TRIM(TO_CHAR(LENGTH(TRIM(TO_CHAR(x.vat_amt,'99999999.99'))),'0X')) || RAWTOHEX(UTL_RAW.CAST_TO_RAW(TRIM(TO_CHAR(x.vat_amt,'99999999.99')))) ) ) US
      , (
        select
          to_char(DUE_DATE,'yyyy-mm-dd')
        from
          ar_payment_schedules_all
        where
          CUSTOMER_TRX_ID = x.cust_trx_id) CF_DUE_DATE
        , DECODE(X.INVOICE_NO
        ,'X',NULL
          ,X.INVOICE_NO) INVOICE_NO
        , DECODE(X.CUST_NAME
        ,'X',NULL
          ,X.CUST_NAME) CUST_NAME
        , DECODE(X.ACCOUNT_NUMBER
        ,'X',NULL
          ,X.ACCOUNT_NUMBER) ACCOUNT_NUMBER
        , NULL CF_CUSTOMER_VAT_REG_NO
        , x.bill_site_use_id
        , X.INVOICE_DATE
        , DECODE(X.ORDER_NUMBER
        ,'X',NULL
          ,X.ORDER_NUMBER) ORDER_NUMBER
        , DECODE(X.ORDER_HEADER_ID
        ,0,NULL
          ,X.ORDER_HEADER_ID) ORDER_HEADER_ID
      , X.CUST_TRX_ID CUST_TRX_ID
      , X.SHIP_CUST_NAME SHIP_CUST_NAME
      , X.ORGANIZATION_NAME_PHONETIC SHIP_CUST_NAME_AR
      --, X.SHIP_TO_LOC SHIP_TO_LOC
        , X.SHIP_TO_ADDR1 SHIP_TO_ADDR1
        , X.SHIP_TO_AR_ADDR1 SHIP_TO_AR_ADDR1
        , X.SHIP_TO_ADDR2 SHIP_TO_ADDR2
        , X.SHIP_TO_AR_ADDR2 SHIP_TO_AR_ADDR2
        , X.SHIP_TO_ADDR3 SHIP_TO_ADDR3
        , X.SHIP_TO_ADDR4 SHIP_TO_ADDR4
        , X.SHIP_TO_ADDR5 SHIP_TO_ADDR5
        , DECODE(X.BILL_CUST_NAME
        ,'X',NULL
          ,X.BILL_CUST_NAME) BILL_CUST_NAME
      , X.PARTY_SITE_ID PARTY_SITE_ID
      , X.ORGANIZATION_NAME_PHONETIC BILL_CUST_NAME_AR
      , X.BILL_TO_LOC BILL_TO_LOC
      , X.BILL_TO_ADDR1 BILL_TO_ADDR1
      , X.BILL_TO_AR_ADDR1 BILL_TO_AR_ADDR1
      , X.BILL_TO_ADDR2 BILL_TO_ADDR2
      , X.BILL_TO_AR_ADDR2 BILL_TO_AR_ADDR2
      , X.BILL_TO_ADDR5 BILL_TO_ADDR5
      , X.DELIVERY_NO DELIVERY_NO
      , X.DELIVERY_DATE DELIVERY_DATE
      , X.SALESREP_NAME SALESREP_NAME
      , X.CUSTOMER_VAT_REG_NO CUSTOMER_VAT_REG_NO
      --, x.ship_site_use_id
      , x.ship_to_bill_site_use_id
      --, x.ship_to_location_id
      , x.bill_to_location_id
      , x.tax_rate
      ,
      case
      when
        DECODE(X.TAX_RATE
          ,NULL,0
            ,X.TAX_RATE)=0
      then
        'Reason: Export of goods.  ?????'
      else
        null
      end zero_rate_reason
      , ROUND(x.excluding_vat, 2) CS_TOT_EXCL_VAT
      , ROUND(x.vat_amt, 2) CS_VAT_TOTAL
      , ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2) CF_INVOICE_TOTAL
      , (
        CASE
        WHEN
          LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - LENGTH(REPLACE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), '.', '')) > 0
        THEN
          CASE
          WHEN
            LENGTH(ABS(ROUND(x.excluding_vat, 0) + ROUND(x.vat_amt, 0))) <= 6
          THEN
            TO_CHAR (TO_DATE (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Riyals'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Dollar'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END||' And ' || TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)) * 100 - TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0) * 100, 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Halalas'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Cent'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END
          WHEN
            LENGTH(TRUNC(ABS(ROUND(x.excluding_vat, 2)     + ROUND(x.vat_amt, 2)), 0)) >= 7
            AND LENGTH(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) <= 9
          THEN
            TO_CHAR (TO_DATE (SUBSTR(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), 1, LENGTH (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) - 6 ), 'J'), 'JSP') || ' MILLION ' || TO_CHAR (TO_DATE (SUBSTR(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), LENGTH (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) - 5 ), 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Riyals'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Dollar'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END||' And ' || TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)) * 100 - TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0) * 100, 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Halalas'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Cent'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END
          END
        WHEN
          LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - LENGTH(REPLACE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), '.', '')) = 0
        THEN
          CASE
          WHEN
            LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) <= 6
          THEN
            TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Riyals'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Dollar'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END
          WHEN
            LENGTH(ABS(ROUND(x.excluding_vat, 2)     + ROUND(x.vat_amt, 2))) >= 7
            AND LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) <= 9
          THEN
            TO_CHAR (TO_DATE (SUBSTR(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 1, LENGTH (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - 6 ), 'J'), 'JSP') || ' MILLION ' || TO_CHAR (TO_DATE (SUBSTR(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), LENGTH (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - 5 ), 'J'), 'JSP') || ' '||
            CASE
            WHEN
              x.INVOICE_CURRENCY_CODE = 'SAR'
            THEN
              'Riyals'
            WHEN
              x.INVOICE_CURRENCY_CODE ='USD'
            THEN
              'Dollar'
            ELSE
              x.INVOICE_CURRENCY_CODE
            END
          END
        END ) CF_NUMBER_TO_WORDS_EN
      ,:P_SEND_TO_CUSTOMER REPORT_TYPE
      ,x.PERSON_FIRST_NAME
      ,x.PERSON_LAST_NAME
      ,x.email_address    -----------
	  ,x.SALESREP_Email_Address
	  ,x.BUSINESS_UNIT 
      --  , (
      --    CASE
      --    WHEN
      --      LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - LENGTH(REPLACE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), '.', '')) > 0
      --    THEN
      --      CASE
      --      WHEN
      --        LENGTH(ABS(ROUND(x.excluding_vat, 0) + ROUND(x.vat_amt, 0))) <= 6
      --      THEN
      --        TO_CHAR (TO_DATE (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), 'J'), 'JSP') || ' Riyals And ' || TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)) * 100 - TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0) * 100, 'J'), 'JSP') || ' Halalas'
      --      WHEN
      --        LENGTH(TRUNC(ABS(ROUND(x.excluding_vat, 2)     + ROUND(x.vat_amt, 2)), 0)) >= 7
      --        AND LENGTH(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) <= 9
      --      THEN
      --        TO_CHAR (TO_DATE (SUBSTR(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), 1, LENGTH (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) - 6 ), 'J'), 'JSP') || ' MILLION ' || TO_CHAR (TO_DATE (SUBSTR(TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0), LENGTH (TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0)) - 5 ), 'J'), 'JSP') || ' Riyals And ' || TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)) * 100 - TRUNC(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 0) * 100, 'J'), 'JSP') || ' Halalas'
      --      END
      --    WHEN
      --      LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - LENGTH(REPLACE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), '.', '')) = 0
      --    THEN
      --      CASE
      --      WHEN
      --        LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) <= 6
      --      THEN
      --        TO_CHAR (TO_DATE (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 'J'), 'JSP') || ' Riyals'
      --      WHEN
      --        LENGTH(ABS(ROUND(x.excluding_vat, 2)     + ROUND(x.vat_amt, 2))) >= 7
      --        AND LENGTH(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) <= 9
      --      THEN
      --        TO_CHAR (TO_DATE (SUBSTR(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), 1, LENGTH (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - 6 ), 'J'), 'JSP') || ' MILLION ' || TO_CHAR (TO_DATE (SUBSTR(ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2)), LENGTH (ABS(ROUND(x.excluding_vat, 2) + ROUND(x.vat_amt, 2))) - 5 ), 'J'), 'JSP') || ' Riyals'
      --      END
      --    END ) CF_NUMBER_TO_WORDS_EN
      -----------
    FROM
      (
        SELECT
          HP.PARTY_ID
          , RCTA.ORG_ID
          ,
          -- MSIB.ORGANIZATION_ID,
          -- MSIB.INVENTORY_ITEM_ID,
          RCTA.TRX_NUMBER INVOICE_NO
          , rcta.last_update_date
          , HP.PARTY_NAME CUST_NAME
          , HCA.ACCOUNT_NUMBER
          , TO_CHAR(RCTA.TRX_DATE,'RRRR-MM-DD') INVOICE_DATE
          , (
            SELECT
              TYPE
            FROM
              RA_CUST_TRX_TYPES_ALL
            WHERE
              CUST_TRX_TYPE_seq_ID = RCTA.cust_TRX_TYPE_seq_ID) TRX_CLASS
          , (
            SELECT
              RCTL.INTERFACE_LINE_ATTRIBUTE1
            FROM
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'LINE'
            AND rownum             = 1) ORDER_NUMBER
          , RCTA.ATTRIBUTE10 ATTRIBUTE10
          , (
            SELECT
              HEADER_ID
            FROM
              doo_headers_all dha
              , --OE_ORDER_LINES_ALL OOLA
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'LINE'
            AND dha.order_number   = RCTL.sales_order
            AND dha.ORG_ID         = RCTL.ORG_ID
            AND dha.submitted_flag = 'Y'
            and rownum             =1 ) ORDER_HEADER_ID
          , RCTA.CUSTOMER_TRX_ID CUST_TRX_ID
          ,
          --------SHIP TO
          HP1.PARTY_NAME SHIP_CUST_NAME
          , hca.account_name ORGANIZATION_NAME_PHONETIC
          -- HP.ORGANIZATION_NAME_PHONETIC,
          --,HCS.LOCATION SHIP_TO_LOC
          , hl.location_id ship_to_location_id
          , HL.ADDRESS1 SHIP_TO_ADDR1
          ,
          --HCAS.ATTRIBUTE1 SHIP_TO_AR_ADDR1,
          hl.short_description SHIP_TO_AR_ADDR1
          , HL.ADDRESS2 SHIP_TO_ADDR2
          ,
          --HCAS.ATTRIBUTE2 SHIP_TO_AR_ADDR2,
          hl.description SHIP_TO_AR_ADDR2
            , HL.ADDRESS3 SHIP_TO_ADDR3
            , HL.ADDRESS4 SHIP_TO_ADDR4
            , DECODE (HL.CITY
            ,NULL, NULL
              ,HL.CITY || ', ')|| DECODE (HL.STATE
            ,NULL, HL.PROVINCE || ', '
              ,HL.STATE || ', ')|| DECODE (HL.POSTAL_CODE
            , NULL, NULL
              , HL.POSTAL_CODE || ', ')|| DECODE (HL.COUNTRY
            , NULL, NULL
              , HL.COUNTRY) SHIP_TO_ADDR5
          ,
          ----------BILL TO
          HP.PARTY_NAME BILL_CUST_NAME
          , HPS.PARTY_SITE_ID
          ,
          /*--- New Field added on 22/3/18 to fetch customer vat number from either account or site level---*/
          HCS1.LOCATION BILL_TO_LOC
          , hl1.location_id bill_to_location_id
          , HL1.ADDRESS1 BILL_TO_ADDR1
          ,
          --HCAS1.ATTRIBUTE1 BILL_TO_AR_ADDR1,
          hl.short_description BILL_TO_AR_ADDR1
          , HL1.ADDRESS1 BILL_TO_ADDR2
          ,
          --HCAS1.ATTRIBUTE1 BILL_TO_AR_ADDR2,
          hl.description BILL_TO_AR_ADDR2
            , DECODE (HL1.CITY
            ,NULL, NULL
              , HL1.CITY || ', ')|| DECODE (HL1.STATE
            , NULL, HL1.PROVINCE || ', '
              ,HL1.STATE || ', ')|| DECODE (HL1.POSTAL_CODE
            , NULL, NULL
              ,HL1.POSTAL_CODE || ', ' ) || DECODE (HL1.COUNTRY
            , NULL, NULL
              , HL1.COUNTRY) BILL_TO_ADDR5
          ,
          ------ DELIVERY DETAILS
          (
            SELECT
              RCTL.INTERFACE_LINE_ATTRIBUTE7
            FROM
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'LINE'
            AND rownum             = 1) DELIVERY_NO
          , TO_CHAR(
          /*(
          SELECT ACTUAL_SHIPMENT_DATE
          FROM OE_ORDER_LINES_ALL OOLA
          WHERE OOLA.LINE_ID = RCTL.INTERFACE_LINE_ATTRIBUTE6
          AND OOLA.ORG_ID = RCTL.ORG_ID
          )*/
          SYSDATE, 'RRRR-MM-DD' ) DELIVERY_DATE
          , (
            SELECT Distinct
              JRR.party_name ASE_NAME
            FROM
              --HZ_CUST_SITE_USES_ALL HCSUA,
              JTF_RS_SALESREPS JRS
              , HZ_PARTIES JRR --JTF.JTF_RS_RESOURCE_EXTNS_TL JRR
            WHERE
              RCTA.PRIMARY_RESOURCE_SALESREP_ID = JRS.resource_SALESREP_ID
            AND JRS.RESOURCE_ID                 = JRR.party_id
              --AND JRR.LANGUAGE = 'US'
              --AND SITE_USE_ID = HCS1.SITE_USE_ID
            AND JRS.STATUS = 'A' ) SALESREP_NAME
			,(
        SELECT Distinct
          PEA.EMAIL_ADDRESS
        FROM
          --HZ_CUST_SITE_USES_ALL HCSUA,
          JTF_RS_SALESREPS JRS
          , HZ_PARTIES JRR --JTF.JTF_RS_RESOURCE_EXTNS_TL JRR
		  ,Per_users PU
		  ,Per_all_people_f PAPF
		  ,PER_EMAIL_ADDRESSES PEA
        WHERE
          RCTA.PRIMARY_RESOURCE_SALESREP_ID = JRS.resource_SALESREP_ID
        AND JRS.RESOURCE_ID                 = JRR.party_id
		AND JRR.USER_GUID = PU.User_GUID
		AND PU.Person_id = PAPF.Person_id
		AND SYSDATE BETWEEN PAPF.EFFECTIVE_START_DATE AND PAPF.EFFECTIVE_END_DATE
		AND PAPF.Primary_email_id=PEA.EMAIL_ADDRESS_ID
          --AND JRR.LANGUAGE = 'US'
          --AND SITE_USE_ID = HCS1.SITE_USE_ID
        AND JRS.STATUS = 'A' ) SALESREP_Email_Address
          , ' ' CUSTOMER_VAT_REG_NO
          ,
          --HP.ATTRIBUTE10 VAT_GROUP_NUMBER, --commented for Fusion
          ptp.rep_registration_number VAT_GROUP_NUMBER
          , --added for Fusion
          RCTA.PREVIOUS_CUSTOMER_TRX_ID
          , HCS1.site_use_id bill_site_use_id
          --, hcs.site_use_id ship_site_use_id
          , hcs.bill_to_site_use_id ship_to_bill_site_use_id
          , (
            SELECT
              SUM(
                (
                  CASE
                  WHEN
                    (
                      SELECT
                        TYPE
                      FROM
                        RA_CUST_TRX_TYPES_ALL
                      WHERE
                        CUST_TRX_TYPE_seq_ID = RCTA.cust_TRX_TYPE_seq_ID) IN ('INV'
                                                                             ,'DM')
                  THEN
                    (RCTL.QUANTITY_INVOICED * RCTL.UNIT_SELLING_PRICE)
                  WHEN
                    (
                      SELECT
                        TYPE
                      FROM
                        RA_CUST_TRX_TYPES_ALL
                      WHERE
                        CUST_TRX_TYPE_seq_ID = RCTA.cust_TRX_TYPE_seq_ID) = 'CM'
                  THEN
                    (nvl(RCTL.QUANTITY_CREDITED, RCTL.QUANTITY_INVOICED) * RCTL.UNIT_SELLING_PRICE)
                    --(RCTL.QUANTITY_CREDITED * RCTL.UNIT_SELLING_PRICE)
                  END) )
            FROM
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'LINE' ) excluding_vat
          , (
            SELECT
              sum(NVL(RCTL.TAX_RECOVERABLE,0))
            FROM
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'LINE' ) vat_amt
          , (
            SELECT
              RCTL.tax_rate
            FROM
              RA_CUSTOMER_TRX_LINES_ALL RCTL
            WHERE
              RCTL.CUSTOMER_TRX_ID = RCTA.CUSTOMER_TRX_ID
            AND RCTL.LINE_TYPE     = 'TAX'
            AND rownum             = 1) tax_rate
          ,INVOICE_CURRENCY_CODE
          ,CON.PERSON_FIRST_NAME
          ,CON.PERSON_LAST_NAME
          ,CON.CONTACT_POINT_VALUE email_address
		  , houft.Bu_name BUSINESS_UNIT
        FROM
          RA_CUSTOMER_TRX_ALL RCTA
          , HZ_PARTIES HP
          , HZ_CUST_ACCOUNTS HCA
          , zx_party_tax_profile ptp
          , --------------------
          HZ_CUST_SITE_USES_ALL HCS
          , HZ_CUST_ACCT_SITES_ALL HCAS
          , HZ_LOCATIONS HL
          , HZ_PARTY_SITES HPS
          , hz_party_site_uses hpsu
          , --added for Fusion
          HZ_PARTIES HP1
          , HZ_CUST_ACCOUNTS HCA1
          , --------------------
          HZ_CUST_SITE_USES_ALL HCS1
          , HZ_CUST_ACCT_SITES_ALL HCAS1
          , HZ_LOCATIONS HL1
          , HZ_PARTY_SITES HPS1
          , HZ_PARTIES HP2
          , HZ_CUST_ACCOUNTS HCA2
          ,Contact CON
		  , fun_all_business_units_v houft
        WHERE
          1             = 1
		  AND RCTA.ORG_ID = houft.BU_ID
        AND RCTA.ORG_ID = :P_ORG_ID
          --AND RCTA.SOLD_TO_CUSTOMER_ID = HCA.CUST_ACCOUNT_ID --commented for Fusion
        AND rcta.sold_to_party_id = hp.party_id --added for Fusion
        AND HCA.PARTY_ID          = HP.PARTY_ID
        AND hp.party_id           = ptp.party_id (+) ----------------------------------------------
          --AND RCTA.SHIP_TO_CUSTOMER_ID = HCA1.CUST_ACCOUNT_ID(+) --commented for Fusion
        AND RCTA.ship_to_party_id                   = HP1.PARTY_ID(+) --added for Fusion
        AND HCA1.PARTY_ID(                       +) = HP1.PARTY_ID
          --AND RCTA.SHIP_TO_SITE_USE_ID = HCS.SITE_USE_ID(+) --commented for Fusion
        AND rcta.ship_to_party_site_use_id                               = hpsu.party_site_use_id(                     +) --added for Fusion
        AND hpsu.party_site_id                                           = hps.party_site_id (                         +) --added for Fusion
        AND HCS.CUST_ACCT_SITE_ID                                        = HCAS.CUST_ACCT_SITE_ID (                    +)
        AND hcs.bill_to_site_use_id (                                                    +) = rcta.bill_to_site_use_id --added for Fusion
        AND HCAS.PARTY_SITE_ID (                                                         +) = HPS.PARTY_SITE_ID
        AND HPS.LOCATION_ID                                              =HL.LOCATION_ID(+) ---------------------------------
        AND RCTA.BILL_TO_CUSTOMER_ID                                     = HCA2.CUST_ACCOUNT_ID
        AND HCA2.PARTY_ID                                                = HP2.PARTY_ID
        AND RCTA.BILL_TO_SITE_USE_ID                                     = HCS1.SITE_USE_ID
        AND HCS1.CUST_ACCT_SITE_ID                                       = HCAS1.CUST_ACCT_SITE_ID
        AND RCTA.BILL_TO_SITE_USE_ID                                     = HCS1.SITE_USE_ID
        AND HCS1.CUST_ACCT_SITE_ID                                       = HCAS1.CUST_ACCT_SITE_ID
        AND HCAS1.PARTY_SITE_ID                                          = HPS1.PARTY_SITE_ID
        AND HPS1.LOCATION_ID                                             = HL1.LOCATION_ID
        AND RCTA.BILL_TO_CUSTOMER_ID                                     = CON.CUST_ACCOUNT_ID(+)
        AND (
            trunc(RCTA.TRX_DATE) BETWEEN NVL (:P_TRX_DATE_FROM,TRUNC (RCTA.TRX_DATE))
          AND NVL(:P_TRX_DATE_TO, TRUNC (RCTA.TRX_DATE)) )
        AND (
            RCTA.TRX_NUMBER BETWEEN NVL(:P_TRX_NO_LOW,RCTA.TRX_NUMBER)
          AND NVL(:P_TRX_NO_HIGH,RCTA.TRX_NUMBER))
          /* AND (
          :P_TRX_NO_LOW     = 'Select Invoice'
          and RCTA.TRX_NUMBER LIKE '%'
          OR (
          :P_TRX_NO_LOW     <> 'Select Invoice'
          AND RCTA.TRX_NUMBER >= :P_TRX_NO_LOW))
          AND (
          :P_TRX_NO_HIGH    = 'Select Invoice'
          and RCTA.TRX_NUMBER LIKE '%'
          OR (
          :P_TRX_NO_HIGH    <> 'Select Invoice'
          AND RCTA.TRX_NUMBER <= :P_TRX_NO_HIGH)) ) */
          -- AND HP.PARTY_NAME = nvl(:P_ACCOUNT_NO,HP.PARTY_NAME)
        AND (
            (
              HCA.ACCOUNT_NUMBER) IN (:P_ACCOUNT_NO)
          OR COALESCE(:P_ACCOUNT_NO, NULL) IS NULL ) ) X
      --WHERE x.cust_trx_id = 5021
    WHERE
      1=1
    AND (
        (
          X.DELIVERY_NO) IN (:P_DELIVERY_NO)
      OR COALESCE(:P_DELIVERY_NO, NULL) IS NULL )
    AND (
        (
          X.ORDER_NUMBER BETWEEN NVL (:P_FROM_SALES_ORDER,X.ORDER_NUMBER)
        AND NVL(:P_TO_SALES_ORDER, X.ORDER_NUMBER) )
      or(
          (
            :P_FROM_SALES_ORDER is null
          and :P_TO_SALES_ORDER is null)
        and (
            X.ORDER_NUMBER is null
          or X.ORDER_NUMBER is not null ))))