-- ============================================================
-- REPORT  : Payments Tax (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : AP_TERMS_TL, FND_LOOKUP_VALUES_TL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, HZ_PARTIES, IBY_EXT_PARTY_PMT_MTHDS, IBY_EXTERNAL_PAYEES_ALL, IBY_PAYMENT_METHODS_TL, PER_USERS, PO_DET, PO_HEADERS_ALL, PO_LINES_ALL, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_SITE_ASSIGNMENTS_ALL_M, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, POZ_SUPPLIERS_PII, POZ_SUPPLIERS_V, ZX_PARTY_TAX_PROFILE
-- PARAMS  : :P_VENDOR_NAME, :P_VENDOR_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 810.sql (last saved 2025-07-28)
-- FAMILY  : F333 (variant)
-- TAGS    : payments, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_DET AS
  (
    select
      *
    from
      (
        SELECT
          PHA.VENDOR_ID       AS VENDOR_ID
          ,PHA.VENDOR_SITE_ID AS VENDOR_SITE_ID
          ,PHA.SEGMENT1       AS PO_NUM
          ,PHA.CREATION_DATE  AS CREATION_DATE
          -- ,FABUV.BU_NAME AS PROC_BU
          ,ROW_NUMBER() OVER
                             (
                               PARTITION BY PHA.VENDOR_ID
                               ORDER BY PHA.CREATION_DATE DESC
                             )
          row_num
        FROM
          PO_HEADERS_ALL PHA
          ,PO_LINES_ALL PLA
          , FUN_ALL_BUSINESS_UNITS_V FABUV
        WHERE
          PHA.PO_HEADER_ID=PLA.PO_HEADER_ID
        AND PHA.PRC_BU_ID = FABUV.BU_ID)
    where
      row_num=1)
  ,Contact_user as
  (
    SELECT
      -- UserRoles.USER_ROLE_ID
      Party.PARTY_ID   AS PARTY_ID1
      , Users.PARTY_ID AS PARTY_ID
      , Users.USER_ID  AS USER_ID2
      , Users.USERNAME
    FROM
      PER_USERS Users
      -- , POZ_SUPP_ROLE_ASSIGNMENTS_V UserRoles
      , HZ_PARTIES Party
    WHERE
      1=1
      -- Users.USER_ID    = UserRoles.USER_ID(+)
    AND Users.PARTY_ID = Party.PARTY_ID( +) )
SELECT
  -- CU.* PSV.VENDOR_NAME         AS VENDOR_NAME
  , PSV.SEGMENT1                  AS VENDOR_NUMBER
  , PSV.VENDOR_TYPE_LOOKUP_CODE   AS VENDOR_TYPE_LOOKUP_CODE
  , PSSM.Vendor_site_code         AS SITE_NAME
  , PSAV.COUNTRY                  AS COUNTRY_CODE
  , PSAV.ADDRESS1                 AS Address_Line1
  , PSAV.ADDRESS2                 AS Address_Line2
  , PSAV.ADDRESS3                 AS Address_Line3
  , PSAV.CITY                     AS City
  , nvl(PSAV.STATE,PSAV.PROVINCE) AS State
  , PSAV.POSTAL_CODE              AS POSTAL_CODE
  , PSAV.PROVINCE                 AS PROVINCE
  ,TERMS.NAME                     AS PAYMENT_TERMS
  ,PSV.creation_date              AS SUPPLIER_CREATED_ON
  ,PSV.last_update_date           AS SUPPLIER_LAST_UPDATED_ON
  , PSV.created_by                AS SUPPLIER_CREATED_BY
  , PSV.last_updated_by           AS SUPPLIER_LAST_UPDATED_BY
  ,PSV.END_DATE_ACTIVE            AS HEADER_END_DATE_ACTIVE
  ,PSSM.INACTIVE_DATE             AS SITE_END_DATE_ACTIVE
  ,Territory.TERRITORY_SHORT_NAME AS COUNTRY
  ,PSP.INCOME_TAX_ID              AS TAXPAYER_ID
  ,ZPTP.REP_REGISTRATION_NUMBER   AS TAX_REGISTRATION_NUMBER
  -- ,PSV.ALLOW_AWT_FLAG                 AS WITHHOLDING_TAX
  ,PSV.ONE_TIME_FLAG   AS ONE_TIME_FLAG
  ,BU.BU_NAME          AS PROC_BU
  ,PSV.VENDOR_NAME_ALT AS VENDOR_NAME_ALT
  ,NULL                AS ADDRESS_LINES_ALT
  -- ,NULL                               AS SALES_TAX_STATUS
  ,NULL                               AS PURPOSE1
  ,NULL                               AS PURPOSE2
  ,NULL                               AS PURPOSE3
  ,ZPTP.TAX_CLASSIFICATION_CODE       AS TAX_CLASSIFICATION
  ,PSSM.AUTO_TAX_CALC_FLAG            AS AUTOCALCULATE_TAX_FLAG
  ,PSSM.OFFSET_TAX_FLAG               AS ALLOW_OFFSET_TAXES_FLAG
  ,NULL                               AS SET_INV_VAL_AS_TAX_INCLUSIVE
  ,PSSM.ENFORCE_SHIP_TO_LOCATION_CODE AS ENFORCE_SHIP_TO_LOC
  ,PSSM.DAYS_EARLY_RECEIPT_ALLOWED    AS DAYS_EARLY_RCPT_ALLOWED
  ,PSSM.DAYS_LATE_RECEIPT_ALLOWED     AS DAYS_LATE_RCPT_ALLOWED
  ,PSSM.MATCH_OPTION                  AS MATCH_OPTION
  ,PSSM.QTY_RCV_TOLERANCE             AS QTY_RECEIVE_TOLERANCE
  ,PSSM.QTY_RCV_EXCEPTION_CODE        AS QTY_RECEIVE_EXCEPTION
  ,PSSM.RECEIPT_DAYS_EXCEPTION_CODE   AS RECEIPT_DATE_EXCEPTION
  ,NULL                               AS SHIP_VIA
  ,PO.PO_NUM                          AS LAST_PO_NUM
  ,PO.CREATION_DATE                   AS LAST_PO_DATE
  ,FLV.MEANING                        AS ROUNDING_RULE
  ,(
    SELECT
      SEGMENT1 ||'-'||SEGMENT2 ||'-'||SEGMENT3||'-'||SEGMENT4 ||'-'||SEGMENT5||'-'||SEGMENT6||'-'||SEGMENT7
    FROM
      GL_CODE_COMBINATIONS
    WHERE
      CODE_COMBINATION_ID =PSAA.ACCTS_PAY_CODE_COMBINATION_ID)AS LIABILITY_ACCOUNT
  , (
    SELECT distinct
      (
        SELECT DISTINCT
          PAYMENT_METHOD_NAME
        FROM
          iby_payment_methods_tl
        WHERE
          PAYMENT_METHOD_CODE=ppm.payment_method_code
		  and ROWNUM=1) " Payment Method"
    FROM
      POZ_SUPPLIERS sup
      , POZ_SUPPLIER_SITES_V ss
      , IBY_EXTERNAL_PAYEES_ALL epa -- IBY_EXTERNAL_PAYEES_ALL
      , IBY_EXT_PARTY_PMT_MTHDS ppm
    WHERE
      sup.end_date_active IS NULL
    AND ppm.inactive_date IS NULL
    AND PPM.PRIMARY_FLAG  ='Y'
    AND sup.vendor_id     = ss.vendor_id
    and sup.vendor_id     =psv.vendor_id
    AND ss.vendor_site_id = epa.supplier_site_id
    and ss.vendor_site_id = PSSM.vendor_site_id
    AND epa.inactive_date IS NULL
    AND epa.ext_payee_id = ppm.ext_pmt_party_id
    and epa.ext_payee_id =IEPA.ext_payee_id
    AND ss.inactive_date IS NULL ) AS PAYMENT_METHOD
  , PSAV.PARTY_SITE_NAME ADDRESS_NAME
  -- ,PO.PROC_BU AS PROC_BU
  , PSSM.PAY_SITE_FLAG
  , PSSM.PRIMARY_PAY_SITE_FLAG
  , PSSM.PURCHASING_SITE_FLAG
  , PSSM.RFQ_ONLY_SITE_FLAG
  , (
    CASE
    WHEN
      NVL(PSSM.INACTIVE_DATE,SYSDATE+1) > SYSDATE
    THEN
      'ACTIVE'
    ELSE
      'INACTIVE'
    END)             AS SUPPLIER_SITE_STATUS
  , ClientBu.BU_NAME AS ClientBu
  , BillToBu.BU_NAME AS BillToBu
  ,PSAV.ADDRESS_PURPOSE_RFQ_OR_BIDDING RFQ_OR_BIDDING
  ,PSAV.ADDRESS_PURPOSE_ORDERING ORDERING
  ,PSAV.ADDRESS_PURPOSE_REMIT_TO REMIT_TO
  ,PSC.NAME          AS CONCATENATED_NAMES
  ,PSC.EMAIL_ADDRESS AS EMAIL
  ,PSC.STATUS        AS STATUS
  ,CU.USERNAME       AS USER_NAME1
FROM
  POZ_SUPPLIERS_V PSV
  ,poz_supplier_sites_all_m PSSM
  ,POZ_SUPPLIER_ADDRESS_V PSAV
  ,AP_TERMS_TL TERMS
  ,FND_TERRITORIES_VL Territory
  ,ZX_PARTY_TAX_PROFILE ZPTP
  ,POZ_SUPPLIERS_PII PSP
  ,FND_LOOKUP_VALUES_TL FLV
  , POZ_SITE_ASSIGNMENTS_ALL_M PSAA
  , IBY_EXTERNAL_PAYEES_ALL IEPA
  , FUN_ALL_BUSINESS_UNITS_V BU
  ,PO_DET PO
  ,POZ_SITE_ASSIGNMENTS_ALL_M PSAM
  , FUN_ALL_BUSINESS_UNITS_V BillToBu
  , FUN_ALL_BUSINESS_UNITS_V ClientBu
  ,POZ_ALL_SUPPLIER_CONTACTS_V PSC
  ,Contact_user CU
WHERE
  1 =1
  -- AND PSV.SEGMENT1     ='19023431'
AND PSSM.VENDOR_ID (                                                     +)                      = PSV.VENDOR_ID
AND PSSM.LOCATION_ID                         =PSAV.LOCATION_ID(                               +)
AND PSSM.TERMS_ID                            =TERMS.TERM_ID(                                  +)
AND TERMS.LANGUAGE(                                                      +)='US'
and PSAV.COUNTRY                             = Territory.TERRITORY_CODE( +)
AND PSV.VENDOR_ID                            =PSP.VENDOR_ID(             +)
and PSV.PARTY_ID                             = ZPTP.PARTY_ID(            +)
  -- AND ZPTP.PARTY_TYPE_CODE(                        +)='THIRD_PARTY'
AND FLV.LOOKUP_CODE(+)= ZPTP.ROUNDING_RULE_CODE
AND (
    FLV.LOOKUP_TYPE ='ZX_ROUNDING_RULE'
  OR FLV.LOOKUP_TYPE IS NULL)
AND FLV.SOURCE_LANG(                                                                +)                                                 ='US'
AND PSSM.VENDOR_SITE_ID                                                =PSAA.VENDOR_SITE_ID(                                       +)
AND PSSM.VENDOR_SITE_ID                                                = IEPA.SUPPLIER_SITE_ID(                                    +)
AND PSV.VENDOR_ID                                                      = PO.VENDOR_ID (                                            +)
AND PSSM.VENDOR_SITE_ID                                                =PO.VENDOR_SITE_ID (                                        +)
and PSSM.PRC_BU_ID                                                     = BU.BU_ID(                                                 +)
and PSAM.vendor_site_id(                                                            +)                     =PSSM.vendor_site_id
AND PSAM.BILL_TO_BU_ID                                                 = BillToBu.BU_ID(                +)
AND PSAM.BU_ID                                                         = ClientBu.BU_ID(                +)
AND PSC.SUP_PARTY_ID(                                                               +) = PSV.PARTY_ID
AND PSC.PER_PARTY_ID                                                   =CU.PARTY_ID(+)
AND (
    PSV.SEGMENT1 IN (:P_VENDOR_NUMBER)
  OR COALESCE(:P_VENDOR_NUMBER, NULL) IS NULL )
AND (
    PSV.VENDOR_NAME IN (:P_VENDOR_NAME)
  OR COALESCE(:P_VENDOR_NAME, NULL) IS NULL )