-- ============================================================
-- REPORT  : Invoices Payments (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_CURRENCIES_VL, FND_SETID_ASSIGNMENTS, FUN_ALL_BUSINESS_UNITS_V, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, OKC_CONTACTS, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PJB_BILL_PLANS_B, PJB_INVOICE_HEADERS, PJB_INVOICE_LINES, RA_SALESREPS, RA_TERMS_TL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 12.sql (last saved 2026-11-13)
-- FAMILY  : F416 (master)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  invoiceheadereo.invoice_id
  , invoiceheadereo.invoice_comment
  , invoiceheadereo.ra_invoice_number RA_INV
  , invoiceheadereo.invoice_currency_code
  , invoiceheadereo.acctd_currency_code
  , invoiceheadereo.contract_currency_code
  , invoiceheadereo.bill_to_date
  , invoiceheadereo.bill_from_date
  , TO_CHAR(invoiceheadereo.reported_from_date, 'YYYY-MM-DD') as reported_from_date
  , TO_CHAR(invoiceheadereo.reported_to_date, 'YYYY-MM-DD')   as reported_to_date
  , contractheaderpeo.contract_number
  , contractlinepeo.cust_po_number    cust_po_number
  , invoicelinefields.payment_term_id AS payment_term_id
  , ratermeo.name                     AS payment_term_name
  , TO_CHAR(
  (
    SELECT
      arpt_sql_func_util.get_first_due_date(invoicelinefields.payment_term_id, invoiceheadereo.invoice_date)
    FROM
      dual
    WHERE
      rownum < 2), 'MM-DD-YYYY') AS due_date
  , partypeo.party_name          AS bill_to_customer_name
  , customeraccountpeo.account_name
  , invoiceheadereo.invoice_num
  , TO_CHAR(invoiceheadereo.invoice_date, 'MM-DD-YYYY') as invoice_date
  , businessunitpeo.bu_name                             AS business_
  _name
  , sitelocationpeo.address1                            AS bill_to_address1
  , sitelocationpeo.address2                            AS bill_to_address2
  , sitelocationpeo.address3                            AS bill_to_address3
  , sitelocationpeo.address4                            AS bill_to_address4
  , sitelocationpeo.province                            AS bill_to_province
  , sitelocationpeo.city                                AS bill_to_city
  , sitelocationpeo.state                               AS bill_to_state
  , sitelocationpeo.postal_code                         AS bill_to_postal_code
  , sitelocationpeo.country                             AS bill_to_country
  , currencypeo.symbol
  , currencypeo.name                     AS invoice_currency_meaning
  , invoiceheadereo.INVOICE_INSTRUCTIONS as Payment_Instructions
  , (
    SELECT
      party_name
    from
      hz_parties
    where
      party_id =
      (
        select
          CONTACT_PERSON_ID
        from
          HZ_CUST_ACCOUNT_ROLES
        where
          CUST_ACCOUNT_ROLE_ID = invoiceheadereo.BILL_TO_CONTACT_ID)
    AND rownum = 1) AS customer_contact_name
  , (
    SELECT
      SalesrepRaPEO.NAME
    FROM
      RA_SALESREPS SalesrepRaPEO
    Where
      sysdate between nvl(SalesrepRaPEO.start_date_active, sysdate) AND nvl(SalesrepRaPEO.end_date_active, sysdate)
    AND SalesrepRaPEO.set_id in (
                                 (
                                   select
                                     set_id
                                   from
                                     fnd_setid_assignments
                                   where
                                     reference_group_name = 'HZ_SALES_PERSON'
                                   AND determinant_type   = 'BU'
                                   and determinant_value  = contractheaderpeo.ORG_ID)
                                 , 0)
    AND contractheaderpeo.BILLING_SALESREP_ID = SalesrepRaPEO.RESOURCE_SALESREP_ID
    AND rownum                                = 1) AS sales_person
  , (
    SELECT
      min(decode(contact_point_type
                 , 'TLX',telex_number
                 , phone_number))
    from
      hz_contact_points
    where
      owner_table_name     = 'HZ_PARTIES'
    and contact_point_type = 'PHONE'
    and phone_line_type    = 'GEN'
    and RELATIONSHIP_ID    =
      (
        select
          RELATIONSHIP_ID
        from
          HZ_CUST_ACCOUNT_ROLES
        where
          CUST_ACCOUNT_ROLE_ID = invoiceheadereo.BILL_TO_CONTACT_ID)
    AND rownum = 1)                   AS customer_contact_phone
  , invoicelinefields.invoice_amt     AS invoice_amt
  , invoicelinefields.tax_amt         AS tax_amt
  , invoicelinefields.total_amt       AS total_amt
  , contractlinepeo.ATTRIBUTE_NUMBER1 Min_Bill_Amt
FROM
  pjb_invoice_headers        invoiceheadereo
  , okc_k_headers_all_b      contractheaderpeo
  , okc_k_lines_b            contractlinepeo
  , pjb_bill_plans_b         billplaneo
  , hz_cust_accounts         customeraccountpeo
  , hz_parties               partypeo
  , fun_all_business_units_v businessunitpeo
  , hz_locations             sitelocationpeo
  , hz_party_sites           sitepartypeo
  , hz_cust_acct_sites_all   acctsitepeo
  , hz_cust_site_uses_all    siteusepeo
  , fnd_currencies_vl        currencypeo
  , okc_contacts             okccontacteo
  , ra_terms_tl              ratermeo
  , (
    select
      SUM(inv_curr_line_amt)                            AS invoice_amt
      , nvl(SUM(output_tax_amt), 0)                     AS tax_amt
      , SUM(inv_curr_line_amt + nvl(output_tax_amt, 0)) AS total_amt
      , max(payment_term_id)                            AS payment_term_id
    FROM
      pjb_invoice_lines
    WHERE
      invoice_id = :g_invoice_id) invoicelinefields
WHERE
  (
    invoiceheadereo.contract_id = contractheaderpeo.id)
AND (
    (
      ContractHeaderPEO.version_type in ('A'
                                         , 'C')
      AND ContractHeaderPEO.sts_code in ('ACTIVE'
                                         , 'EXPIRED'
                                         , 'HOLD'
                                         , 'CLOSED'))
    OR (
      ContractHeaderPEO.version_type ='C'
      and ContractHeaderPEO.sts_code = 'UNDER_AMENDMENT'
      and not exists
      (
        select
          1
        from
          okc_k_headers_all_b a
        WHERE
          a.id             =ContractHeaderPEO.ID
        and a.version_type = 'A')) )
AND (
    contractlinepeo.dnz_chr_id = contractheaderpeo.id)
AND (
    contractlinepeo.major_version = contractheaderpeo.major_version)
AND (
    contractlinepeo.bill_plan_id = billplaneo.bill_plan_id)
AND (
    billplaneo.major_version = contractlinepeo.major_version)
AND (
    billplaneo.bill_set_num = invoiceheadereo.bill_set_num)
AND (
    billplaneo.contract_id = invoiceheadereo.contract_id)
AND (
    invoiceheadereo.org_id = businessunitpeo.bu_id)
AND (
    invoiceheadereo.bill_to_cust_acct_id = customeraccountpeo.cust_account_id)
AND (
    customeraccountpeo.party_id = partypeo.party_id)
AND invoiceheadereo.bill_to_site_use_id = siteusepeo.site_use_id
AND siteusepeo.cust_acct_site_id        = acctsitepeo.cust_acct_site_id
AND acctsitepeo.party_site_id           = sitepartypeo.party_site_id
AND sitepartypeo.location_id            = sitelocationpeo.location_id
AND contractheaderpeo.id                = okccontacteo.dnz_chr_id
AND contractheaderpeo.template_yn       = 'N'
AND okccontacteo.owner_yn               = 'Y'
AND ratermeo.term_id                    = invoicelinefields.payment_term_id
AND (
    ratermeo.LANGUAGE = USERENV('LANG'))
AND invoiceheadereo.invoice_currency_code = currencypeo.currency_code
AND invoiceheadereo.invoice_id            = :g_invoice_id
AND rownum                                < 2