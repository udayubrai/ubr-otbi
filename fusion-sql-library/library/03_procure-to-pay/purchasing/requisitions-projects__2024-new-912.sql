-- ============================================================
-- REPORT  : Requisitions Projects (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_TL, FND_CURRENCIES_B, FND_CURRENCIES_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ORGANIZATION_UNITS_F_TL, HZ_LOCATIONS, HZ_PARTIES, PER_PERSON_NAMES_F_V, PER_USERS, PJC_PROJECT_ID, PJF_PROJECTS_ALL_VL, PO_ACTION_HISTORY, PO_DISTRIBUTIONS_ALL, PO_DOC_STYLE_LINES_VL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_LINES_DRAFT_ALL, PO_SYSTEM_PARAMETERS_ALL, PO_VERSIONS, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, XLE_ENTITY_PROFILES
-- PARAMS  : :BINDAPPROVALREQUIRED, :BINDATTACHMENTSTATUS, :BINDCONTRACTDEVIATIONEXISTS, :BINDISIMPLFYITASK, :BINDISONLINENOTIF, :BINDSUBMITINFOREQUIRED, :BINDTASKDETAILSTEXT, :BINDTRANSACTIONDETAILSLINK, :BINDVIEWCHANGEORDERTEXT, :BINDVIEWORDERTEXT, :BINDVIEWPRIVILEGE, :BINDWORKLISTURLLINK
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 912.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       Header.PO_HEADER_ID                                                                                                                                  AS PoHeaderId
     , Header.SEGMENT1                                                                                                                                      AS Segment1
     , Header.VENDOR_ORDER_NUM                                                                                                                              AS SupplierOrder
     , Supplier.SEGMENT1                                                                                                                                    AS SupplierNumber
     , DocStyle.DISPLAY_NAME                                                                                                                                AS DocumentStyle
     , NVL(Version.CO_NUM,0)                                                                                                                                AS CoNum
     , Version.Change_order_desc                                                                                                                            AS ChangeOrderDesc
     , BuyerName.DISPLAY_NAME                                                                                                                               AS DisplayName1
     , PO_BIP_HELPER.get_amount_change_txn(Header.po_header_id,null,Version.co_sequence, NVL(Version.CO_NUM,0))                                             AS HeaderAmountChange
     , Decode(Version.ORIGINATOR_ROLE,'SUPPLIER', SupplierPartyNameForChangeOrder.PARTY_NAME , OriginatorName.DISPLAY_NAME)                                 AS CoInitiatedBy
     , ProcurementBu.NAME                                                                                                                                   AS PrcBuName
     , RequisitionBu.NAME                                                                                                                                   AS ReqBuName
     , SoldToLe.NAME                                                                                                                                        AS SoldToLeName
     , Header.TYPE_LOOKUP_CODE                                                                                                                              AS TypeLookupCode
     , Header.CURRENCY_CODE                                                                                                                                 AS CurrencyCode
     , Currency.NAME                                                                                                                                        AS Name4
     , Header.CANCEL_FLAG                                                                                                                                   AS CancelFlag
     , Header.COMMENTS                                                                                                                                      AS Comments
     , Header.NOTE_TO_AUTHORIZER                                                                                                                            AS NoteToAuthorizer
     , Header.NOTE_TO_VENDOR                                                                                                                                AS NoteToSupplier
     , PO_BIP_HELPER.get_shipto_loc(Header.PO_HEADER_ID,Null,'TXN','0')                                                                                     AS ShipToLocation
     , PO_BIP_HELPER.get_global_attr('ISSHIPTOLOCMULTIPLE')                                                                                                 AS IsShipToLocationMultiple
     , PO_BIP_HELPER.get_cost_center(Header.PO_HEADER_ID,NULL,'TXN','0')                                                                                    AS CostCenter
     , PO_BIP_HELPER.get_global_attr('ISCOSTCENTERMULTIPLE')                                                                                                AS IsCostCenterMultiple
     , PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID                                                                                               as Definvorgid
     , PozSupplierSite.VENDOR_SITE_CODE                                                                                                                     AS SupplierSite
     , PO_BIP_HELPER.get_formatted_supplier_address(SupplierLocation.LOCATION_ID)                                                                           as SupplierAddress
     , PO_BIP_HELPER.get_ordered_display(Header.PO_HEADER_ID,'0','TXN','H',Header.CURRENCY_CODE)                                                            AS OrderedDisplay
     , PO_BIP_HELPER.get_total_tax_txn(Header.PO_HEADER_ID,'HEADER')                                                                                        AS TotalTaxDisplay
     , PO_BIP_HELPER.get_global_attr('RECOVERABLEINCLUSIVETAX_DISPLAY')                                                                                     AS RecoverableInclusiveTaxDisplay
    , PO_BIP_HELPER.get_header_total_upc_attr(Header.CURRENCY_CODE, FND_GLOBAL.CURRENCY, NVL(FinancialOptions.DEFAULT_EXCHANGE_RATE_TYPE,'Corporate')) AS Total
     , (code.PO_HEADER_AMOUNT * RATE678)                                                                                                                AS Total_new
     , code.RATE678                                                                                                                                     AS Conversion_Rate
	 , (REPLACE(PO_BIP_HELPER.get_total_tax(Header.PO_HEADER_ID,'HEADER'),',','') + REPLACE(nvl(code.PO_HEADER_AMOUNT,0),',','')) * REPLACE(nvl(code.RATE678,0),',','') as Currency_Total
     , REPLACE(PO_BIP_HELPER.get_total_tax(Header.PO_HEADER_ID,'HEADER'),',','') + REPLACE(nvl((code.PO_HEADER_AMOUNT * RATE678),0),',','')   AS TOTAL_Amount
	 -- REPLACE(PO_BIP_HELPER.get_ordered_display(poh.PO_HEADER_ID,'0','TXN','H',poh.CURRENCY_CODE),',','')
     , code.CURRENCY_CODE289
     , PO_BIP_HELPER.get_global_attr('TOTAL_UPC')                                                                                                           AS TotalUPC
     , PO_BIP_HELPER.get_global_attr('ORDERED_UPC')                                                                                                         AS OrderedUPC
     , PO_BIP_HELPER.get_global_attr('TOTAL_TAX_UPC')                                                                                                       AS TotalTaxUPC
     , PO_BIP_HELPER.get_global_attr('RECOVERABLE_TAX_UPC')                                                                                                 AS RecoverableTaxUPC
     , decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('HEADER_AMOUNT_CHANGE_UPC'))                                                         AS HeaderAmountChangeUPC
     , (
              SELECT
                     SYMBOL
              FROM
                     FND_CURRENCIES_B
              WHERE
                     CURRENCY_CODE = Header.Currency_CODE
       )
                                                                                                                           AS FuncCurrencySymbol
     , FND_GLOBAL.CURRENCY                                                                                                 AS UPCCode
     , PO_BIP_HELPER.get_requester_name(Header.PO_HEADER_ID,null,'TXN',Version.CO_SEQUENCE)                                as HdrRequester
     , Header.Document_status                                                                                              AS OrderStatus
     , PO_BIP_HELPER.get_global_attr('SHIPTOCUSTOMERNAME')                                                                 AS HdrShipToCustomerName
     , PO_BIP_HELPER.get_global_attr('DESTINATIONTYPECODE')                                                                AS HdrDestinationTypeCode
     , PO_BIP_HELPER.is_ship_to_cust_multiple(Header.PO_HEADER_ID,'TXN',0)                                                 As IsShipToCustomerMultiple
     , PO_BIP_HELPER.is_dest_type_drop_ship(Header.PO_HEADER_ID,'TXN',0)                                                   As IsDestTypeDropShip
     , PO_BIP_HELPER.drop_ship_sched_exists(Header.PO_HEADER_ID,'TXN',0)                                                   As DropShipSchedExists
     , PO_BIP_HELPER.get_global_attr('ISREQUESTERMULTIPLE')                                                                AS IsRequesterMultiple
     , SupplierPartyName.PARTY_NAME                                                                                        AS SupplierPartyName
     , PO_BIP_HELPER.get_requisition_num(Header.PO_HEADER_ID,null,'TXN','0')                                               AS RequisitionNum
	 , (select A.APPROVED_DATE from POR_REQUISITION_HEADERS_ALL A where A.REQUISITION_NUMBER=PO_BIP_HELPER.get_requisition_num(Header.PO_HEADER_ID,null,'TXN','0') ) AS APPROVED_DATE
     , PO_BIP_HELPER.get_global_attr('ISREQUISITIONMULTIPLE')                                                              AS IsRequisitionMultiple
     , Header.FUNDS_STATUS                                                                                                 AS FundsStatus
     , OverriderName.DISPLAY_NAME                                                                                          AS Overrider
     , PO_BIP_HELPER.get_credit_amount('TXN',Header.PO_HEADER_ID,Header.CURRENCY_CODE)                                     AS CreditAmount
     , PO_BIP_HELPER.get_discount_amount('TXN',Header.PO_HEADER_ID)                                                        AS "DiscountAmount"
     , PO_BIP_HELPER.get_global_attr('ORDERED_BEFORE_ADJ_DISPLAY')                                                         AS OrderedBeforeAdj
     , Version.REQUESTER_PROPOSAL_FLAG                                                                                     AS RequesterProposalFlag
     , decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_co_changed_lines_txn(HEADER.po_header_id, Version.CO_SEQUENCE)) AS ChangeOrderChangedLines
     , decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('CO_CANCELED_LINES'))                               AS ChangeOrderCanceledLines
     , decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('CO_NEW_LINES'))                                    AS ChangeOrderNewLines
     , Version.CHANGE_ORDER_STATUS                                                                                         AS ChangeOrderStatus
     , Header.ALT_CONTACT_EMAIL_ADDRESS                                                                                    AS AdditionalContactEmail
	 , PAH.ACTION_DATE                                                                                                              AS PRApproved_date
     , (
              SELECT distinct
                     BlanketHdr.SEGMENT1
              FROM
                     PO_HEADERS_ALL     BlanketHdr
                   , PO_LINES_DRAFT_ALL pla
                   , PO_HEADERS_ALL     pha1
              WHERE
                     1                              = 1
                     AND BlanketHdr.PO_HEADER_ID(+) = pla.FROM_HEADER_ID
                     AND pla.po_header_id           = pha1.po_header_id
                     AND pha1.segment1              = Header.segment1
                     and rownum                     =1
       )
       AS Agreement_Reference
     , (
              SELECT distinct
                     fnl.MEANING
              FROM
                    FND_LOOKUPS    fnl
              where
                     1                                    =1
                     and Header.freight_terms_lookup_code = FNL.lookup_code(+)
                     AND FNL.lookup_type(+)               = 'FREIGHT TERMS'
                     AND rownum                           =1
       )
                                    AS Delivery_Terms
											,( SELECT Distinct
                            Ap.NAME    
                     FROM
                            AP_TERMS_TL Ap
                     WHERE
                                      Ap.LANGUAGE = 'US'
									  and Header.TERMS_ID = ap.TERM_ID
									    AND rownum                           =1)AS Payment_tetms
	   ,('https://your-pod.fa.your-dc.oraclecloud.com/fndSetup/faces/deeplink?objType=PURCHASE_ORDER&objKey=poHeaderId='
              ||Header.po_header_id) URL
		
	  , ('https://your-pod.fa.your-dc.oraclecloud.com/fscmUI/faces/deeplink?objType=PURCHASE_AGREEMENT&objKey=poHeaderId='
	       ||(
              SELECT distinct
                     BlanketHdr.PO_HEADER_ID
              FROM
                     PO_HEADERS_ALL     BlanketHdr
                   , PO_LINES_DRAFT_ALL pla
                   , PO_HEADERS_ALL     pha1
              WHERE
                     1                              = 1
                     AND BlanketHdr.PO_HEADER_ID(+) = pla.FROM_HEADER_ID
                     AND pla.po_header_id           = pha1.po_header_id
                     AND pha1.segment1              = Header.segment1
                     and rownum                     =1
       ))Areement_URL
	 , ('https://your-pod.fa.your-dc.oraclecloud.com/fscmUI/faces/deeplink?objType=PURCHASE_REQUISITION_LOBUSER&action=VIEW&objKey=requisitionHeaderId'
      ||PRHA.REQUISITION_HEADER_ID)REQ_URL
	    , 'https://your-pod.fa.your-dc.oraclecloud.com/fscmUI/faces/deeplink?objType=PURCHASE_REQUISITION_LOBUSER&action=VIEW&objKey=requisitionHeaderId'
 MUL_REQ_URL
	
	 , (select distinct A.MEANING from  Fnd_lookup_Values_VL A where header.FOB_LOOKUP_CODE = A.LOOKUP_CODE and A.LOOKUP_TYPE='FOB') AS FOB_LOOKUP_CODE
     , Checklist.TITLE                                                                                                     AS ChecklistTtile
     , Checklist.INITIATIVE_NUMBER                                                                                         AS ChecklistNumber
     , :bindViewPrivilege                                                                                                  AS ViewPrivilege
     , :bindAttachmentStatus                                                                                               AS AttachmentStatus
     , :bindContractDeviationExists                                                                                        AS ContrDevExists
     , :bindWorklistUrlLink                                                                                                AS BINDWORKLISTURLLINK
     , :bindTransactionDetailsLink                                                                                         AS BINDTRANSACTIONDETAILSLINK
     , :bindViewOrderText                                                                                                  AS BINDVIEWORDERTEXT
     , :bindViewChangeOrderText                                                                                            AS BINDVIEWCHANGEORDERTEXT
     , :bindTaskDetailsText                                                                                                AS BINDTASKDETAILSTEXT
     , :bindIsOnlineNotif                                                                                                  AS BINDISONLINENOTIF
     , :bindSubmitInfoRequired                                                                                             AS BINDSUBMITINFOREQUIRED
     , :bindApprovalRequired                                                                                               AS BINDAPPROVALREQUIRED
FROM
       PO_HEADERS_ALL               Header
     , PO_DOC_STYLE_LINES_VL        DocStyle
     , PO_VERSIONS                  Version
     , POZ_SUPPLIERS                Supplier
     , HZ_PARTIES                   SupplierPartyName
     , HZ_PARTIES                   SupplierPartyNameForChangeOrder
     , POZ_SUPPLIER_SITES_ALL_M     PozSupplierSite
     , HR_ORGANIZATION_UNITS_F_TL   ProcurementBu
     , HR_ORGANIZATION_UNITS_F_TL   RequisitionBu
     , PER_PERSON_NAMES_F_V         BuyerName
     , PER_PERSON_NAMES_F_V         OriginatorName
     , FND_CURRENCIES_VL            Currency
     , XLE_ENTITY_PROFILES          SoldToLe
     , FINANCIALS_SYSTEM_PARAMS_ALL FinancialOptions
     , PER_USERS                    OverrideUser
     , PER_PERSON_NAMES_F_V         OverriderName
     , PO_SYSTEM_PARAMETERS_ALL     PurchasingSystemParameterPEO
     , HZ_LOCATIONS                 SupplierLocation
     , POQ_INITIATIVES              Checklist
	 , PO_ACTION_HISTORY            PAH
     , FND_LOOKUPS                  FNL
	 	 , POR_REQUISITION_HEADERS_ALL PRHA
	 , POR_REQUISITION_LINES_ALL PRLA
         , (
              SELECT
                     Amount.PO_HEADER_ID673
                   , nvl(Amount.RATE678,1) AS RATE678
                   , Amount.PO_HEADER_AMOUNT
                   , Amount.PO_DISTRIBUTION_ID
				   ,GL.CURRENCY_CODE289
              FROM
                     (
                            SELECT
                                   PDR.PO_DISTRIBUTION_ID
                                 , PDR.PO_HEADER_ID AS PO_HEADER_ID78
                                 , PDR.SET_OF_BOOKS_ID
                                 , PDR.CODE_COMBINATION_ID                                              AS CODE_COMBINATION_ID82
                                 , PDR.PJC_PROJECT_ID                                                   AS PJC_PROJECT_ID173
                                 , PHA.CURRENCY_CODE                                                    AS CURRENCY_CODE642
                                 , PHA.PO_HEADER_ID                                                     AS PO_HEADER_ID673
                                 , PHA.RATE                                                             AS RATE678
                                 , PHA.SEGMENT1                                                         AS SEGMENT1688
                                 , (PO_CORE_S.GET_ORDER_TOTAL('TXN_HEADER',PHA.PO_HEADER_ID, 'N', 'N')) AS PO_HEADER_AMOUNT
                            FROM
                                   PO_DISTRIBUTIONS_ALL  PDR
                                 , PO_LINE_LOCATIONS_ALL PLLA
                                 , PO_LINES_ALL          PLA
                                 , PO_HEADERS_ALL        PHA
                            WHERE
                                   (
                                          PDR.LINE_LOCATION_ID = PLLA.LINE_LOCATION_ID
                                          AND PLLA.PO_LINE_ID  = PLA.PO_LINE_ID
                                          AND PLA.PO_HEADER_ID = PHA.PO_HEADER_ID
                                   )
                                   -- AND
                                   -- (
                                          -- (
                                                 -- EXISTS
                                                 -- (
                                                        -- SELECT
                                                               -- 0
                                                        -- FROM
                                                               -- PO_AGENT_ACCESSES PAA
                                                        -- WHERE
                                                               -- PAA.agent_id IN
                                                               -- (
                                                                      -- SELECT
                                                                             -- HRC_SESSION_UTIL.GET_USER_PERSONID
                                                                      -- FROM
                                                                             -- DUAL
                                                               -- )
                                                               -- AND PAA.PRC_BU_ID = PHA.PRC_BU_ID
                                                               -- AND
                                                               -- (
                                                                      -- (
                                                                             -- PHA.type_lookup_code       = 'STANDARD'
                                                                             -- AND PAA.access_action_code = 'MANAGE_PURCHASE_ORDERS'
                                                                      -- )
                                                                      -- OR
                                                                      -- (
                                                                             -- PHA.type_lookup_code IN ('BLANKET'
                                                                                                    -- , 'CONTRACT')
                                                                             -- AND PAA.access_action_code = 'MANAGE_PURCHASE_AGREEMENTS'
                                                                      -- )
                                                               -- )
                                                               -- AND PAA.active_flag  = 'Y'
                                                               -- AND PAA.allowed_flag = 'Y'
                                                               -- AND
                                                               -- (
                                                                      -- PAA.access_others_level_code IN ('VIEW'
                                                                                                     -- ,'MODIFY'
                                                                                                     -- ,'FULL')
                                                                      -- OR PHA.agent_id = PAA.agent_id
                                                               -- )
                                                 -- )
                                          -- )
                                          -- AND
                                          -- (
                                                 -- PHA.TYPE_LOOKUP_CODE = 'STANDARD'
                                          -- )
                                   -- )
                     )
                     Amount
			    , (
                                        SELECT
                                               ProjectPEO.PROJECT_ID
                                             , ProjectPEO.PROJFUNC_CURRENCY_CODE
                                        FROM
                                               PJF_PROJECTS_ALL_VL ProjectPEO
                                 )
                                 V155465014
                               , (
                                        SELECT
                                               /*+ qb_name(LedgerPVO) */
                                               Ledger.CURRENCY_CODE AS CURRENCY_CODE289
                                             , Ledger.LEDGER_ID
                                        FROM
                                               GL_LEDGERS Ledger
                                        WHERE
                                               (
                                                      (
                                                             Ledger.OBJECT_TYPE_CODE = 'L'
                                                      )
                                               )
                                 )
                                 GL
                               , (
                                        SELECT
                                               CurrenciesBPEO.CURRENCY_CODE
                                             , CurrenciesBPEO.DIGITAL_CURRENCY_CODE
                                        FROM
                                               FND_CURRENCIES_B CurrenciesBPEO
                                 )
                                 V220341495
                               , (
                                        SELECT
                                               /*+ qb_name(CodeCombinationPVO) */
                                               CodeCombination.CODE_COMBINATION_ID
                                        FROM
                                               GL_CODE_COMBINATIONS CodeCombination
                                 )
                                 V25564196
                          WHERE
                                 (
                                        Amount.PJC_PROJECT_ID173         = V155465014.PROJECT_ID(+)
                                        AND Amount.SET_OF_BOOKS_ID       = GL.LEDGER_ID(+)
                                        AND Amount.CURRENCY_CODE642      = V220341495.CURRENCY_CODE(+)
                                        AND Amount.CODE_COMBINATION_ID82 = V25564196.CODE_COMBINATION_ID(+)
                                 )
                   )
       
       Code
WHERE
       (
              Header.PRC_BU_ID = ProcurementBu.ORGANIZATION_ID(+)
              and trunc(sysdate) BETWEEN ProcurementBu.EFFECTIVE_START_DATE(+) AND ProcurementBu.EFFECTIVE_END_DATE(+)
              AND USERENV('LANG') = ProcurementBu.LANGUAGE(+)
       )
       AND
       (
              Header.REQ_BU_ID = RequisitionBu.ORGANIZATION_ID(+)
              AND trunc(sysdate) BETWEEN RequisitionBu.EFFECTIVE_START_DATE(+) AND RequisitionBu.EFFECTIVE_END_DATE(+)
              AND USERENV('LANG') = RequisitionBu.LANGUAGE(+)
       )
       and
       (
              Header.SOLDTO_LE_ID = SoldToLe.LEGAL_ENTITY_ID
       )
       AND
       (
              Header.AGENT_ID = BuyerName.PERSON_ID(+)
              AND trunc(sysdate) BETWEEN BuyerName.EFFECTIVE_START_DATE(+) AND BuyerName.EFFECTIVE_END_DATE(+)
       )
       AND
       (
              Version.ORIGINATOR_ID = OriginatorName.PERSON_ID(+)
              AND trunc(sysdate) BETWEEN OriginatorName.EFFECTIVE_START_DATE(+) AND OriginatorName.EFFECTIVE_END_DATE(+)
       )
       AND
       (
              Header.VENDOR_ID      = Supplier.VENDOR_ID(+)
              AND Supplier.PARTY_ID = SupplierPartyName.PARTY_ID(+)
       )
       AND Header.VENDOR_SITE_ID = PozSupplierSite.VENDOR_SITE_ID(+)
       AND Version.ORIGINATOR_ID = SupplierPartyNameForChangeOrder.PARTY_ID(+)
       AND
       (
              Header.style_id             = DocStyle.STYLE_ID (+)
              AND Header.TYPE_LOOKUP_CODE = DocStyle.DOCUMENT_SUBTYPE (+)
       )
       AND
       (
              Header.TYPE_LOOKUP_CODE = 'STANDARD'
       )
       AND
       (
              Header.PO_HEADER_ID = Version.PO_HEADER_ID
       )
       AND
       (
              Version.CHANGE_ORDER_STATUS = 'PROCESSED'
       )
       AND
       (
              Header.CURRENCY_CODE = Currency.CURRENCY_CODE(+)
       )
       AND Header.REQ_BU_ID         = FinancialOptions.ORG_ID(+)
       AND Version.OVERRIDE_USER_ID = OverrideUser.USER_ID(+)
       AND OverrideUser.PERSON_ID   = OverriderName.PERSON_ID(+)
       and
       (
              PurchasingSystemParameterPEO.PRC_BU_ID = ProcurementBu.ORGANIZATION_ID
       )
       AND
       (
              PozSupplierSite.LOCATION_ID = SupplierLocation.LOCATION_ID(+)
       )
       AND
       (
              Version.CHECKLIST_ID = Checklist.INITIATIVE_ID(+)
       )
       AND NVL(:bindIsImplFyiTask, 'N') = 'Y'
	   	   AND Header.PO_HEADER_ID          = Code.PO_HEADER_ID673(+)
       AND PAH.OBJECT_ID(+)                = Header.PO_HEADER_ID
	   	   AND PRLA.PO_HEADER_ID(+) =Header.PO_HEADER_ID
	   and PRHA.REQUISITION_HEADER_ID(+)  = PRLA.REQUISITION_HEADER_ID
       AND rownum                       = 1