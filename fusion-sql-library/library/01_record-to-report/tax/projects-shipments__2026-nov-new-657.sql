-- ============================================================
-- REPORT  : Projects Shipments (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : AP_DISTRIBUTION_SETS_ALL, AP_HOLDS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, HR_ALL_ORGANIZATION_UNITS_F_VL, HR_ALL_ORGANIZATION_UNITS_VL, HR_LOCATIONS, HR_LOCATIONS_ALL_F_VL, HR_ORGANIZATION_V, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_CONS_ADVICE_TXNS_V, INV_ORGANIZATION_DEFINITIONS_V, INV_UNITS_OF_MEASURE_VL, PER_ADDRESSES_F, PER_ALL_PEOPLE_F, PER_LOCATION_DETAILS_F, PER_LOCATION_DETAILS_F_TL, PER_PERSON_NAMES_F_V, PJF_EXP_TYPES_VL, PJF_LATESTPROJECTMANAGER_V, PJF_PROJ_ELEMENTS_VL, PJF_PROJECT_TYPES_VL, PJF_PROJECTS_ALL_VL, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_VL, PO_LINES_ALL, PO_LOOKUP_CODES, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, XLE_ENTITY_PROFILES, ZX_FC_CODES_DENORM_VL, ZX_FC_CODES_VL, ZX_FC_PRODUCT_CATEGORIES_V, ZX_FC_USER_DEFINED_V, ZX_ID_TCC_MAPPING_ALL, ZX_JURISDICTIONS_VL, ZX_LINES_SUMMARY, ZX_PRODUCT_TYPES_V, ZX_RATES_VL, ZX_REGIMES_VL, ZX_STATUS_VL, ZX_TAXES_VL, ZX_WHT_LINES_SUMMARY
-- PARAMS  : :BINDHOLDID, :BINDINVOICELINENUMBERS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 657.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--An updated version of this data set is available for use. It is now recommended to use dataset INV_LINES_DS_V2
Select
         Ail.Line_Number Line_Number
       , Alc.Displayed_Field Line_Type
       , Alc.lookup_code Line_Type_Code
       , Ail.Amount Line_Amount
       , Ail.RETAINED_AMOUNT
       , Ail.RETAINED_AMOUNT_REMAINING
       , (
                SELECT
                       aia.INVOICE_NUM
                FROM   AP_INVOICES_ALL aia
                WHERE  aia.INVOICE_ID = ail.RETAINED_INVOICE_ID) AS RETAINED_INVOICE_NUMBER
       , Ail.RETAINED_LINE_NUMBER
       , Ds.Distribution_Set_Name As Distribution_Set_Name
       , Decode(Ail.Default_Dist_Ccid
              , Null,''
              , Fnd_Flex_Ext.Get_Segs('GL', 'GL#', Glcodecombinations.Chart_Of_Accounts_Id, Ail.Default_Dist_Ccid )) As Dist_Comb
       , Decode(Ail.Default_Dist_Ccid
              , Null,''
              , Gl_Flexfields_Pkg.Get_Concat_Description(Glcodecombinations.Chart_Of_Accounts_Id, Ail.Default_Dist_Ccid, 'ENFORCE')) As Dist_Comb_Desc
       , Ail.Description Line_Desc
       , Ail.Base_Amount Base_Amount
       , Ail.Rounding_Amt Rounding_Amount
       , Ail.Accounting_Date Accounting_Date
       , Ail.Prorate_Across_All_Items Prorate_Across_All_Items
       , Ail.Reference_1
       , Ail.Reference_2
       , (
                Select
                       Lookups.Displayed_Field
                From   Ap_Lookup_Codes Lookups
                Where  Decode(Ail.Wfapproval_Status
                            , 'STOPPED','WITHDRAWN'
                            , Ail.Wfapproval_Status) = Lookups.Lookup_Code
                And    Lookups.Lookup_Type = 'AP_WFAPPROVAL_STATUS' ) As Line_Approval_Status
       , (
                Select
                       Displayed_Field
                From   Ap_Lookup_Codes
                Where  Lookup_Type = 'LINE SOURCE'
                And    Lookup_Code = Ail.Line_Source ) As Line_Source
       , Ail.Tax_Classification_Code Tax_Classification
       , Lot.Location_Code As Ship_To_Location
       , (
                         Select Distinct
                                         Fnd.Meaning Description
                         From            Fnd_Lookup_Values_Vl Fnd
                                       , Zx_Id_Tcc_Mapping_All Idtc
                         Where           Fnd.Lookup_Type = 'ZX_WHT_TAX_CLASSIFICATION_CODE'
                         And             Fnd.Lookup_Code = Idtc.Tax_Classification_Code
                         And             Idtc.Source In ('USER_DEFINED'
                                                       , 'AP')
                         And             Fnd.Enabled_Flag = 'Y'
                         And             Idtc.Tax_Rate_Code_Id=Ail.Awt_Group_Id ) Withholding_Tax_Rate_Code
       , (
                Select
                       (Loc.Address1
                       ||Loc.Address2
                       ||Loc.Address3
                       ||Loc.Address4
                       ||','
                       ||Loc.City
                       ||','
                       ||Loc.Postal_Code) As Address
                From   Hz_Locations Loc
                Where  Ail.Ship_From_Location_Id = Loc.Location_Id ) As Ship_From_Location
       , Nvl(
         (
                Select
                       (Address1
                       ||' '
                       ||Address2
                       ||' '
                       ||Address3
                       ||' '
                       ||Address4
                       ||' '
                       ||City
                       ||' '
                       ||State
                       ||' '
                       ||Postal_Code)
                From   Hz_Locations Hzloc
                Where  Hzloc.Location_Id =Ail.Final_Discharge_Location_Id ), (
                Select
                       (Address_Line_1
                       ||' '
                       ||Address_Line_2
                       ||' '
                       ||Address_Line_3
                       ||' '
                       ||Address_Line_4
                       ||' '
                       ||Town_Or_City
                       ||' '
                       ||Region_2
                       ||' '
                       ||Postal_Code)
                From   Hr_Locations Hrloc
                Where  Hrloc.Location_Id =Ail.Final_Discharge_Location_Id )) As Final_Discharge_Location
       , (
                Select
                       Tbc.Classification_Name
                From   Zx_Fc_Codes_Denorm_Vl Tbc
                Where  Tbc.Classification_Type_Code = 'TRX_BUSINESS_CATEGORY'
                And    Tbc.Enabled_Flag = 'Y'
                And    Tbc.Concat_Classif_Code = Ail.Trx_Business_Category
                And    Rownum = 1 ) As Trx_Business_Cat
       , (
                Select
                       Display_Name
                From   Per_Person_Names_F_V
                Where  Person_Id=Ail.Requester_Id
                And    Trunc(Sysdate) Between Trunc(Effective_Start_Date) And Trunc(Effective_End_Date) ) As Line_Request_User_Id
       , Nvl(
         (
                Select
                       Mct.Description
                From   Egp_Categories_Tl Mct
                Where  Mct.Category_Id=Ail.Intended_Use_Classif_Id ), (
                Select
                       Fc.Classification_Name
                From   Zx_Fc_Codes_Vl Fc
                Where  Fc.Classification_Id=Ail.Intended_Use_Classif_Id )) As Intended_Use
       , (
                Select
                       Mct.Category_Name
                From   Egp_Categories_B Mc
                     , Egp_Categories_Tl Mct
                Where  Mc.Category_Id = Mct.Category_Id
                And    Mct.Language = Userenv('LANG')
                And    Mc.Category_Id = Ail.Prod_Fc_Categ_Id ) As Product_Fisc_Class
       , (
                Select
                       Udc.Classification_Name
                From   Zx_Fc_User_Defined_V Udc
                Where  Udc.Classification_Code = Ail.User_Defined_Fisc_Class
                And    Rownum = 1 ) As Userdef_Fisc_Class
       , (
                Select
                       Classification_Name
                From   Zx_Product_Types_V
                Where  Classification_Code=Ail.Product_Type ) As Product_Type
       , (
                Select
                       Pc.Concat_Leaf_Name
                From   Zx_Fc_Product_Categories_V Pc
                Where  Pc.Classification_Code = Ail.Product_Category
                And    Rownum = 1 ) As Product_Category
       , Ail.Assessable_Value Invline_Assessable_Value
       , Ail.Control_Amount Tax_Control_Amount
       , Pha.Segment1 Purchase_Order_Number
       , Pl.Line_Num Purchase_Order_Line
       , Pll.Shipment_Num Purchase_Order_Schedule
       , Ail.Quantity_Invoiced Quantity_Invoiced
       , Ail.Unit_Price Unit_Price
       , Iuom.Unit_Of_Measure as Unit_Of_Measure
       , Ail.Final_Match_Flag Invline_Final_Match_Flag
       , (
                Select
                       Lookups.Displayed_Field
                From   Po_Line_Locations_All Pll
                     , Ap_Lookup_Codes Lookups
                Where  Pll.Matching_Basis = Lookups.Lookup_Code
                And    Lookups.Lookup_Type = 'MATCHING BASIS'
                And    Pll.Line_Location_Id = Ail.Po_Line_Location_Id ) As Matching_Basis
       , (
                Select
                       Lookups.Displayed_Field
                From   Po_Line_Locations_All Pll
                     , Po_Lookup_Codes Lookups
                Where  Pll.Match_Option = Lookups.Lookup_Code
                And    Lookups.Lookup_Type = 'PO INVOICE MATCH OPTION'
                And    Pll.Line_Location_Id = Ail.Po_Line_Location_Id ) As Match_Option_Display
       , (
                Select
                       Mct.Category_Name
                From   Egp_Categories_B Mc
                     , Egp_Categories_Tl Mct
                Where  Mc.Category_Id = Mct.Category_Id
                And    Mct.Language = Userenv('LANG')
                And    Mc.Category_Id = Ail.Purchasing_Category_Id) As Purchasing_Cat_Name
       , Esi.Item_Number Inventory_Item_Num
       , Ail.Item_Description As Inventory_Item_Desc
       , Balancing_Segment
       , Account_Segment
       , Cost_Center_Segment
       , Overlay_Dist_Code_Concat Overlay_Distribution
       , Ail.Income_Tax_Region
       , Ail.Type_1099 Income_Tax_Type
       , (
                Select
                       Invoice_Num
                From   Ap_Invoices_All Prepayinv
                Where  Prepayinv.Invoice_Id=Ail.Prepay_Invoice_Id) Prepay_Invocie_Num
       , Ail.Prepay_Line_Number
       , (
                Select
                       Lookups.Displayed_Field
                From   Ap_Lookup_Codes Lookups
                Where  Lookups.Lookup_Code=Ail.Invoice_Includes_Prepay_Flag
                And    Lookups.Lookup_Type='LINE_YES_NO') Invoice_Includes_Prepay_Flag
       , Assets_Tracking_Flag
       , Ail.Serial_Number
       , Ail.Manufacturer Line_Manufacturer
       , Ail.Model_Number
       , Ail.Asset_Book_Type_Code Line_Asset_Book
       , Correctinv.Invoice_Num Corrected_Inv_Num
       , (
                Select
                       Payableslookuppeo.Displayed_Field
                From   Ap_Lookup_Codes Payableslookuppeo
                     , Ap_Invoice_Lines_All Correctinv_Line
                Where  Payableslookuppeo.Lookup_Type='CORRECTION OPTION'
                And    Correctinv_Line.Invoice_Id=Ail.Invoice_Id
                And    Ail.Corrected_Line_Number=Correctinv_Line.Line_Number
                And    Payableslookuppeo.Lookup_Code=Correctinv_Line.Match_Type) As Corrected_Inv_Type
       , Corrected_Line_Number
       , ProjectPEO.NAME AS "Project_Number"
       , Ptae.element_number AS "Task_Number"
       , Ptae.name As "TASK_NAME"
       , Ail.Pjc_Expenditure_Item_Date As "Expenditure_Item_Date"
       , (
                         Select Distinct
                                         Pete.Expenditure_Type_Name
                         From            PJF_EXP_TYPES_VL Pete
                         Where           Ail.Pjc_Expenditure_Type_Id Is Not Null
                         And             Ail.Pjc_Expenditure_Type_Id = Pete.Expenditure_Type_Id
                         FETCH FIRST 1 ROWS ONLY) As "Expenditure_Type"
       , Haou.Name as "Expenditure_Organization"
       ,
         Case
         When
           Alc.lookup_code = 'ITEM'
           And Pll.Shipment_Num Is Not Null
           And Pl.Line_Num Is Not Null
         Then
           Decode(Sign(Nvl(Pll.Quantity_Billed,0) + Nvl(Pll.Quantity_Cancelled,0) -Pll.Quantity)
                , 1, (Nvl(Pll.Quantity_Billed,0) + Nvl(Pll.Quantity_Cancelled,0) -Pll.Quantity)
                , 0)
         Else
           Null
         End Quantity_Overbilled
       ,
         Case
         When
           Alc.lookup_code = 'ITEM'
           And Pll.Shipment_Num Is Not Null
           And Pl.Line_Num Is Not Null
         Then
           Decode(Sign(Nvl(Pll.Amount_Billed,0) + Nvl(Pll.Amount_Cancelled,0) - Pll.Amount)
                , 1, (Nvl(Pll.Amount_Billed,0) + Nvl(Pll.Amount_Cancelled,0) - Pll.Amount)
                , 0)
         Else
           Null
         End Amount_Overbilled
       ,
         Case
         When
           Alc.lookup_code = 'ITEM'
           And Pll.Shipment_Num Is Not Null
           And Pl.Line_Num Is Not Null
         Then
           Decode (Sign(Nvl(Ail.Unit_Price,0) - Nvl(Pll.Price_Override,0))
                 , 1,(Nvl(Ail.Unit_Price,0) - Nvl(Pll.Price_Override,0))
                 , 0)
         Else
           Null
         End Unit_Price_Variance
       ,
         Case
         When
           Alc.lookup_code = 'ITEM'
           And Pll.Shipment_Num Is Not Null
           And Pl.Line_Num Is Not Null
         Then
           Decode(Sign(Nvl(Pll.Quantity_Billed,0) - Nvl(Pll.Quantity_Received,0))
                , 1, (Nvl(Pll.Quantity_Billed,0) - Nvl(Pll.Quantity_Received,0))
                , 0)
         Else
           Null
         End Not_Received
       , Trunc(Pll.Need_By_Date) Inv_Line_Need_By_Date
       , Ail.Invoice_Id
       , Ail.Creation_Date Creation_Date
       , Ail.Created_By Created_By
       , Ail.Last_Update_Date Last_Update_Date
       , Ail.Last_Updated_By Last_Updated_By
       , Ail.Last_Update_Login Last_Update_Login
       , (
                Select
                       Count(Countdist.Invoice_Id)
                From   Ap_Invoice_Distributions_All Countdist
                Where  Countdist.Invoice_Id=Ail.Invoice_Id
                And    Countdist.Invoice_Line_Number=Ail.Line_Number) As Invdists_Count_Perline
       ,
         --missing attributes list
         (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( (upper(pll.match_option) = 'C'))
             THEN
               TO_CHAR(AP_MATCHING_UTILS_PKG.Get_Net_Consumed_Quantity(Txn.CONSUMPTION_LINE_ID))
             ELSE
               'N/A'
             END
           else
             'N/A'
           end ) as AIL_CONSUMED_QUAN
       , (
           CASE
           WHEN
             ( ( upper(pll.match_option) = 'R')
             or (
               upper(pll.match_option) = 'C'))
           THEN
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'QUANTITY')
             THEN
               AP_BIP_UTIL_PKG.get_po_quantity('RETURNED', ail.rcv_transaction_id)
             ELSE
               'N/A'
             END
           else
             'N/A'
           end ) as AIL_RETURNED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( ( upper(pll.match_option) = 'P') )
             THEN
               CASE
               WHEN
                 (upper(PLL.INSPECTION_REQUIRED_FLAG) = 'N')
               THEN
                 (
                   CASE
                   WHEN
                     NVL(PLL.QUANTITY_ACCEPTED,0) = 0
                   THEN
                     'N/A'
                   ELSE
                     TO_CHAR(NVL(PLL.QUANTITY_ACCEPTED,0))
                   END)
               ELSE
                 TO_CHAR(NVL(PLL.QUANTITY_ACCEPTED,0))
               END
             WHEN
               ( ( upper(pll.match_option) = 'R')
               or (
                 upper(pll.match_option) = 'C') )
             THEN
               AP_BIP_UTIL_PKG.get_po_quantity('ACCEPTED', ail.rcv_transaction_id)
             END
           ELSE
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'AMOUNT')
             THEN
               'N/A'
             END
           END ) as AIL_ACCEPTED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( ( upper(pll.match_option) = 'P') )
             THEN
               CASE
               WHEN
                 (upper(PLL.RECEIPT_REQUIRED_FLAG) = 'N')
               THEN
                 (
                   CASE
                   WHEN
                     NVL(PLL.QUANTITY_RECEIVED,0) = 0
                   THEN
                     'N/A'
                   ELSE
                     TO_CHAR(NVL(PLL.QUANTITY_RECEIVED,0))
                   END)
               ELSE
                 TO_CHAR(NVL(PLL.QUANTITY_RECEIVED,0))
               END
             WHEN
               ( ( upper(pll.match_option) = 'R')
               or (
                 upper(pll.match_option) = 'C') )
             THEN
               AP_BIP_UTIL_PKG.get_po_quantity('RECEIVED', ail.rcv_transaction_id)
             END
           ELSE
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'AMOUNT')
             THEN
               CASE
               WHEN
                 ( ( upper(pll.match_option) = 'P') )
               THEN
                 CASE
                 WHEN
                   (upper(PLL.RECEIPT_REQUIRED_FLAG) = 'N')
                 THEN
                   (
                     CASE
                     WHEN
                       NVL(PLL.AMOUNT_RECEIVED,0) = 0
                     THEN
                       'N/A'
                     ELSE
                       TO_CHAR(NVL(PLL.AMOUNT_RECEIVED,0))
                     END)
                 ELSE
                   TO_CHAR(NVL(PLL.AMOUNT_RECEIVED,0))
                 END
               WHEN
                 (( upper(pll.match_option) = 'R') )
               THEN
                 AP_BIP_UTIL_PKG.get_po_amount('RECEIVED', ail.rcv_transaction_id)
               END
             END
           end ) as AIL_RECEIVED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             TO_CHAR(NVL(PLL.QUANTITY_SHIPPED,0))
           ELSE
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'AMOUNT')
             THEN
               CASE
               WHEN
                 PLL.AMOUNT_SHIPPED is null
               THEN
                 'N/A'
               else
                 TO_CHAR(PLL.AMOUNT_SHIPPED)
               END
             END
           end ) as AIL_SHIPPED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( ( upper(pll.match_option) = 'P')
               or upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
               or ail.rcv_transaction_id is null )
             THEN
               TO_CHAR(DECODE(PLL.MATCH_OPTION
                            , 'P',PLL.QUANTITY_BILLED
                            , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                        , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                            , NULL,PLL.QUANTITY_BILLED
                                                            , RT.QUANTITY_BILLED)
                                        , RT.QUANTITY_BILLED))
                            , 'C',Txn.BILLED_QUANTITY))
             WHEN
               ( ( upper(pll.match_option) = 'R') )
             THEN
               AP_BIP_UTIL_PKG.get_po_quantity('BILLED', ail.rcv_transaction_id)
             WHEN
               ((upper(pll.match_option) = 'C'))
             THEN
               TO_CHAR(DECODE(PLL.MATCH_OPTION
                            , 'P',PLL.QUANTITY_BILLED
                            , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                        , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                            , NULL,PLL.QUANTITY_BILLED
                                                            , RT.QUANTITY_BILLED)
                                        , RT.QUANTITY_BILLED))
                            , 'C',Txn.BILLED_QUANTITY))
             END
           ELSE
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'AMOUNT')
             THEN
               CASE
               WHEN
                 ( ( upper(pll.match_option) = 'P')
                 or upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
                 or ail.rcv_transaction_id is null )
               THEN
                 TO_CHAR(DECODE(PLL.MATCH_OPTION
                              , 'P',PLL.AMOUNT_BILLED
                              , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                          , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                              , NULL,PLL.AMOUNT_BILLED
                                                              , RT.AMOUNT_BILLED)
                                          , RT.AMOUNT_BILLED))
                              , 'C',Txn.BILLED_AMOUNT))
               WHEN
                 ( ( upper(pll.match_option) = 'R') )
               THEN
                 AP_BIP_UTIL_PKG.get_po_amount('BILLED', ail.rcv_transaction_id)
               END
             END
           end ) as AIL_BILLED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( ( upper(pll.match_option) = 'P')
               or upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
               or ail.rcv_transaction_id is null )
             THEN
               TO_CHAR(DECODE(PLL.MATCH_OPTION
                            , 'P',PLL.QUANTITY
                            , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                        , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                            , NULL,PLL.QUANTITY
                                                            , RT.QUANTITY)
                                        , RT.QUANTITY))
                            , 'C',PLL.QUANTITY))
             WHEN
               ( ( upper(pll.match_option) = 'R') )
             THEN
               AP_BIP_UTIL_PKG.get_po_quantity('ORDERED', ail.rcv_transaction_id)
             WHEN
               ((upper(pll.match_option) = 'C'))
             THEN
               TO_CHAR(DECODE(PLL.MATCH_OPTION
                            , 'P',PLL.QUANTITY
                            , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                        , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                            , NULL,PLL.QUANTITY
                                                            , RT.QUANTITY)
                                        , RT.QUANTITY))
                            , 'C',PLL.QUANTITY) )
             END
           ELSE
             CASE
             WHEN
               (UPPER(pll.matching_basis) = 'AMOUNT')
             THEN
               CASE
               WHEN
                 ( ( upper(pll.match_option) = 'P')
                 or upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
                 or ail.rcv_transaction_id is null )
               THEN
                 TO_CHAR(DECODE(PLL.MATCH_OPTION
                              , 'P',PLL.AMOUNT
                              , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                          , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                              , NULL,PLL.AMOUNT
                                                              , RT.AMOUNT)
                                          , RT.AMOUNT))
                              , 'C',PLL.AMOUNT))
               WHEN
                 ( ( upper(pll.match_option) = 'R') )
               THEN
                 AP_BIP_UTIL_PKG.get_po_amount('ORDERED', ail.rcv_transaction_id)
               WHEN
                 ((upper(pll.match_option) = 'C'))
               THEN
                 TO_CHAR(DECODE(PLL.MATCH_OPTION
                              , 'P',PLL.AMOUNT
                              , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                          , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                              , NULL,PLL.AMOUNT
                                                              , RT.AMOUNT)
                                          , RT.AMOUNT))
                              , 'C',PLL.AMOUNT))
               END
             END
           end ) as AIL_ORDERED
       , (
           CASE
           WHEN
             (UPPER(pll.matching_basis) = 'QUANTITY')
           THEN
             CASE
             WHEN
               ( upper(pll.match_option) = 'P')
             THEN
               TO_CHAR(
                 CASE
                 WHEN
                   (((DECODE(PLL.MATCH_OPTION
                           , 'P',PLL.QUANTITY
                           , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                       , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                           , NULL,PLL.QUANTITY
                                                           , RT.QUANTITY)
                                       , RT.QUANTITY))
                           , 'C',PLL.QUANTITY)) - DECODE(PLL.MATCH_OPTION
                                                       , 'P',PLL.QUANTITY_BILLED
                                                       , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                                   , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                       , NULL,PLL.QUANTITY_BILLED
                                                                                       , RT.QUANTITY_BILLED)
                                                                   , RT.QUANTITY_BILLED))
                                                       , 'C',Txn.BILLED_QUANTITY) - NVL(PLL.QUANTITY_CANCELLED,0)) < 0)
                 THEN
                   0
                 ELSE
                   ((DECODE(PLL.MATCH_OPTION
                          , 'P',PLL.QUANTITY
                          , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                      , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                          , NULL,PLL.QUANTITY
                                                          , RT.QUANTITY)
                                      , RT.QUANTITY))
                          , 'C',PLL.QUANTITY)) - DECODE(PLL.MATCH_OPTION
                                                      , 'P',PLL.QUANTITY_BILLED
                                                      , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                                  , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                      , NULL,PLL.QUANTITY_BILLED
                                                                                      , RT.QUANTITY_BILLED)
                                                                  , RT.QUANTITY_BILLED))
                                                      , 'C',Txn.BILLED_QUANTITY) - NVL(PLL.QUANTITY_CANCELLED,0))
                 END )
             WHEN
               ( ( upper(pll.match_option) = 'R') )
             THEN
               (
                 CASE
                 WHEN
                   (upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
                   or ail.rcv_transaction_id is null)
                 THEN
                   TO_CHAR((DECODE(PLL.MATCH_OPTION
                                 , 'P',PLL.QUANTITY
                                 , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                             , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                 , NULL,PLL.QUANTITY
                                                                 , RT.QUANTITY)
                                             , RT.QUANTITY))
                                 , 'C',PLL.QUANTITY)) - DECODE(PLL.MATCH_OPTION
                                                             , 'P',PLL.QUANTITY_BILLED
                                                             , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                                         , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                             , NULL,PLL.QUANTITY_BILLED
                                                                                             , RT.QUANTITY_BILLED)
                                                                         , RT.QUANTITY_BILLED))
                                                             , 'C',Txn.BILLED_QUANTITY) - NVL(PLL.QUANTITY_CANCELLED,0))
                 ELSE
                   (
                     CASE
                     WHEN
                       (AP_BIP_UTIL_PKG.get_po_quantity('RECEIVED', ail.rcv_transaction_id) <> 'N/A')
                     THEN
                       TO_CHAR(TO_NUMBER((AP_BIP_UTIL_PKG.get_po_quantity('RECEIVED', ail.rcv_transaction_id))) - TO_NUMBER(AP_BIP_UTIL_PKG.get_po_quantity('BILLED', ail.rcv_transaction_id)))
                     ELSE
                       'N/A'
                     END)
                 end)
             WHEN
               ((upper(pll.match_option) = 'C'))
             THEN
               TO_CHAR(
                 CASE
                 WHEN
                   AP_MATCHING_UTILS_PKG.Get_Available_Ca_Quantity(Txn.CONSUMPTION_LINE_ID) < 0
                 then
                   0
                 else
                   AP_MATCHING_UTILS_PKG.Get_Available_Ca_Quantity(Txn.CONSUMPTION_LINE_ID)
                 END )
             END
           WHEN
             (UPPER(pll.matching_basis) = 'AMOUNT')
           THEN
             CASE
             WHEN
               ( upper(pll.match_option) = 'P')
             THEN
               TO_CHAR(
                 CASE
                 WHEN
                   ((DECODE(PLL.MATCH_OPTION
                          , 'P',PLL.AMOUNT
                          , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                      , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                          , NULL,PLL.AMOUNT
                                                          , RT.AMOUNT)
                                      , RT.AMOUNT))
                          , 'C',PLL.AMOUNT) - DECODE(PLL.MATCH_OPTION
                                                   , 'P',PLL.AMOUNT_BILLED
                                                   , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                               , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                   , NULL,PLL.AMOUNT_BILLED
                                                                                   , RT.AMOUNT_BILLED)
                                                               , RT.AMOUNT_BILLED))
                                                   , 'C',TXN.BILLED_AMOUNT) - NVL(PLL.AMOUNT_CANCELLED,0)) < 0)
                 THEN
                   0
                 ELSE
                   (DECODE(PLL.MATCH_OPTION
                         , 'P',PLL.AMOUNT
                         , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                     , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                         , NULL,PLL.AMOUNT
                                                         , RT.AMOUNT)
                                     , RT.AMOUNT))
                         , 'C',PLL.AMOUNT) - DECODE(PLL.MATCH_OPTION
                                                  , 'P',PLL.AMOUNT_BILLED
                                                  , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                              , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                  , NULL,PLL.AMOUNT_BILLED
                                                                                  , RT.AMOUNT_BILLED)
                                                              , RT.AMOUNT_BILLED))
                                                  , 'C',TXN.BILLED_AMOUNT) - NVL(PLL.AMOUNT_CANCELLED,0))
                 END)
             WHEN
               ( upper(pll.match_option) = 'R')
             THEN
               (
                 CASE
                 WHEN
                   (upper(Correctinv.INVOICE_TYPE_LOOKUP_CODE) = 'PREPAYMENT'
                   or ail.rcv_transaction_id is null)
                 THEN
                   TO_CHAR(
                     CASE
                     WHEN
                       ((DECODE(PLL.MATCH_OPTION
                              , 'P',PLL.AMOUNT
                              , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                          , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                              , NULL,PLL.AMOUNT
                                                              , RT.AMOUNT)
                                          , RT.AMOUNT))
                              , 'C',PLL.AMOUNT) - DECODE(PLL.MATCH_OPTION
                                                       , 'P',PLL.AMOUNT_BILLED
                                                       , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                                   , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                       , NULL,PLL.AMOUNT_BILLED
                                                                                       , RT.AMOUNT_BILLED)
                                                                   , RT.AMOUNT_BILLED))
                                                       , 'C',TXN.BILLED_AMOUNT) - NVL(PLL.AMOUNT_CANCELLED,0)) < 0)
                     THEN
                       0
                     ELSE
                       (DECODE(PLL.MATCH_OPTION
                             , 'P',PLL.AMOUNT
                             , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                         , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                             , NULL,PLL.AMOUNT
                                                             , RT.AMOUNT)
                                         , RT.AMOUNT))
                             , 'C',PLL.AMOUNT) - DECODE(PLL.MATCH_OPTION
                                                      , 'P',PLL.AMOUNT_BILLED
                                                      , 'R',(DECODE(Correctinv.INVOICE_TYPE_LOOKUP_CODE
                                                                  , 'PREPAYMENT',DECODE(RT.TRANSACTION_ID
                                                                                      , NULL,PLL.AMOUNT_BILLED
                                                                                      , RT.AMOUNT_BILLED)
                                                                  , RT.AMOUNT_BILLED))
                                                      , 'C',TXN.BILLED_AMOUNT) - NVL(PLL.AMOUNT_CANCELLED,0))
                     END)
                 ELSE
                   (
                     CASE
                     WHEN
                       (AP_BIP_UTIL_PKG.get_po_amount('RECEIVED', ail.rcv_transaction_id) <> 'N/A')
                     THEN
                       TO_CHAR(TO_NUMBER((AP_BIP_UTIL_PKG.get_po_amount('RECEIVED', ail.rcv_transaction_id))) - TO_NUMBER(AP_BIP_UTIL_PKG.get_po_amount('BILLED', ail.rcv_transaction_id)))
                     ELSE
                       'N/A'
                     END)
                 END )
             END
           end ) as AIL_AVAILABLE
       , Ail.Lcm_Enabled_Flag As Ca_Lcm_Enable
       ,
         -- start of PO Headers
         pha.segment1 as PO_PUR_ORDER_NUM
       , Requisitionbu.Name As Po_Req_Name
       , Procurementbu.Name As PO_PROC_BU_NAME
       , BillToBu.Name as PO_BILL_BU_NAME
       , Soldtole.Name As PO_SOL_TO_LE_NAME
       , Orderstatuslookuppeo.Displayed_Field As Po_Status
       , Personname.Display_Name As Po_Buyer
       , Pha.Creation_Date PO_CREATION_DATE
       , Supplierpartyname.Party_Name As PO_SUPPLIER
       , Pozsuppliersite.Vendor_Site_Code As PO_SUPP_SITE
       , (
           Case
           When
             Pha.Supplier_Notif_Method Is Not Null
           Then
             (
                    Select
                           Communicationpolookuppeo.Displayed_Field
                    From   Po_Lookup_Codes Communicationpolookuppeo
                    Where  Pha.Supplier_Notif_Method=Communicationpolookuppeo.Lookup_Code
                           And Communicationpolookuppeo.Lookup_Type='DOCUMENT_COMMUNICATION_METHOD')
           Else
             Null
           End)As PO_COMMUNICATION_METHOD
       , Billtoloc.Location_Name As PO_BILL_LOC
       , Shiptoloc.Location_Name As PO_SHIP_LOC
       , Pha.Currency_Code As PO_CURR_CODE
       , Pha.Comments As PO_DESCRIPTION
       , (
           Case
           When
             Pha.Vendor_Contact_Id Is Not Null
           Then
             (
                    Select
                           Suppliercontactpartyname.Party_Name
                    From   Poz_Supplier_Contacts Suppliercontact
                         , Hz_Parties Suppliercontactpartyname
                    Where  Pha.Vendor_Contact_Id=Suppliercontact.Vendor_Contact_Id
                           And Suppliercontact.Per_Party_Id=Suppliercontactpartyname.Party_Id)
           Else
             Null
           End) As Po_Supplier_Contact
       , Po_Core_S.Get_Total('H',Pha.Po_Header_Id) As Po_Ordered
       , (
                Select
                       Nvl(Sum(Recoverable_Tax),0)+Nvl(Sum(Nonrecoverable_Tax),0)+Nvl(Sum(Recoverable_Inclusive_Tax),0)+Nvl(Sum(Nonrecoverable_Inclusive_Tax), 0)
                From   Po_Distributions_All
                Where  Po_Header_Id = Pha.Po_Header_Id)As PO_TOTAL_TAX
       , ((Po_Core_S.Get_Total('H',Pha.Po_Header_Id)) +
         (
                Select
                       Nvl(Sum(Recoverable_Tax),0)+Nvl(Sum(Nonrecoverable_Tax),0)+Nvl(Sum(Recoverable_Inclusive_Tax),0)+Nvl(Sum(Nonrecoverable_Inclusive_Tax), 0)
                From   Po_Distributions_All
                Where  Po_Header_Id = Pha.Po_Header_Id)) As Po_Total
       ,
         -- end of PO Headers
         --start of po lines
         (
                         Select Distinct
                                         Ppa.Name
                         From            Pjf_Projects_All_Vl Ppa
                                       , PO_DISTRIBUTIONS_ALL pd
                         Where           pd.Pjc_Project_Id Is Not Null
                         And             pd.Pjc_Project_Id = Ppa.Project_Id
                         and             pl.po_line_id=pd.po_line_id
                         FETCH FIRST 1 ROW ONLY ) As "PL_Project_Number"
       , (
                         Select Distinct
                                         Ptae.element_number
                         From            pjf_proj_elements_vl Ptae
                                       , PO_DISTRIBUTIONS_ALL pd
                         Where           pd.Pjc_Task_Id Is Not Null
                         And             pd.Pjc_Task_Id = Ptae.proj_element_id
                         and             pl.po_line_id=pd.po_line_id
                         FETCH FIRST 1 ROW ONLY ) As "PL_Task_Number"
       , (
                         Select Distinct
                                         Ptae.Name
                         From            pjf_proj_elements_vl Ptae
                                       , PO_DISTRIBUTIONS_ALL pd
                         Where           pd.Pjc_Task_Id Is Not Null
                         And             pd.Pjc_Task_Id = Ptae.proj_element_id
                         and             pl.po_line_id=pd.po_line_id
                         FETCH FIRST 1 ROW ONLY ) As "PL_TASK_NAME"
       , (
                select
                       pd.Pjc_Expenditure_Item_Date
                from   PO_DISTRIBUTIONS_ALL pd
                where  pl.po_line_id = pd.po_line_id
                FETCH FIRST 1 ROW ONLY) As "PL_Expenditure_Item_Date"
       , (
                         Select Distinct
                                         Pete.Expenditure_Type_Name
                         From            PJF_EXP_TYPES_VL Pete
                                       , PO_DISTRIBUTIONS_ALL pd
                         Where           pd.Pjc_Expenditure_Type_Id Is Not Null
                         And             pd.Pjc_Expenditure_Type_Id = Pete.Expenditure_Type_Id
                         and             pl.po_line_id=pd.po_line_id
                         FETCH FIRST 1 ROW ONLY ) As "PL_Expenditure_Type"
       , (
                         Select Distinct
                                         Haou.Name
                         From            Hr_All_Organization_Units_Vl Haou
                                       , PO_DISTRIBUTIONS_ALL pd
                         Where           pd.Pjc_Organization_Id Is Not Null
                         And             pd.Pjc_Organization_Id = Haou.Organization_Id
                         and             pl.po_line_id=pd.po_line_id
                         FETCH FIRST 1 ROW ONLY ) As "PL_Expenditure_Organization"
       , (
                select
                       AwardHeaderInfo.CONTRACT_NUMBER
                from   GMS_AWARD_HEADERS_INFO_V AwardHeaderInfo
                     , PO_DISTRIBUTIONS_ALL pd
                where  pd.PJC_CONTRACT_ID is not null
                and    pd.PJC_CONTRACT_ID = AwardHeaderInfo.CONTRACT_ID
                and    pl.po_line_id=pd.po_line_id
                FETCH FIRST 1 ROW ONLY ) as "PL_CONTRACT_NUMBER"
       , (
                SELECT
                       FS.FUNDING_SOURCE_NAME
                FROM   GMS_FUNDING_SOURCES_ALL_V FS
                     , PO_DISTRIBUTIONS_ALL pd
                WHERE  pd.PJC_RESERVED_ATTRIBUTE1 is not null
                and    FS.FUNDING_SOURCE_ID = pd.PJC_RESERVED_ATTRIBUTE1
                and    pl.po_line_id=pd.po_line_id
                FETCH FIRST 1 ROW ONLY ) AS PL_FUNDING_SOURCE_NAME
       , lookuppeo.displayed_field as PL_DEST_TYPE
       , pll.need_by_date as PL_NEED_BY_DATE
       , pll.promised_date as PL_PROMISED_DATE
       , (
           CASE
           WHEN
             (PLL.INSPECTION_REQUIRED_FLAG is not null
             and PLL.RECEIPT_REQUIRED_FLAG is not null)
           THEN
             (
               CASE
               WHEN
                 (PLL.INSPECTION_REQUIRED_FLAG='N'
                 and PLL.RECEIPT_REQUIRED_FLAG = 'N')
               THEN
                 '2-Way'
               WHEN
                 (PLL.INSPECTION_REQUIRED_FLAG='N'
                 and PLL.RECEIPT_REQUIRED_FLAG = 'Y')
               THEN
                 '3-Way'
               ELSE
                 '4-Way'
               END )
           ELSE
             NULL
           END) AS PL_MATCH_APP_LEV
       , SrcAggLine.LINE_NUM as PL_SRC_AGR_LINE
       , (
           CASE
           WHEN
             pl.contract_id is not null
             and ContractHdr.segment1 is not null
           THEN
             ContractHdr.segment1
           WHEN
             pl.FROM_HEADER_ID is not null
             and BlanketHdr.segment1 is not null
           THEN
             BlanketHdr.segment1
           ELSE
             null
           END) as Pl_Source_Agr
       , Pl.Item_Description As Pl_Item_Desc
       , LineType.line_type as PL_LINE_TYPE
       , Pl.Quantity As Pl_Quantity
       , (
                Select
                       Item.Item_Number
                From   Egp_System_Items_Vl Item
                Where  Item.Organization_Id = Pl.Prc_Bu_Id
                And    Pl.Item_Id = Item.Inventory_Item_Id) As Pl_Item_Num
       , (
                Select
                       Delivertolocation.Location_Code
                From   Po_Distributions_All Transdistribution
                     , Hr_Locations_All_F_Vl Delivertolocation
                Where  Transdistribution.Po_Line_Id=Pl.Po_Line_Id
                And    Transdistribution.Deliver_To_Location_Id = Delivertolocation.Location_Id
                Fetch First Row Only) As Pl_Del_To_Location
       , (
                         Select Distinct
                                         Requisitionheaderpeo.Requisition_Number
                         From            Po_Distributions_All Draftdistributioneo
                                       , Por_Req_Distributions_All Requisitiondistributionpeo
                                       , Por_Requisition_Lines_All Requisitionlinepeo
                                       , Por_Requisition_Headers_All Requisitionheaderpeo
                         Where           (
                                           Draftdistributioneo.Req_Distribution_Id = Requisitiondistributionpeo.Distribution_Id(+))
                         And             (
                                           Requisitiondistributionpeo.Requisition_Line_Id = Requisitionlinepeo.Requisition_Line_Id(+))
                         And             (
                                           Requisitionlinepeo.Requisition_Header_Id = Requisitionheaderpeo.Requisition_Header_Id(+))
                         And             Draftdistributioneo.Po_Line_Id=Pl.Po_Line_Id) As Pl_Requisition
       , Po_Bip_Helper.Get_Requester_Name(Null,Pl.Po_Line_Id,'LINES','0') As Pl_Requester
       , (
                Select
                       Fnd_Flex_Ext.Get_Segs('GL', 'GL#', Glcodecombinations.Chart_Of_Accounts_Id, Transdistribution.Code_Combination_Id)
                From   Po_Distributions_All Transdistribution
                     , Gl_Code_Combinations Glcodecombinations
                Where  Glcodecombinations.Code_Combination_Id = Transdistribution.Code_Combination_Id
                And    Transdistribution.Po_Line_Id=Pl.Po_Line_Id
                Fetch First Row Only) As "PL_PO_CHARGE_ACC"
       , (
           Case
           When
             Pl.Order_Type_Lookup_Code = 'QUANTITY'
           Then
             Pl.Unit_Price
           Else
             Pl.Amount
           End) As Pl_Price
       , Uom.Unit_Of_Measure As Pl_Uom
       , Categorypeo.Category_Name As Pl_Category_Name
       , (
                select
                       nvl(sum(decode(nvl(pll.matching_basis, 'QUANTITY')
                                    , 'AMOUNT', nvl(PD.amount_ordered, 0) - nvl(PD.amount_cancelled,0)
                                    , (nvl(PD.quantity_ordered, 0) - nvl(PD.quantity_cancelled, 0)) * nvl(pll.price_override , 0) )), 0)
                FROM   po_distributions_all PD
                WHERE  pll.line_location_id = PD.line_location_id
                AND    PD.po_line_id = pl.po_line_id) as PL_ORDERED_TOTAL
       , (
                SELECT
                       NVL(SUM(RECOVERABLE_TAX),0)+NVL(SUM(NONRECOVERABLE_TAX),0)+NVL(SUM(RECOVERABLE_INCLUSIVE_TAX),0)+NVL(SUM(NONRECOVERABLE_INCLUSIVE_TAX), 0)
                FROM   PO_DISTRIBUTIONS_ALL
                WHERE  PO_LINE_ID = pl.po_line_id) as PL_TOTAL_TAX
       , (
         (
                select
                       nvl(sum(decode(nvl(pll.matching_basis, 'QUANTITY')
                                    , 'AMOUNT', nvl(PD.amount_ordered, 0) - nvl(PD.amount_cancelled,0)
                                    , (nvl(PD.quantity_ordered, 0) - nvl(PD.quantity_cancelled, 0)) * nvl(pll.price_override , 0) )), 0)
                FROM   po_distributions_all PD
                WHERE  pll.line_location_id = PD.line_location_id
                AND    PD.po_line_id = pl.po_line_id) +
         (
                SELECT
                       NVL(SUM(RECOVERABLE_TAX),0)+NVL(SUM(NONRECOVERABLE_TAX),0)+NVL(SUM(RECOVERABLE_INCLUSIVE_TAX),0)+NVL(SUM(NONRECOVERABLE_INCLUSIVE_TAX), 0)
                FROM   PO_DISTRIBUTIONS_ALL
                WHERE  PO_LINE_ID = pl.po_line_id)) as PL_TOTAL
       , Pl.VENDOR_PRODUCT_NUM as PL_SUPPLIER_ITEM
       ,
         --end of po lines
         -- start of consumption advice
         Txn.Consumption_Number As Invline_Cons_Num
       , consPO.segment1 as Ca_purch_agreemnt
       , BusinessUnitPEO.BU_NAME as CA_BILLTOBU
       , ItemPEO.DESCRIPTION as CA_ITEM_DESC
       , Txn.Consumption_Line_Number As Invline_Cons_Line_Num
       , Txn.Transaction_Date As Ca_Trans_Date
       , Txn.Consumed_Quantity As Ca_Consume_Quan
       , Txn.Consumption_Unit_Price As Ca_Unit_Price
       , Txn.Extended_Price As Ca_Ext_Price
       , Unitofmeasurepeo.Unit_Of_Measure As Ca_Uom
       , Orgorganizationdefinitionspe1.Organization_Name As Ca_Org_Name
       , Itempeo.Item_Number As Ca_Item_Num
       ,
         --end of consumption advice
         --start receipts
         (
           CASE
           WHEN
             (rsh.LSP_FLAG = 'Y')
           THEN
             (
                    select
                           PartySitePEO.PARTY_SITE_NAME
                    from   HZ_PARTY_SITES PartySitePEO
                    where  rsh.VENDOR_SITE_ID = PartySitePEO.PARTY_SITE_ID(+)
                    FETCH FIRST 1 ROW ONLY)
           ELSE
             (
                    select
                           SupplierSiteDPEO.VENDOR_SITE_CODE
                    from   POZ_SUPPLIER_SITES_ALL_M SupplierSiteDPEO
                    where  rsh.VENDOR_SITE_ID=SupplierSiteDPEO.VENDOR_SITE_ID(+)
                    FETCH FIRST 1 ROW ONLY )
           END) AS RP_SUPPLIER_SITE
       , (
           CASE
           WHEN
             (rt.employee_id is not null)
           then
             (
                    select
                           PersonNameDPEO.LIST_NAME
                    from   PER_PERSON_NAMES_F_V PersonNameDPEO
                    where  rt.employee_id = PersonNameDPEO.person_id(+)
                           AND TRUNC(sysdate) BETWEEN TRUNC(effective_start_date)
                           AND TRUNC(effective_end_date)
                    FETCH FIRST 1 ROW ONLY)
           else
             null
           END) as RP_RECEIVE_BY
       , rt.TRANSACTION_DATE as RP_RECEIPT_DATE
       , (
           CASE
           WHEN
             ((Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id ) Is Not Null )
             and (
               Pll.MATCHING_BASIS = 'AMOUNT'))
           THEN
             (Regexp_Substr( (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )),'[^:]+',1,4))
           else
             null
           end) as RP_CURRENCY
       , (
           CASE
           WHEN
             (rsl.ITEM_ID is not null
             and rsl.TO_ORGANIZATION_ID is not null)
           THEN
             (
                    select
                           ItemPEO.ITEM_NUMBER
                    from   EGP_SYSTEM_ITEMS_VL ItemPEO
                    where  ItemPEO.INVENTORY_ITEM_ID=rsl.item_id
                           and ItemPEO.ORGANIZATION_ID = rsl.TO_ORGANIZATION_ID
                    FETCH FIRST 1 ROW ONLY )
           else
             null
           end) as RP_ITEM
       , InvOrganization.ORGANIZATION_CODE as RP_INV_ORG_CODE
       , Rsh.Receipt_Num as INVLINE_RECEIPT_NUMBER
       , Rsl.Line_Num As INVLINE_RECEIPT_LINE
       , Rsh.Shipment_Num As Rp_Ship_Num
       , Rsh.Shipped_Date As Rp_Shipped_Date
       , Rsl.Item_Description As Rp_Item_Desc
       , Rsl.Consigned_Flag As Rp_Cons_Flag
       , (Decode(Rt.Source_Document_Code
               , 'PO', Pll.Shipment_Num
               , 'RMA', Rsl.Ra_Doc_Schedule_Number
               , Null )) As Rp_Doc_Schedule
       , Decode(Rt.Source_Document_Code
              , 'PO', Pl.Line_Num
              , 'RMA', Rsl.Ra_Document_Line_Number
              , Rsl.Line_Num ) As Rp_Doc_Line
       , (
           Case
           When
             (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )) Is Not Null
           Then
             (Regexp_Substr( (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )),'[^:]+',1,3))
           Else
             Null
           End) As Rp_Ord_Quantity
       , (
           Case
           When
             (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )) Is Not Null
           Then
             (Regexp_Substr( (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )),'[^:]+',1,2))
           Else
             Null
           End) As Rp_Returned_Quan
       , (
           Case
           When
             (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )) Is Not Null
           Then
             (Regexp_Substr( (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )),'[^:]+',1,1))
           Else
             Null
           End) As Rp_Rejected_Quan
       , (
           Case
           When
             (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )) Is Not Null
           Then
             (Regexp_Substr( (Rcv_Txn_Hist_Summary.Receipt_Summary_Qty(Rsl.Shipment_Header_Id, Rsl.Shipment_Line_Id,Rsl.Item_Description,Rsl.Item_Revision,Rsl.Item_Id )),'[^:]+',1,4))
           Else
             Null
           End) As Rp_Unit_Of_Measure
       , Decode(Rt.Source_Document_Code
              , 'PO',Trunc(Nvl(Pll.Anticipated_Arrival_Date, Nvl(Pll.Promised_Date,Pll.Need_By_Date)))
              , 'RMA', Trunc(Rsl.Ra_Expected_Receipt_Date )
              , Trunc(Rsh.Expected_Receipt_Date )) As Rp_Due_Date
       , Decode(Rsl.Uom_Code
              , Rsl.Primary_Uom_Code,Rsl.Quantity_Received
              , Rcv_Utilities.Convert_Quantity
                                               (
                                                 P_Item_Id => Rsl.Item_Id
                                               , P_From_Quantity => Rsl.Quantity_Received
                                               , P_From_Uom => Rsl.Uom_Code
                                               , P_To_Uom => Rsl.Primary_Uom_Code
                                               )
                ) As Rp_Quantity_Received
       ,
         --end receipts
         -- start projects
         ProjectPEO.NAME AS IL_PROJECT_NAME
       , (
                SELECT
                       BU.NAME
                FROM   HR_ALL_ORGANIZATION_UNITS_F_VL BU
                WHERE  BU.ORGANIZATION_ID = ail.PJC_ORGANIZATION_ID
                AND    TRUNC(SYSDATE) BETWEEN BU.EFFECTIVE_START_DATE AND BU.EFFECTIVE_END_DATE) AS IL_EXPEND_ORG_NAME
       , AwardHeaderInfoPEO.CONTRACT_NAME as IL_CONTRACT_NAME
       , AwardHeaderInfoPEO.CONTRACT_NUMBER as IL_CONTRACT_NUM
       , AwardHeaderInfoPEO.AWARD_TYPE_NAME as IL_AWARD_TYPE
       , AwardHeaderInfoPEO.AWARD_PURPOSE_NAME as IL_AWARD_PURPOSE
       , AwardHeaderInfoPEO.AWARD_BUSINESS_UNIT_NAME AS IL_AWARD_OWN_BU_NAME
       , AwardHeaderInfoPEO.PI_NAME as IL_PERSON_NAME
       , AwardHeaderInfoPEO.PERSON_NUMBER AS IL_PERSON_NUMBER
       , (
                SELECT
                       FS.FUNDING_SOURCE_NAME
                FROM   GMS_FUNDING_SOURCES_ALL_V FS
                WHERE  FS.FUNDING_SOURCE_ID = ail.PJC_RESERVED_ATTRIBUTE1) AS IL_FUNDING_SOURCE_NAME
       , (
                SELECT
                       FS.FUNDING_SOURCE_NUMBER
                FROM   GMS_FUNDING_SOURCES_ALL_V FS
                WHERE  FS.FUNDING_SOURCE_ID = ail.PJC_RESERVED_ATTRIBUTE1) AS IL_FUNDING_SOURCE_NUMBER
       , (
                SELECT
                       PT.PROJECT_TYPE
                FROM   PJF_PROJECT_TYPES_VL PT
                WHERE  PT.PROJECT_TYPE_ID = ProjectPEO.PROJECT_TYPE_ID) AS IL_PRJS_PROJECT_TYPE
       , (
                SELECT
                       BU.NAME
                FROM   HR_ALL_ORGANIZATION_UNITS_F_VL BU
                WHERE  BU.ORGANIZATION_ID = ProjectPEO.ORG_ID
                AND    TRUNC(SYSDATE) BETWEEN BU.EFFECTIVE_START_DATE AND BU.EFFECTIVE_END_DATE) AS IL_PROJOWN_BU_NAME
       , (
                SELECT
                       PN.DISPLAY_NAME
                FROM   PER_PERSON_NAMES_F_V PN
                WHERE  PN.PERSON_ID = LatestProjMgrPEO.RESOURCE_SOURCE_ID
                AND    TRUNC(SYSDATE) BETWEEN TRUNC(PN.EFFECTIVE_START_DATE) AND TRUNC(PN.EFFECTIVE_END_DATE)) AS IL_PROJECT_MANAGE_NAME
       , (
                SELECT
                       PE.PERSON_NUMBER
                FROM   PER_ALL_PEOPLE_F PE
                WHERE  PE.PERSON_ID = LatestProjMgrPEO.RESOURCE_SOURCE_ID
                AND    TRUNC(SYSDATE) BETWEEN TRUNC(PE.EFFECTIVE_START_DATE) AND TRUNC(PE.EFFECTIVE_END_DATE)) AS IL_PROJECT_MANAGER_NUMBER
       ,
         --end projects
         -- start taxes
         (
                SELECT
                       NVL(TAX_RATE_NAME, TAX_RATE_CODE)
                FROM   ZX_RATES_VL ZxRatesVl
                WHERE  ZxRatesVl.TAX_RATE_ID = ZxLinesSummary.TAX_RATE_ID ) AS trans_tax_rate_name
       , ZxLinesSummary.TAX_RATE AS trans_tax_rate
       , ZxLinesSummary.TAX_AMT AS trans_tax_amount
       , nvl(ZxLinesSummary.CANCEL_FLAG, 'N') AS TRANS_TAX_CANCEL_FLAG
       , ZxLinesSummary.TAX_AMT_INCLUDED_FLAG AS TRANS_TAX_AMT_INCLUDED_FLAG
       , ZxLinesSummary.SELF_ASSESSED_FLAG AS TRANS_SELF_ASSESSED_FLAG
       , ZxLinesSummary.TAX_ONLY_LINE_FLAG AS TRANS_TAX_ONLY_LINE_FLAG
       , ZXREGIMESVL.TAX_REGIME_NAME AS TRANS_TAX_REGIME_NAME
       , (
                SELECT
                       ZxTaxesVL.TAX_FULL_NAME
                FROM   ZX_TAXES_VL ZxTaxesVL
                WHERE  ZXTAXESVL.TAX_REGIME_CODE = ZXLINESSUMMARY.TAX_REGIME_CODE
                AND    ZXTAXESVL.TAX = ZXLINESSUMMARY.TAX
                AND    ROWNUM <=1 ) AS trans_tax_Name
       , (
                SELECT
                       ZxStatusVL.TAX_STATUS_NAME
                FROM   ZX_STATUS_VL ZxStatusVL
                WHERE  ZxStatusVL.TAX_REGIME_CODE = ZxLinesSummary.TAX_REGIME_CODE
                AND    ZxStatusVL.TAX = ZxLinesSummary.TAX
                AND    ZxStatusVL.TAX_STATUS_CODE = ZxLinesSummary.TAX_STATUS_CODE
                AND    ROWNUM <=1 ) AS TRANS_TAX_STATUS_NAME
       , (
                SELECT
                       ZxJurisdictionsVL.TAX_JURISDICTION_NAME
                FROM   ZX_JURISDICTIONS_VL ZxJurisdictionsVL
                WHERE  ZxJurisdictionsVL.TAX_REGIME_CODE = ZxLinesSummary.TAX_REGIME_CODE
                AND    ZxJurisdictionsVL.TAX = ZxLinesSummary.TAX
                AND    ZxJurisdictionsVL.TAX_JURISDICTION_CODE = ZxLinesSummary.TAX_JURISDICTION_CODE
                AND    ROWNUM <=1 ) AS trans_tax_JURISDICTION_NAME
       ,
         --end taxes
         --start withholding taxes
         WithholdingSummaryTaxLineEO.TAX_RATE wtax_rate
       , WithholdingSummaryTaxLineEO.TAX_RATE_CODE AS WTAX_RATE_CODE
       , WithholdingSummaryTaxLineEO.TAX_AMT AS WTAX_AMT
       , nvl(WITHHOLDINGSUMMARYTAXLINEEO.CANCEL_FLAG, 'N') as WTAX_CANCEL_FLAG
       , (
                SELECT
                       lookup.meaning
                FROM   ZX_TAXES_VL ZxTaxesVL
                     , fnd_lookups lookup
                WHERE  lookup.lookup_type = 'ZX_WHT_CALC_POINT'
                AND    ZxTaxesVL.WHT_CALC_POINT_FLAG = lookup.lookup_code
                AND    ZxTaxesVL.TAX_REGIME_CODE = WithholdingSummaryTaxLineEO.TAX_REGIME_CODE
                AND    ZXTAXESVL.TAX = WITHHOLDINGSUMMARYTAXLINEEO.TAX
                AND    ROWNUM =1 ) AS WTAX_CALC_POINT
       , ZxRegimesVlWith.TAX_REGIME_NAME as WTAX_TAX_REGIME_NAME
       , (
                SELECT
                       ZxTaxesVL.TAX_FULL_NAME
                FROM   ZX_TAXES_VL ZxTaxesVL
                WHERE  ZxTaxesVL.TAX_REGIME_CODE = WithholdingSummaryTaxLineEO.TAX_REGIME_CODE
                AND    ZxTaxesVL.TAX = WithholdingSummaryTaxLineEO.TAX
                AND    ROWNUM <=1 ) AS WTAX_NAME
       , (
                SELECT
                       ZxJurisdictionsVL.TAX_JURISDICTION_NAME
                FROM   ZX_JURISDICTIONS_VL ZxJurisdictionsVL
                WHERE  ZxJurisdictionsVL.TAX_REGIME_CODE = WithholdingSummaryTaxLineEO.TAX_REGIME_CODE
                AND    ZxJurisdictionsVL.TAX = WithholdingSummaryTaxLineEO.TAX
                AND    ZxJurisdictionsVL.TAX_JURISDICTION_CODE = WithholdingSummaryTaxLineEO.TAX_JURISDICTION_CODE
                AND    rownum <=1 ) AS WTAX_JURISDICTION_NAME
       , (
                SELECT
                       ZxStatusVL.TAX_STATUS_NAME
                FROM   ZX_STATUS_VL ZxStatusVL
                WHERE  ZxStatusVL.TAX_REGIME_CODE = WithholdingSummaryTaxLineEO.TAX_REGIME_CODE
                AND    ZxStatusVL.TAX = WithholdingSummaryTaxLineEO.TAX
                AND    ZxStatusVL.TAX_STATUS_CODE = WithholdingSummaryTaxLineEO.TAX_STATUS_CODE
                AND    ROWNUM <=1 ) AS WTAX_STATUS_NAME
       ,
         --end withholding taxes
         Rsh.WAYBILL_AIRBILL_NUM as RP_WAY_BILL
       , Rsh.BILL_OF_LADING as RP_BILL_LADING
       , per_address_format.format_address(paf.address_line_1,paf.address_line_2,paf.address_line_3,paf.address_line_4, paf.town_or_city,paf.postal_code,NULL,NULL,NULL,paf.floor_number, paf.building,paf.country,paf.addl_address_attribute1,paf.addl_address_attribute2, paf.addl_address_attribute3,paf.addl_address_attribute4,paf.addl_address_attribute5, 'POSTAL_ADDR',NULL,NULL,NULL,NULL,NULL,'US') ship_to_address
From     Ap_Invoice_Lines_All Ail
       , Po_Headers_All Pha
       , Po_Lines_All Pl
       , Po_Line_Locations_All Pll
       , Ap_Lookup_Codes Alc
       , Ap_Distribution_Sets_All Ds
       , Gl_Code_Combinations Glcodecombinations
       , Egp_System_Items_Vl Esi
       , Ap_Invoices_All Correctinv
       ,
         -- from clause for PO header
         Hr_Organization_V Requisitionbu
       , Hr_Organization_V Procurementbu
       , Xle_Entity_Profiles Soldtole
       , Hr_Locations_All_F_Vl Shiptoloc
       , Po_Lookup_Codes Orderstatuslookuppeo
       , Per_Person_Names_F_V Personname
       , Hr_Locations_All_F_Vl Billtoloc
       , Hz_Parties Supplierpartyname
       , Poz_Suppliers Supplier
       , Poz_Supplier_Sites_All_M Pozsuppliersite
       , HR_ORGANIZATION_V BillToBu
       ,
         --end of from clause
         --from clause for PO lines
         Po_Lookup_Codes lookuppeo
       , PO_HEADERS_ALL ContractHdr
       , PO_HEADERS_ALL BlanketHdr
       , PO_LINES_ALL SrcAggLine
       , Inv_Units_Of_Measure_Vl Uom
       , Egp_Categories_Vl Categorypeo
       , PO_LINE_TYPES_VL LineType
       ,
         --end clause for PO Lines
         --from clause for Consumption advice
         PO_HEADERS_ALL consPO
       , FUN_ALL_BUSINESS_UNITS_V BusinessUnitPEO
       , Inv_Cons_Advice_Txns_V Txn
       , Inv_Organization_Definitions_V Orgorganizationdefinitionspe1
       , Inv_Units_Of_Measure_Vl Unitofmeasurepeo
       , Egp_System_Items_Vl Itempeo
       ,
         --end of CA
         --from clause for receipts
         Rcv_Transactions Rt
       , Rcv_Shipment_Headers Rsh
       , Rcv_Shipment_Lines Rsl
       , Inv_Organization_Definitions_V InvOrganization
       ,
         --end from for receipts
         --from for projects
         GMS_AWARD_HEADERS_INFO_V AwardHeaderInfoPEO
       , PJF_LATESTPROJECTMANAGER_V LatestProjMgrPEO
       , PJF_PROJECTS_ALL_VL ProjectPEO
       ,
         --end for projects
         -- taxes
         ZX_LINES_SUMMARY ZxLinesSummary
       , ZX_REGIMES_VL ZxRegimesVl
       ,
         --end taxes
         --withholding taxes
         ZX_WHT_LINES_SUMMARY WithholdingSummaryTaxLineEO
       , ZX_REGIMES_VL ZxRegimesVlWith
       ,
         -- end taxes
         per_addresses_f paf
       , hr_locations_all_f_vl hrl
       , pjf_proj_elements_vl Ptae
       , Hr_All_Organization_Units_Vl Haou
       , Inv_Units_Of_Measure_Vl Iuom
       , Per_Location_Details_F Loc
       , Per_Location_Details_F_Tl Lot
Where    Ail.Po_Header_Id = Pha.Po_Header_Id(+)
And      Pl.Po_Line_Id(+) = Ail.Po_Line_Id
And      Pll.Line_Location_Id(+) = Ail.Po_Line_Location_Id
And      Alc.Lookup_Type = 'INVOICE LINE TYPE'
And      Alc.Lookup_Code = Ail.Line_Type_Lookup_Code
And      Ds.Distribution_Set_Id(+) =Ail.Distribution_Set_Id
And      Glcodecombinations.Code_Combination_Id(+) = Ail.Default_Dist_Ccid
And      Esi.Inventory_Item_Id(+)=Ail.Inventory_Item_Id
And      Ail.Org_Id=Esi.Organization_Id(+)
And      Correctinv.Invoice_Id(+)=Ail.Corrected_Inv_Id
         --joins for PO headers
And      Pha.Vendor_Id=Supplier.Vendor_Id(+)
And      Supplier.Party_Id=Supplierpartyname.Party_Id(+)
And      Pha.Vendor_Site_Id=Pozsuppliersite.Vendor_Site_Id(+)
And      (
           Pha.Prc_Bu_Id = Procurementbu.Organization_Id(+)
           And Trunc(Sysdate) Between Procurementbu.Effective_Start_Date(+) And Procurementbu.Effective_End_Date(+)
           And Procurementbu.Classification_Code (+) = 'FUN_BUSINESS_UNIT')
And      Pha.Soldto_Le_Id = Soldtole.Legal_Entity_Id(+)
And      (
           Pha.Agent_Id = Personname.Person_Id(+)
           And Trunc(Sysdate) Between Personname.Effective_Start_Date(+) And Personname.Effective_End_Date(+))
And      (
           Pha.Ship_To_Location_Id = Shiptoloc.Location_Id(+)
           And Trunc(Sysdate) Between Shiptoloc.Effective_Start_Date(+) And Shiptoloc.Effective_End_Date(+))
And      (
           Pha.Bill_To_Location_Id = Billtoloc.Location_Id(+)
           And Trunc(Sysdate) Between Billtoloc.Effective_Start_Date(+) And Billtoloc.Effective_End_Date(+))
And      (
           Pha.Req_Bu_Id = Requisitionbu.Organization_Id(+)
           And Trunc(Sysdate) Between Requisitionbu.Effective_Start_Date(+) And Requisitionbu.Effective_End_Date(+)
           And Requisitionbu.Classification_Code (+) = 'FUN_BUSINESS_UNIT')
And      Pha.Document_Status=Orderstatuslookuppeo.Lookup_Code(+)
And      Orderstatuslookuppeo.Lookup_Type(+)='ORDER_STATUS'
and      (
           pha.BILLTO_BU_ID = BillToBu.ORGANIZATION_ID(+)
           AND trunc(sysdate) BETWEEN BillToBu.EFFECTIVE_START_DATE(+) AND BillToBu.EFFECTIVE_END_DATE(+)
           and BillToBu.CLASSIFICATION_CODE(+) = 'FUN_BUSINESS_UNIT' )
         -- end of joins for PO Headers
         -- joins for PO Lines
and      Pl.LINE_TYPE_ID = LineType.LINE_TYPE_ID(+)
And      Pl.Uom_Code = Uom.Uom_Code(+)
And      Pl.Category_Id = Categorypeo.Category_Id(+)
AND      pl.contract_id = ContractHdr.po_header_id(+)
AND      pl.from_header_id = BlanketHdr.po_header_id(+)
and      pl.from_line_id=SrcAggLine.po_line_id(+)
And      Pll.DESTINATION_TYPE_CODE=lookuppeo.Lookup_Code(+)
And      lookuppeo.Lookup_Type(+)='DESTINATION TYPE'
         --end joins
         --where for Consump Advice
And      Ail.Po_Header_Id = Txn.Po_Header_Id(+)
And      Ail.Consumption_Advice_Header_Id = Txn.Consumption_Header_Id(+)
and      txn.BUSINESS_UNIT_ID = BusinessUnitPEO.BU_ID(+)
and      txn.agreement_header_id=consPO.Po_Header_Id(+)
And      Ail.Po_Line_Id = Txn.Po_Line_Id(+)
And      Ail.Po_Line_Location_Id = Txn.Po_Schedule_Id(+)
And      Txn.Consumed_Quantity_Uom_Code = Unitofmeasurepeo.Uom_Code(+)
And      Txn.Inventory_Organization_Id = Orgorganizationdefinitionspe1.Organization_Id(+)
And      Txn.Inventory_Organization_Id = Itempeo.Organization_Id(+)
And      Txn.Inventory_Item_Id = Itempeo.Inventory_Item_Id(+)
         --end joins for consumption
         --where for receipts
And      Ail.Po_Header_Id = Rt.Po_Header_Id(+)
And      Ail.Rcv_Shipment_Line_Id = Rt.Shipment_Line_Id(+)
And      Rt.Shipment_Header_Id = Rsh.Shipment_Header_Id(+)
And      Rsh.Shipment_Header_Id = Rsl.Shipment_Header_Id(+)
And      Rt.Shipment_Line_Id = Rsl.Shipment_Line_Id(+)
And      Rsl.Po_Line_Location_Id(+) = Pll.Line_Location_Id
And      Rsl.Po_Line_Id(+) = Pl.Po_Line_Id
AND      RT.TRANSACTION_ID(+) =AIL.RCV_TRANSACTION_ID
AND      rt.organization_id= InvOrganization.Organization_Id(+)
         -- end where for receipts
         --projects join
and      ail.PJC_CONTRACT_ID = AwardHeaderInfoPEO.CONTRACT_ID(+)
AND      ail.PJC_PROJECT_ID = LatestProjMgrPEO.PROJECT_ID (+)
AND      TRUNC(SYSDATE) between TRUNC(LatestProjMgrPEO.START_DATE_ACTIVE(+)) and TRUNC(NVL(LatestProjMgrPEO.END_DATE_ACTIVE(+),SYSDATE))
AND      ail.PJC_PROJECT_ID = ProjectPEO.PROJECT_ID (+)
         --end projects
         --start taxes join
and      ail.INVOICE_ID = ZxLinesSummary.TRX_ID(+)
AND      ail.SUMMARY_TAX_LINE_ID = ZxLinesSummary.SUMMARY_TAX_LINE_ID(+)
AND      ZxLinesSummary.TAX_REGIME_CODE = ZxRegimesVl.TAX_REGIME_CODE(+)
AND      ZxLinesSummary.Application_id(+) =200
AND      ZXLINESSUMMARY.ENTITY_CODE(+) = 'AP_INVOICES'
AND      (
           (
             ZXLINESSUMMARY.EVENT_CLASS_CODE is null)
           or (
             ZXLINESSUMMARY.EVENT_CLASS_CODE IN ('STANDARD INVOICES'
                                               , 'EXPENSE REPORTS'
                                               , 'PREPAYMENT INVOICES'
                                               , 'PAYMENT REQUESTS')))
         --end taxes join
         --start wtaxes join
AND      ail.INVOICE_ID = WithholdingSummaryTaxLineEO.TRX_ID(+)
AND      ail.SUMMARY_TAX_LINE_ID = WithholdingSummaryTaxLineEO.SUMMARY_TAX_LINE_ID(+)
and      WithholdingSummaryTaxLineEO.TAX_REGIME_CODE = ZxRegimesVlWith.TAX_REGIME_CODE(+)
AND      WithholdingSummaryTaxLineEO.APPLICATION_ID(+) = 200
AND      WITHHOLDINGSUMMARYTAXLINEEO.ENTITY_CODE(+) = 'AP_INVOICES'
AND      (
           (
             WITHHOLDINGSUMMARYTAXLINEEO.EVENT_CLASS_CODE is null)
           or WITHHOLDINGSUMMARYTAXLINEEO.EVENT_CLASS_CODE IN ('STANDARD INVOICES'
                                                             , 'EXPENSE REPORTS'
                                                             , 'PREPAYMENT INVOICES'
                                                             , 'PAYMENT REQUESTS'))
         --end wtaxes join
AND      hrl.location_id(+) = Ail.ship_to_location_id
AND      TRUNC(sysdate) BETWEEN TRUNC(nvl(hrl.effective_start_date, sysdate-1)) AND TRUNC(nvl(hrl.effective_end_date, sysdate+1))
AND      TRUNC(sysdate) BETWEEN TRUNC(nvl(paf.effective_start_date, sysdate-1)) AND TRUNC(nvl(paf.effective_end_date, sysdate+1))
AND      paf.address_id (+) = hrl.address_id
AND      (
           :bindholdid IS NULL
           OR (
             :bindholdid IS NOT NULL
             AND EXISTS
             (
                    SELECT
                           ah.line_location_id
                    FROM   ap_holds_all ah
                    WHERE  ah.hold_id =:bindholdid
                    AND    (
                             ah.line_location_id = ail.po_line_location_id
                             OR ah.line_location_id IS NULL ) ) ) )
and      (
           (
             :bindInvoiceLineNumbers is null)
           or (
             :bindInvoiceLineNumbers is not null
             and Ail.Line_Number IN
             (
                    SELECT
                           (column_value).getstringval()
                    FROM   xmltable(:bindInvoiceLineNumbers))))
and      Ail.Pjc_Task_Id = Ptae.proj_element_id(+)
and      Ail.Pjc_Organization_Id = Haou.Organization_Id(+)
and      Iuom.Uom_Code(+) =Ail.Unit_Meas_Lookup_Code
and      Trunc(Sysdate) <= Trunc(Nvl(Iuom.Disable_Date,Sysdate))
And      Loc.Location_Details_Id = Lot.Location_Details_Id(+)
And      Loc.Effective_Start_Date = Lot.Effective_Start_Date(+)
And      Loc.Effective_End_Date = Lot.Effective_End_Date(+)
And      Lot.Language(+) = Userenv('LANG')
And      Loc.Location_Id(+) = Ail.Ship_To_Location_Id
And      Trunc(Sysdate) Between Trunc(Loc.Effective_Start_Date(+)) And Trunc(Loc.Effective_End_Date(+))
Order By Ail.Line_Number
FETCH FIRST 30 ROWS ONLY