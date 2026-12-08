-- ============================================================
-- REPORT  : Banks Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYEES_ALL, IBY_PMT_INSTR_USES_ALL, POZ_BUSINESS_CLASSIFICATIONS_V, POZ_EXT_BANK_ACCOUNTS_V, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_AS_OF_DATE, :P_REGISTRATION_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 816.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with supplier as
  (
    SELECT
      Supplier.CREATION_DATE AS CREATION_DATE
      , Supplier.SEGMENT1
      , Supplier.VENDOR_ID AS VENDOR_ID
      , Party.PARTY_ID     AS PARTY_ID
      , Party.PARTY_NAME   AS PARTY_NAME
      , site.VENDOR_SITE_CODE sup_site_code
      , site.VENDOR_SITE_ID sup_site_id
      , site.prc_bu_id site_bu_id
    FROM
      POZ_SUPPLIERS Supplier
      , HZ_PARTIES Party
      , POZ_SUPPLIER_SITES_ALL_M site
    WHERE
      (
        Supplier.PARTY_ID = Party.PARTY_ID )
    AND site.VENDOR_ID    = Supplier.VENDOR_ID(+)
      -- and  Supplier.SEGMENT1='10003'
    AND (
        (
          1=1 ) ) )
  , bank_details as
  (
    SELECT
      Payee.EXT_PAYEE_ID
      , Payee.SUPPLIER_SITE_ID
      , BankAccount.EXT_BANK_ACCOUNT_ID
      , BankAccount.IBAN
      , BankAccount.COUNTRY_CODE
      , BankAccountInfo.EXT_BANK_ACCOUNT_ID AS EXT_BANK_ACCOUNT_ID1
      , BankAccountInfo.BANK_NAME
      , BankAccountInfo.BRANCH_NAME
    FROM
      IBY_EXTERNAL_PAYEES_ALL Payee
      , IBY_PMT_INSTR_USES_ALL Use
      , IBY_EXT_BANK_ACCOUNTS BankAccount
      , POZ_EXT_BANK_ACCOUNTS_V BankAccountInfo
    WHERE
      (
        Payee.EXT_PAYEE_ID                = Use.EXT_PMT_PARTY_ID(               +)
      AND Use.INSTRUMENT_ID               = BankAccount.EXT_BANK_ACCOUNT_ID(    +)
      AND BankAccount.EXT_BANK_ACCOUNT_ID = BankAccountInfo.EXT_BANK_ACCOUNT_ID(+) )
    AND (
        (
          (
            Payee.SUPPLIER_SITE_ID IS NOT NULL ) ) ) )
  , registration_num as
  (
    SELECT
      SuppBusinessClassification.CLASSIFICATION_ID
      , SuppBusinessClassification.CERTIFICATE_NUMBER
      , SuppBusinessClassification.START_DATE
      , SuppBusinessClassification.EXPIRATION_DATE
      , SuppBusinessClassification.STATUS
      , SuppBusinessClassification.VENDOR_ID
    FROM
      POZ_BUSINESS_CLASSIFICATIONS_V SuppBusinessClassification
    where
      SuppBusinessClassification.DISPLAYED_FIELD='Commercial Registration Certificate' )
  , supplier_iban as
  (
    SELECT
      Payee.EXT_PAYEE_ID
      , Payee.PAYEE_PARTY_ID
      , BankAccount.EXT_BANK_ACCOUNT_ID
      , BankAccount.IBAN
      , BankAccountInfo.BANK_NAME
      , BankAccountInfo.BRANCH_NAME
      ,BankAccount.COUNTRY_CODE
      -- BankAccount.MASKED_IBAN
    FROM
      IBY_EXTERNAL_PAYEES_ALL Payee
      , IBY_PMT_INSTR_USES_ALL Use
      , IBY_EXT_BANK_ACCOUNTS BankAccount
      , POZ_EXT_BANK_ACCOUNTS_V BankAccountInfo
    WHERE
      (
        Payee.EXT_PAYEE_ID                = Use.EXT_PMT_PARTY_ID(               +)
      AND Use.INSTRUMENT_ID               = BankAccount.EXT_BANK_ACCOUNT_ID(    +)
      AND BankAccount.EXT_BANK_ACCOUNT_ID = BankAccountInfo.EXT_BANK_ACCOUNT_ID(+) )
    AND (
        (
          (
            Payee.SUPPLIER_SITE_ID IS NULL )
        AND (
            Payee.PAYEE_PARTY_ID IS NOT NULL )
        AND (
            Payee.PARTY_SITE_ID IS NULL ) ) ) )
select
  *
from
  (select
  count(*)over
                 (
                   partition by a.CERTIFICATE_NUMBER
                 )
  count_CR 
  ,a.* from
  (
    select distinct
      sup.SEGMENT1
      , sup.PARTY_NAME
      , TO_CHAR(sup.CREATION_DATE , 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')CREATION_DATE
      -- , sup.sup_site_code
      -- , fab.bu_name
      , nvl(bank.BANK_NAME,supplier_iban.BANK_NAME)BANK_NAME
      , nvl(bank.BRANCH_NAME,supplier_iban.BRANCH_NAME)BRANCH_NAME
      , Territory.TERRITORY_SHORT_NAME COUNTRY_CODE
      , reg_num.CERTIFICATE_NUMBER
      , TO_CHAR(reg_num.START_DATE, 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH') START_DATE
      , TO_CHAR(reg_num.EXPIRATION_DATE, 'DD-MM-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH')EXPIRATION_DATE 
      , reg_num.STATUS
      , nvl(:P_registration_num,'All') Pregistration_new
    FROM
      supplier Sup
      -- , s_join                   s_join
      , fun_all_business_units_v fab
      , bank_details bank
      , registration_num reg_num
      , FND_TERRITORIES_VL Territory
      ,POZ_SUPPLIER_ADDRESS_V SupplierAddress
      , supplier_iban supplier_iban
    where
      1                         =1
    AND fab.bu_id               = sup.site_bu_id
    and sup.sup_site_id         =bank.SUPPLIER_SITE_ID(       +)
    and sup.PARTY_ID            =supplier_iban.PAYEE_PARTY_ID(+)
    and sup.PARTY_ID            =SupplierAddress.PARTY_ID(    +)
    and SupplierAddress.COUNTRY = Territory.TERRITORY_CODE(   +)
    and sup.VENDOR_ID           = reg_num.VENDOR_ID(          +)
    and (
        reg_num.CERTIFICATE_NUMBER is not null )
    and (
        reg_num.STATUS ='Current'
      or reg_num.STATUS is null )
      -- and sup.SEGMENT1='90286'
    and trunc(reg_num.EXPIRATION_DATE)<=trunc(:p_as_of_date)
    AND (
        (
          reg_num.CERTIFICATE_NUMBER ) IN (:P_registration_num)
      OR COALESCE(:P_registration_num, NULL) IS NULL)
    order BY
      sup.PARTY_NAME ) a )
where
  1         =1
and count_CR>1