-- ============================================================
-- REPORT  : Shipments Receiving (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_AP_INVOICE_DTLS, CMR_PROCESS_RUN_DTLS, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_EVENT_TYPES, CMR_RCV_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, GL_CODE_COMBINATIONS, INV_UNITS_OF_MEASURE_VL, PO_NUMBER
-- PARAMS  : :P_AGE_OF_LAST_TRANSACTION, :P_BUSINESS_UNIT_ID, :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_ITEM_FROM, :P_ITEM_TO, :P_OPERATOR, :P_PARTY_SITE_NAME, :P_TOLERANCE, :P_TRANSACTION_DATE_FROM, :P_TRANSACTION_DATE_TO, :P_VENDOR_ID, :P_VENDOR_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 46@2025-01-08_181911 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  fabuv.bu_name
  , gl.name ledger_name
  , gl.currency_code currency
  , temp1.last_run_date
  , fcv2.symbol symbol_currency
  ,
  &FLEX_SEGMENT_DATA accrual_account_id_1
  , b.chart_of_accounts_id
  , b.po_currency
  , b.transaction_currency
  , b.po_shipment_number
  , b.po_distribution_number
  , b.destination_type
  , flv.meaning po_match_option
  , b.uom
  , esiv.item_number item
  , b.po_price
  , b.po_quantity
  , b.po_line_number
  , psv.vendor_name supplier
  , b.cmr_accrual_amt
  , b.net_accrual_balance
  , b.po_number
  , fcv1.symbol symbol_po_currency
  , b.ap_accrual_amt
  , b.currency_conversion_type
  , b.currency_conversion_rate
  , b.currency_conversion_date
  , b.transaction_type
  , b.quantity
  , b.transaction_price
  , b.entered_amount
  , b.functional_price
  , b.functional_amount
  , b.transaction_date
  , b.sold_to_business_unit_id
  , b.cmr_po_distribution_id
  , b.receiving_transaction_id
  , b.invoice_distribution_id
  , b.invoice_number
  , b.invoice_line_number
  , b.receipt_number
  , ec.category_code
  , ec.category_name
  , iodv.organization_name destination_organization
  , b.txnuom
FROM
  (
    SELECT
      cpod.distribution_number po_distribution_number
        , cpod.shipment_number po_shipment_number
        , cpod.line_number po_line_number
        , cpod.po_number
        , cpod.quantity_ordered-cpod.quantity_cancelled po_quantity
        , cpod.destination_type_code destination_type
        , cpod.price po_price
        , cpod.match_option po_match_option
        , crs.INVENTORY_ORGANIZATION_ID deliver_to_inventory_org_id
        , cpod.vendor_id
        , cpod.vendor_site_id
        , cpod.inventory_item_id
        , cpod.category_id
        , crs.accrual_account_id
        , crs.chart_of_accounts_id
        , card.currency_conversion_type
        , card.currency_conversion_rate
        , card.currency_conversion_date
        , DECODE(card.invoice_distribution_id
        , NULL, cret.transaction_type
          , caid.invoice_type) transaction_type
              , card.event_qty quantity
              , DECODE(card.event_qty
              , NULL, NULL
          ,0,0,card.event_entered_amt/card.event_qty) transaction_price
      , card.event_entered_amt entered_amount
              , DECODE(card.event_qty
              , NULL, NULL
          ,0,0, card.event_accounted_amt/card.event_qty) functional_price
      , card.event_accounted_amt functional_amount
        , card.event_transaction_date transaction_date
        , crs.sold_to_business_unit_id
        , cpod.currency_code po_currency
        , card.currency_code transaction_currency
        , txnuom.unit_of_measure txnuom
        , uom.unit_of_measure uom
        , crs.cmr_po_distribution_id
        , card.cmr_rcv_transaction_id receiving_transaction_id
        , card.invoice_distribution_id
        , caid.invoice_number
        , caid.invoice_line_number
        , crt.receipt_number
        , sum(decode(card.event_type_code
        , null,nvl(event_accounted_amt,0)
          ,0)) OVER
                    (
                      PARTITION BY crs.sold_to_business_unit_id
                        , crs.accrual_account_id
                        , crs.chart_of_accounts_id
                        ,crs.cmr_po_distribution_id
                        , cpod.inventory_item_id
                        ,cpod.uom_code
                    )
      as ap_accrual_amt
        , sum(decode(card.invoice_distribution_id
        , null,nvl(event_accounted_amt,0)
          ,0)) OVER
                    (
                      PARTITION BY crs.sold_to_business_unit_id
                        ,crs.accrual_account_id
                        , crs.chart_of_accounts_id
                        ,crs.cmr_po_distribution_id
                        ,cpod.inventory_item_id
                        ,cpod.uom_code
                    )
      as cmr_accrual_amt
      , sum(nvl(event_accounted_amt,0)) OVER
                                             (
                                               PARTITION BY crs.sold_to_business_unit_id
                                                 ,crs.accrual_account_id
                                                 , crs.chart_of_accounts_id
                                                 ,crs.cmr_po_distribution_id
                                                 ,cpod.inventory_item_id
                                                 ,cpod.uom_code
                                             )
      as net_accrual_balance
      , ABS(sum(nvl(event_accounted_amt,0)) OVER
                                                 (
                                                   PARTITION BY crs.sold_to_business_unit_id
                                                     ,crs.accrual_account_id
                                                     , crs.chart_of_accounts_id
                                                     ,crs.cmr_po_distribution_id
                                                     ,cpod.inventory_item_id
                                                     ,cpod.uom_code
                                                 )
      ) as abs_net_accrual_balance
    FROM
      cmr_accr_reconc_dtls card
      , cmr_purchase_order_dtls cpod
      , cmr_rcv_transactions crt
      , cmr_ap_invoice_dtls caid
      , cmr_rcv_event_types cret
      , cmr_accr_reconc_headers crs
      , inv_units_of_measure_vl uom
      , inv_units_of_measure_vl txnuom
      , gl_code_combinations gcc1
    WHERE
      cpod.active_flag ='Y'
      /* Removed condition - cpod.accrue_on_receipt_flag ='Y' bug#25577752  */
    AND cpod.cmr_po_distribution_id                                  =crs.cmr_po_distribution_id
    AND card.cmr_rcv_transaction_id                                  =crt.cmr_rcv_transaction_id( +)
    AND card.event_uom_code                                          = txnuom.uom_code(           +)
    AND cpod.uom_code                                                = uom.uom_code(              +)
    AND card.invoice_distribution_id                                 =caid.external_system_ref_id(+)
    AND cret.event_type_code(                                     +) =card.event_type_code
    AND crs.cmr_accr_reconc_header_id                                =card.cmr_accr_reconc_header_id
    AND TRUNC(card.event_transaction_date) BETWEEN NVL(to_timestamp(:p_transaction_date_from), TRUNC(card.event_transaction_date))
    AND NVL(to_timestamp(:p_transaction_date_to),card.event_transaction_date)
    AND gcc1.code_combination_id  =crs.accrual_account_id
    AND gcc1.chart_of_accounts_id =crs.chart_of_accounts_id
    AND crs.sold_to_business_unit_id =:p_business_unit_id )b
  , egp_system_items_vl esiv
  , (
    SELECT
      eic.inventory_item_id
      , eic.category_id
      , eic.organization_id
      , ecv.category_code
      , ecv.category_name
    FROM
      egp_item_categories eic
      , egp_default_category_sets edc
      , egp_categories_vl ecv
    WHERE
      eic.category_set_id      = edc.category_set_id
    AND edc.functional_area_id = 2
    AND eic.category_id        = ecv.category_id ) ec
  , inv_organization_definitions_v iodv
  , fun_all_business_units_v fabuv
  , poz_suppliers_v psv
  , hz_party_sites hps
  , poz_supplier_sites_v pssv
  , gl_ledgers gl
  , fnd_currencies_vl fcv1
  , fnd_currencies_vl fcv2
  , FND_LOOKUP_VALUES_VL flv
  , (
    SELECT
      MAX(NVL(crb.p_to_date, temp.last_transaction_date)) run_end_date
      , MAX(crb.creation_date) last_run_date
      , MAX(temp.last_transaction_date) last_transaction_date
    FROM
      cmr_process_run_dtls crb
      , (
        SELECT
          MAX(carh.event_latest_txn_date) last_transaction_date
        FROM
          cmr_accr_reconc_headers carh
        WHERE
          carh.sold_to_business_unit_id=:p_business_unit_id ) temp
    WHERE
      crb.p_sold_to_business_unit_id=:p_business_unit_id ) temp1
  , gl_code_combinations gcc
WHERE
  gcc.code_combination_id    =b.accrual_account_id
AND gcc.chart_of_accounts_id =b.chart_of_accounts_id
AND
  &FLEX_GL_ACCOUNT_DESC
AND (
    (
      NVL(:p_category_from, -1) = -1)
  OR ec.category_name BETWEEN NVL(:p_category_from, ec.category_name)
  AND NVL(:p_category_to, ec.category_name) )
AND b.inventory_item_id           = ec.inventory_item_id(+)
AND b.deliver_to_inventory_org_id = ec.organization_id(  +)
AND (
    esiv.item_number IS NULL
  OR (
      esiv.item_number BETWEEN NVL(:p_item_from, esiv.item_number)
    AND NVL(:p_item_to, esiv.item_number) ) )
AND NVL(b.vendor_id,-1)        =NVL(:p_vendor_id, NVL(b.vendor_id,-1))
AND NVL(psv.vendor_name, 1)    = NVL(NVL(:p_vendor_name, psv.vendor_name),1)
AND NVL(hps.party_site_name,1) =NVL(NVL(:p_party_site_name, hps.party_site_name),1)
AND hps.party_site_id          = pssv.party_site_id
AND pssv.vendor_site_id        = b.vendor_site_id
AND
  case
  when
    :p_tolerance is null
  then
    1
  WHEN
    :p_operator = '<'
  THEN
    case
    when
      (b.abs_net_accrual_balance < NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  when
    :p_operator = '<='
  then
    case
    when
      (b.abs_net_accrual_balance <= NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  when
    :p_operator = '<>'
  then
    case
    when
      (b.abs_net_accrual_balance <> NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  WHEN
    :p_operator = '>'
  THEN
    case
    when
      (b.abs_net_accrual_balance > NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  when
    :p_operator = '>='
  then
    case
    when
      (b.abs_net_accrual_balance >= NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  when
    :p_operator = '='
  then
    case
    when
      (b.abs_net_accrual_balance = NVL(:p_tolerance, 0))
    then
      1
    else
      0
    end
  else
    1
  end = 1
AND (
    (
      :p_age_of_last_transaction IS NULL)
  OR (
      (
        TRUNC(temp1.last_run_date)                                                               - TRUNC(temp1.last_transaction_date)) >= :p_age_of_last_transaction ))
AND b.inventory_item_id                                                 = esiv.inventory_item_id(+)
AND b.deliver_to_inventory_org_id                                       =esiv.organization_id(   +)
AND psv.vendor_id                                                       =b.vendor_id
AND fabuv.bu_id                                                         =b.sold_to_business_unit_id
AND fabuv.primary_ledger_id                                             =gl.ledger_id
AND iodv.organization_id                                                =b.deliver_to_inventory_org_id
AND fcv1.currency_code                                                  = b.po_currency
AND fcv2.currency_code                                                  = gl.currency_code
AND b.po_match_option                                                   = flv.lookup_code
AND lookup_type                                                         = 'PO INVOICE MATCH OPTION'