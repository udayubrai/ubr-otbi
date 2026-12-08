-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_HIST_DISTS, AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_DISTRIBUTIONS_ALL, AR_MISC_CASH_DISTRIBUTIONS_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, CE_EXTERNAL_TRANSACTIONS, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_HDR, CST_HDR_ITEM, CST_ITEM, CST_ITM, CST_PO, CST_PO_ITEM, CST_TRANSACTIONS, EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_TL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, FA_TRANSACTION_HEADERS, GL_BALANCES, GL_CODE_COMBINATIONS, GL_DAILY_CONVERSION_TYPES, GL_DAILY_RATES, GL_IMPORT_REFERENCES, GL_JE_ACTION_LOG, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, GL_PERIODS, GL_TRANSLATION_RATES, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, JE_BATCH_ID, JE_CATEGORY_NAME, JE_SOURCE, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RCV_TRANSACTIONS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_ACCT_FROM, :P_DEPT_FROM, :P_LEDGER_NAME, :P_PERIOD_FROM, :P_PERIOD_TO, :P_SOURCE, :P_TRX_NUM, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 765.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**===*=============================================================================================*
|        Custom GL Drilldown Report  (OPTIMIZED, Oracle (+) join syntax, Cost Accounting enriched)   |
|---------------------------------------------------------------------------------------------------|
| Same logic, FIX 1-7 and output columns as before. NEW (FIX 8): the subledger-backed GL block now  |
| returns Product_Category, Item, Item_Description, Location and PO_Number for Cost Accounting      |
| journals through the cst_* CTEs (one row per XLA header, so no row multiplication).      |
|                                                                                                   |
| NEW: P_VENDOR and P_TRX_NUM parameters; Cost Accounting now has its own strict branch (see CA).   |
|                                                                                                   |
| FIX 8: Cost Accounting PO = xla_transaction_entities.transaction_number (validated: it is the PO  |
| number); item via cst_transactions, else cost distribution lines; all keyed by XLA header.        |
|                                                                                                   |
| FIX 9 (SIMPLIFIED, 1-to-1): Receipt Accounting rows get Item / Category / Location / PO through   |
| ONE CTE (rcpt_item): XLA header -> xla_transaction_entities.source_id_int_1 -> rcv_transactions   |
| -> PO header / PO line -> item. No tiers, no receipt-number matching, no cst_transactions, no     |
| 'MULTIPLE'. Interorg / transfer receipts (no PO) return a blank PO_Number.                        |
|                                                                                                   |
| (+) syntax constraints handled in this version:                                                   |
|  - A table can be outer joined to only ONE other table (ORA-01417). Item master (esi / eitem) is  |
|    needed through an org lookup AND an item id, so each is wrapped in an inline view (itm).       |
|    In rcpt_item the item master is read through scalar subqueries for the same reason.            |
|  - (+) cannot be used with OR / IN. ADJ uses DECODE(ada.source_table,'ADJ',ada.source_id) so     |
|    that adjustments match only 'ADJ' distributions while 'RA' rows are still kept (FIX 5).        |
|  - cst_item is outer joined to the report on xah.ae_header_id only (FIX 8).                        |
*===*===============================================================================================*/
WITH led AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   gll.ledger_id
                 , gll.chart_of_accounts_id
            FROM   gl_ledgers gll
            WHERE  gll.name = :p_ledger_name
            OR     :p_ledger_name IS NULL )
   , per AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT   glp.period_name
            FROM   gl_periods glp
            WHERE  glp.start_date >= NVL(
                   (
                          SELECT
                                 MIN(f.start_date)
                          FROM   gl_periods f
                          WHERE  f.period_name = :p_period_from), glp.start_date)
            AND    glp.end_date <= NVL(
                   (
                          SELECT
                                 MAX(t.end_date)
                          FROM   gl_periods t
                          WHERE  t.period_name = :p_period_to ), glp.end_date) )
   , srcs AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       gjs.je_source_name
                     , MAX(gjs.user_je_source_name) AS user_je_source_name
              FROM     gl_je_sources                gjs
              GROUP BY gjs.je_source_name )
   , cats AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       gjc.je_category_name
                     , MAX(gjc.user_je_category_name) AS user_je_category_name
              FROM     gl_je_categories               gjc
              GROUP BY gjc.je_category_name )
   , src_sel AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   s.je_source_name
            FROM   srcs s
            WHERE  COALESCE(NULL, :p_source) IS NULL
            OR     s.user_je_source_name IN (:p_source)
            OR     s.je_source_name      IN (:p_source) )
   , src_flags AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   CASE
                   WHEN
                     COALESCE(NULL, :p_source) IS NULL
                   THEN
                     'Y'
                   ELSE
                     'N'
                   END AS all_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Payables'
                     THEN
                       'Y'
                     END), 'N') AS pay_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Receivables'
                     THEN
                       'Y'
                     END), 'N') AS rec_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Assets'
                     THEN
                       'Y'
                     END), 'N') AS fa_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Cash Management'
                     THEN
                       'Y'
                     END), 'N') AS cm_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Adjustment'
                     THEN
                       'Y'
                     END), 'N') AS adj_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Cost Accounting'
                     THEN
                       'Y'
                     END), 'N') AS cst_f
                 , NVL(MAX(
                     CASE
                     WHEN
                       ss.je_source_name = 'Receipt Accounting'
                     THEN
                       'Y'
                     END), 'N') AS rcpt_f
            FROM   src_sel      ss )
     /* ---------------- GL spine, read once ---------------- */
   , jl AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   geh.je_header_id
                 , gel.je_line_num
                 , geh.je_batch_id
                 , geh.je_source
                 , geh.je_category
                 , geh.period_name
                 , geh.name          AS journal_name
                 , geh.description   AS je_hdr_description
                 , geh.currency_code AS hdr_currency_code
                 , geh.posting_acct_seq_value
                 , TO_CHAR(geh.posted_date, 'MM/DD/YY')   AS geh_posted_date
                 , TO_CHAR(geh.creation_date, 'MM/DD/YY') AS geh_creation_date
                 , gjb.name                               AS batch_name
                 , gjb.description                        AS batch_description
                 , gjb.created_by                         AS batch_created_by
                 , gel.description                        AS je_line_description
                 , gel.attribute1                         AS gel_attribute1
                 , gel.effective_date
                 , gel.code_combination_id
                 , geh.ledger_id
                 , led.chart_of_accounts_id
                 , gir.gl_sl_link_id
                 , gir.gl_sl_link_table
                 , gir.reference_7
                 , gir.reference_8
            FROM   gl_je_headers geh
                 , led
                 , gl_je_lines          gel
                 , gl_je_batches        gjb
                 , gl_import_references gir
                 , gl_code_combinations gcc
            WHERE  geh.ledger_id            = led.ledger_id
            AND    gel.je_header_id         = geh.je_header_id
            AND    gel.ledger_id            = geh.ledger_id
            AND    gjb.je_batch_id          = geh.je_batch_id
            AND    gir.je_header_id         = gel.je_header_id
            AND    gir.je_line_num          = gel.je_line_num
            AND    gcc.code_combination_id  = gel.code_combination_id
            AND    gcc.chart_of_accounts_id = led.chart_of_accounts_id
            AND    geh.status               = 'P'
            AND    geh.period_name IN
                   (
                          SELECT
                                 p.period_name
                          FROM   per p)
            AND    geh.je_source IN
                   (
                          SELECT
                                 ss.je_source_name
                          FROM   src_sel ss)
            AND    (
                     COALESCE(NULL, :p_acct_from) IS NULL
                     OR gcc.segment3 IN (:p_acct_from) )
            AND    (
                     COALESCE(NULL, :p_dept_from) IS NULL
                     OR gcc.segment2 IN (:p_dept_from) ) )
     /* ---------------- FIX 8: Cost Accounting enrichment (item / category / PO / supplier), keyed by XLA header ----------------
     Validated against the traces you supplied (CST1 / CST2 / DM output):
     - xla_transaction_entities.transaction_number (329213) IS the PO NUMBER: po_headers_all has segment1 = 329213
     (po_header_id 2144, 2 lines, one category).  It is the same value on every entity of the transaction
     (PO_DELIVERY_INTO_INVENTORY and ACQUISITION_COST_ADJUSTMENT), so the PO is taken from here.
     - cst_transactions.txn_source_ref_doc_number is NOT a reliable PO number (CYC_COUNT / SHIP_REF / SUB / RCV-PO mix) -> not used for the PO.
     - xla_transaction_entities.source_id_int_1 = cst_transactions.transaction_id only matches 29 of 101 entities (cost transactions);
     the other 72 PO-delivery entities have no row in cst_transactions, so the item for those is read from the cost
     distribution lines (cst_cost_distribution_lines.ae_header_id -> cst_cost_distributions.inventory_item_id).
     Join grain is the XLA header (ae_header_id): one header = one event = one transaction, so every CTE below is outer joined
     to the report by ONE column of ONE table (no ORA-01417) and returns at most one row per header (no row multiplication). */
   , cst_hdr AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT xah.ae_header_id
                 , xte.source_id_int_1
                 ,
                   CASE
                   WHEN
                     xte.entity_code    LIKE 'PO%'
                     OR xte.entity_code LIKE 'ACQUISITION%'
                   THEN
                     xte.transaction_number
                   END                      AS po_candidate
            FROM   jl                       s
                 , xla_ae_lines             xal
                 , xla_ae_headers           xah
                 , xla_transaction_entities xte
            WHERE  s.je_source          = 'Cost Accounting'
            AND    xal.gl_sl_link_id    = s.gl_sl_link_id
            AND    xal.gl_sl_link_table = s.gl_sl_link_table
            AND    xal.ledger_id        = s.ledger_id
            AND    xal.application_id   = 707
            AND    xah.ae_header_id     = xal.ae_header_id
            AND    xah.application_id   = 707
            AND    xah.ledger_id        = s.ledger_id
            AND    xte.entity_id        = xah.entity_id
            AND    xte.application_id   = 707
            AND    EXISTS
                   (
                          SELECT
                                 /*+ NO_UNNEST */
                                 1
                          FROM   src_flags f
                          WHERE  f.all_f = 'Y'
                          OR     f.cst_f = 'Y') )
     /* header -> inventory item ids.  Cost transaction first (cst_transactions); if the header has no cost transaction row,
     fall back to the cost distribution lines.  Fan-out here is harmless: items are de-duplicated with COUNT(DISTINCT) below. */
   , cst_hdr_item AS
     (
            SELECT
                   /*+ MATERIALIZE PARALLEL(ct 8) PARALLEL(cdl 8) */
                   h.ae_header_id
                 , h.po_candidate
                 , NVL(ct.inventory_item_id, cd.inventory_item_id) AS inventory_item_id
            FROM   cst_hdr                                         h
                 , cst_transactions                                ct
                 , cst_cost_distribution_lines                     cdl
                 , cst_cost_distributions                          cd
            WHERE  ct.transaction_id( +) = h.source_id_int_1
            AND    cdl.ae_header_id(  +) = h.ae_header_id
            AND    cd.distribution_id(+) = cdl.distribution_id )
     /* ---------------- FIX 9 (SIMPLIFIED): Receipt Accounting enrichment, keyed by XLA header ----------------
     1 XLA header = 1 receiving transaction = 1 PO line = 1 row.
     Path: xla_transaction_entities.source_id_int_1 -> rcv_transactions.transaction_id -> po_headers_all / po_lines_all -> category / supplier.
     Item is read with scalar subqueries (needs item id AND organization) so no ORA-01417.
     Needs validation against the latest Oracle Fusion Tables and Views: RCV_TRANSACTIONS.PO_HEADER_ID / PO_LINE_ID / VENDOR_ID / ORGANIZATION_ID,
     and that source_id_int_1 = rcv_transactions.transaction_id for Receipt Accounting entities (test with receipt 1105 / PO KR100249). */
   , rcpt_item AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT xah.ae_header_id AS ae_header_id
                 , pha.segment1              AS po_number
                 , sup.vendor_name           AS vendor_name
                 , cat.category_name         AS category_name
                 , (
                          SELECT
                                 MIN(i.item_number)
                          FROM   egp_system_items_vl i
                          WHERE  i.inventory_item_id = pol.item_id
                          AND    i.organization_id   = rt.organization_id) AS item_number
                 , (
                          SELECT
                                 MIN(i.description)
                          FROM   egp_system_items_vl i
                          WHERE  i.inventory_item_id = pol.item_id
                          AND    i.organization_id   = rt.organization_id) AS item_description
            FROM   jl                                                      s
                 , xla_ae_lines                                            xal
                 , xla_ae_headers                                          xah
                 , xla_transaction_entities                                xte
                 , rcv_transactions                                        rt
                 , po_headers_all                                          pha
                 , po_lines_all                                            pol
                 , egp_categories_vl                                       cat
                 , poz_suppliers_v                                         sup
            WHERE  s.je_source          = 'Receipt Accounting'
            AND    xal.gl_sl_link_id    = s.gl_sl_link_id
            AND    xal.gl_sl_link_table = s.gl_sl_link_table
            AND    xal.ledger_id        = s.ledger_id
            AND    xah.ae_header_id     = xal.ae_header_id
            AND    xah.ledger_id        = s.ledger_id
            AND    xte.entity_id        = xah.entity_id
            AND    rt.transaction_id(+) = xte.source_id_int_1
            AND    pha.po_header_id( +) = rt.po_header_id
            AND    pol.po_line_id(   +) = rt.po_line_id
            AND    cat.category_id(  +) = pol.category_id
            AND    sup.vendor_id(    +) = rt.vendor_id
            AND    EXISTS
                   (
                          SELECT
                                 /*+ NO_UNNEST */
                                 1
                          FROM   src_flags f
                          WHERE  f.all_f  = 'Y'
                          OR     f.rcpt_f = 'Y') )
     /* PO level: one row per PO number.  Category only when all PO lines share the same category.  Supplier from the PO header. */
   , cst_po AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       pha.segment1         AS po_number
                     , MAX(sup.vendor_name) AS vendor_name
                     ,
                       CASE
                       WHEN
                         COUNT(DISTINCT pol.category_id) = 1
                       THEN
                         MIN(mcv.category_name)
                       END               AS category_name
              FROM     po_headers_all    pha
                     , po_lines_all      pol
                     , egp_categories_vl mcv
                     , poz_suppliers_v   sup
              WHERE    pol.po_header_id(+) = pha.po_header_id
              AND      mcv.category_id( +) = pol.category_id
              AND      sup.vendor_id(   +) = pha.vendor_id
              AND      pha.segment1 IN
                       (
                              SELECT
                                     hh.po_candidate
                              FROM   cst_hdr hh
                              WHERE  hh.po_candidate IS NOT NULL )
              GROUP BY pha.segment1 )
     /* PO + item level: category of the PO line that carries the same item (wins over the PO-level category) */
   , cst_po_item AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       pha.segment1           AS po_number
                     , pol.item_id            AS inventory_item_id
                     , MIN(mcv.category_name) AS category_name
              FROM     po_headers_all         pha
                     , po_lines_all           pol
                     , egp_categories_vl      mcv
              WHERE    pol.po_header_id   = pha.po_header_id
              AND      mcv.category_id(+) = pol.category_id
              AND      pha.segment1 IN
                       (
                              SELECT
                                     hh.po_candidate
                              FROM   cst_hdr hh
                              WHERE  hh.po_candidate IS NOT NULL )
              GROUP BY pha.segment1
                     , pol.item_id )
     /* item master by item id only (item number / description do not depend on the organization) */
   , cst_itm AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       i.inventory_item_id
                     , MIN(i.item_number)  AS item_number
                     , MIN(i.description)  AS description
              FROM     egp_system_items_vl i
              WHERE    i.inventory_item_id IN
                       (
                              SELECT
                                     hi.inventory_item_id
                              FROM   cst_hdr_item hi
                              WHERE  hi.inventory_item_id IS NOT NULL)
              GROUP BY i.inventory_item_id )
     /* FINAL: exactly one row per XLA header.  More than one distinct item on a header -> Item = 'MULTIPLE'. */
   , cst_item AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       hi.ae_header_id AS ae_header_id
                     ,
                       CASE
                       WHEN
                         COUNT(DISTINCT hi.inventory_item_id) = 1
                       THEN
                         MIN(itm.item_number)
                       WHEN
                         COUNT(DISTINCT hi.inventory_item_id) > 1
                       THEN
                         'MULTIPLE'
                       END AS item_number
                     ,
                       CASE
                       WHEN
                         COUNT(DISTINCT hi.inventory_item_id) = 1
                       THEN
                         MIN(itm.description)
                       WHEN
                         COUNT(DISTINCT hi.inventory_item_id) > 1
                       THEN
                         'MULTIPLE ITEMS'
                       END AS item_description
                     ,
                       CASE
                       WHEN
                         COUNT(DISTINCT NVL(poi.category_name, po.category_name)) = 1
                       THEN
                         MIN(NVL(poi.category_name, po.category_name))
                       END                 AS category_name
                     , MAX(po.po_number)   AS po_number
                     , MAX(po.vendor_name) AS vendor_name
              FROM     cst_hdr_item        hi
                     , cst_itm             itm
                     , cst_po              po
                     , cst_po_item         poi
              WHERE    itm.inventory_item_id(+) = hi.inventory_item_id
              AND      po.po_number(         +) = hi.po_candidate
              AND      poi.po_number(        +) = hi.po_candidate
              AND      poi.inventory_item_id(+) = hi.inventory_item_id
              GROUP BY hi.ae_header_id )
   , RCP_DETAILS AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   DISTINCT pha.segment1 AS po_number
                 , sup.vendor_name       AS vendor_name
                 , cat.category_name     AS category_name
                 , egp.item_number       AS item_number
                 , egp.description       AS item_description
                 , rt.transaction_id
            FROM   rcv_transactions         rt
                 , po_headers_all           pha
                 , po_lines_all             pol
                 , egp_categories_vl        cat
                 , poz_suppliers_v          sup
                 , PO_SYSTEM_PARAMETERS_ALL POS
                 , egp_system_items_vl      EGP
            WHERE  1                             =1
            AND    pol.PO_HEADER_ID              = pha.PO_HEADER_ID
            AND    pha.PRC_BU_ID                 = POS.PRC_BU_ID
            AND    pha.TYPE_LOOKUP_CODE          = 'STANDARD'
            and    pol.ITEM_ID                   = EGP.inventory_item_id
            and    POS.INVENTORY_ORGANIZATION_ID = EGP.organization_id
            AND    pha.po_header_id(+)           = rt.po_header_id
            AND    pol.po_line_id(  +)           = rt.po_line_id
            AND    cat.category_id( +)           = pol.category_id
            AND    sup.vendor_id(   +)           = pha.vendor_id
            AND    rt.transaction_type           = 'RECEIVE')
   , Item_Cat AS
     (
            SELECT
                   esi.item_number
                 , esit.description AS item_description
                 , iop.organization_code
                 , ecst.category_set_name AS catalog_name
                 , ecb.category_code
                 , ect.category_name
                 , esi.inventory_item_id
            FROM   egp_system_items_b esi
            JOIN   egp_system_items_tl esit
            ON     esit.inventory_item_id = esi.inventory_item_id
            AND    esit.organization_id   = esi.organization_id
            AND    esit.language          = USERENV('LANG')
            JOIN   inv_org_parameters iop
            ON     iop.organization_id = esi.organization_id
            JOIN   egp_item_categories eic
            ON     eic.inventory_item_id = esi.inventory_item_id
            AND    eic.organization_id   = esi.organization_id
            JOIN   egp_default_category_sets edcs
            ON     edcs.category_set_id    = eic.category_set_id
            AND    edcs.functional_area_id = 2
            JOIN   egp_category_sets_tl ecst
            ON     ecst.category_set_id = eic.category_set_id
            AND    ecst.language        = USERENV('LANG')
            JOIN   egp_categories_b ecb
            ON     ecb.category_id = eic.category_id
            JOIN   egp_categories_tl ect
            ON     ect.category_id     = eic.category_id
            AND    ect.language        = USERENV('LANG')
            WHERE  iop.organization_id = iop.master_organization_id)
   , lines AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   u.*
            FROM   (
                     /* ============================ PC : Payables payment clearing ============================ */
                     SELECT
                            'PC'                                                               AS line_type
                          , s.je_source                                                        AS je_source
                          , s.geh_posted_date                                                  AS geh_posted_date
                          , s.geh_creation_date                                                AS geh_creation_date
                          , s.je_batch_id                                                      AS je_batch_id
                          , s.batch_created_by                                                 AS batch_created_by
                          , s.journal_name                                                     AS journal_name
                          , s.batch_name                                                       AS batch_name
                          , s.batch_description                                                AS batch_description
                          , s.posting_acct_seq_value                                           AS posting_acct_seq_value
                          , aeh.je_category_name                                               AS je_category_name
                          , s.period_name                                                      AS period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')                           AS accounting_date
                          , NVL(ail.attribute1, pov.vendor_name)                               AS vendor_customer_name
                          , aia.invoice_num                                                    AS transaction_number
                          , aia.invoice_date                                                   AS transaction_date
                          , TO_CHAR(aia.creation_date, 'MM/DD/YY')                             AS trx_creation_date
                          , ael.description                                                    AS line_description
                          , ael.currency_code                                                  AS currency_code
                          , s.je_header_id                                                     AS je_header_id
                          , s.je_line_num                                                      AS je_line_num
                          , s.je_line_description                                              AS je_line_description
                          , s.je_hdr_description                                               AS je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) AS accounted_amount
                          , s.code_combination_id                                              AS code_combination_id
                          , s.chart_of_accounts_id                                             AS chart_of_accounts_id
                          , CAST(NULL AS VARCHAR2(240))                                        AS product_category
                          , CAST(NULL AS VARCHAR2(240))                                        AS item
                          , CAST(NULL AS VARCHAR2(240))                                        AS item_description
                          , CAST(NULL AS VARCHAR2(25))                                         AS loc_segment4
                          , CAST(NULL AS NUMBER)                                               AS loc_coa_id
                          , CAST(NULL AS VARCHAR2(240))                                        AS po_number
                     FROM   jl                                                                 s
                          , xla_ae_lines                                                       ael
                          , xla_ae_headers                                                     aeh
                          , xla_distribution_links                                             xdl
                          , ap_payment_hist_dists                                              aphd
                          , ap_invoice_distributions_all                                       aid
                          , ap_invoices_all                                                    aia
                          , ap_invoice_lines_all                                               ail
                          , poz_suppliers_v                                                    pov
                     WHERE  s.je_source                      = 'Payables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 200
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.source_distribution_type     = 'AP_PMT_DIST'
                     AND    aphd.payment_hist_dist_id        = xdl.source_distribution_id_num_1
                     AND    aid.invoice_distribution_id      = aphd.invoice_distribution_id
                     AND    aia.invoice_id                   = aid.invoice_id
                     AND    ail.invoice_id                   = aia.invoice_id
                     AND    ail.line_number                  = aid.invoice_line_number
                     AND    pov.vendor_id(+)                 = aia.vendor_id
                     AND    aeh.je_category_name             LIKE '%Payments'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.pay_f = 'Y')
                     
                     UNION ALL
                     /* ============================ AP : Payables invoice ============================ */
                     SELECT
                            'AP'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(ail.attribute1, pov.vendor_name)
                          , aia.invoice_num
                          , aia.invoice_date
                          , TO_CHAR(aia.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , category.category_name                -- Product_Category
                          , itm.item_number                       -- Item
                          , NVL(itm.description, ail.description) -- Item_Description
                          , gc.segment4                           -- Location (description resolved once at the end)
                          , gc.chart_of_accounts_id
                          , pha.segment1 -- PO_Number
                     FROM   jl                           s
                          , xla_ae_lines                 ael
                          , xla_ae_headers               aeh
                          , xla_distribution_links       xdl
                          , ap_invoice_distributions_all aid
                          , ap_invoices_all              aia
                          , ap_invoice_lines_all         ail
                          , poz_suppliers_v              pov
                            /* FIX 7: PSPA + item master wrapped in one inline view so it is outer joined to ONE table only (ORA-01417) */
                          , (
                                   SELECT
                                          pspa.prc_bu_id
                                        , esi.inventory_item_id
                                        , esi.item_number
                                        , esi.description
                                   FROM   po_system_parameters_all pspa
                                        , egp_system_items_v       esi
                                   WHERE  esi.organization_id = pspa.inventory_organization_id ) itm
                          , po_headers_all                                                       pha
                          , egp_categories_vl                                                    category
                          , gl_code_combinations                                                 gc
                     WHERE  s.je_source                      = 'Payables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 200
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.source_distribution_type     = 'AP_INV_DIST'
                     AND    aid.invoice_distribution_id      = xdl.source_distribution_id_num_1
                     AND    aia.invoice_id                   = aid.invoice_id
                     AND    ail.invoice_id                   = aia.invoice_id
                     AND    ail.line_number                  = aid.invoice_line_number
                     AND    pov.vendor_id(         +)        = aia.vendor_id
                     AND    itm.prc_bu_id(         +)        = ail.org_id
                     AND    itm.inventory_item_id( +)        = ail.inventory_item_id
                     AND    pha.po_header_id(      +)        = ail.po_header_id
                     AND    category.category_id(  +)        = ail.purchasing_category_id
                     AND    gc.code_combination_id(+)        = aid.dist_code_combination_id
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.pay_f = 'Y')
                     
                     UNION ALL
                     /* ============================ IC : Intercompany AP invoice ============================ */
                     SELECT
                            'IC'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , (
                                   SELECT
                                          NVL(ail2.attribute1, pov.vendor_name)
                                   FROM   ap_invoice_lines_all ail2
                                   WHERE  ail2.invoice_id = aia.invoice_id
                                   AND    ROWNUM          = 1 )
                          , aia.invoice_num
                          , aia.invoice_date
                          , TO_CHAR(aia.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(ael.accounted_dr, (-1) * ael.accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                       s
                          , xla_ae_lines             ael
                          , xla_ae_headers           aeh
                          , xla_transaction_entities xte
                          , ap_invoices_all          aia
                          , poz_suppliers_v          pov
                     WHERE  s.je_source               = 'Payables'
                     AND    ael.gl_sl_link_id         = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table      = s.gl_sl_link_table
                     AND    ael.ledger_id             = s.ledger_id
                     AND    ael.accounting_class_code = 'INTER'
                     AND    aeh.ae_header_id          = ael.ae_header_id
                     AND    aeh.ledger_id             = s.ledger_id
                     AND    aeh.application_id        = 200
                     AND    xte.entity_id             = aeh.entity_id
                     AND    xte.application_id        = aeh.application_id
                            -- RISK (not changed): add  AND xte.entity_code = 'AP_INVOICES'  after validating the entity code
                     AND    aia.invoice_id                   = xte.source_id_int_1
                     AND    pov.vendor_id(+)                 = aia.vendor_id
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.pay_f = 'Y')
                     
                     UNION ALL
                     /* ============================ IP : Intercompany AP payment ============================ */
                     SELECT
                            'IP'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , (
                                   SELECT
                                          NVL(ail2.attribute1, pov.vendor_name)
                                   FROM   ap_invoice_lines_all ail2
                                   WHERE  ail2.invoice_id = aia.invoice_id
                                   AND    ROWNUM          = 1 )
                          , aia.invoice_num
                          , aia.invoice_date
                          , TO_CHAR(aia.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , DECODE(ael.accounted_dr
                                 , NULL, (-1) * aip.amount
                                 , aip.amount)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                       s
                          , xla_ae_lines             ael
                          , xla_ae_headers           aeh
                          , xla_transaction_entities xte
                          , ap_invoice_payments_all  aip
                          , ap_invoices_all          aia
                          , poz_suppliers_v          pov
                     WHERE  s.je_source                      = 'Payables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    ael.accounting_class_code        = 'INTER'
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 200
                     AND    xte.entity_id                    = aeh.entity_id
                     AND    xte.application_id               = aeh.application_id
                     AND    xte.entity_code                  = 'AP_PAYMENTS'
                     AND    aip.check_id                     = xte.source_id_int_1
                     AND    aia.invoice_id                   = aip.invoice_id
                     AND    pov.vendor_id(+)                 = aia.vendor_id
                     AND    aeh.je_category_name             LIKE '%Payments'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.pay_f = 'Y')
                     
                     UNION ALL
                     /* ============================ IR : Intercompany AR receipt ============================ */
                     SELECT
                            'IR'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , cr.receipt_number
                          , cr.receipt_date
                          , TO_CHAR(cr.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(ael.accounted_dr, (-1) * ael.accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                       s
                          , xla_ae_lines             ael
                          , xla_ae_headers           aeh
                          , xla_transaction_entities xte
                          , ar_cash_receipts_all     cr
                          , hz_cust_accounts         cust
                          , hz_parties               party
                     WHERE  s.je_source                      = 'Receivables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    ael.accounting_class_code        = 'INTER'
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 222
                     AND    xte.entity_id                    = aeh.entity_id
                     AND    xte.application_id               = aeh.application_id
                     AND    xte.entity_code                  = 'RECEIPTS'
                     AND    cr.cash_receipt_id               = xte.source_id_int_1
                     AND    cust.cust_account_id(+)          = cr.pay_from_customer
                     AND    party.party_id(      +)          = cust.party_id
                     AND    aeh.je_category_name             LIKE '%Receipts'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ AR : Receivables transaction ============================ */
                     SELECT
                            'AR'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , trx.trx_number
                          , trx.trx_date
                          , TO_CHAR(trx.creation_date, 'MM/DD/YY')
                          , trxl.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , IC.category_name                                   -- Product_Category
                          , itm.item_number                        -- Item
                          , NVL(itm.description, trxl.description) -- Item_Description
                          , gc.segment4                            -- Location
                          , gc.chart_of_accounts_id
                          , trx.purchase_order -- PO_Number
                     FROM   jl                           s
                          , xla_ae_lines                 ael
                          , xla_ae_headers               aeh
                          , xla_distribution_links       xdl
                          , ra_cust_trx_line_gl_dist_all dist
                          , ra_customer_trx_all          trx
                          , ra_customer_trx_lines_all    trxl
                          , hz_cust_accounts             cust
                          , hz_parties                   party
                            /* FIX 2 + 7: item enrichment is a true outer join; sysp + item master wrapped in an inline view.
                            To restore the OLD row filtering add:  AND trxl.inventory_item_id IS NOT NULL  and drop the (+) on itm */
                          , (
                                   SELECT
                                          sysp.org_id
                                        , eitem.inventory_item_id
                                        , eitem.item_number
                                        , eitem.description
                                   FROM   ar_system_parameters_all sysp
                                        , egp_system_items_vl      eitem
                                   WHERE  eitem.organization_id = sysp.item_validation_org_id ) itm
                          , gl_code_combinations                                                gc
						  , Item_Cat IC
                     WHERE  s.je_source                      = 'Receivables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    TO_NUMBER(s.reference_8)         = ael.ae_line_num
                     AND    TO_NUMBER(s.reference_7)         = ael.ae_header_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 222
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.source_distribution_type     = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
                     AND    dist.cust_trx_line_gl_dist_id(+) = xdl.source_distribution_id_num_1
                     AND    trx.customer_trx_id(          +) = dist.customer_trx_id
                     AND    trxl.customer_trx_id(         +) = dist.customer_trx_id
                     AND    trxl.customer_trx_line_id(    +) = dist.customer_trx_line_id
                     AND    cust.cust_account_id(         +) = trx.bill_to_customer_id
                     AND    party.party_id(               +) = cust.party_id
                     AND    itm.org_id(                   +) = trxl.org_id
                     AND    itm.inventory_item_id(        +) = trxl.inventory_item_id
                     AND    gc.code_combination_id(       +) = ael.code_combination_id
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
					 AND    IC.inventory_item_id(        +) = trxl.inventory_item_id
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ RC : AR cash receipt (CRH) ============================ */
                     SELECT
                            'RC'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , cr.receipt_number
                          , cr.receipt_date
                          , TO_CHAR(cr.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                          s
                          , xla_ae_lines                ael
                          , xla_ae_headers              aeh
                          , xla_distribution_links      xdl
                          , ar_distributions_all        dist
                          , ar_cash_receipt_history_all crh
                          , ar_cash_receipts_all        cr
                          , hz_cust_accounts            cust
                          , hz_parties                  party
                     WHERE  s.je_source                  = 'Receivables'
                     AND    ael.gl_sl_link_id            = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table         = s.gl_sl_link_table
                     AND    ael.ledger_id                = s.ledger_id
                     AND    ael.application_id           = 222
                     AND    TO_NUMBER(s.reference_8)     = ael.ae_line_num
                     AND    TO_NUMBER(s.reference_7)     = ael.ae_header_id
                     AND    aeh.ae_header_id             = ael.ae_header_id
                     AND    aeh.ledger_id                = s.ledger_id
                     AND    aeh.application_id           = 222
                     AND    xdl.ae_header_id             = ael.ae_header_id
                     AND    xdl.ae_line_num              = ael.ae_line_num
                     AND    xdl.event_id                 = aeh.event_id
                     AND    xdl.application_id           = 222
                     AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                     AND    dist.line_id                 = xdl.source_distribution_id_num_1
                     AND    dist.source_table            = 'CRH'
                     AND    crh.cash_receipt_history_id  = dist.source_id
                     AND    crh.event_id IS NOT NULL
                     AND    cr.cash_receipt_id               = crh.cash_receipt_id
                     AND    cr.set_of_books_id               = aeh.ledger_id
                     AND    cust.cust_account_id(+)          = cr.pay_from_customer
                     AND    party.party_id(      +)          = cust.party_id
                     AND    aeh.je_category_name             = 'Receipts'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ RA : AR receipt application ============================ */
                     SELECT
                            'RA'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , cr.receipt_number
                          , trx.trx_date
                          , TO_CHAR(trx.creation_date, 'MM/DD/YY')
                          , NVL(ael.description, trxl.description)
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                             s
                          , xla_ae_lines                   ael
                          , xla_ae_headers                 aeh
                          , xla_distribution_links         xdl
                          , ar_distributions_all           dist
                          , ar_receivable_applications_all ra
                          , ar_cash_receipts_all           cr
                          , ra_customer_trx_all            trx
                          , ra_customer_trx_lines_all      trxl
                          , hz_cust_accounts               cust
                          , hz_parties                     party
                     WHERE  s.je_source                      = 'Receivables'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    ael.application_id               = 222
                     AND    TO_NUMBER(s.reference_8)         = ael.ae_line_num
                     AND    TO_NUMBER(s.reference_7)         = ael.ae_header_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    aeh.application_id               = 222
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.application_id               = 222
                     AND    xdl.source_distribution_type     = 'AR_DISTRIBUTIONS_ALL'
                     AND    dist.line_id                     = xdl.source_distribution_id_num_1
                     AND    dist.source_table                = 'RA'
                     AND    ra.receivable_application_id     = dist.source_id
                     AND    cr.cash_receipt_id               = ra.cash_receipt_id
                     AND    cr.set_of_books_id               = aeh.ledger_id
                     AND    trx.customer_trx_id(      +)     = ra.applied_customer_trx_id
                     AND    trxl.customer_trx_id(     +)     = ra.applied_customer_trx_id
                     AND    trxl.customer_trx_line_id(+)     = ra.applied_customer_trx_line_id
                     AND    cust.cust_account_id(     +)     = cr.pay_from_customer
                     AND    party.party_id(           +)     = cust.party_id
                     AND    aeh.je_category_name             = 'Receipts'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                            /* FIX 3: was a join to ar_cash_receipt_history_all on cash_receipt_id only (row multiplier) */
                     AND    EXISTS
                            (
                                   SELECT
                                          1
                                   FROM   ar_cash_receipt_history_all crh
                                   WHERE  crh.cash_receipt_id = cr.cash_receipt_id
                                   AND    crh.event_id IS NOT NULL )
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ MC : AR miscellaneous receipt ============================ */
                     SELECT
                            'MC'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , cr.receipt_number
                          , cr.receipt_date
                          , TO_CHAR(cr.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                             s
                          , xla_ae_lines                   ael
                          , xla_ae_headers                 aeh
                          , xla_distribution_links         xdl
                          , ar_distributions_all           dist
                          , ar_misc_cash_distributions_all msd
                          , ar_cash_receipts_all           cr
                          , hz_cust_accounts               cust
                          , hz_parties                     party
                     WHERE  s.je_source                  = 'Receivables'
                     AND    ael.gl_sl_link_id            = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table         = s.gl_sl_link_table
                     AND    ael.ledger_id                = s.ledger_id
                     AND    ael.application_id           = 222
                     AND    TO_NUMBER(s.reference_8)     = ael.ae_line_num
                     AND    TO_NUMBER(s.reference_7)     = ael.ae_header_id
                     AND    aeh.ae_header_id             = ael.ae_header_id
                     AND    aeh.ledger_id                = s.ledger_id
                     AND    aeh.application_id           = 222
                     AND    xdl.ae_header_id             = ael.ae_header_id
                     AND    xdl.ae_line_num              = ael.ae_line_num
                     AND    xdl.event_id                 = aeh.event_id
                     AND    xdl.application_id           = 222
                     AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                            /* FIX 4: line_id join restored (was commented out). If MC rows now look too LOW, remove "dist.line_id = ..." and compare. */
                     AND    dist.line_id                  = xdl.source_distribution_id_num_1
                     AND    dist.source_table             = 'MCD'
                     AND    msd.misc_cash_distribution_id = dist.source_id
                     AND    msd.event_id                  = aeh.event_id
                     AND    msd.event_id IS NOT NULL
                     AND    cr.cash_receipt_id               = msd.cash_receipt_id
                     AND    cr.set_of_books_id               = aeh.ledger_id
                     AND    cr.type                          = 'MISC'
                     AND    cust.cust_account_id(+)          = cr.pay_from_customer
                     AND    party.party_id(      +)          = cust.party_id
                     AND    aeh.je_category_name             = 'Misc Receipts'
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ ADJ : AR adjustments / credit memos ============================ */
                     SELECT
                            'ADJ'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(party.party_name, s.gel_attribute1)
                          , adj.adjustment_number
                          , adj.apply_date
                          , TO_CHAR(adj.creation_date, 'MM/DD/YY')
                          , NVL(ael.description, trxl.description)
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                        s
                          , xla_ae_lines              ael
                          , xla_ae_headers            aeh
                          , xla_distribution_links    xdl
                          , ar_distributions_all      ada
                          , ar_adjustments_all        adj
                          , ra_customer_trx_all       trx
                          , ra_customer_trx_lines_all trxl
                          , hz_cust_accounts          cust
                          , hz_parties                party
                     WHERE  s.je_source                  = 'Receivables'
                     AND    ael.gl_sl_link_id            = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table         = s.gl_sl_link_table
                     AND    ael.ledger_id                = s.ledger_id
                     AND    TO_NUMBER(s.reference_8)     = ael.ae_line_num
                     AND    TO_NUMBER(s.reference_7)     = ael.ae_header_id
                     AND    aeh.ae_header_id             = ael.ae_header_id
                     AND    aeh.ledger_id                = s.ledger_id
                     AND    aeh.application_id           = 222
                     AND    xdl.ae_header_id             = ael.ae_header_id
                     AND    xdl.ae_line_num              = ael.ae_line_num
                     AND    xdl.event_id                 = aeh.event_id
                     AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                     AND    ada.line_id                  = xdl.source_distribution_id_num_1
                     AND    ada.source_table IN ('ADJ'
                                               , 'RA')
                            /* FIX 5: DECODE keeps RA rows (adj = NULL) but matches an adjustment only for source_table = 'ADJ' */
                     AND    adj.adjustment_id(+) = DECODE(ada.source_table
                                                        , 'ADJ', ada.source_id)
                     AND    NVL(adj.org_id(+), -99)      = NVL(ada.org_id, -99)
                     AND    trx.customer_trx_id(      +) = adj.customer_trx_id
                     AND    trxl.customer_trx_id(     +) = adj.customer_trx_id
                     AND    trxl.customer_trx_line_id(+) = adj.customer_trx_line_id
                     AND    cust.cust_account_id(     +) = trx.bill_to_customer_id
                     AND    party.party_id(           +) = cust.party_id
                     AND    aeh.je_category_name IN ('Adjustment'
                                                   , 'Credit Memos')
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.rec_f = 'Y')
                     
                     UNION ALL
                     /* ============================ FA : Fixed Assets ============================ */
                     SELECT
                            'FA'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(TO_CHAR(fth.asset_id), s.gel_attribute1)
                          , TO_CHAR(fth.transaction_header_id)
                          , fth.transaction_date_entered
                          , TO_CHAR(fth.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                     s
                          , xla_ae_lines           ael
                          , xla_ae_headers         aeh
                          , xla_distribution_links xdl
                          , fa_transaction_headers fth
                     WHERE  s.je_source                      = 'Assets'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.accounting_line_code         LIKE 'FA%'
                     AND    fth.transaction_header_id(+)     = xdl.source_distribution_id_num_1
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.fa_f  = 'Y')
                     
                     UNION ALL
                     /* ============================ CM : Cash Management ============================ */
                     /* FIX 1: gl_code_combinations gcc (no join predicate = cartesian product) removed from this block */
                     SELECT
                            'CM'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , aeh.je_category_name
                          , s.period_name
                          , TO_CHAR(ael.accounting_date, 'MM/DD/YY')
                          , NVL(cet.attribute1, s.gel_attribute1)
                          , TO_CHAR(cet.transaction_id)
                          , cet.transaction_date
                          , TO_CHAR(cet.creation_date, 'MM/DD/YY')
                          , ael.description
                          , ael.currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   jl                       s
                          , xla_ae_lines             ael
                          , xla_ae_headers           aeh
                          , xla_distribution_links   xdl
                          , ce_external_transactions cet
                     WHERE  s.je_source                      = 'Cash Management'
                     AND    ael.gl_sl_link_id                = s.gl_sl_link_id
                     AND    ael.gl_sl_link_table             = s.gl_sl_link_table
                     AND    ael.ledger_id                    = s.ledger_id
                     AND    aeh.ae_header_id                 = ael.ae_header_id
                     AND    aeh.ledger_id                    = s.ledger_id
                     AND    xdl.ae_header_id                 = ael.ae_header_id
                     AND    xdl.ae_line_num                  = ael.ae_line_num
                     AND    xdl.event_id                     = aeh.event_id
                     AND    xdl.accounting_line_code         LIKE 'EXT%'
                     AND    cet.transaction_id(+)            = xdl.source_distribution_id_num_1
                     AND    aeh.gl_transfer_status_code      = 'Y'
                     AND    aeh.accounting_entry_status_code = 'F'
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.cm_f  = 'Y')
                     
                     UNION ALL
                     /* ============================ CA : Cost Accounting (dedicated branch, FIX 8) ============================
                     Strict XLA joins (application 707, ledger, event) so a GL line can never pick up a second header / event / distribution.
                     Enrichment (ci) is joined on the XLA header only -> one row per header, no row multiplication.
                     The generic GL branch below EXCLUDES 'Cost Accounting', so nothing is returned twice.
                     line_type is kept as 'GL' to keep the output contract; change to 'CA' if you want to isolate these rows.          */
                     SELECT
                            'GL'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , s.je_category
                          , s.period_name
                          , TO_CHAR(s.effective_date, 'MM/DD/YY')
                          , NVL(ci.vendor_name, s.gel_attribute1) -- Vendor (PO supplier), else line attribute1
                          , xte.transaction_number
                          , xe.transaction_date
                          , NULL
                          , NVL(s.je_line_description, xal.description)
                          , s.hdr_currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , ci.category_name        -- Product_Category
                          , ci.item_number          -- Item
                          , ci.item_description     -- Item_Description
                          , gc.segment4             -- Location (always, like AP / AR)
                          , gc.chart_of_accounts_id -- loc_coa_id
                          , ci.po_number            -- PO_Number
                     FROM   jl                       s
                          , xla_ae_lines             xal
                          , xla_ae_headers           xah
                          , xla_events               xe
                          , xla_transaction_entities xte
                          , xla_distribution_links   xdl
                          , cst_item                 ci
                          , gl_code_combinations     gc
                     WHERE  s.je_source               = 'Cost Accounting'
                     AND    xal.gl_sl_link_id         = s.gl_sl_link_id
                     AND    xal.gl_sl_link_table      = s.gl_sl_link_table
                     AND    xal.ledger_id             = s.ledger_id
                     AND    xal.application_id        = 707
                     AND    xah.ae_header_id          = xal.ae_header_id
                     AND    xah.application_id        = 707
                     AND    xah.ledger_id             = s.ledger_id
                     AND    xe.event_id               = xah.event_id
                     AND    xe.application_id         = 707
                     AND    xte.entity_id             = xe.entity_id
                     AND    xte.application_id        = 707
                     AND    xdl.ae_header_id          = xal.ae_header_id
                     AND    xdl.ae_line_num           = xal.ae_line_num
                     AND    xdl.event_id              = xah.event_id
                     AND    xdl.application_id        = 707
                     AND    ci.ae_header_id(       +) = xah.ae_header_id
                     AND    gc.code_combination_id(+) = s.code_combination_id
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.cst_f = 'Y')
                     
                     UNION ALL
                     /* ============================ GL : subledger-backed GL (Receipt Accounting enriched / others, NOT Cost Accounting) ============================
                     FIX 9 (simplified): for je_source = 'Receipt Accounting' the six enrichment columns are filled through rcpt_item (one row per XLA header).
                     PO_Number shows the PO number only (interorg / transfer receipts without a PO stay blank).
                     rr is outer joined to xah only (DECODE on the non-outer side), gc to s only -> no ORA-01417.                          */
                     SELECT
                            'GL'
                          , s.je_source
                          , s.geh_posted_date
                          , s.geh_creation_date
                          , s.je_batch_id
                          , s.batch_created_by
                          , s.journal_name
                          , s.batch_name
                          , s.batch_description
                          , s.posting_acct_seq_value
                          , s.je_category
                          , s.period_name
                          , TO_CHAR(s.effective_date, 'MM/DD/YY')
                          , NVL(rd.vendor_name, s.gel_attribute1)
                          , xte.transaction_number
                          , xe.transaction_date
                          , NULL
                          , NVL(s.je_line_description, xal.description)
                          , s.hdr_currency_code
                          , s.je_header_id
                          , s.je_line_num
                          , s.je_line_description
                          , s.je_hdr_description
                          , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr)
                          , s.code_combination_id
                          , s.chart_of_accounts_id
                          , rd.category_name    -- Product_Category
                          , rd.item_number      -- Item
                          , rd.item_description -- Item_Description
                          ,
                            CASE
                            WHEN
                              s.je_source = 'Receipt Accounting'
                            THEN
                              gc.segment4
                            END -- Location
                          ,
                            CASE
                            WHEN
                              s.je_source = 'Receipt Accounting'
                            THEN
                              gc.chart_of_accounts_id
                            END          -- loc_coa_id
                          , rd.po_number -- PO_Number
                     FROM   jl                       s
                          , xla_ae_lines             xal
                          , xla_ae_headers           xah
                          , xla_events               xe
                          , xla_transaction_entities xte
                          , xla_distribution_links   xdl
                            -- , rcpt_item rr
                          , RCP_DETAILS          rd
                          , gl_code_combinations gc
                     WHERE  s.je_source NOT IN ('Receivables'
                                              , 'Cash Management'
                                              , 'Cost Accounting')
                     AND    (
                              s.je_source NOT IN ('Payables'
                                                , 'Assets')
                              OR s.batch_name LIKE 'Reverses%' )
                            /* FIX 6: gl_sl_link_table now matched as well */
                     AND    xal.gl_sl_link_id    = s.gl_sl_link_id
                     AND    xal.gl_sl_link_table = s.gl_sl_link_table
                     AND    xah.ae_header_id     = xal.ae_header_id
                     AND    xah.ledger_id        = s.ledger_id
                     AND    xe.event_id          = xah.event_id
                     AND    xte.entity_id        = xe.entity_id
                     AND    xdl.ae_header_id     = xal.ae_header_id
                     AND    xdl.ae_line_num      = xal.ae_line_num
                     AND    rd.transaction_id(+) = DECODE(s.je_source
                                                        , 'Receipt Accounting', xte.source_id_int_1)
                     AND    gc.code_combination_id(+) = s.code_combination_id
                     
                     UNION ALL
                     /* ============================ GL (2) : manual / conversion / reversal journals (no XLA) ============================ */
                     SELECT
                            'GL'
                          , geh.je_source
                          , TO_CHAR(geh.posted_date, 'MM/DD/YY')
                          , TO_CHAR(geh.creation_date, 'MM/DD/YY')
                          , gjb.je_batch_id
                          , gjb.created_by
                          , geh.name
                          , gjb.name
                          , gjb.description
                          , geh.posting_acct_seq_value
                          , geh.je_category
                          , geh.period_name
                          , TO_CHAR(gel.effective_date, 'MM/DD/YY')
                          , gel.attribute1
                          , NULL
                          , NULL
                          , NULL
                          , gel.description
                          , geh.currency_code
                          , geh.je_header_id
                          , gel.je_line_num
                          , gel.description
                          , geh.description
                          , NVL(gel.accounted_dr, 0) - NVL(gel.accounted_cr, 0)
                          , gel.code_combination_id
                          , led.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   gl_je_headers geh
                          , led
                          , gl_je_lines          gel
                          , gl_je_batches        gjb
                          , srcs                 gjs
                          , gl_code_combinations gcc
                     WHERE  geh.ledger_id            = led.ledger_id
                     AND    gel.je_header_id         = geh.je_header_id
                     AND    gel.ledger_id            = geh.ledger_id
                     AND    gjb.je_batch_id          = geh.je_batch_id
                     AND    gjs.je_source_name       = geh.je_source
                     AND    gcc.code_combination_id  = gel.code_combination_id
                     AND    gcc.chart_of_accounts_id = led.chart_of_accounts_id
                     AND    geh.status               = 'P'
                     AND    geh.je_source NOT IN ('Cash Management')
                     AND    (
                              (
                                geh.je_source = 'Payables'
                                AND gjb.name  LIKE 'Reverses%' )
                              OR (
                                geh.je_source = 'Assets'
                                AND gjb.name  LIKE 'Reverses%' )
                              OR (
                                geh.je_source = 'Receivables'
                                AND gjb.name  LIKE 'Reverses%' )
                              OR (
                                gjs.user_je_source_name = 'Conversion' )
                              OR (
                                gjs.user_je_source_name = 'Manual' ) )
                     AND    geh.period_name IN
                            (
                                   SELECT
                                          p.period_name
                                   FROM   per p)
                     AND    geh.je_source IN
                            (
                                   SELECT
                                          ss.je_source_name
                                   FROM   src_sel ss)
                     AND    (
                              COALESCE(NULL, :p_acct_from) IS NULL
                              OR gcc.segment3 IN (:p_acct_from) )
                     AND    (
                              COALESCE(NULL, :p_dept_from) IS NULL
                              OR gcc.segment2 IN (:p_dept_from) )
                     
                     UNION ALL
                     /* ============================ CURRADJ : currency conversion adjustment (computed) ============================ */
                     SELECT
                            'CURRADJ'
                          , 'Adjustment'
                          , TO_CHAR(SYSDATE, 'MM/DD/YY')
                          , TO_CHAR(SYSDATE, 'MM/DD/YY')
                          , NULL
                          , NULL
                          , 'ADJ-'
                            ||gcc.segment1
                            ||'-'
                            ||gcc.segment2
                          , 'ADJ-'
                            ||gcc.segment1
                            ||'-'
                            ||gcc.segment2
                          , NULL
                          , NULL
                          , 'Adjustment'
                          , gb.period_name
                          , TO_CHAR(glp.end_date, 'MM/DD/YY')
                          , 'Currency Conversion Adj'
                          , NULL
                          , glp.end_date
                          , TO_CHAR(glp.end_date, 'MM/DD/YY')
                          , 'ADJ-'
                            ||gcc.segment1
                            ||'-'
                            ||gcc.segment2
                          , gb.currency_code
                          , NULL
                          , NULL
                          , 'ADJ-'
                            ||gcc.segment1
                            ||'-'
                            ||gcc.segment2
                          , 'ADJ-'
                            ||gcc.segment1
                            ||'-'
                            ||gcc.segment2
                          , ROUND( ( (gb_tr.period_net_dr - gb_tr.period_net_cr) - ( (gb.period_net_dr - gb.period_net_cr) * (
                              CASE
                              WHEN
                                gcc.segment2    LIKE '1%'
                                OR gcc.segment2 LIKE '2%'
                                OR gcc.segment2 LIKE '3%'
                              THEN
                                (
                                       SELECT
                                              gdr.conversion_rate
                                       FROM   gl_daily_rates gdr
                                       WHERE  gdr.from_currency       = gb.currency_code
                                              AND gdr.to_currency     = 'USD'
                                              AND gdr.conversion_type = 'Corporate'
                                              AND gdr.conversion_date = glp.end_date )
                              WHEN
                                gcc.segment2    LIKE '4%'
                                OR gcc.segment2 LIKE '5%'
                                OR gcc.segment2 LIKE '6%'
                                OR gcc.segment2 LIKE '7%'
                                OR gcc.segment2 LIKE '8%'
                                OR gcc.segment2 LIKE '9%'
                              THEN
                                (
                                       SELECT
                                              ROUND(gdr.conversion_rate, 5)
                                       FROM   gl_daily_conversion_types gdct
                                            , gl_daily_rates            gdr
                                            , gl_periods                gp1
                                       WHERE  gdct.user_conversion_type = 'Period Average'
                                              AND gdct.conversion_type  = gdr.conversion_type
                                              AND gdr.conversion_date   = gp1.end_date
                                              AND gp1.period_name       = gb.period_name
                                              AND gdr.from_currency     = gb.currency_code
                                              AND gdr.to_currency       = 'USD' )
                              ELSE
                                1
                              END ) ) ), 2)
                          , gcc.code_combination_id
                          , gcc.chart_of_accounts_id
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                          , NULL
                     FROM   gl_balances gb_tr
                          , gl_balances gb
                          , led
                          , gl_code_combinations gcc
                          , gl_translation_rates gtr
                          , gl_periods           glp
                     WHERE  gb_tr.translated_flag = 'Y'
                     AND    gb.translated_flag IS NULL
                     AND    gb.ledger_id            = gb_tr.ledger_id
                     AND    gb.period_name          = gb_tr.period_name
                     AND    gb.code_combination_id  = gb_tr.code_combination_id
                     AND    led.ledger_id           = gb.ledger_id
                     AND    gcc.code_combination_id = gb.code_combination_id
                     AND    gtr.set_of_books_id     = gb.ledger_id
                     AND    gtr.period_name         = gb.period_name
                     AND    gtr.to_currency_code    = 'USD'
                     AND    glp.period_name         = gb.period_name
                     AND    gb_tr.period_name IN
                            (
                                   SELECT
                                          p.period_name
                                   FROM   per p)
                     AND    gb.period_name IN
                            (
                                   SELECT
                                          p.period_name
                                   FROM   per p)
                     AND    (
                              COALESCE(NULL, :p_acct_from) IS NULL
                              OR gcc.segment3 IN (:p_acct_from) )
                     AND    (
                              COALESCE(NULL, :p_dept_from) IS NULL
                              OR gcc.segment2 IN (:p_dept_from) )
                     AND    EXISTS
                            (
                                   SELECT
                                          /*+ NO_UNNEST */
                                          1
                                   FROM   src_flags f
                                   WHERE  f.all_f = 'Y'
                                   OR     f.adj_f = 'Y') ) u
                   /* P_VENDOR / P_TRX_NUM: applied on the union so the optimizer can push them into every branch */
            WHERE  (
                     COALESCE(NULL, :p_vendor) IS NULL
                     OR u.vendor_customer_name IN (:p_vendor) )
            AND    (
                     COALESCE(NULL, :p_trx_num) IS NULL
                     OR TO_CHAR(NVL(u.transaction_number, u.je_line_num)) IN (:p_trx_num) ) )
     /* ---------------- Flexfield descriptions once per distinct code combination ---------------- */
   , cc_desc AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   gcc.code_combination_id
                 , gcc.chart_of_accounts_id
                 , gcc.segment1
                 , gcc.segment2
                 , gcc.segment3
                 , gcc.segment4
                 , gcc.segment5
                 , gcc.segment6
                 , gcc.segment7
                 , gcc.segment8
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)
                          FROM   dual) AS d1
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)
                          FROM   dual) AS d2
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3)
                          FROM   dual) AS d3
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4)
                          FROM   dual) AS d4
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 5, gcc.segment5)
                          FROM   dual) AS d5
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6)
                          FROM   dual) AS d6
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 7, gcc.segment7)
                          FROM   dual) AS d7
                 , (
                          SELECT
                                 gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 8, gcc.segment8)
                          FROM   dual)  AS d8
            FROM   gl_code_combinations gcc
            WHERE  gcc.code_combination_id IN
                   (
                          SELECT
                                 l.code_combination_id
                          FROM   lines l) )
   , appr AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       lg.je_batch_id
                     , MIN(lg.user_id)  AS user_id -- old code: ROWNUM = 1 (arbitrary)
              FROM     gl_je_action_log lg
              WHERE    lg.action_code = 'APPROVED'
              AND      lg.je_batch_id IN
                       (
                              SELECT
                                     l.je_batch_id
                              FROM   lines l)
              GROUP BY lg.je_batch_id )
/* ---------------- Final shape: identical column names / order to the original report ---------------- */
SELECT
       l.line_type
     , c.segment1 AS Company
     , c.segment2 AS Department
     , c.segment3 AS Account
     , c.segment4 AS Location
     , c.segment5 AS Product
     , c.segment6 AS Intercompany
     , c.segment7 AS Future1
     , c.segment8 AS Future2
     , c.d1       AS company_desc
     , c.segment2 AS Department_2
     , c.d2       AS Department_name
     , c.d3       AS natural_Account_Desc
     , TRANSLATE(l.journal_name, '_'
       ||CHR(10)
       ||CHR(13), '_') AS journal_name
     , l.batch_name
     , l.batch_description
     , l.posting_acct_seq_value
     , NVL(ap.user_id, 'N/A') AS final_approver
     , l.geh_creation_date    AS geh_creation_Date
     , l.geh_posted_date      AS geh_posted_date
     , l.batch_created_by
     , gs.user_je_source_name     AS je_source
     , gcat.user_je_category_name AS je_category_name
     , l.period_name
     , l.accounting_date
     , c.segment1
       ||'-'
       ||c.segment2
       ||'-'
       ||c.segment3
       ||'-'
       ||c.segment4
       ||'-'
       ||c.segment5
       ||'-'
       ||c.segment6
       ||'-'
       ||c.segment7
       ||'-'
       ||c.segment8 AS all_segments
     , c.d1
       ||'-'
       ||c.d2
       ||'-'
       ||c.d3
       ||'-'
       ||c.d4
       ||'-'
       ||c.d5
       ||'-'
       ||c.d6
       ||'-'
       ||c.d7
       ||'-'
       ||c.d8 AS all_segments_desc
     , l.vendor_customer_name
     , TO_CHAR(NVL(l.transaction_number, l.je_line_num)) AS transaction_number
     , TO_CHAR(l.transaction_date, 'MM/DD/YY')           AS transaction_date
     , l.trx_creation_date                               AS trx_creation_Date
     , l.line_description
     , l.currency_code
     , l.je_header_id
     , l.je_line_num
     , TRANSLATE(l.je_line_description, '_'
       ||CHR(10)
       ||CHR(13), '_') AS je_line_description
     , TRANSLATE(l.je_hdr_description, '_'
       ||CHR(10)
       ||CHR(13), '_')              AS je_hdr_description
     , ROUND(l.accounted_amount, 2) AS accounted_amount
     , l.code_combination_id
     , l.chart_of_accounts_id
     , l.product_category AS Product_Category
     , l.item             AS Item
     , l.item_description AS Item_Description
     ,
       CASE
       WHEN
         l.loc_segment4 IS NOT NULL
       THEN
         (
                SELECT
                       gl_flexfields_pkg.get_description_sql(l.loc_coa_id, 4, l.loc_segment4)
                FROM   dual)
       END         AS Location_Description
     , l.po_number AS PO_Number
FROM   lines       l
     , cc_desc     c
     , srcs        gs
     , cats        gcat
     , appr        ap
WHERE  c.code_combination_id    = l.code_combination_id
AND    c.chart_of_accounts_id   = l.chart_of_accounts_id
AND    gs.je_source_name(    +) = l.je_source
AND    gcat.je_category_name(+) = l.je_category_name
AND    ap.je_batch_id(       +) = l.je_batch_id