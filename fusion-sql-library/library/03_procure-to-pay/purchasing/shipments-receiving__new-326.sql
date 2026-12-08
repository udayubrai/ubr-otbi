-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_TL, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COSTED_VU_COSTS_V, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FND_LOOKUP_VALUES_VL, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGERS, GL_PERIODS, INV_ITEM_LOCATIONS, INV_ORGANIZATION_DEFINITIONS_V, PER_PERSON_NAMES_F_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINE_TYPES_TL, PO_LINES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_BU_ID, :P_FROM_DATE, :P_FROM_MONTH, :P_SET_NAME, :P_TO_DATE, :P_TO_MONTH, :P_TYPE, :P_TZ_HRS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 326.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*********************************************************************************************************************************************************************
Report Name: Live PO Receipts
Changes:
____________________________________________________________________________________________________________________________________________________________________
Version   Date    DESCRIPTION                     by    Ticket#   Remark
____________________________________________________________________________________________________________________________________________________________________

********************************************************************************************************************************************************************
*/
WITH cst AS
  (
    SELECT
      SUM(unit_cost) unit_cost
    , inventory_item_id
    , cost_org_id
    , cost_book_id
    , val_unit_id
    , snapshot_date
    , eff_to_date
    FROM
      cst_costed_vu_costs_v
    WHERE
      SYSDATE BETWEEN NVL(snapshot_date,SYSDATE) AND NVL(eff_to_date,SYSDATE)
    GROUP BY
      inventory_item_id
    , cost_org_id
    , cost_book_id
    , val_unit_id
    , snapshot_date
    , eff_to_date
  )
, gp_StartDate AS
  (
    SELECT
      MIN(gp.start_date)  AS GPStartDate
    FROM
      gl_periods                     gp
    , inv_organization_definitions_v org
    WHERE
      gp.period_set_name       = :p_set_name
      AND gp.period_set_name   = org.period_set_name
      AND org.business_unit_id = :p_bu_id
      AND gp.period_name       = :p_from_month
  )
, -- Added by KFPang
  gp_EndDate AS
  (
    SELECT
      (MAX(gp.end_date)  AS GPEndDate
    FROM
      gl_periods                     gp
    , inv_organization_definitions_v org
    WHERE
      gp.period_set_name       = :p_set_name
      AND gp.period_set_name   = org.period_set_name
      AND org.business_unit_id = :p_bu_id
      AND gp.period_name       = :p_to_month
  )
, -- Added by KFPang
  orig_del AS
  (
    SELECT *
    FROM
      (
        SELECT
          pla.line_location_id
        , pla.from_co_seq
        , (pla.promised_date ) promised_date
        , ROW_NUMBER() OVER( PARTITION BY line_location_id ORDER BY
                            from_co_seq ASC ) AS rownumber
        FROM
          po_line_locations_archive_all pla
        , rcv_transactions              rt
        , rcv_shipment_headers          rsh
          --,inv_organization_definitions_v  org
        , gp_StartDate
        , gp_EndDate
        WHERE
          1 = 1
          --and org.business_unit_id = (:p_bu_id)
          AND pla.line_location_id = rt.po_line_location_id
          --and rt.transaction_type in ('DELIVER')
          AND
          (
            (
              'JMTD' = :p_type
              AND rt.transaction_type IN ('DELIVER')
            )
            OR
            (
              'RCTD' = :p_type
              AND rt.transaction_type IN ('RECEIVE')
            )
          )
          AND rsh.shipment_header_id = rt.shipment_header_id
          AND
          (
            (
              'JMTD'                   = :p_type
              AND rt.transaction_date >= gp_StartDate.GPStartDate
              AND rt.transaction_date <= gp_EndDate.GPEndDate
            )
            OR
            (
              'RCTD'                   = :p_type
              AND rt.transaction_date >= to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD')
              AND rt.transaction_date <= to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')  
            )
          )
      )
    WHERE
      rownum = 1
  )
/********************************* Main Query ***************************************/
SELECT *
FROM
  (
    /** By Journal Periods filter : Only Take in "Deliver to Stock" **/
    SELECT *
    FROM
      (
        SELECT
          led.name ledger_name
        , org.organization_code
        , org.business_unit_name
          --,rt.subinventory                                      --- Commented by sshaik for resolving SR502551
        , NVL(rt.subinventory,rsl.to_subinventory) subinventory --- Added by sshaik for resolving SR502551
        , iloc.segment1                            locator
        , item.item_number
        , NVL(itemt.description,pol.item_description) description
        , item.full_lead_time
        , cat.category_name
        , SUBSTR(item.attribute1,1,instr(item.attribute1,'.')-1) Product_line
        , SUBSTR(item.attribute1,instr(item.attribute1,'.')+1)   Revenue_type
        , icv.item_class_name
        , rsl.quantity_delivered
          --,nvl(rt.quantity,1)  quantity -- Removed by KFPang
        ,(rt.quantity + NVL(
                             (
                               SELECT
                                 NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction -- Partial correction for TRANSACTION_TYPE = 'CORRECT'
                               FROM
                                 Rcv_Transactions RcvTran
                               WHERE
                                 RcvTran.PO_Header_ID            = pol.po_header_id
                                 AND RcvTran.PO_Line_ID          = pol.po_line_id
                                 AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                 AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                 AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                 AND RcvTran.TRANSACTION_TYPE IN ('CORRECT')
                                 --and RcvTran.Parent_transaction_id = rt.transaction_ID  -- No Need as Only included Correct after DELIVER   	
                                 AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                 START WITH RcvTran.transaction_id       = rt.Transaction_id
                                 CONNECT BY Prior RcvTran.Transaction_ID = RcvTran.parent_transaction_id
                               GROUP BY
                                 RcvTran.PO_Header_ID
                               , RcvTran.PO_Line_ID
                               , RcvTran.PO_LINE_LOCATION_ID
                               , RcvTran.SHIPMENT_HEADER_ID
                               , RcvTran.SHIPMENT_LINE_ID
                            )
                            ,0) - NVL(
                                       (
                                         SELECT
                                           NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV -- TRANSACTION_TYPE = 'RETURN TO VENDOR'
                                         FROM
                                           Rcv_Transactions RcvTran
                                         WHERE
                                           RcvTran.PO_Header_ID              = pol.po_header_id
                                           AND RcvTran.PO_Line_ID            = pol.po_line_id
                                           AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                           AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                           AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                           AND RcvTran.TRANSACTION_TYPE      = 'RETURN TO VENDOR'
                                           AND RcvTran.Parent_transaction_id = rt.Parent_transaction_ID -- Only included RTV after DELIVER	
                                           AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                         GROUP BY
                                           RcvTran.PO_Header_ID
                                         , RcvTran.PO_Line_ID
                                         , RcvTran.PO_LINE_LOCATION_ID
                                         , RcvTran.SHIPMENT_HEADER_ID
                                         , RcvTran.SHIPMENT_LINE_ID
                                      )
                                      ,0) ) AS quantity -- Added by KFPang
        , rt.uom_code
          --,nvl(rt.primary_quantity,1) primary_quantity -- Removed by KFPANG
        ,(rt.Primary_quantity + NVL(
                                     (
                                       SELECT
                                         NVL(SUM(RcvTran.Primary_Quantity),0) AS TotalQty_Correction -- Partial correction for TRANSACTION_TYPE = 'CORRECT'
                                       FROM
                                         Rcv_Transactions RcvTran
                                       WHERE
                                         RcvTran.PO_Header_ID            = pol.po_header_id
                                         AND RcvTran.PO_Line_ID          = pol.po_line_id
                                         AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                         AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                         AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                         AND RcvTran.TRANSACTION_TYPE IN ('CORRECT')
                                         --and RcvTran.Parent_transaction_id = rt.transaction_ID  -- No Need as Only included Correct after DELIVER   	
                                         AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                         START WITH RcvTran.transaction_id       = rt.Transaction_id
                                         CONNECT BY Prior RcvTran.Transaction_ID = RcvTran.parent_transaction_id
                                       GROUP BY
                                         RcvTran.PO_Header_ID
                                       , RcvTran.PO_Line_ID
                                       , RcvTran.PO_LINE_LOCATION_ID
                                       , RcvTran.SHIPMENT_HEADER_ID
                                       , RcvTran.SHIPMENT_LINE_ID
                                    )
                                    ,0) - NVL(
                                               (
                                                 SELECT
                                                   NVL(SUM(RcvTran.Primary_Quantity),0) AS TotalQty_RTV -- TRANSACTION_TYPE = 'RETURN TO VENDOR'
                                                 FROM
                                                   Rcv_Transactions RcvTran
                                                 WHERE
                                                   RcvTran.PO_Header_ID              = pol.po_header_id
                                                   AND RcvTran.PO_Line_ID            = pol.po_line_id
                                                   AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                                   AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                                   AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                                   AND RcvTran.TRANSACTION_TYPE      = 'RETURN TO VENDOR'
                                                   AND RcvTran.Parent_transaction_id = rt.Parent_transaction_ID -- Only included RTV after DELIVER	
                                                   AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                                 GROUP BY
                                                   RcvTran.PO_Header_ID
                                                 , RcvTran.PO_Line_ID
                                                 , RcvTran.PO_LINE_LOCATION_ID
                                                 , RcvTran.SHIPMENT_HEADER_ID
                                                 , RcvTran.SHIPMENT_LINE_ID
                                              )
                                              ,0) ) AS primary_quantity 
        , rt.primary_uom_code
        , rsh.gl_date
        , rsh.waybill_airbill_num
        , rsh.receipt_num
        , (
            SELECT
              NVL2(RcvTran.Transaction_Date,CAST(RcvTran.Transaction_Date AS DATE),'') AS receipt_date
            FROM
              Rcv_Transactions RcvTran
            WHERE
              RcvTran.PO_Header_ID                           = pol.po_header_id
              AND RcvTran.PO_Line_ID                         = pol.po_line_id
              AND RcvTran.PO_LINE_LOCATION_ID                = pll.LINE_LOCATION_ID
              AND RcvTran.SHIPMENT_HEADER_ID                 = rsl.SHIPMENT_HEADER_ID
              AND RcvTran.SHIPMENT_LINE_ID                   = rsl.SHIPMENT_LINE_ID
              AND RcvTran.TRANSACTION_TYPE                   = 'RECEIVE'
              START WITH RcvTran.transaction_id              = rt.Transaction_id
              CONNECT BY Prior RcvTran.parent_Transaction_ID = RcvTran.transaction_id
          )
          AS receipt_date -- Added by KFPang
        , rsh.shipment_num
        ,(rt.transaction_date                  + ((:p_tz_hrs)/24))  transaction_date
        , extract(DAY FROM rt.transaction_date - poh.creation_date) lead_time
        , (
            SELECT DISTINCT
              gp.period_num
            FROM
              gl_periods                     gp
            , inv_organization_definitions_v org
            WHERE
              gp.period_set_name           = :p_set_name
              AND gp.period_set_name       = org.period_set_name
              AND org.business_unit_id     = :p_bu_id
              AND gp.ADJUSTMENT_PERIOD_FLAG='N'
              AND TO_CHAR(rt.transaction_date + ((8)/24),'YYYY-MM-DD') BETWEEN TO_CHAR((gp.start_date),'YYYY-MM-DD') AND TO_CHAR((gp.end_date),'YYYY-MM-DD')
          )
          AS trx_month 
        , (
            SELECT DISTINCT
              gp.period_year
            FROM
              gl_periods                     gp
            , inv_organization_definitions_v org
            WHERE
              gp.period_set_name           = :p_set_name
              AND gp.period_set_name       = org.period_set_name
              AND org.business_unit_id     = :p_bu_id
              AND gp.ADJUSTMENT_PERIOD_FLAG='N'
              AND TO_CHAR(rt.transaction_date + ((8)/24),'YYYY-MM-DD') BETWEEN TO_CHAR((gp.start_date),'YYYY-MM-DD') AND TO_CHAR((gp.end_date),'YYYY-MM-DD')
          )
                       AS trx_year 
        , poh.segment1    po_number
        , pol.line_num    po_line_num
        , (
            SELECT
              pol_TL.Description
            FROM
              PO_LINE_TYPES_TL pol_TL
            WHERE
              pol_TL.LINE_TYPE_ID = pol.LINE_TYPE_ID
              AND pol_TL.LANGUAGE = 'US'
          )
                                                                                                 line_type
        ,(poh.creation_date)                                                  creation_date
        ,(pll.NEED_BY_DATE )                                                  Requested_Dlv_date
        , ROUND ((pll.NEED_BY_DATE ) - (poh.creation_date )) LT_Based_Reqted_date
        , ROUND ((pll.promised_date) - (poh.creation_date )) LT_Based_Promised_date
        , ROUND ((pll.promised_date) - (pll.NEED_BY_DATE))   Prm_vs_req
        , supp.segment1                                                                           supp_code
        , supp.vendor_name                                                                        supp_name
        , site.vendor_site_code
        , site.country
        , prh.requisition_number
        , reqstr.display_name requestor_name
        , flv_dest.meaning    destination_type_code
        , gcc.segment1  ||
          '.'           ||
            gcc.segment2||
          '.'           ||
            gcc.segment3||
          '.'           ||
            gcc.segment4||
          '.'           ||
            gcc.segment5||
          '.'           ||
            gcc.segment6||
          '.'           ||
            gcc.segment7                                      charge_account
        ,(pll.need_by_date )               need_by_date
        ,(pll.promised_date )               promised_date
        , NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) unit_price
        , rt.currency_code                                    trx_currency
        , led.currency_code                                   func_currency
        ,'Corporate'                                          currency_conversion_type
        , DECODE(rt.currency_code
                 ,'USD', 1
                 , gdr.conversion_rate) currency_conversion_rate
        , rt.currency_conversion_date
        , rt.amount         fixed_amount
        , trm.name          payment_terms
        , name.display_name person_name
        , DECODE(pol.LINE_TYPE_ID
                 , 6, 1
                 ,(rt.quantity + NVL(
                                      (
                                        SELECT
                                          NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction -- Partial correction for TRANSACTION_TYPE = 'CORRECT'
                                        FROM
                                          Rcv_Transactions RcvTran
                                        WHERE
                                          RcvTran.PO_Header_ID            = pol.po_header_id
                                          AND RcvTran.PO_Line_ID          = pol.po_line_id
                                          AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                          AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                          AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                          AND RcvTran.TRANSACTION_TYPE IN ('CORRECT')
                                          AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                          START WITH RcvTran.transaction_id       = rt.Transaction_id
                                          CONNECT BY Prior RcvTran.Transaction_ID = RcvTran.parent_transaction_id
                                        GROUP BY
                                          RcvTran.PO_Header_ID
                                        , RcvTran.PO_Line_ID
                                        , RcvTran.PO_LINE_LOCATION_ID
                                        , RcvTran.SHIPMENT_HEADER_ID
                                        , RcvTran.SHIPMENT_LINE_ID
                                     )
                                     ,0) - NVL(
                                                (
                                                  SELECT
                                                    NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV 
                                                  FROM
                                                    Rcv_Transactions RcvTran
                                                  WHERE
                                                    RcvTran.PO_Header_ID              = pol.po_header_id
                                                    AND RcvTran.PO_Line_ID            = pol.po_line_id
                                                    AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                                    AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                                    AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                                    AND RcvTran.TRANSACTION_TYPE      = 'RETURN TO VENDOR'
                                                    AND RcvTran.Parent_transaction_id = rt.Parent_transaction_ID -- Only included RTV after DELIVER	
                                                    AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                                  GROUP BY
                                                    RcvTran.PO_Header_ID
                                                  , RcvTran.PO_Line_ID
                                                  , RcvTran.PO_LINE_LOCATION_ID
                                                  , RcvTran.SHIPMENT_HEADER_ID
                                                  , RcvTran.SHIPMENT_LINE_ID
                                               )
                                               ,0) )) * NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) po_amount 
        , DECODE(pol.LINE_TYPE_ID
                 , 6, 1
                 ,(rt.quantity + NVL(
                                      (
                                        SELECT
                                          NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction 
                                        FROM
                                          Rcv_Transactions RcvTran
                                        WHERE
                                          RcvTran.PO_Header_ID            = pol.po_header_id
                                          AND RcvTran.PO_Line_ID          = pol.po_line_id
                                          AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                          AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                          AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                          AND RcvTran.TRANSACTION_TYPE IN ('CORRECT')
                                          AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                          START WITH RcvTran.transaction_id       = rt.Transaction_id
                                          CONNECT BY Prior RcvTran.Transaction_ID = RcvTran.parent_transaction_id
                                        GROUP BY
                                          RcvTran.PO_Header_ID
                                        , RcvTran.PO_Line_ID
                                        , RcvTran.PO_LINE_LOCATION_ID
                                        , RcvTran.SHIPMENT_HEADER_ID
                                        , RcvTran.SHIPMENT_LINE_ID
                                     )
                                     ,0) - NVL(
                                                (
                                                  SELECT
                                                    NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV 
                                                  FROM
                                                    Rcv_Transactions RcvTran
                                                  WHERE
                                                    RcvTran.PO_Header_ID              = pol.po_header_id
                                                    AND RcvTran.PO_Line_ID            = pol.po_line_id
                                                    AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                                    AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                                    AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                                    AND RcvTran.TRANSACTION_TYPE      = 'RETURN TO VENDOR'
                                                    AND RcvTran.Parent_transaction_id = rt.Parent_transaction_ID 
                                                    AND RcvTran.transaction_date BETWEEN gp_StartDate.GPStartDate AND gp_EndDate.GPEndDate
                                                  GROUP BY
                                                    RcvTran.PO_Header_ID
                                                  , RcvTran.PO_Line_ID
                                                  , RcvTran.PO_LINE_LOCATION_ID
                                                  , RcvTran.SHIPMENT_HEADER_ID
                                                  , RcvTran.SHIPMENT_LINE_ID
                                               )
                                               ,0) )) * NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) * DECODE(rt.currency_code
                                                                                                                     ,'USD', 1
                                                                                                                     , gdr.conversion_rate) po_func_amount 
        , NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) * DECODE(rt.currency_code
                                                                       ,'USD', 1
                                                                       , gdr.conversion_rate) po_unit_func_price
        , NVL(orig_del.promised_date,pll.promised_date) + ((:p_tz_hrs)/24)                    orig_promised_date
          --,round(rt.transaction_date - nvl(orig_del.promised_date,pll.promised_date)) otd
        , ROUND (rt.transaction_date - pll.promised_date)    otd
        , cst.unit_cost                                      avg_cost
        , pll.Shipment_Num                                AS Shipment_LineNum
        , pol.vendor_product_num                          AS Supplier_Item
        FROM
          rcv_shipment_headers           rsh
        , rcv_shipment_lines             rsl
        , rcv_transactions               rt
        , po_distributions_all           pod
        , po_line_locations_all          pll
        , po_lines_all                   pol
        , po_headers_all                 poh
        , gl_ledgers                     led
        , gl_code_combinations           gcc
        , inv_organization_definitions_v org
        , per_person_names_f_v           reqstr
        , por_requisition_headers_all    prh
        , por_requisition_lines_all      prl
        , por_req_distributions_all      prd
        , fnd_lookup_values_vl flv_dest
        , poz_suppliers_v      supp
        , poz_supplier_sites_v site
        , ap_terms_tl          trm
        , per_person_names_f_v name
        , gl_daily_rates       gdr
        , egp_system_items_b   item
        , egp_system_items_tl  itemt
        , inv_item_locations   iloc
        , egp_item_classes_vl  icv
        , egp_categories_vl    cat
        , cst_cost_inv_orgs  ccio
        , cst_cost_org_books ccob
        , cst_val_units_b    cval
        , cst
        , orig_del
        , gp_StartDate 
        , gp_EndDate   
        WHERE
          1                          =1
          AND 'JMTD'                 = :p_type
          AND rsh.shipment_header_id = rsl.shipment_header_id
          AND rsl.shipment_line_id   = rt.shipment_line_id
          AND rt.transaction_type IN ('DELIVER')
          AND receipt_source_code      = 'VENDOR'
          AND rt.po_distribution_id    = pod.po_distribution_id
          AND rt.po_header_id          = poh.po_header_id
          AND rt.po_line_id            = pol.po_line_id
          AND rt.po_line_location_id   = pll.line_location_id
          AND pod.set_of_books_id      = led.ledger_id
          AND rt.organization_id       = org.organization_id
          AND pod.code_combination_id  = gcc.code_combination_id
          AND pod.deliver_to_person_id = reqstr.person_id (+)
          AND TRUNC (SYSDATE) BETWEEN NVL(reqstr.effective_start_date,TRUNC(SYSDATE)) AND NVL(reqstr.effective_end_date,SYSDATE)
          AND pod.req_distribution_id   = prd.distribution_id(+)
          AND prd.requisition_line_id   = prl.requisition_line_id(+)
          AND prl.requisition_header_id = prh.requisition_header_id(+)
          AND flv_dest.lookup_type(+) = 'POR_DESTINATION_TYPE'
          AND pod.destination_type_code = flv_dest.lookup_code(+)
          AND rt.vendor_id              = supp.vendor_id
          AND rt.vendor_site_id         = site.vendor_site_id
          AND poh.terms_id              = trm.term_id
          AND trm.language              = USERENV('LANG')
          AND poh.agent_id              = name.person_id
          AND TRUNC (SYSDATE) BETWEEN name.effective_start_date AND name.effective_end_date
          AND TRUNC(rt.transaction_date) = gdr.conversion_date (+)
          AND 'Corporate'                = gdr.conversion_type (+)
          AND 'USD'                      = gdr.to_currency (+)
          AND rt.currency_code           = gdr.from_currency (+)
          AND pol.category_id        = cat.category_id(+)
          AND rsl.item_id            = item.inventory_item_id(+)
          AND rsl.to_organization_id = item.organization_id(+)
          AND item.inventory_item_id = itemt.inventory_item_id(+)
          AND item.organization_id   = itemt.organization_id(+)
          AND itemt.language (+)     = USERENV('LANG')
          AND NVL(rt.locator_id,rsl.locator_id) = iloc.inventory_location_id(+) 
          AND rt.organization_id                = iloc.organization_id(+)
          AND item.item_catalog_group_id        = icv.item_class_id (+)
          AND item.organization_id              = ccio.inv_org_id (+)
          AND ccio.cost_org_id                  = ccob.cost_org_id (+)
          AND ccob.primary_book_flag (+)        = 'Y'
          AND ccob.cost_org_id                  = cval.cost_org_id (+)
          AND ccob.cost_book_id                 = cval.cost_book_id (+)
          AND DECODE(SUBSTR(org.organization_code,2,1)
                     ,'6', rt.subinventory
                     , org.organization_code) = cval.val_unit_code (+)
          AND cval.cost_org_id                =cst.cost_org_id(+)
          AND cval.cost_book_id               =cst.cost_book_id(+)
          AND cval.val_unit_id                =cst.val_unit_id(+)
          AND pol.item_id                     = cst.inventory_item_id(+)
          AND pll.line_location_id            = orig_del.line_location_id (+)
          AND org.business_unit_id            = (:p_bu_id)
          AND rt.transaction_date            >= gp_StartDate.GPStartDate 
          AND rt.transaction_date            <= gp_EndDate.GPEndDate     
        
      )
      a
    WHERE
      	
      a.quantity         > 0
      OR a.fixed_amount <> 0 
    UNION ALL
    SELECT *
    FROM
      (
        SELECT
          led.name ledger_name
        , org.organization_code
        , org.business_unit_name                                   
        , NVL(rt.subinventory,rsl.to_subinventory) subinventory 
        , iloc.segment1                            locator
        , item.item_number
        , NVL(itemt.description,pol.item_description) description
        , item.full_lead_time
        , cat.category_name
        , SUBSTR(item.attribute1,1,instr(item.attribute1,'.')-1) Product_line
        , SUBSTR(item.attribute1,instr(item.attribute1,'.')+1)   Revenue_type
        , icv.item_class_name
        , rsl.quantity_delivered
        ,(rt.quantity + NVL(
                             (
                               SELECT
                                 NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction     	
                               FROM
                                 Rcv_Transactions RcvTran
                               WHERE
                                 RcvTran.PO_Header_ID              = pol.po_header_id
                                 AND RcvTran.PO_Line_ID            = pol.po_line_id
                                 AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                 AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                 AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                 AND RcvTran.TRANSACTION_TYPE      = 'CORRECT'
                                 AND RcvTran.Parent_transaction_id = rt.transaction_ID 
                                 AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD') AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')
                                 START WITH RcvTran.transaction_id       = rt.transaction_id
                                 CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                               GROUP BY
                                 RcvTran.PO_Header_ID
                               , RcvTran.PO_Line_ID
                               , RcvTran.PO_LINE_LOCATION_ID
                               , RcvTran.SHIPMENT_HEADER_ID
                               , RcvTran.SHIPMENT_LINE_ID
                            )
                            ,0) - NVL(
                                       (
                                         SELECT
                                           NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV 
                                         FROM
                                           Rcv_Transactions RcvTran
                                         WHERE
                                           RcvTran.PO_Header_ID            = pol.po_header_id
                                           AND RcvTran.PO_Line_ID          = pol.po_line_id
                                           AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                           AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                           AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                           AND RcvTran.TRANSACTION_TYPE    = 'RETURN TO VENDOR'
                                           AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD')  AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')
                                           START WITH RcvTran.transaction_id       = rt.transaction_id
                                           CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                         GROUP BY
                                           RcvTran.PO_Header_ID
                                         , RcvTran.PO_Line_ID
                                         , RcvTran.PO_LINE_LOCATION_ID
                                         , RcvTran.SHIPMENT_HEADER_ID
                                         , RcvTran.SHIPMENT_LINE_ID
                                      )
                                      ,0) ) AS quantity 
        , rt.uom_code
        ,(rt.Primary_quantity + NVL(
                                     (
                                       SELECT
                                         NVL(SUM(RcvTran.Primary_Quantity),0) AS TotalQty_Correction 
                                       FROM
                                         Rcv_Transactions RcvTran
                                       WHERE
                                         RcvTran.PO_Header_ID              = pol.po_header_id
                                         AND RcvTran.PO_Line_ID            = pol.po_line_id
                                         AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                         AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                         AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                         AND RcvTran.TRANSACTION_TYPE      = 'CORRECT'
                                         AND RcvTran.Parent_transaction_id = rt.transaction_ID 
                                         AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD') AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')
                                         START WITH RcvTran.transaction_id       = rt.transaction_id
                                         CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                       GROUP BY
                                         RcvTran.PO_Header_ID
                                       , RcvTran.PO_Line_ID
                                       , RcvTran.PO_LINE_LOCATION_ID
                                       , RcvTran.SHIPMENT_HEADER_ID
                                       , RcvTran.SHIPMENT_LINE_ID
                                    )
                                    ,0) - NVL(
                                               (
                                                 SELECT
                                                   NVL(SUM(RcvTran.Primary_Quantity),0) AS TotalQty_RTV 
                                                 FROM
                                                   Rcv_Transactions RcvTran
                                                 WHERE
                                                   RcvTran.PO_Header_ID            = pol.po_header_id
                                                   AND RcvTran.PO_Line_ID          = pol.po_line_id
                                                   AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                                   AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                                   AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                                   AND RcvTran.TRANSACTION_TYPE    = 'RETURN TO VENDOR'
                                                   AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD') AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD') 
                                                   START WITH RcvTran.transaction_id       = rt.transaction_id
                                                   CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                                 GROUP BY
                                                   RcvTran.PO_Header_ID
                                                 , RcvTran.PO_Line_ID
                                                 , RcvTran.PO_LINE_LOCATION_ID
                                                 , RcvTran.SHIPMENT_HEADER_ID
                                                 , RcvTran.SHIPMENT_LINE_ID
                                              )
                                              ,0) ) AS primary_quantity 
        , rt.primary_uom_code
        , rsh.gl_date
        , rsh.waybill_airbill_num
        , rsh.receipt_num
        , (
            SELECT
              NVL2(MAX(RcvTran.Transaction_Date),CAST(MAX(RcvTran.Transaction_Date) AS DATE) AS receipt_date
            FROM
              Rcv_Transactions RcvTran
            WHERE
              RcvTran.PO_Header_ID            = pol.po_header_id
              AND RcvTran.PO_Line_ID          = pol.po_line_id
              AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
              AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
              AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
              AND RcvTran.Transaction_ID      = rt.Transaction_ID 
              AND RcvTran.TRANSACTION_TYPE    = 'RECEIVE'
          )
          AS receipt_date 
        , rsh.shipment_num
        ,(rt.transaction_date                   transaction_date
        , extract(DAY FROM rt.transaction_date - poh.creation_date) lead_time
        , (
            SELECT DISTINCT
              gp.period_num
            FROM
              gl_periods                     gp
            , inv_organization_definitions_v org
            WHERE
              gp.period_set_name           = :p_set_name
              AND gp.period_set_name       = org.period_set_name
              AND org.business_unit_id     = :p_bu_id
              AND gp.ADJUSTMENT_PERIOD_FLAG='N'
              AND TO_CHAR(rt.transaction_date + ((8)/24),'YYYY-MM-DD') BETWEEN TO_CHAR((gp.start_date),'YYYY-MM-DD') AND TO_CHAR((gp.end_date),'YYYY-MM-DD')
          )
          AS trx_month 
        , (
            SELECT DISTINCT
              gp.period_year
            FROM
              gl_periods                     gp
            , inv_organization_definitions_v org
            WHERE
              gp.period_set_name           = :p_set_name
              AND gp.period_set_name       = org.period_set_name
              AND org.business_unit_id     = :p_bu_id
              AND gp.ADJUSTMENT_PERIOD_FLAG='N'
              AND TO_CHAR(rt.transaction_date + ((8)/24),'YYYY-MM-DD') BETWEEN TO_CHAR((gp.start_date),'YYYY-MM-DD') AND TO_CHAR((gp.end_date),'YYYY-MM-DD')
          )
                       AS trx_year 
        , poh.segment1    po_number
        , pol.line_num    po_line_num
        , (
            SELECT
              pol_TL.Description
            FROM
              PO_LINE_TYPES_TL pol_TL
            WHERE
              pol_TL.LINE_TYPE_ID = pol.LINE_TYPE_ID
              AND pol_TL.LANGUAGE = 'US'
          )
                                                                                                 line_type
        ,(poh.creation_date)                                                  creation_date
        ,(pll.NEED_BY_DATE )                                                  Requested_Dlv_date
        , ROUND ((pll.NEED_BY_DATE ) - (poh.creation_date )) LT_Based_Reqted_date
        , ROUND ((pll.promised_date) - (poh.creation_date )) LT_Based_Promised_date
        , ROUND ((pll.promised_date) - (pll.NEED_BY_DATE+ ))   Prm_vs_req
        , supp.segment1                                                                           supp_code
        , supp.vendor_name                                                                        supp_name
        , site.vendor_site_code
        , site.country
        , prh.requisition_number
        , reqstr.display_name requestor_name
        , flv_dest.meaning    destination_type_code
        , gcc.segment1  ||
          '.'           ||
            gcc.segment2||
          '.'           ||
            gcc.segment3||
          '.'           ||
            gcc.segment4||
          '.'           ||
            gcc.segment5||
          '.'           ||
            gcc.segment6||
          '.'           ||
            gcc.segment7                                      charge_account
        ,(pll.need_by_date  )               need_by_date
        ,(pll.promised_date )               promised_date
        , NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) unit_price
        , rt.currency_code                                    trx_currency
        , led.currency_code                                   func_currency
        ,'Corporate'                                          currency_conversion_type
        , DECODE(rt.currency_code
                 ,'USD', 1
                 , gdr.conversion_rate) currency_conversion_rate
        , rt.currency_conversion_date
        , rt.amount         fixed_amount
        , trm.name          payment_terms
        , name.display_name person_name
        , DECODE(pol.LINE_TYPE_ID
                 , 6, 1
                 ,(rt.quantity + NVL(
                                      (
                                        SELECT
                                          NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction    	
                                        FROM
                                          Rcv_Transactions RcvTran
                                        WHERE
                                          RcvTran.PO_Header_ID              = pol.po_header_id
                                          AND RcvTran.PO_Line_ID            = pol.po_line_id
                                          AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                          AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                          AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                          AND RcvTran.TRANSACTION_TYPE      = 'CORRECT'
                                          AND RcvTran.Parent_transaction_id = rt.transaction_ID 
                                          AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD') AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD') 
                                          START WITH RcvTran.transaction_id       = rt.transaction_id
                                          CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                        GROUP BY
                                          RcvTran.PO_Header_ID
                                        , RcvTran.PO_Line_ID
                                        , RcvTran.PO_LINE_LOCATION_ID
                                        , RcvTran.SHIPMENT_HEADER_ID
                                        , RcvTran.SHIPMENT_LINE_ID
                                     )
                                     ,0) - NVL(
                                                (
                                                  SELECT
                                                    NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV 
                                                  FROM
                                                    Rcv_Transactions RcvTran
                                                  WHERE
                                                    RcvTran.PO_Header_ID            = pol.po_header_id
                                                    AND RcvTran.PO_Line_ID          = pol.po_line_id
                                                    AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                                    AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                                    AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                                    AND RcvTran.TRANSACTION_TYPE    = 'RETURN TO VENDOR'
                                                    AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD')  AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')
                                                    START WITH RcvTran.transaction_id       = rt.transaction_id
                                                    CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                                  GROUP BY
                                                    RcvTran.PO_Header_ID
                                                  , RcvTran.PO_Line_ID
                                                  , RcvTran.PO_LINE_LOCATION_ID
                                                  , RcvTran.SHIPMENT_HEADER_ID
                                                  , RcvTran.SHIPMENT_LINE_ID
                                               )
                                               ,0) )) * NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) po_amount 
        , DECODE(pol.LINE_TYPE_ID
                 , 6, 1
                 ,(rt.quantity + NVL(
                                      (
                                        SELECT
                                          NVL(SUM(RcvTran.Quantity),0) AS TotalQty_Correction    	
                                        FROM
                                          Rcv_Transactions RcvTran
                                        WHERE
                                          RcvTran.PO_Header_ID              = pol.po_header_id
                                          AND RcvTran.PO_Line_ID            = pol.po_line_id
                                          AND RcvTran.PO_LINE_LOCATION_ID   = pll.LINE_LOCATION_ID
                                          AND RcvTran.SHIPMENT_HEADER_ID    = rsl.SHIPMENT_HEADER_ID
                                          AND RcvTran.SHIPMENT_LINE_ID      = rsl.SHIPMENT_LINE_ID
                                          AND RcvTran.TRANSACTION_TYPE      = 'CORRECT'
                                          AND RcvTran.Parent_transaction_id = rt.transaction_ID 
                                          AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD') AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD') 
                                          START WITH RcvTran.transaction_id       = rt.transaction_id
                                          CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                        GROUP BY
                                          RcvTran.PO_Header_ID
                                        , RcvTran.PO_Line_ID
                                        , RcvTran.PO_LINE_LOCATION_ID
                                        , RcvTran.SHIPMENT_HEADER_ID
                                        , RcvTran.SHIPMENT_LINE_ID
                                     )
                                     ,0) - NVL(
                                                (
                                                  SELECT
                                                    NVL(SUM(RcvTran.Quantity),0) AS TotalQty_RTV -- TRANSACTION_TYPE = 'RETURN TO VENDOR'
                                                  FROM
                                                    Rcv_Transactions RcvTran
                                                  WHERE
                                                    RcvTran.PO_Header_ID            = pol.po_header_id
                                                    AND RcvTran.PO_Line_ID          = pol.po_line_id
                                                    AND RcvTran.PO_LINE_LOCATION_ID = pll.LINE_LOCATION_ID
                                                    AND RcvTran.SHIPMENT_HEADER_ID  = rsl.SHIPMENT_HEADER_ID
                                                    AND RcvTran.SHIPMENT_LINE_ID    = rsl.SHIPMENT_LINE_ID
                                                    AND RcvTran.TRANSACTION_TYPE    = 'RETURN TO VENDOR'
                                                    
                                                    AND RcvTran.transaction_date BETWEEN to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD')  AND to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD') 
                                                    START WITH RcvTran.transaction_id       = rt.transaction_id
                                                    CONNECT BY PRIOR RcvTran.transaction_id = RcvTran.Parent_Transaction_id
                                                  GROUP BY
                                                    RcvTran.PO_Header_ID
                                                  , RcvTran.PO_Line_ID
                                                  , RcvTran.PO_LINE_LOCATION_ID
                                                  , RcvTran.SHIPMENT_HEADER_ID
                                                  , RcvTran.SHIPMENT_LINE_ID
                                               )
                                               ,0) )) * NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) * DECODE(rt.currency_code
                                                                                                                     ,'USD', 1
                                                                                                                     , gdr.conversion_rate) po_func_amount 
        , NVL(NVL(rt.po_unit_price,pol.unit_price),rt.amount) * DECODE(rt.currency_code
                                                                       ,'USD', 1
                                                                       , gdr.conversion_rate) po_unit_func_price
        , NVL(orig_del.promised_date,pll.promised_date) + ((:p_tz_hrs)/24)                    orig_promised_date
        , ROUND (rt.transaction_date - pll.promised_date)    otd
        , cst.unit_cost                                      avg_cost
        , pll.Shipment_Num                                AS Shipment_LineNum
        , pol.vendor_product_num                          AS Supplier_Item
        FROM
          rcv_shipment_headers           rsh
        , rcv_shipment_lines             rsl
        , rcv_transactions               rt
        , po_distributions_all           pod
        , po_line_locations_all          pll
        , po_lines_all                   pol
        , po_headers_all                 poh
        , gl_ledgers                     led
        , gl_code_combinations           gcc
        , inv_organization_definitions_v org
        , per_person_names_f_v           reqstr
        , por_requisition_headers_all    prh
        , por_requisition_lines_all      prl
        , por_req_distributions_all      prd
        , fnd_lookup_values_vl flv_dest
        , poz_suppliers_v      supp
        , poz_supplier_sites_v site
        , ap_terms_tl          trm
        , per_person_names_f_v name
        , gl_daily_rates       gdr
        , egp_system_items_b   item
        , egp_system_items_tl  itemt
        , inv_item_locations   iloc
        , egp_item_classes_vl  icv
        , egp_categories_vl    cat
          -- ,egp_item_categories icat
        , cst_cost_inv_orgs  ccio
        , cst_cost_org_books ccob
        , cst_val_units_b    cval
        , cst
        , orig_del
        WHERE
          1                          =1
          AND 'RCTD'                 = :p_type
          AND rsh.shipment_header_id = rsl.shipment_header_id
          AND rsl.shipment_line_id   = rt.shipment_line_id
          AND rt.transaction_type IN ('RECEIVE')
          AND receipt_source_code = 'VENDOR'
           AND
          (
            rt.po_distribution_id IS NULL
            OR
            (
              rt.po_distribution_id IS NOT NULL
              AND rt.po_distribution_id       = pod.po_distribution_id
            )
          )
          
          AND rt.po_header_id          = poh.po_header_id
          AND rt.po_line_id            = pol.po_line_id
          AND rt.po_line_location_id   = pll.line_location_id
          AND pod.po_header_id         = rt.po_header_id      
          AND pod.po_line_id           = rt.po_line_id        
          AND pll.Line_Location_ID     = pod.Line_Location_ID 
          AND pod.set_of_books_id      = led.ledger_id
          AND rt.organization_id       = org.organization_id
          AND pod.code_combination_id  = gcc.code_combination_id
          AND pod.deliver_to_person_id = reqstr.person_id (+)
          AND TRUNC (SYSDATE) BETWEEN NVL(reqstr.effective_start_date,TRUNC(SYSDATE)) AND NVL(reqstr.effective_end_date,SYSDATE)
          AND pod.req_distribution_id   = prd.distribution_id(+)
          AND prd.requisition_line_id   = prl.requisition_line_id(+)
          AND prl.requisition_header_id = prh.requisition_header_id(+)
          AND flv_dest.lookup_type(+) = 'POR_DESTINATION_TYPE'
          AND pod.destination_type_code = flv_dest.lookup_code(+) 
          AND rt.vendor_id              = supp.vendor_id
          AND rt.vendor_site_id         = site.vendor_site_id
          AND poh.terms_id              = trm.term_id
          AND trm.language              = USERENV('LANG')
          AND poh.agent_id              = name.person_id
          AND TRUNC (SYSDATE) BETWEEN name.effective_start_date AND name.effective_end_date
          AND TRUNC(rt.transaction_date) = gdr.conversion_date (+)
          AND 'Corporate'                = gdr.conversion_type (+)
          AND 'USD'                      = gdr.to_currency (+)
          AND rt.currency_code           = gdr.from_currency (+)
          AND pol.category_id        = cat.category_id(+)
          AND rsl.item_id            = item.inventory_item_id(+)
          AND rsl.to_organization_id = item.organization_id(+)
          AND item.inventory_item_id = itemt.inventory_item_id(+)
          AND item.organization_id   = itemt.organization_id(+)
          AND itemt.language (+)     = USERENV('LANG')      
          AND NVL(rt.locator_id,rsl.locator_id) = iloc.inventory_location_id(+) 
          AND rt.organization_id                = iloc.organization_id(+)
          AND item.item_catalog_group_id        = icv.item_class_id (+)
          AND item.organization_id              = ccio.inv_org_id (+)
          AND ccio.cost_org_id                  = ccob.cost_org_id (+)
          AND ccob.primary_book_flag (+)        = 'Y'
          AND ccob.cost_org_id                  = cval.cost_org_id (+)
          AND ccob.cost_book_id                 = cval.cost_book_id (+)
          AND DECODE(SUBSTR(org.organization_code,2,1)
                     ,'6', rt.subinventory
                     , org.organization_code) = cval.val_unit_code (+)
          AND cval.cost_org_id                =cst.cost_org_id(+)
          AND cval.cost_book_id               =cst.cost_book_id(+)
          AND cval.val_unit_id                =cst.val_unit_id(+)
          AND pol.item_id                     = cst.inventory_item_id(+)
          AND pll.line_location_id            = orig_del.line_location_id (+)
          AND org.business_unit_id            = (:p_bu_id)
          AND rt.transaction_date >= to_date(SUBSTR(:p_from_date,1,10),'YYYY-MM-DD')     
          AND rt.transaction_date <= to_date(SUBSTR(:p_to_date,1,10),'YYYY-MM-DD')  
      )
      a
    WHERE
     
      a.quantity        <> 0
      OR a.fixed_amount <> 0 
  )
  Final
ORDER BY
  Final.business_unit_name
, Final.organization_code
, Final.item_number
, Final.transaction_date