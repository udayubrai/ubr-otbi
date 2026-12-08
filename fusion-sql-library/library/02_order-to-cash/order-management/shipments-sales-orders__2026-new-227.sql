-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_VL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_V, HR_LOCATIONS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORGANIZATION_DEFINITIONS_V, MSC_SR_LOOKUP_VALUES_TL, PER_USERS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM, :P_ORG, :P_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 227.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  DHA.HEADER_ID
  , hp.party_number                                customer_number
  , hp.party_name                                  customer_name
  , DHA.ORDER_NUMBER||'-'||DLA.display_line_number rma_ref
  , DHA.CREATED_BY                                 RMA_Created_by
  ,--Added
  to_char(re.TRANSACTION_DATE,'DD-Mon-YYYY')receiving_date
  , DHA.ORDER_NUMBER
  , DHA.ORDER_TYPE_CODE                     order_type
  , to_char(DHA.ORDERED_DATE,'DD-Mon-YYYY') ORDERED_DATE
  , rct.trx_number                          credit_memo
  , to_char(rct.trx_date,'DD-Mon-YYYY')     credit_memo_Date
  , DLA.display_line_number                 line_number
  , ec.SEGMENT1
  , ec.SEGMENT2
  , ec.SEGMENT3
  , egp.item_number  item_number
  , egp.description  item_description
  , DFLA.ORDERED_UOM uom
  , DFLA.status_code line_status
  , MSC.LOOKUP_CODE  Reason_code
  ,--Added
  MSC.MEANING                                                                         reason_name
  , nvl(DFLA.UNIT_SELLING_PRICE,DFLA.UNIT_LIST_PRICE )                                UNIT_LIST
  , DFLA.RMA_DELIVERED_QTY                                                            RETURNED_QUANTITY
  , nvl(DFLA.RMA_DELIVERED_QTY,0) *nvl(DFLA.UNIT_SELLING_PRICE,DFLA.UNIT_LIST_PRICE ) TOTAL_PRICE
  , re.USERNAME                                                                       received_By
  , (inv.ORGANIZATION_CODE||'-'||INV.ORGANIZATION_NAME)                               as WAREHOUSE_CODE
  , (
    select distinct
      lr.LOCATION_CODE
    from doo_headers_all     dha
      , doo_lines_all        dla
      , wsh_delivery_details DelDet
      -- , doo_fulfill_lines_all    dfla
      , wsh_delivery_assignments DelAssgn
      , wsh_new_deliveries       del
      , HR_LOCATIONS             LR
    where 1 =1
      -- AND DelDet.ORG_ID = houft.BU_ID
    and del.INITIAL_PICKUP_LOCATION_ID = lr.location_id
    and dha.header_id                  =dla.header_id
    and dha.submitted_flag             = 'Y'
    and dla.header_id                  = dfla.header_id
    and dla.line_id                    = dfla.line_id
    AND DelDet.source_shipment_id      = Dfla.fulfill_line_id
    and DelDet.source_header_number    = dha.order_number
    AND DelDet.delivery_detail_id      = delassgn.delivery_detail_id
    AND DelAssgn.delivery_id           = Del.delivery_id)LOCATION_CODE
  , re.subinventory                                      as SUBINVENTORY
  -- ,(select distinct SHIPPED_QTY from DOO_LINES_ALL A where 1=1 and A.LINE_ID=DFLA.LINE_ID and a.LINE_TYPE_CODE='ORA_BUY')QUANTITY_SHIPPED
  -- ,DLA.SHIPPED_QTY
  , DFLA.RMA_DELIVERED_QTY as QUANTITY_SHIPPED
from HZ_CUST_ACCOUNTS
  , hz_parties                     hp
  , EGP_SYSTEM_ITEMS_V             egp
  , INV_ORGANIZATION_DEFINITIONS_V inv
  , DOO_LINES_ALL                  DLA
  , DOO_FULFILL_LINES_ALL          DFLA
  , MSC_SR_LOOKUP_VALUES_TL        MSC
  , DOO_HEADERS_ALL                DHA
  -- , DOO_DOCUMENT_REFERENCES        dcr
  , ra_customer_trx_lines_all      rctla
  , ra_customer_trx_all            rct
  , (
    select
      DOA.HEADER_ID               as HEADER_ID
      , DOA.CUST_ACCT_SITE_USE_ID as CUST_ACCT_SITE_USE_ID
      , DOA.CUST_ACCT_ID          as CUST_ACCT_ID
      , HPS.PARTY_SITE_NUMBER     as PARTY_SITE_NUMBER
    from HZ_PARTY_SITES           HPS
      , HZ_CUST_SITE_USES_ALL     HCSU
      , HZ_CUST_ACCT_SITES_ALL    HCAS
      , DOO_ORDER_ADDRESSES       DOA
    where DOA.CUST_ACCT_SITE_USE_ID=HCSU.SITE_USE_ID
    and HCSU.CUST_ACCT_SITE_ID     =HCAS.CUST_ACCT_SITE_ID
    and HCAS.PARTY_SITE_ID         =HPS.PARTY_SITE_ID
    and DOA.ADDRESS_USE_TYPE       ='BILL_TO'
    and HCSU.SITE_USE_CODE         ='BILL_TO' ) bill
  , (
    SELECT
      hp.party_id
      , hp.party_name
      , hp.party_number
      , hca.account_number
      , hps.party_site_id
      , HPS.party_site_Number AS SHIP_TO_SITE_NUMBER
      , HPS.party_site_Name   AS SHIP_TO_SITE_NAME
      , HL.POSTAL_CODE        AS ZIP_CODE
      , HL.CITY               AS City
      , HL.STATE              AS State
      , HL.COUNTRY            AS ShipCountry
      , HL.ADDRESS1
      , HL.ADDRESS2
      , hl.location_id
      , hrl.LOCATION_CODE
    FROM hz_cust_site_uses_all hcsua
      , hz_cust_acct_sites_all hcasa
      , hz_parties             hp
      , hz_party_sites         hps
      , hz_cust_accounts       hca
      , hz_locations           hl
      , hr_locations           hrl
    WHERE 1                     = 1
    and hl.location_id          = hrl.location_id
    AND hcsua.cust_acct_site_id = hcasa.cust_acct_site_id
    AND hcsua.site_use_code     = 'SHIP_TO'
    AND hp.party_id             = hps.party_id
    AND hcasa.party_site_id     = hps.party_site_id
    AND hca.party_id            = hp.party_id
    and hca.cust_account_id     =hcasa.cust_account_id
    AND hps.location_id         = hl.location_id
      --AND hca.CUST_ACCOUNT_ID = hcpf.CUST_ACCOUNT_ID (+)
      --AND hcpf.SITE_USE_ID IS NULL
    AND hcsua.STATUS='A'
    --AND SYSDATE BETWEEN hcpf.EFFECTIVE_START_DATE(+) AND hcpf.EFFECTIVE_END_DATE(+)
    --AND hcpf.PROFILE_CLASS_ID = hcpc.PROFILE_CLASS_ID(+)
    --AND (COALESCE(NULL, :P_CUST) IS NULL OR  (hp.party_id) IN (:P_CUST))
  )ship_to
  , (
    SelECT
      rt.TRANSACTION_DATE
      , rah.ra_document_number rma
      , ral.ra_doo_line_number
      , ral.ra_doo_fulfillment_line_number
      , rsh.receipt_num
      , ral.receipt_advice_line_number
      , ral.ra_quantity_expected
      , ral.quantity_received
      , rt.subinventory
      , rt.transaction_type
      , ral.shipment_line_status_code
      , pu.USERNAME
      , rt.QUANTITY
    FROM rcv_transactions    rt
      , rcv_shipment_headers rah
      , rcv_shipment_lines   ral
      , rcv_shipment_headers rsh
      , rcv_shipment_lines   rsl
      , per_users            pu
    WHERE rt.receipt_advice_header_id = rah.shipment_header_id
    AND rt.receipt_advice_line_id     = ral.shipment_line_id
    AND rt.shipment_header_id         = rsh.shipment_header_id
    AND rt.shipment_line_id           = rsl.shipment_line_id
    AND rt.transaction_type           = 'DELIVER'
    and rsl.employee_id               =pu.person_id(+) )re
  , (
    select
      EIC.INVENTORY_ITEM_ID
      , EIC.ORGANIZATION_ID
      , ECS.CATEGORY_SET_NAME
      , EC.CATEGORY_CODE
      , (substr( EC.CATEGORY_CODE,1,instr( EC.CATEGORY_CODE,'.',1)-1))                                                              segment1
      , (substr(EC.CATEGORY_CODE,instr(EC.CATEGORY_CODE,'.',1)+1,instr(EC.CATEGORY_CODE,'.',1,2)-instr(EC.CATEGORY_CODE,'.',1)-1 )) segment2
      , (SUBSTR(EC.CATEGORY_CODE, INSTR(EC.CATEGORY_CODE,'.', 1, 2)                             + 1,
      -- INSTR(EC.CATEGORY_CODE, '.', 1, 3) -
      INSTR(EC.CATEGORY_CODE, '.', 1, 2) - 1 ))segment3
    from EGP_CATEGORY_SETS_VL                  ECS
      , EGP_CATEGORIES_B                       EC
      , EGP_ITEM_CATEGORIES                    EIC
    where 1                   =1
    and EIC.CATEGORY_SET_ID   =ECS.CATEGORY_SET_ID
    and EIC.CATEGORY_ID       =EC.CATEGORY_ID
    and ECS.CATEGORY_SET_NAME ='AIC_DSR_CATEGORY') ec
where 1                          =1
and rctla.customer_trx_id        =rct.customer_trx_id(            +)
and to_char(dfla.FULFILL_LINE_ID)=rctla.INTERFACE_LINE_ATTRIBUTE5(+)
-- and dcr.DOC_REF_TYPE             ='ORIGINAL_SALES_ORDER'
-- and dcr.HEADER_ID                =dha.HEADER_ID
-- and dcr.FULFILL_LINE_ID          =dfla.FULFILL_LINE_ID
and dfla.FULFILL_LINE_ID         =re.receipt_advice_line_number(+)
AND DFLA.SHIP_TO_PARTY_SITE_ID   = ship_to.party_site_id(       +)
and DHA.HEADER_ID                =bill.HEADER_ID
and DHA.HEADER_ID                =DFLA.HEADER_ID
and DFLA.LINE_ID                 =DLA.LINE_ID
and DFLA.FULFILL_ORG_ID          =inv.ORGANIZATION_ID
and DFLA.BILL_TO_CUSTOMER_ID     =HZ_CUST_ACCOUNTS.CUST_ACCOUNT_ID
and HZ_CUST_ACCOUNTS.party_id    =hp.party_id
and DHA.SUBMITTED_FLAG           ='Y'
and DFLA.inventory_item_id       = egp.inventory_item_id
and DFLA.FULFILL_ORG_ID          =egp.organization_id
and egp.inventory_item_id        =ec.inventory_item_id(+)
and egp.organization_id          =ec.organization_id(  +)
-- and DHA.ORDER_TYPE_CODE          like '%RETURN%'
  --and	DHA.ORDER_NUMBER ='283'
-- AND MSc.LOOKUP_TYPE = 'RETURN_REASON'
-- AND MSC.LOOKUP_CODE = DFLA.RETURN_REASON_CODE
-- AND MSC.LANGUAGE    = USERENV('LANG')
and DHA.org_id      =nvl(:p_org,DHA.org_id)
and dha.ORDERED_DATE between :P_from and :p_to
  -- and DHA.ORDER_NUMBER in('50000321')
order by DHA.ORDER_NUMBER
  , DLA.display_line_number