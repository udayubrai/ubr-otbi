-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_AGING_PERIODS, AP_CHECKS_ALL, AP_INVOICE_AGING_GT, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, HZ_PARTIES, IBY_PAYMENTS_ALL, INV_CURR, PER_ROLES_DN_VL, PER_USERS, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, POZ_SUPPLIERS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_BUSINESS_UNIT, :P_INVOICE_TYPE, :P_LEDGER, :P_PARTY_ID, :P_PERIOD_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 77.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  sa.*
, (bucket_1 + bucket_2 + bucket_3 + bucket_4 + bucket_5) total_due
FROM
  (
    WITH period_info AS
      (
        SELECT
          lines.days_start
        , lines.days_to
        , lines.period_sequence_num
        , report_heading1
        , report_heading2
        FROM
          ap_aging_period_lines lines
        , ap_aging_periods      periods
        WHERE
          lines.aging_period_id              = periods.aging_period_id
          AND upper(periods.aging_period_id) = upper(:P_PERIOD_TYPE)
        ORDER BY
          lines.period_sequence_num
      )
    SELECT
      aia.party_name      vendor_name
    , aia.party_site_name party_site_name
    , aia.invoice_num     invoice_number
    , aia.invoice_id
    , aia.trx_currency_code inv_curr
    , aia.entered_rem_amount
    , aia.accounted_rem_amount
    , aia.PAYABLE_INV_BASE_AMOUNT ai_base_amount
    , aia.acctd_gross_total
    , aia.COLUMN1                bucket_1
    , aia.COLUMN2                bucket_2
    , aia.COLUMN3                bucket_3
    , aia.COLUMN4                bucket_4
    , aia.COLUMN5                bucket_5
    , aia.AI_APS_ROUNDING_AMOUNT ai_aps_Rounding
    , aia.TB_APS_ROUNDING_AMOUNT tb_aps_catch_all
    , (
        SELECT
          hou.bu_name
        FROM
          ap_invoices_all          aiaa
        , fun_all_business_units_v hou
        where
          1                   = 1
          AND aiaa.invoice_id = aia.invoice_id
          AND aiaa.org_id     = hou.bu_id
      )
      bu_name
    , (
        SELECT
          aps.segment1
        FROM
          poz_suppliers   aps
        , ap_invoices_all aia1
        WHERE
          1                   = 1
          AND aia1.invoice_id = aia.invoice_id
          AND aia1.vendor_id  = aps.vendor_id
      )
      vendor_number
    , (
        SELECT
          TO_CHAR(AIA_1.invoice_date, 'DD-MON-YY' , 'nls_date_language=American')
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
      INVOICE_DATE
    , (
        SELECT
          AIA_1.invoice_currency_code
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
      CURRENCY_CODE
    , (
        SELECT
          TO_CHAR(AIA_1.terms_date, 'DD-MON-YY' , 'nls_date_language=American')
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
      DUE_DATE
    , (
        SELECT
          TO_CHAR(AIA_1.gl_date, 'DD-MON-YY' , 'nls_date_language=American')
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
      VOUCHER_DATE
    , (
        SELECT
          AIA_1.invoice_amount
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
      INVOICE_AMT_NC
    , (
        SELECT
          AIA_1.exchange_rate
        FROM
          ap_invoices_all AIA_1
        WHERE
          AIA_1.invoice_id = AIA.invoice_id
      )
         INV_EXCHANGE_RATE
    ,' ' ACCOUNTING_CLASS_CODE
    FROM
      ap_invoice_aging_gt aia
      -- start: added by LPaguinto to add new logic for Prepayments
    WHERE
      NOT EXISTS
      (
        SELECT
          1
        FROM
          ap_invoices_all
        WHERE
          INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT'
          AND invoice_id           = aia.invoice_id
      ) -- EXCEPT PREPAYMENTS
    UNION
    /* OUTSTANDING PREPAYMENT
    ** Invoices should be accounted
    ** Unpaid + Paid but Unapplied
    */
    SELECT
      vendor_name
    , party_site_name
    , invoice_number
    , invoice_id
    , inv_curr
    , NULL entered_rem_amount
    ,
       --(ai_base_amount + applied_amount) accounted_rem_amount,
       applied_amount accounted_rem_amount
    , ai_base_amount
    , NULL acctd_gross_total
    ,
      (
        CASE
          WHEN days_due >=
            (
              SELECT
                days_start
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 1
            )
            AND days_due <=
            (
              SELECT
                days_to
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 1
            )
            THEN applied_amount
            --(ai_base_amount + applied_amount)
            ELSE 0
        END
      )
      bucket_1
    ,
      (
        CASE
          WHEN days_due >=
            (
              SELECT
                days_start
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 2
            )
            AND days_due <=
            (
              SELECT
                days_to
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 2
            )
            THEN applied_amount
            --(ai_base_amount + applied_amount)
            ELSE 0
        END
      )
      bucket_2
    ,
      (
        CASE
          WHEN days_due >=
            (
              SELECT
                days_start
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 3
            )
            AND days_due <=
            (
              SELECT
                days_to
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 3
            )
            THEN applied_amount
            --(ai_base_amount + applied_amount)
            ELSE 0
        END
      )
      bucket_3
    ,
      (
        CASE
          WHEN days_due >=
            (
              SELECT
                days_start
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 4
            )
            AND days_due <=
            (
              SELECT
                days_to
              FROM
                PERIOD_INFO
              where
                period_sequence_num = 4
            )
            THEN applied_amount
            --(ai_base_amount + applied_amount)
            ELSE 0
        END
      )
      bucket_4
    ,
      (
        CASE
          WHEN days_due <
            (
              SELECT
                min(days_start)
              FROM
                PERIOD_INFO
            )
            OR days_due >
            (
              SELECT
                max(days_to)
              FROM
                PERIOD_INFO
            )
            THEN applied_amount
            --(ai_base_amount + applied_amount)
            ELSE 0
        END
      )
           bucket_5
    , NULL ai_aps_Rounding
    , NULL tb_aps_catch_all
    , bu_name
    , vendor_number
    , invoice_date
    , currency_code
    , due_date
    , voucher_date
    , invoice_amt_nc
    , inv_exchange_rate
    , ACCOUNTING_CLASS_CODE
    FROM
      (
        SELECT
          vendor_name
        , party_site_name
        , invoice_number
        , inv_curr
        , invoice_id
        ,
           --abs(sum(applied_amount))applied_amount,
          (
            case
              when ACCOUNTING_CLASS_CODE = 'LIABILITY'
                then NVL(abs(sum(applied_amount)),0) - abs(payment)
              when ACCOUNTING_CLASS_CODE = 'PREPAID_EXPENSE'
                then NVL(abs(sum(applied_amount)),0) - abs(prepaid_advances)
            END
          )
          applied_amount
        , ai_base_amount
        , days_due
        , bu_name
        , vendor_number
        , invoice_date
        , CURRENCY_CODE
        , due_date
        , voucher_date
        , INVOICE_AMT_NC
        , INV_EXCHANGE_RATE
        , ACCOUNTING_CLASS_CODE
        , payment
        , prepaid_advances
        FROM
          (
            SELECT
              nvl(pozv.vendor_name,hp.party_name) vendor_name
            , pozsv.vendor_site_code              party_site_name
            , aia.invoice_num                     invoice_number
            , aia.invoice_currency_code           inv_curr
            , aia.invoice_id
            ,
              /*NVL(
              (
              SELECT SUM(NVL(aida_s.amount,0)) * NVL(aia.exchange_rate,1)
              FROM ap_invoice_distributions_all aida,
              ap_invoice_distributions_all aida_s,
              ap_invoice_lines_all aila_s
              WHERE aida.invoice_id = aia.invoice_id
              AND aida.invoice_distribution_id = aida_s.prepay_distribution_id
              AND aida_s.line_type_lookup_code(+) IN ('PREPAY', 'REC_TAX', 'NONREC_TAX')
              AND aida_s.invoice_id = aila_s.invoice_id
              AND aila_s.org_id(+) = aida_s.org_id
              AND aida_s.invoice_line_number = aila_s.line_number
              AND aila_s.line_type_lookup_code = 'PREPAY'
              AND aida_s.accounting_date <= :P_AS_OF_DATE
              )
              ,0) applied_amount,*/
              /*(-1)* NVL(
              ( SELECT NVL(SUM(aip.AMOUNT),0) * NVL(aia.exchange_rate,1)
              FROM --AP_INVOICES_ALL aia,
              AP_INVOICE_PAYMENTS_ALL aip,
              AP_CHECKS_ALL aca,
              IBY_PAYMENTS_ALL IPAY
              WHERE
              aia.invoice_id = aip.invoice_id
              AND aip.check_id = aca.check_id
              AND aca.payment_id = IPAY.payment_id
              AND NVL(aca.CLEARED_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              AND NVL(aca.VOID_DATE,:P_AS_OF_DATE) >= :P_AS_OF_DATE
              AND NVL(IPAY.VOID_DATE,:P_AS_OF_DATE) >= :P_AS_OF_DATE
              AND NVL(IPAY.PAYMENT_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              AND NVL(aip.ACCOUNTING_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              )
              ,0)applied_amount,*/
              /*NVL((ACCOUNTED_DR),CASE WHEN XALs.ACCOUNTING_CLASS_CODE = 'LIABILITY' THEN ((SELECT NVL(SUM(aip.AMOUNT),0) * NVL(aia.exchange_rate,1)
              FROM --AP_INVOICES_ALL aia,
              AP_INVOICE_PAYMENTS_ALL aip,
              AP_CHECKS_ALL aca,
              IBY_PAYMENTS_ALL IPAY
              WHERE
              aia.invoice_id = aip.invoice_id
              AND aip.check_id = aca.check_id
              AND aca.payment_id = IPAY.payment_id
              AND NVL(aca.CLEARED_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              AND NVL(aca.VOID_DATE,:P_AS_OF_DATE) >= :P_AS_OF_DATE
              AND NVL(IPAY.VOID_DATE,:P_AS_OF_DATE) >= :P_AS_OF_DATE
              AND NVL(IPAY.PAYMENT_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              AND NVL(aip.ACCOUNTING_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              )-ACCOUNTED_CR)ELSE (-1)*ACCOUNTED_CR END)applied_amount,*/
              NVL((Xals.ACCOUNTED_DR),(-1)*(Xals.ACCOUNTED_CR)) applied_amount
            , NVL(
                   (
                     SELECT
                       sum(NVL(aida_s.amount,0)) * NVL(aia.exchange_rate,1)
                     FROM
                       ap_invoice_distributions_all aida
                     , ap_invoice_distributions_all aida_s
                     , ap_invoice_lines_all         aila_s
                     WHERE
                       aida.invoice_id                  = aia.invoice_id
                       AND aida.invoice_distribution_id = aida_s.prepay_distribution_id
                       AND aida_s.line_type_lookup_code(+) IN ('PREPAY'
                                                             , 'REC_TAX'
                                                             , 'NONREC_TAX')
                       AND aida_s.invoice_id            = aila_s.invoice_id
                       AND aila_s.org_id(+)             = aida_s.org_id
                       AND aida_s.invoice_line_number   = aila_s.line_number
                       AND aila_s.line_type_lookup_code = 'PREPAY'
                       AND aida_s.accounting_date      <= :P_AS_OF_DATE
                  )
                  ,0) prepaid_advances
            , (
                SELECT
                  NVL(SUM(aip.AMOUNT),0) * NVL(aia.exchange_rate,1)
                FROM --AP_INVOICES_ALL aia,
                   AP_INVOICE_PAYMENTS_ALL aip
                , AP_CHECKS_ALL            aca
                , IBY_PAYMENTS_ALL         IPAY
                WHERE
                  aia.invoice_id                              = aip.invoice_id
                  AND aip.check_id                            = aca.check_id
                  AND aca.payment_id                          = IPAY.payment_id
                  AND NVL(aca.CLEARED_DATE,:P_AS_OF_DATE)    <= :P_AS_OF_DATE
                  AND NVL(aca.VOID_DATE,:P_AS_OF_DATE)       >= :P_AS_OF_DATE
                  AND NVL(IPAY.VOID_DATE,:P_AS_OF_DATE)      >= :P_AS_OF_DATE
                  AND NVL(IPAY.PAYMENT_DATE,:P_AS_OF_DATE)   <= :P_AS_OF_DATE
                  AND NVL(aip.ACCOUNTING_DATE,:P_AS_OF_DATE) <= :P_AS_OF_DATE
              )
              payment
            ,
              (
                CASE
                  WHEN aia.APPROVAL_status = 'CANCELLED'
                    THEN aia.CANCELLED_AMOUNT
                    ELSE aia.invoice_amount
                END
              )
              * nvl(aia.exchange_rate,1)                                                                       ai_base_amount
            , NVL(ceil(to_date(to_char( :P_AS_OF_DATE , 'DD-MON-RRRR' ) , 'DD-MON-RRRR' ) - apsa.due_date ),0) days_due
            , (
                SELECT
                  hou.bu_name
                FROM
                  ap_invoices_all          aiaa
                , fun_all_business_units_v hou
                WHERE
                  1                   = 1
                  AND aiaa.invoice_id = aia.invoice_id
                  AND aiaa.org_id     = hou.bu_id
              )
                                                                                    bu_name
            , pozv.segment1                                                         vendor_number
            , TO_CHAR(aia.invoice_date, 'DD-MON-YY' , 'nls_date_language=American') invoice_date
            , aia.invoice_currency_code                                             CURRENCY_CODE
            , TO_CHAR(aia.terms_date, 'DD-MON-YY' , 'nls_date_language=American')   due_date
            , TO_CHAR(aia.gl_date, 'DD-MON-YY' , 'nls_date_language=American')      voucher_date
            , aia.invoice_amount                                                    INVOICE_AMT_NC
            , aia.exchange_rate                                                     INV_EXCHANGE_RATE
            , XALs.ACCOUNTING_CLASS_CODE
            FROM
              ap_invoices_all          aia
            , poz_suppliers_v          pozv
            , hz_parties               hp
            , poz_supplier_sites_v     pozsv
            , ap_payment_schedules_all apsa
            , xla_transaction_entities XTEs
            , xla_ae_headers           XAHs
            , xla_ae_lines             XALs
            WHERE
              1=1
              --AND aia.invoice_num = 'ASHA:PAY:1'
              AND aia.org_id                   = :P_BUSINESS_UNIT
              AND aia.set_of_books_id          = :P_LEDGER
              AND aia.approval_status         != 'ORA_DRAFT'
              AND aia.INVOICE_TYPE_LOOKUP_CODE = 'PREPAYMENT'
              --AND aia.payment_status_flag = 'Y' -- commented on 08/27/20 to retrieved paid and unpaid prepayments
              AND
              (
                :P_INVOICE_TYPE          = 'PREPAYMENT'
                OR :P_INVOICE_TYPE IS NULL
              )
              --AND aia.cancelled_date IS NULL
              AND NVL(aia.cancelled_date,:P_AS_OF_DATE) >= :P_AS_OF_DATE
              AND aia.vendor_id                          =pozv.vendor_id(+)
              AND aia.party_id                           = hp.party_id
              AND
              (
                hp.party_id          = :P_PARTY_ID
                or :P_PARTY_ID is null
              )
              AND aia.vendor_site_id           = pozsv.vendor_site_id (+)
              AND apsa.org_id                  = :P_BUSINESS_UNIT
              AND aia.invoice_id               = apsa.invoice_id
              AND aia.INVOICE_ID               = xtes.source_id_int_1
              AND xahs.entity_id               = xtes.entity_id
              AND XAHs.ae_header_id            = XALs.ae_header_id
              AND trunc(XALs.ACCOUNTING_DATE) <= :P_AS_OF_DATE
              AND XALs.ACCOUNTING_CLASS_CODE IN ('LIABILITY'
                                               ,'PREPAID_EXPENSE')
              AND XALs.SUBLEDGER_XCC_COMPLETE_STATUS is not null
              and EXISTS
              (
                SELECT
                  1
                FROM
                  (
                    SELECT distinct
                      pr.role_id
                    , pr.role_name
                    , role.ACTIVE_FLAG
                    , BU.BU_ID
                    FROM
                      fusion.FUN_ALL_BUSINESS_UNITS_V    bu
                    , fusion.FUN_USER_ROLE_DATA_ASGNMNTS role
                    , fusion.per_users                   pu
                    , fusion.per_roles_dn_vl             pr
                    WHERE
                      role.org_id             = bu.bu_id
                      AND pu.USER_GUID        = role.USER_GUID
                      and role.ACTIVE_FLAG    ='Y'
                      AND pu.USER_GUID        = FND_GLOBAL.USER_GUID --FILTERING WITH CURRENT USER
                      AND pr.ROLE_COMMON_NAME = role.ROLE_NAME
                      and bu.BU_ID            = apsa.org_id ---Refer the BU_ID from Transaction
                  )
                                       fuda
                , fnd_lookup_values_vl flv
                where
                  to_char(fuda.ROLE_ID) = flv.lookup_code --Role id
                  AND flv.enabled_flag  = 'Y'
                  AND flv.lookup_type   = 'DPWBIP_FIN_AP'
                  AND fuda.BU_ID        = apsa.org_id ---Refer the BU_ID from Transaction
              )
              AND EXISTS
              (
                SELECT
                  1
                FROM
                  ap_invoice_distributions_all aida
                WHERE
                  aia.invoice_id            = aida.invoice_id
                  AND aida.accounting_date <= :P_AS_OF_DATE
              ) -- accounting date should be as of date
              AND ap_invoices_pkg.get_posting_status(aia.invoice_id) = 'Y'
          )
        group by
          vendor_name
        , party_site_name
        , invoice_number
        , inv_curr
        , invoice_id
        ,
           --sum(applied_amount)applied_amount,
           ai_base_amount
        , days_due
        , bu_name
        , vendor_number
        , invoice_date
        , CURRENCY_CODE
        , due_date
        , voucher_date
        , INVOICE_AMT_NC
        , INV_EXCHANGE_RATE
        , ACCOUNTING_CLASS_CODE
        , payment
        , prepaid_advances
      )
    where
      applied_amount <> 0
  )
  sa