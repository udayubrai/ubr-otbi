-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TERMS_TL, FND_LOOKUP_VALUES_VL, GL_CODE_COMBINATIONS, GL_LEDGER_NORM_SEG_VALS, HR_ALL_ORGANIZATION_UNITS, IBY_EXT_PARTY_PMT_MTHDS, IBY_EXTERNAL_PAYEES_ALL, IBY_PAYMENT_METHODS_TL, PER_PERSON_NAMES_F, PER_USERS, POZ_APPROVAL_HISTORY, POZ_SITE_ASSIGNMENTS_ALL_M, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS, :P_LEGAL_ENTITY_NAME, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 2.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:Vendors Needing Approval Report/Vendors Needing Approval DM
DataSetName: Main
Purpose: This Report lists Suppliers created by Business Unit/Legal Entity over a range of dates with Approval Status.
******************************************************************************************
Change History:
** Ver   Date            Author                 Description
** 1     23/10/26        FAIS Accelerate        Initial Version 1.0
** 2     11/11/26        Uday                   Updated LE, Lib_Acc, Approval with clause
** 2     11/11/26        Uday                   Updated the parameter for multiselect option
** 3     12/11/26        Uday                   Liability account from site assignment (7 segs); Default payment method via IBY_EXTERNAL_PAYEES_ALL
** 4     12/11/26        Uday                   Added BUSINESS_RELATIONSHIP
** 4     16/11/26        Uday                   Approver based on action code
******************************************************************************************
*/
WITH LEGAL_ENTITY AS
     (
            SELECT
                   GL_LEDGER_NORM_SEG_VALS.SEGMENT_VALUE AS COMPANY_SEGMENT_VALUE
                 , XLE_ENTITY_PROFILES.NAME AS LEGAL_ENTITY_NAME
                 , GL_LEDGER_NORM_SEG_VALS.SEGMENT_TYPE_CODE
            FROM   GL_LEDGER_NORM_SEG_VALS
                 , XLE_ENTITY_PROFILES
            WHERE  XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID = GL_LEDGER_NORM_SEG_VALS.LEGAL_ENTITY_ID
            AND    GL_LEDGER_NORM_SEG_VALS.SEGMENT_TYPE_CODE = 'B'
            AND    (
                     GL_LEDGER_NORM_SEG_VALS.END_DATE IS NULL
                     OR GL_LEDGER_NORM_SEG_VALS.END_DATE > TRUNC(SYSDATE)) )
   , LIABILITY_ACCOUNT AS
     (
       -- Liability Distribution from Supplier Site > Site Assignments
       SELECT
              SA.VENDOR_SITE_ID
            , SA.BU_ID
            , GCC.SEGMENT1
              ||'-'
              ||GCC.SEGMENT2
              ||'-'
              ||GCC.SEGMENT3
              ||'-'
              ||GCC.SEGMENT4
              ||'-'
              ||GCC.SEGMENT5
              ||'-'
              ||GCC.SEGMENT6
              ||'-'
              ||GCC.SEGMENT7 AS DEFAULT_PAYABLES_ACCOUNT
       FROM   POZ_SITE_ASSIGNMENTS_ALL_M SA
            , GL_CODE_COMBINATIONS GCC
       WHERE  GCC.CODE_COMBINATION_ID = SA.ACCTS_PAY_CODE_COMBINATION_ID
       -- AND    UPPER(SA.STATUS) = 'ACTIVE'
     )
   , PAYMENT_METHOD AS
     (
       -- Default (primary) payment method at supplier site level
       SELECT
              IEP.SUPPLIER_SITE_ID AS VENDOR_SITE_ID
            , IEP.PAYEE_PARTY_ID
            , IPM.PAYMENT_METHOD_CODE
            , IPMT.PAYMENT_METHOD_NAME
       FROM   IBY_EXTERNAL_PAYEES_ALL IEP
            , IBY_EXT_PARTY_PMT_MTHDS IPM
            , IBY_PAYMENT_METHODS_TL IPMT
       WHERE  IEP.EXT_PAYEE_ID = IPM.EXT_PMT_PARTY_ID
       AND    IEP.PAYMENT_FUNCTION = 'PAYABLES_DISB'
       AND    IPM.PRIMARY_FLAG = 'Y'
       AND    (
                IPM.INACTIVE_DATE IS NULL
                OR IPM.INACTIVE_DATE > TRUNC(SYSDATE))
       AND    IPMT.PAYMENT_METHOD_CODE = IPM.PAYMENT_METHOD_CODE
       AND    IPMT.LANGUAGE = 'US' )
   , APPROVAL AS
     (
            SELECT
                   VENDOR_ID
                 , ACTION_CODE
                 , APPROVER
                 , APPROVER_COMMENTS
            FROM   (
                          SELECT
                                 POZ_APPROVAL_HISTORY.VENDOR_ID
                               , POZ_APPROVAL_HISTORY.ACTION_CODE
                               ,
                                 CASE
                                 WHEN
                                   POZ_APPROVAL_HISTORY.ACTION_CODE NOT IN ('SUBMIT','APPROVE')
                                 THEN
                                   NULL
                                 ELSE
                                   NVL( PU.USERNAME
                                   ||'-'
                                   ||ppnf.DISPLAY_NAME, 'Worklow System')
                                 END AS APPROVER
                               , POZ_APPROVAL_HISTORY.ADDITIONAL_INFO AS APPROVER_COMMENTS
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY POZ_APPROVAL_HISTORY.VENDOR_ID
                                                     ORDER BY POZ_APPROVAL_HISTORY.CREATION_DATE DESC
                                                   )
                                 AS RN
                          FROM   POZ_APPROVAL_HISTORY
                               , per_person_names_f ppnf
                               , per_users PU
                          WHERE  POZ_APPROVAL_HISTORY.performer_id = ppnf.person_id(+)
                          AND    PU.person_id = ppnf.person_id(+)
                          AND    PPNF.name_type='GLOBAL' )
            WHERE  RN = 1 )
   , BUSINESS_RELATIONSHIP_LOOKUP AS
     (
            SELECT
                   FLV.MEANING
                 , FLV.LOOKUP_CODE
            FROM   fnd_lookup_values_vl FLV
            WHERE  FLV.LOOKUP_TYPE = 'ORA_POZ_BUSINESS_RELATIONSHIP' )
   , Person_details AS
     (
            SELECT
                   PU.USERNAME
                 , PU.PERSON_ID
                 , ppnf.DISPLAY_NAME
            FROM   per_users PU
                 , PER_PERSON_NAMES_F PPNF
            WHERE  PPNF.NAME_TYPE='GLOBAL'
            AND    PPNF.PERSON_ID= PU.PERSON_ID )
SELECT
         PSV.VENDOR_NAME AS SUPPLIER_NAME
       , LEGAL_ENTITY.LEGAL_ENTITY_NAME AS LEGAL_ENTITY_NAME
       , PSV.VENDOR_NAME_ALT AS LEGAL_NAME
       , PSV.VENDOR_TYPE_LOOKUP_CODE AS SUPPLIER_TYPE_CODE
       , AP_TERMS_TL.NAME AS PAYMENT_TERMS
       , PAYMENT_METHOD.PAYMENT_METHOD_NAME AS DEFAULT_PAYMENT_METHOD
       , LIABILITY_ACCOUNT.DEFAULT_PAYABLES_ACCOUNT AS DEFAULT_PAYABLES_ACCOUNT
       , PSV.CREATION_DATE AS DATE_CREATED
       , PSV.Last_update_DATE AS DATE_Updated
       , PSV.CREATED_BY
         ||'-'
         ||PD.DISPLAY_NAME AS SUPPLIER_CREATED_BY
       , APPROVAL.ACTION_CODE AS APPROVAL_STATUS
       , APPROVAL.APPROVER AS APPROVER
       , APPROVAL.APPROVER_COMMENTS AS APPROVER_COMMENTS
       , PSV.ATTRIBUTE7 AS SUBSIDIARY_ID
       , PSV.ATTRIBUTE6 AS COA_COM_SEG_VAL
       , HR_ALL_ORGANIZATION_UNITS.NAME AS BUSINESS_UNIT_NAME
       , PSV.SEGMENT1
       , BRL.MEANING BUSINESS_RELATIONSHIP
FROM     POZ_SUPPLIERS_V PSV
       , POZ_SUPPLIER_SITES_ALL_M
       , AP_TERMS_TL
       , PAYMENT_METHOD
       , APPROVAL
       , HR_ALL_ORGANIZATION_UNITS
       , LEGAL_ENTITY
       , LIABILITY_ACCOUNT
       , BUSINESS_RELATIONSHIP_LOOKUP BRL
       , Person_details PD
WHERE
         -- Outer join conditions
         PSV.VENDOR_ID = POZ_SUPPLIER_SITES_ALL_M.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PAY_SITE_FLAG (+)= 'Y'
AND      POZ_SUPPLIER_SITES_ALL_M.TERMS_ID = AP_TERMS_TL.TERM_ID (+)
AND      AP_TERMS_TL.LANGUAGE (+) = 'US'
AND      POZ_SUPPLIER_SITES_ALL_M.VENDOR_SITE_ID = PAYMENT_METHOD.VENDOR_SITE_ID (+)
AND      PSV.VENDOR_ID = APPROVAL.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID = HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID (+)
AND      PSV.ATTRIBUTE6 = LEGAL_ENTITY.COMPANY_SEGMENT_VALUE (+)
AND      POZ_SUPPLIER_SITES_ALL_M.VENDOR_SITE_ID = LIABILITY_ACCOUNT.VENDOR_SITE_ID (+)
AND      PSV.BUSINESS_RELATIONSHIP= BRL.LOOKUP_CODE(+)
AND      PSV.CREATED_BY= PD.USERNAME(+)
         -- Filters
AND      (
           :P_SUPPLIER_CREATION_FROM_DATE IS NULL
           OR PSV.CREATION_DATE >= :P_SUPPLIER_CREATION_FROM_DATE)
AND      (
           :P_SUPPLIER_CREATION_TO_DATE IS NULL
           OR PSV.CREATION_DATE <= :P_SUPPLIER_CREATION_TO_DATE)
AND      (
           PSV.VENDOR_NAME IN (:P_SUPPLIER_NAME)
           OR COALESCE(:P_SUPPLIER_NAME,NULL) IS NULL)
AND      (
           PSV.SEGMENT1 IN (:P_SUPPLIER_NUMBER)
           OR COALESCE(:P_SUPPLIER_NUMBER,NULL) IS NULL)
AND      (
           PSV.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE)
           OR COALESCE(:P_SUPPLIER_TYPE,NULL) IS NULL)
AND      (
           APPROVAL.ACTION_CODE IN (:P_APPROVAL_STATUS)
           OR COALESCE(:P_APPROVAL_STATUS,NULL) IS NULL)
AND      (
           PSV.ATTRIBUTE7 IN (:P_SUBSIDIARY_NAME)
           OR COALESCE(:P_SUBSIDIARY_NAME,NULL) IS NULL)
AND      (
           PAYMENT_METHOD.PAYMENT_METHOD_CODE IN (:P_PAYMENT_METHOD)
           OR COALESCE(:P_PAYMENT_METHOD,NULL) IS NULL)
AND      (
           PSV.CREATED_BY IN (:P_SUPPLIER_CREATED_BY_NAME)
           OR COALESCE(:P_SUPPLIER_CREATED_BY_NAME,NULL) IS NULL)
AND      (
           LEGAL_ENTITY.LEGAL_ENTITY_NAME IN (:P_LEGAL_ENTITY_NAME)
           OR COALESCE(:P_LEGAL_ENTITY_NAME,NULL) IS NULL)
ORDER BY PSV.CREATION_DATE DESC
       , PSV.VENDOR_NAME