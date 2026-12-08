-- ============================================================
-- REPORT  : Projects Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_TERMS_TL, EGP_CATEGORIES_B, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_VL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_V, FND_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, HR_ALL_POSITIONS_F_VL, HR_LOCATIONS, HR_ORGANIZATION_UNITS_F_TL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_DEPARTMENTS, PER_EMAIL_ADDRESSES, PER_JOBS_F_VL, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F, PJF_EXP_TYPES_VL, PJF_PROJ_ROLE_TYPES_V, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B, PJF_TASKS_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PON_AUCTION_HEADERS_ALL_V, PON_AUCTION_ITEM_PRICES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : :P_APP_FROM_DATE, :P_APP_TO_DATE, :P_BU, :P_BUYER, :P_FROM_DATE, :P_LINE_STATUS, :P_TO_DATE, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 8.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Employee as
  (
    SELECT
      PAPF.PERSON_ID
      , PAPF.PERSON_NUMBER
      ,HOUFT.NAME AS BU
      ,PPOS.DATE_START
      ,PPNF.FULL_NAME
      ,PJFT.NAME AS JOB
      ,PD.NAME   AS DEPT
      ,PEA.EMAIL_ADDRESS
      ,M_PPNF.FULL_NAME AS MGR_NAME
      ,ASSIGNMENT_NAME
    FROM
      PER_ALL_PEOPLE_F PAPF
      ,PER_ALL_ASSIGNMENTS_M PAAF
      ,HR_ORGANIZATION_UNITS_F_TL HOUFT
      ,PER_PERIODS_OF_SERVICE PPOS
      ,PER_PERSON_NAMES_F PPNF
      ,PER_JOBS_F_VL PJFT
      ,PER_DEPARTMENTS PD
      ,PER_EMAIL_ADDRESSES PEA
      ,PER_ASSIGNMENT_SUPERVISORS_F PASF
      ,PER_PERSON_NAMES_F M_PPNF
      ,HR_ALL_POSITIONS_F_VL HAPFV
    WHERE
      SYSDATE BETWEEN PAPF.EFFECTIVE_START_DATE AND PAAF.EFFECTIVE_END_DATE
    AND SYSDATE BETWEEN PAAF.EFFECTIVE_START_DATE AND PAAF.EFFECTIVE_END_DATE
    AND PAPF.PERSON_ID       = PAAF.PERSON_ID
    AND PAAF.ASSIGNMENT_TYPE = 'E'
    AND PAAF.PRIMARY_FLAG    = 'Y'
    AND HOUFT.LANGUAGE       = 'US'
    AND SYSDATE BETWEEN HOUFT.EFFECTIVE_START_DATE AND HOUFT.EFFECTIVE_END_DATE
    AND HOUFT.ORGANIZATION_ID       = PAAF.BUSINESS_UNIT_ID
    AND PPOS.PERSON_ID              = PAAF.PERSON_ID
    AND PPOS.PERIOD_OF_SERVICE_ID   = PAAF.PERIOD_OF_SERVICE_ID
    AND PAAF.ASSIGNMENT_STATUS_TYPE = 'ACTIVE'
    AND SYSDATE BETWEEN PPNF.EFFECTIVE_START_DATE AND PPNF.EFFECTIVE_END_DATE
    AND PPNF.PERSON_ID = PAAF.PERSON_ID
    AND PPNF.NAME_TYPE = 'GLOBAL'
    AND SYSDATE BETWEEN PJFT.EFFECTIVE_START_DATE(  +) AND PJFT.EFFECTIVE_END_DATE(+)
    AND PJFT.JOB_ID(                                +) = PAAF.JOB_ID
    AND SYSDATE BETWEEN PD.EFFECTIVE_START_DATE(    +) AND PD.EFFECTIVE_END_DATE(+)
    AND PD.ORGANIZATION_ID(                         +) = PAAF.ORGANIZATION_ID
    AND PEA.EMAIL_ADDRESS_ID(                       +) = PAPF.PRIMARY_EMAIL_ID
    AND SYSDATE BETWEEN PASF.EFFECTIVE_START_DATE(  +) AND PASF.EFFECTIVE_END_DATE(+)
    AND PASF.PERSON_ID(                             +) = PAAF.PERSON_ID
    AND PASF.ASSIGNMENT_ID(                         +) = PAAF.ASSIGNMENT_ID
    AND PASF.PRIMARY_FLAG(                          +) = 'Y'
    AND PASF.MANAGER_TYPE(                          +) = 'LINE_MANAGER'
    AND SYSDATE BETWEEN M_PPNF.EFFECTIVE_START_DATE(+) AND M_PPNF.EFFECTIVE_END_DATE
    AND M_PPNF.PERSON_ID(                           +) = MANAGER_ID
    AND M_PPNF.NAME_TYPE(                           +) = 'GLOBAL'
    AND HAPFV.POSITION_ID(                          +) = PAAF.POSITION_ID
    AND SYSDATE BETWEEN HAPFV.EFFECTIVE_START_DATE( +) AND HAPFV.EFFECTIVE_END_DATE(+) )
select
  FABU.BU_NAME Business_Unit
  , PHA.SEGMENT1 Purchase_Order_Number
  , PHA.CURRENCY_CODE Currency_Code
  , PHA.RATE_DATE Conversion_Date
  , PHA.RATE Conversion_Rate
  , PPN.DISPLAY_NAME Buyer
  , PHA.DOCUMENT_STATUS PO_Status
  , PLA.LINE_STATUS PO_Line_Status
  , PLLA.CLOSED_FOR_RECEIVING_DATE Closed_to_Receiving_Date
  , PLA.CLOSED_DATE Closed_Line_Date
  , PHA.CREATION_DATE PO_Creation_Date
  , PHA.SUBMIT_DATE PO_Submission_Date
  , PHA.APPROVED_DATE PO_Approval_Date
  , PLA.CANCEL_DATE Cancellation_Date
  , PSV.SEGMENT1 Supplier_Number
  , PSV.VENDOR_NAME Supplier
  , PSSV.VENDOR_SITE_CODE Supplier_Site
  , hl.LOCATION_NAME Ship_To_Location
  , apt.name Payment_Terms
  , (
    SELECT
      Lookup.meaning
    FROM
      FND_LOOKUPS Lookup
    WHERE
      1                    =1
    AND Lookup.LOOKUP_CODE =pha.FREIGHT_TERMS_LOOKUP_CODE
    AND Lookup.LOOKUP_TYPE ='FREIGHT TERMS'
    AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL(start_date_active,SYSDATE))
    AND TRUNC(NVL(end_date_active,sysdate +1))
    and rownum=1 ) FREIGHT_TERMS
  , PLA.LINE_NUM Purchase_Order_Line_Number
  ,
  --PLA.ITEM_DESCRIPTION Line_Description,	
  ESI.ITEM_NUMBER
  , REPLACE(REPLACE(NVL(ESI.DESCRIPTION,PLA.ITEM_DESCRIPTION),CHR(13),''),CHR(10),'') Item_Description
  ,
  --nvl(ESI.DESCRIPTION,PLA.ITEM_DESCRIPTION) Item_Description,	
  ESI.FULL_LEAD_TIME Item_Lead_Time
  , cat.CATEGORY_CODE Item_Category
  , ecat.category_name Procurement_Category
  , ecat.DESCRIPTION Category_Description
  , ESI.PRIMARY_UOM_CODE Item_UOM
  , PLA.UOM_CODE Procurement_UOM
  , PLA.QUANTITY Ordered_Quantity
  , (PLA.QUANTITY*nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE)) Purchase_Order_Line_Amount
  , nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE) PO_Line_Price
  , (nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE)*nvl(PHA.RATE,1)) PO_Functional_Line_Price
  , ((PLA.QUANTITY                     *nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE))*nvl(PHA.RATE,1)) PO_Functional_Line_Amount
  , null Budget_Price
  , (pda.RECOVERABLE_TAX+pda.NONRECOVERABLE_TAX) Tax_Amount
  , plla.PROMISED_DATE Original_Promised_Delivery_Date
  , PLLA.NEED_BY_DATE Requested_Delivery_Date
  , plla.quantity_received Received_Quantity
  , (
    Select
      max(rt.transaction_date)
    From
      rcv_transactions rt
    Where
      1                       =1
    and rt.po_header_id       =pha.po_header_id
    and rt.po_line_id         =pla.po_line_id
    and rt.po_line_location_id=plla.line_location_id
    and rt.transaction_type   = 'RECEIVE') Last_Receiving_Date
    , decode(plla.INSPECTION_REQUIRED_FLAG
    ,'Y', plla.QUANTITY_ACCEPTED
      , null) Inspected_Quantity
  ,
  -- (Select sum(rt.quantity)
  -- From rcv_transactions rt
  -- Where 1=1
  -- and rt.po_header_id=pha.po_header_id
  -- and rt.po_line_id=pla.po_line_id
  -- and rt.po_line_location_id=plla.line_location_id
  -- and rt.INSPECTION_STATUS_CODE='ACCEPTED')Inspected_Quantity,
  (
    Select
      sum(rt.quantity)
    From
      rcv_transactions rt
    Where
      1                       =1
    and rt.po_header_id       =pha.po_header_id
    and rt.po_line_id         =pla.po_line_id
    and rt.po_line_location_id=plla.line_location_id
    and rt.transaction_type   = 'DELIVER') Delivered_Quantity
  ,
  /* plla.quantity_shipped */
  plla.QUANTITY_ACCEPTED Accepted_Quantity
    , (plla.quantity               -nvl(plla.quantity_received,0)) Due_Quantity
    , ROUND((((NVL(plla.quantity,0)-NVL(plla.quantity_received,0))/NULLIF(plla.quantity,0))*100),2) Due_Quantity_PER
    , inv.quantity_invoiced Billed_Quantity
    , plla.QUANTITY_REJECTED Rejected_Quantity
    , plla.QUANTITY_CANCELLED Cancelled_Quantity
    , (plla.QUANTITY_RECEIVED *nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE)) PO_Received_Amount
    , ((plla.QUANTITY_RECEIVED*nvl(PLA.UNIT_PRICE,PLA.LIST_PRICE))*nvl(PHA.RATE,1)) PO_Functional_Received_Amount
    , decode(NVL(Contract.segment1,blanket.segment1)
    ,NULL,'N'
      ,'Y')"Contract_No_Y/N"
  , NVL(Contract.segment1,blanket.segment1) Contract_No_Agreement_No
  , ppa.segment1 Capex_No_Project_No
  , (
    select
      PPN.DISPLAY_NAME
    from
      PER_PERSON_NAMES_F PPN
      , PJF_PROJECT_PARTIES PPP
      , PJF_PROJ_ROLE_TYPES_V PPR
    where
      PPP.PROJECT_ROLE_ID     =PPR.PROJECT_ROLE_ID
    and PPP.RESOURCE_SOURCE_ID=PPN.PERSON_ID
    and PPR.PROJECT_ROLE_NAME in ('Project Manager'
                                 ,'Project Administrator')
    and PPN.NAME_TYPE  ='GLOBAL'
    and PPP.PROJECT_ID =pda.PJC_PROJECT_ID
    and rownum         <2) Capex_Owner
  , pt.Task_Number Task_Number
  , pet.EXPENDITURE_TYPE_NAME Expenditure_Type
  , prh.REQUISITION_NUMBER Requisition_Number
  , prla.LINE_NUMBER Requisition_Line_No
  , (
    Select distinct
      ppnf.full_name
    From
      per_person_names_f ppnf
    Where
      1               =1
    and ppnf.person_id=prla.requester_id
    and ppnf.name_type='GLOBAL'
    and Trunc(sysdate) between Trunc(ppnf.effective_start_date)
    and Trunc(ppnf.effective_end_date) ) Requester_Full_Name
  , prh.DESCRIPTION PR_Description
  , prh.CREATION_DATE PR_Creation_Date
  , prh.APPROVED_DATE PR_Approval_Date
  , PRH.DOCUMENT_STATUS PR_Status
  , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2) Cost_Center_Name
  , gcc.SEGMENT2 Cost_Center_Number
  , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3) Account_Description
  , gcc.segment3 Account_Code
  , gcc.SEGMENT1||'-'||gcc.SEGMENT2||'-'|| gcc.SEGMENT3||'-'||gcc.SEGMENT4||'-'||gcc.SEGMENT5||'-'||gcc.SEGMENT6||'-'||gcc.SEGMENT7||gcc.SEGMENT8||'-'||gcc.SEGMENT9 Concatenated_Segments
  , Ponh.DOCUMENT_NUMBER RFQ_Number
  , Ponh.CREATION_DATE RFQ_Creation_Date
  , Ponh.OPEN_BIDDING_DATE RFQ_Open_Date
  , Ponh.CLOSE_BIDDING_DATE RFQ_Close_Date
  , Ponh.AUCTION_STATUS RFQ_Status
  , pail.LINE_NUMBER RFQ_Line_Number
  , emp.DEPT Department
  , prla.URGENT_FLAG                 as URGENT_FLAG
  , PRH.JUSTIFICATION                as REQ_JUSTIFICATION
  , PRESI.ITEM_NUMBER                as "Requisition Item Code"
  , prla.UOM_CODE                    as "UOM - Requisition Line"
  , prla.QUANTITY                    as "Requested Quantity"
  , nvl(prla.UNIT_PRICE,prla.AMOUNT) as "Requested Price"
from
  EGP_SYSTEM_ITEMS_V ESI
  , EGP_SYSTEM_ITEMS_V PRESI
  , POZ_SUPPLIER_SITES_V PSSV
  , POZ_SUPPLIERS_V PSV
  , PER_PERSON_NAMES_F PPN
  , FUN_ALL_BUSINESS_UNITS_V FABU
  , PO_DISTRIBUTIONS_ALL PDA
  , PO_LINE_LOCATIONS_ALL PLLA
  , PO_LINES_ALL PLA
  , PO_HEADERS_ALL PHA
  , po_headers_all Contract
  , po_headers_all blanket
  , hr_locations hl
  , por_requisition_headers_all prh
  , por_requisition_lines_all prla
  , por_req_distributions_all prda
  , pjf_projects_all_b ppa
  , PJF_TASKS_V pt
  , PJF_EXP_TYPES_VL pet
  , PON_AUCTION_HEADERS_ALL_V Ponh
  , PON_AUCTION_ITEM_PRICES_ALL pail
  , ap_terms_tl apt
  , egp_categories_vl ecat
  , Employee Emp
  , (
    SELECT
      sum(aila.quantity_invoiced) quantity_invoiced
      ,
      --ROUND(((aia.invoice_amount-(aia.invoice_amount-NVL(Amount_paid,0)))/aia.invoice_amount)*100,2) Payment_Percent,
      --aia.invoice_num,
      aila.po_line_id
      , aila.po_header_id
    FROM
      ap_invoices_all aia
      , ap_invoice_lines_all aila
    Where
      aia.invoice_id=aila.invoice_id
    group by --aia.invoice_num,
      aila.po_line_id
      , aila.po_header_id ) Inv
      , gl_code_combinations gcc
      , (
    select
      EIC.INVENTORY_ITEM_ID
      , EIC.ORGANIZATION_ID
      , ECS.CATEGORY_SET_NAME
      , EC.CATEGORY_CODE
    from
      EGP_CATEGORY_SETS_VL ECS
      , EGP_CATEGORIES_B EC
      , EGP_ITEM_CATEGORIES EIC
    where
      1                       =1
    and EIC.CATEGORY_SET_ID   =ECS.CATEGORY_SET_ID
    and EIC.CATEGORY_ID       =EC.CATEGORY_ID
    and ECS.CATEGORY_SET_NAME ='SF Purchasing Catalog' ) cat
where
  1                                                          =1
and pla.category_id                                          =ecat.category_id(      +)
and PRH.PREPARER_ID                                          =Emp.PERSON_ID(         +)
and PLA.AUCTION_LINE_NUMBER                                  =pail.LINE_NUMBER(      +)
and PLA.AUCTION_HEADER_ID                                    =pail.AUCTION_HEADER_ID(+)
and PLA.AUCTION_HEADER_ID                                    =Ponh.AUCTION_HEADER_ID(+)
and PHA.PO_HEADER_ID                                         =PLA.PO_HEADER_ID
and PHA.PRC_BU_ID                                            =FABU.BU_ID
and PLA.PO_HEADER_ID                                         =PLLA.PO_HEADER_ID
and PLA.PO_LINE_ID                                           =PLLA.PO_LINE_ID
and PLLA.PO_HEADER_ID                                        =PDA.PO_HEADER_ID
and PLLA.PO_LINE_ID                                          =PDA.PO_LINE_ID
and PLLA.LINE_LOCATION_ID                                    =PDA.LINE_LOCATION_ID
and pda.code_combination_id                                  =gcc.code_combination_id
and PHA.AGENT_ID                                             =PPN.PERSON_ID
and PHA.VENDOR_ID                                            =PSV.VENDOR_ID
and PHA.VENDOR_SITE_ID                                       =PSSV.VENDOR_SITE_ID
and PSV.VENDOR_ID                                            =PSSV.VENDOR_ID
and PLA.ITEM_ID                                              =ESI.INVENTORY_ITEM_ID(+)
and PLLA.SHIP_TO_ORGANIZATION_ID                             =ESI.ORGANIZATION_ID(  +)
and PPN.NAME_TYPE                                            ='GLOBAL'
and PLLA.SHIP_TO_LOCATION_ID                                 =hl.LOCATION_ID
and pda.req_distribution_id                                  =prda.distribution_id(                                +)
and prda.requisition_line_id                                 =prla.requisition_line_id(                            +)
and prla.requisition_header_id                               =prh.requisition_header_id(                           +)
and pda.PJC_TASK_ID                                          =pt.TASK_ID(                                          +)
and pda.PJC_PROJECT_ID                                       =pt.PROJECT_ID(                                       +)
and pda.PJC_PROJECT_ID                                       =ppa.PROJECT_ID(                                      +)
and PHA.terms_id                                             =apt.term_id(                                         +)
and apt.language(                                                                     +)='US'
and PDA.PJC_EXPENDITURE_TYPE_ID                              =pet.EXPENDITURE_TYPE_ID(+)
and pla.contract_id                                          =Contract.po_header_id(  +)
and pla.from_header_id                                       =blanket.po_header_id(   +)
  --------------AP Invoice------------------------
and pha.po_header_id                =inv.po_header_id(       +)
and pla.po_line_id                  =inv.po_line_id(         +)
and ESI.INVENTORY_ITEM_ID           =CAT.INVENTORY_ITEM_ID(  +)
and ESI.ORGANIZATION_ID             =CAT.ORGANIZATION_ID(    +)
and prla.ITEM_ID                    =PRESI.INVENTORY_ITEM_ID(+)
and prla.DESTINATION_ORGANIZATION_ID=PRESI.ORGANIZATION_ID(  +)
  -- and pha.segment1 =('PO-A-100533')
AND (
    FABU.BU_ID in(:P_BU)
  OR COALESCE(:P_BU,NULL)IS NULL )
AND (
    PSV.VENDOR_ID in(:P_VENDOR)
  OR COALESCE(:P_VENDOR,NULL)IS NULL )
AND (
    PPN.PERSON_ID in(:P_BUYER)
  OR COALESCE(:P_BUYER,NULL)IS NULL )
AND (
    PLA.LINE_STATUS in(:P_LINE_STATUS)
  OR COALESCE(:P_LINE_STATUS,NULL)IS NULL )
and (
    (
      :p_From_Date is null
    and :p_To_Date is null)
  or (
      (
        :p_From_Date is not null
      and :p_To_Date is not null)
    and Trunc(pha.creation_date) between :p_From_Date and :p_To_Date))
and (
    (
      :p_APP_From_Date is null
    and :p_APP_To_Date is null)
  or (
      (
        :p_APP_From_Date is not null
      and :p_APP_To_Date is not null)
    and Trunc(PHA.APPROVED_DATE) between :p_APP_From_Date and :p_APP_To_Date))
order by
  pha.segment1
  ,pla.line_num