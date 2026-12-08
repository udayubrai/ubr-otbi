-- ============================================================
-- REPORT  : Receipts Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORG_PARAMETERS, CST_COST_ORGS_V, CST_DEL_ONHAND_DETAILS, CST_DEL_ONHAND_VALUATIONS, CST_TRANSACTIONS, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, GL_LEDGERS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, RCV_SHIPMENT_HEADERS, RCV_TRANSACTIONS
-- PARAMS  : :P_AS_OF_DATE, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_DOC_TYPE, :P_FROM_DATE, :P_ITEM_DESCRIPTION, :P_ITEM_NUM, :P_SUMMARY, :P_TO_DATE, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 35.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
Report Name : MD FIFO Valuation Report
--*-----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N L O G
--*-----------------------------------------------------------------------------------------------*
--* Date-------Author-------------------------------Description

----------------------------------------------------------------*
--* 14Apr23----Sudhakar Doddi/ Amol Budgujar--------Customized FIFO Valuation report at receipt and warehouse level
--  24Apr23----Amol Badjujar Group name-------------(MD Category) derivation logic
--*-----------------------------------------------------------------------------------------------*
*/
SELECT
       *
       -- CRA val_unit_id  = 300000009252017
FROM
       ( WITH iod AS
       (
           SELECT
                  p.organization_id
                , p.legal_entity_id legal_entity
                , hou.name organization_name
                , p.organization_code
           FROM
                  HR_ORGANIZATION_UNITS_F_TL hou
                , inv_org_parameters p
           WHERE
                  p.organization_id = hou.organization_id
           AND    TRUNC(sysdate) BETWEEN hou.EFFECTIVE_START_DATE AND hou.EFFECTIVE_END_DATE
           AND    hou.LANGUAGE = USERENV('LANG') ) , MD_Category AS
       (
           SELECT
                  *
           FROM
                  (
                      SELECT
                             e.inventory_item_id
                           , e.organization_id
                           , e.attribute_char1 MD_Master_Category
                           , e.attribute_char2 MD_Sub_Category
                           , e.attribute_char3 MD_Sub_Sub_Category
                           , e.attribute_char4 MD_ABC_Framework
                           , e.attribute_char5 Licensor
                           , e.attribute_char6 Brand
                           , e.category_code
                           , ROW_NUMBER() OVER
                                               (
                                                   PARTITION BY organization_id
                                                     , inventory_item_id
                                                   ORDER BY version_start_date DESC
                                               )
                             AS row_num
                           , e.LAST_UPDATE_DATE
                      FROM
                             EGO_ITEM_EFF_B e
                      WHERE
                             UPPER(e.context_code) IN ( 'MD_CATEGORY' )
                      AND    implementation_date IS NOT NULL
                      AND    acd_type = 'PROD'
                      AND    SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
           WHERE
                  row_num = 1 ) ,a AS
       (
           SELECT
                  caod.cost_org_id
                , caod.cost_book_id
                , caod.val_unit_id
                , caod.rec_trxn_id
                , caod.inventory_item_id
                , caod.cost_element_id
                , cost_element_code
                , cost_element_type
                , MAX(DECODE(cost_method_code
                    , 'STANDARD' ,standard_cost
                        , 'PERPETUAL_AVERAGE',perp_average_cost
                            , 'ACTUAL' ,unit_cost) ) unit_cost
                , uom_code
                , currency_code
                , cost_method_code
                , period_name
           FROM
                  cst_del_onhand_details caod
                , cst_cost_elements_b ce
           WHERE
                  1                    =1
           and    cost_element_code    != 'SHIPPING COST'
           and    caod.cost_element_id = ce.cost_element_id
           AND    caod.cost_org_id =:p_cost_org_id
           AND    caod.cost_book_id =:p_cost_book_id
           AND    nvl(:p_as_of_date, SYSDATE) BETWEEN start_date AND end_date
           GROUP BY
                  caod.cost_org_id
                , caod.cost_book_id
                , caod.val_unit_id
                , caod.rec_trxn_id
                , caod.inventory_item_id
                , caod.cost_element_id
                , cost_element_code
                , cost_element_type
                , caod.uom_code
                , caod.currency_code
                , caod.cost_method_code
                , caod.period_name ) ,b AS
       (
           SELECT
                  cdov.cost_org_id
                , cdov.cost_book_id
                , cdov.period_name
                , cdov.val_unit_id
                , cdov.rec_trxn_id
                , cdov.inventory_item_id
                , cdov.inventory_org_id
                , cdov.subinventory_code
                , cdov.country_of_origin_code
                , cdov.locator_id
                , cdov.project_id
                , cdov.task_id
                , SUM(cdov.quantity_onhand) total_quantity
                , DECODE(cdov.cost_method_code
                    , 'STANDARD' ,standard_cost
                        , 'PERPETUAL_AVERAGE',perp_average_cost
                            , 'ACTUAL' ,unit_cost) total_unit_cost
           FROM
                  cst_del_onhand_valuations cdov
           WHERE
                  cdov.cost_org_id =:p_cost_org_id
           AND    cdov.cost_book_id =:p_cost_book_id
           AND    nvl(:p_as_of_date, SYSDATE) BETWEEN start_date AND end_date
           GROUP BY
                  cdov.cost_org_id
                , cdov.cost_book_id
                , cdov.period_name
                , cdov.val_unit_id
                , cdov.rec_trxn_id
                , cdov.inventory_item_id
                , cdov.inventory_org_id
                , cdov.subinventory_code
                , cdov.country_of_origin_code
                , cdov.locator_id
                , cdov.project_id
                , cdov.task_id
                , DECODE(cdov.cost_method_code
                    , 'STANDARD' ,standard_cost
                        , 'PERPETUAL_AVERAGE',perp_average_cost
                            , 'ACTUAL' ,unit_cost) ) ,c AS
       (
           SELECT
                  b.cost_org_id
                , b.cost_book_id
                , b.inventory_item_id
                , b.val_unit_id
                , b.rec_trxn_id
                , a.uom_code
                , a.cost_method_code
                , b.total_quantity sum_quantity
                , b.total_quantity quantity
                , a.unit_cost unit_cost
                , nvl(a.unit_cost * b.total_quantity,0) value
                , a.cost_element_id cost_element_id
                , a.currency_code AS functional_currency
                , a.cost_element_code
                , a.cost_element_type
                , b.inventory_org_id
                , b.subinventory_code
                , b.country_of_origin_code
                , b.locator_id
                , b.project_id
                , b.task_id
           FROM
                  a
                , b
           WHERE
                  b.cost_org_id       = a.cost_org_id
           AND    b.cost_book_id      = a.cost_book_id
           AND    b.val_unit_id       = a.val_unit_id
           AND    b.inventory_item_id = a.inventory_item_id
           AND    a.period_name       = b.period_name
           AND    (
                      b.rec_trxn_id = a.rec_trxn_id )
           
           UNION
           
           SELECT
                  b.cost_org_id
                , b.cost_book_id
                , b.inventory_item_id
                , b.val_unit_id
                , b.rec_trxn_id
                , a.uom_code
                , a.cost_method_code
                , b.total_quantity sum_quantity
                , b.total_quantity quantity
                , a.unit_cost unit_cost
                , nvl(a.unit_cost * b.total_quantity,0) value
                , a.cost_element_id cost_element_id
                , a.currency_code AS functional_currency
                , a.cost_element_code
                , a.cost_element_type
                , b.inventory_org_id
                , b.subinventory_code
                , b.country_of_origin_code
                , b.locator_id
                , b.project_id
                , b.task_id
           FROM
                  a
                , b
           WHERE
                  b.cost_org_id       = a.cost_org_id
           AND    b.cost_book_id      = a.cost_book_id
           AND    b.val_unit_id       = a.val_unit_id
           AND    b.inventory_item_id = a.inventory_item_id
           AND    a.period_name       = b.period_name
           AND    (
                      a.rec_trxn_id =-1 ) ) ,receipts AS
       (
           select
                  rsh.shipment_num
                , rsh.receipt_num
                , rsh.vendor_id
                , rsh.receipt_source_code
                , rcptd.receipt_date
                , rcptd.source_document_code
                , rt.transfer_order_line_id
                , rt.transaction_id rcv_transaction_id
                , itol.attribute_category
                , itol.attribute_char1
                , itol.attribute_char2
                , itol.attribute_char3
                ,
                  CASE
                  when
                      rcptd.source_document_code = 'PO'
                  then
                      hp.party_name
                  when
                      rcptd.source_document_code = 'TRANSFER ORDER'
                  then
                      CASE
                      when
                          itol.attribute_category = 'XFER ORDER MANAGEMENT'
                      then
                          itol.attribute_char4
                      else
                          null
                      end
                  else
                      NULL
                  end Vendor
                , rt.TRANSACTION_type
           from
                  rcv_shipment_headers rsh
                , rcv_transactions rt
                , (
                      select
                             rtr.shipment_header_id
                           , rtr.source_document_code
                           , min (rtr.transaction_date) receipt_date
                      from
                             rcv_transactions rtr
                      where
                             1                    =1
                      and    rtr.transaction_type = 'RECEIVE'
                      group by
                             rtr.shipment_header_id
                           , rtr.source_document_code) rcptd
                         , inv_transfer_order_lines itol
                         , poz_suppliers sup
                         , hz_parties hp
           where
                  1                         =1
           and    rsh.shipment_header_id    = rcptd.shipment_header_id
           and    rsh.shipment_header_id    = rt.shipment_header_id
           and    rt.transaction_type       = 'DELIVER'
           and    rt.transfer_order_line_id = itol.line_id(+)
           and    rt.vendor_id              = sup.vendor_id(+)
           and    sup.party_id              = hp.party_id(+) )--
       --
       --
     , base_data as
       (
           SELECT
                  uom.unit_of_measure uom_code
                , c.rec_trxn_id
                , c.sum_quantity
                , c.quantity
                , c.unit_cost
                , c.value
                , c.cost_element_id
                , c.functional_currency
                  -- , nvl(ct.txn_source_doc_type,ct.txn_source_ref_doc_type)     AS txn_source_doc_type
                  -- , nvl(flv_srdt.meaning,ct.txn_source_ref_doc_type)  AS txn_source_ref_doc_type
                  -- , nvl(flv_sdt.meaning,ct.txn_source_doc_type)  AS txn_source_doc_type
                  -- , nvl(ct.txn_source_doc_number,ct.txn_source_ref_doc_number) AS txn_source_doc_number
                -- , nvl(flv_srdt.meaning,ct.txn_source_ref_doc_type) || ' ~ ' || ct.txn_source_ref_doc_number as trx_source_ref
                , ct.txn_source_ref_doc_number as trx_source_ref
                , nvl(flv_sdt.meaning,ct.txn_source_doc_type) || ' ~ ' || ct.txn_source_doc_number          AS trx_source
                , ct.transaction_date
                , co.cost_org_name
                , cb.cost_book_code
                , vu.val_unit_code
                , c.cost_element_code cost_element_code
                , c.cost_element_type cost_element_type
                , iod.organization_name AS inv_org_name
                , c.subinventory_code
                , gl.name AS ledger_name
                , iod.legal_entity
                , fl.meaning
                , c.country_of_origin_code
                , rcpt.shipment_num
                , rcpt.receipt_num
                , nvl(rcpt.receipt_date, ct.transaction_date) receipt_date
                , rcpt.vendor
                  -- , ct.txn_source_ref_doc_type src_ref_doc_type
                  -- , ct.txn_source_ref_doc_number src_ref_doc_num
                , mdc.MD_Master_Category || decode(mdc.MD_Sub_Category
                    , null ,''
                        , '-') || mdc.MD_Sub_Category || decode(mdc.MD_Sub_Sub_Category
                    , null ,''
                        , '-') || mdc.MD_Sub_Sub_Category Group_name
                , item.item_number item_code
                , item.description item_description
                , iod.organization_code inv_org_code
                ,
                  CASE
                  when
                      upper(c.cost_element_type) = 'MATERIAL'
                      and upper(c.cost_element_code) in ('TARIFF'
                                                      , 'DUTY'
                                                      , 'FREIGHT COST'
                                                      , 'INBOUND FREIGHT')
                  then
                      'Y'
                  else
                      'N'
                  end ImportCostElement
           FROM
                  c
                , cst_val_units_b vu
                , cst_val_structures_b vs
                , cst_cost_books_b cb
                , cst_cost_orgs_v co
                , cst_cost_org_books ccob
                , gl_ledgers gl
                , iod
                , cst_transactions ct
                , inv_units_of_measure_vl uom
                , fnd_lookup_values_vl fl
                , cst_cost_org_parameters ccop
                , receipts rcpt
                , MD_Category mdc
                , egp_system_items_vl item
                , fnd_lookup_values_vl flv_srdt
                , fnd_lookup_values_vl flv_sdt
           WHERE
                  1=1
                  --    and    rcpt.receipt_num = '1659'
           and    ct.cost_transaction_type   = 'RECEIPT'
           and    c.cost_method_code         = fl.lookup_code
           AND    fl.lookup_type             = 'CST_COST_METHODS'
           AND    c.val_unit_id              = vu.val_unit_id
           AND    vs.val_structure_id        = vu.val_structure_id
           AND    c.cost_book_id             = cb.cost_book_id
           AND    c.cost_org_id              = co.cost_org_id
           AND    c.cost_org_id              = ccob.cost_org_id
           AND    c.cost_book_id             = ccob.cost_book_id
           AND    ccob.ledger_id             = gl.ledger_id (+)
           AND    c.cost_org_id              = ccop.cost_org_id
           AND    c.inventory_org_id         = iod.organization_id
           AND    c.uom_code                 = uom.uom_code (+)
           AND    c.rec_trxn_id              = ct.transaction_id
           AND    c.cost_org_id              = ct.cost_org_id
           AND    c.cost_book_id             = ct.cost_book_id
           AND    c.val_unit_id              = ct.val_unit_id
           AND    c.inventory_item_id        = ct.inventory_item_id
           AND    ct.rcv_transaction_id      = rcpt.rcv_transaction_id(+)
           AND    c.inventory_item_id        = mdc.inventory_item_id(+)
           AND    c.inventory_org_id         = mdc.organization_id(+)
           AND    c.inventory_item_id        = item.inventory_item_id
           and    c.inventory_org_id         = item.organization_id
           and    ct.txn_source_ref_doc_type = flv_srdt.lookup_code(+)
           and    flv_srdt.lookup_type(+)    = 'ORA_CST_DOC_FLOW_TYPES'
           and    ct.txn_source_doc_type     = flv_sdt.lookup_code(+)
           and    flv_sdt.lookup_type(+)     = 'ORA_CST_DOC_FLOW_TYPES'
           AND    (
                      :P_item_num IS NULL
                  OR (
                          UPPER( item.item_number) LIKE UPPER('%' || :P_item_num || '%') ) )
           AND    (
                      :P_item_description IS NULL
                  OR (
                          UPPER(item.description) LIKE UPPER('%' || :P_item_description || '%') ) )
           AND    (
                      ct.txn_source_ref_doc_type IN (:P_doc_type)
                  OR COALESCE(:P_doc_type, NULL) IS NULL )
           AND    (
                      (
                          trunc(ct.transaction_date) BETWEEN :P_From_Date and :P_To_Date )
                      -- (trunc(rcpt.receipt_date) BETWEEN :P_From_Date and :P_To_Date )
                  OR (
                          :P_From_Date is null
                      and :P_To_Date is null) )
           AND    (
                      iod.organization_code IN (:P_Warehouse)
                  OR COALESCE(:P_Warehouse, NULL) IS NULL ) )
/*
select * from base_data
where 1=1 */
/*                --
--  Receipt level Summary
-- */
select
       bd.inv_org_code
     , bd.item_code
     , bd.item_description
     , bd.vendor
     , bd.shipment_num
     , bd.receipt_num
     , bd.receipt_date
     , bd.trx_source_ref
     , bd.trx_source
       -- , bd.txn_source_doc_type src_ref_doc_type
       --   , bd.src_ref_doc_type
       -- , bd.src_ref_doc_num
       -- , bd.source_ref
     , bd.transaction_date
     , :p_summary summary_flag
     , sum(
           case
           when
               bd.ImportCostElement = 'N'
           then
               bd.quantity
           else
               0
           end) quantity
--
--  Total Values
--		   
     , round(sum(
           CASE
           when
               upper(bd.cost_element_type) = 'MATERIAL'
               and upper(cost_element_code) in ('TARIFF'
                                             , 'DUTY'
                                             , 'FREIGHT COST'
                                             , 'INBOUND FREIGHT')
           then
               bd.value
           else
               0
           end),2) Import_value           -- Import value 
     , round(sum(
           CASE
           when
               upper(cost_element_code) in ('VENDOR COST')
           then
               bd.value
           else
               0
           end),2) prod_value       -- Proudct or vendor value 
     , round(sum(bd.value),2) total_value   --  Total value or landed cost value 
--
-- Unit level costs
--    
     , round(sum(
           CASE
           when
               upper(bd.cost_element_type) = 'MATERIAL'
               and upper(cost_element_code) in ('VENDOR COST')
           then
               bd.unit_cost
           else
               0
           end),2) prod_cost     -- Product or Vendor cost 
     , round(sum(
           CASE
           when
               upper(bd.cost_element_type) = 'MATERIAL'
               and upper(cost_element_code)  in ('TARIFF'
                                             , 'DUTY'
                                             , 'FREIGHT COST'
                                             , 'INBOUND FREIGHT')
           then
               bd.unit_cost
           else
               0
           end),2) import_cost     -- Import_cost 
     , sum(bd.unit_cost) unit_cost      -- Unit cost or landed cost
     , bd.Group_name
from
       base_data bd
where
       1                   =1
and    NVL(:p_summary,'Y') = 'N'
group by
       bd.inv_org_code
     , bd.item_code
     , bd.item_description
     , bd.vendor
     , bd.shipment_num
     , bd.receipt_num
     , bd.receipt_date
     , bd.trx_source_ref
     , bd.trx_source
       -- , bd.txn_source_doc_type
       -- , bd.src_ref_doc_num
       -- , bd.source_ref
     , bd.transaction_date
     , bd.Group_name
     , :p_summary

UNION

--
-- Warehouse level Summary
--
select
       bd.inv_org_code
     , NULL item_code
     , NULL item_description
     , NULL vendor
     , NULL shipment_num
     , NULL receipt_num
     , NULL receipt_date
     , NULL trx_source_ref
     , NULL trx_source
       -- , NULL src_ref_doc_type
       -- , NULL src_ref_doc_num
       -- , NULL source_ref
     , to_date(null) transaction_date
     , :p_summary summary_flag
     , sum(
           case
           when
               bd.ImportCostElement = 'N'
           then
               bd.quantity
           else
               0
           end) quantity
     , round(sum(
           CASE
           when
               upper(bd.cost_element_type) = 'MATERIAL'
               and upper(cost_element_code) in ('TARIFF'
                                             , 'DUTY'
                                             , 'FREIGHT COST'
                                             , 'INBOUND FREIGHT')
           then
               bd.value
           else
               0
           end),2) Import_value
     , round(sum(
           CASE
           when
               upper(cost_element_code) not in ('TARIFF'
                                             , 'DUTY'
                                             , 'FREIGHT COST'
                                             , 'INBOUND FREIGHT')
           then
               bd.value
           else
               0
           end),2) Inv_value
     , round(sum(bd.value),2) total_value
     , NULL prod_cost
     , NULL import_cost
     , NULL unit_cost
     , NULL Group_name
from
       base_data bd
where
       1                   =1
and    NVL(:p_summary,'Y') = 'Y'
group by
       bd.inv_org_code
     , :p_summary ) fq