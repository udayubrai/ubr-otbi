-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, PO_HEADERS_ALL, RCV_SHIPMENT_HEADERS, RCV_TRANSACTIONS
-- PARAMS  : :P_PO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : PO RCT AP.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Applied_amount AS
  (
    select
      B.INVOICE_ID
      , NVL(
        Case
        when
          INVOICE_TYPE_LOOKUP_CODE= 'STANDARD'
        then
          ((sm_AMOUNT_std_py+sm_AMOUNT_std_tx))
        ELSE
          PREPAY_AMT_REMAINING
        end,0) Applied_amount
    from
      (
        select
          A.*
          , nvl((
            select
              -sum(AMOUNT)
            from
              AP_INVOICE_LINES_ALL ala
            where
              ala.INVOICE_ID             = a.invoice_id
            and ala.LINE_TYPE_LOOKUP_CODE='PREPAY'),0) sm_AMOUNT_std_py
          ,nvl((
            select
              -sum(AMOUNT)
            from
              AP_INVOICE_LINES_ALL ala
            where
              ala.INVOICE_ID             = a.invoice_id
            and ala.LINE_TYPE_LOOKUP_CODE='TAX'
            and ALA.PREPAY_INVOICE_ID IS not NULL ),0) sm_AMOUNT_std_tx
        from
          (
            SELECT
              aia.invoice_amount-sum(ap_prepay_utils_pkg.get_line_prepay_amt_remaining(aila.invoice_id, aila.line_number))prepay_amt_remaining
              -- sum(( select sum(aila1.amount)
              -- from
              -- ap_invoice_lines_all aila1
              -- where 1=1
              -- and AiLA1.PREPAY_INVOICE_ID IS not NULL
              -- and aila1.INVOICE_ID=aia.INVOICE_ID))prepay_amt_remaining
              ,aia.invoice_amount
              , aia.INVOICE_ID
              , aia.INVOICE_TYPE_LOOKUP_CODE
              , aia.invoice_num
            FROM
              AP_INVOICE_LINES_ALL aila
              , AP_INVOICES_ALL aia
              , PO_HEADERS_ALL po
            WHERE
              aila.INVOICE_ID    = aia.INVOICE_ID
            AND aia.PO_HEADER_ID = po.PO_HEADER_ID( +)
              -- and po.SEGMENT1      ='PO-AFIA-100020'
              -- and po.SEGMENT1                        ='PO-AFIA-100198'
              -- and AILA.LINE_TYPE_LOOKUP_CODE ='ITEM'
            group by
              aia.invoice_amount
              , aia.INVOICE_ID
              , aia.INVOICE_TYPE_LOOKUP_CODE
              , aia.invoice_num )A )B )
			  
			  
SELECT 
*
from
(			  
			  
select distinct
  invoice.INVOICE_NUM
  -- ,(Invoice_Total-(Applied_amount))UNAPPLIED_AMOUNT
  -- ,(sum(Invoice_Line_Amount)+(VAT_AMOUNT)-(Applied_amount))UNAPPLIED_AMOUNT
  ,case when invoice.INVOICE_TYPE_LOOKUP_CODE='PREPAYMENT'
  then (sum(invoice.Invoice_Line_Amount)+(invoice.VAT_AMOUNT)-(invoice.Applied_amount))
  ELSE 0
  END UNAPPLIED_AMOUNT
  ,invoice.Unpaid_amount Unpaid_amount
  -- ,sum(Unpaid_amount)Unpaid_amount
  ,nvl(invoice.AMOUNT_PAID,0)AMOUNT_PAID
  ,(ap_invoices_pkg.get_prepaid_amount (invoice.invoice_id))PAID_AMOUNT_TEST_case
  ,invoice.Applied_amount
  -- ,unpaid_amount_TEST
  -- ,PAID_AMOUNT_TEST
  ,invoice.INVOICE_TYPE_LOOKUP_CODE
  ,invoice.PAYMENT_CURRENCY_CODE
  ,sum(invoice.Invoice_Line_Amount)Invoice_Line_Amount
  ,invoice.DESCRIPTION
  ,invoice.Invoice_Total
  ,invoice.Withholding_Amount
  ,invoice.VAT_AMOUNT
  ,invoice.INVOICE_DATE
  ,invoice.INVOICE_CURRENCY_CODE
  ,invoice.invoice_status
  , nvl(
    case
    when
      invoice.INVOICE_TYPE_LOOKUP_CODE='STANDARD'
    then
      sum(invoice.Invoice_Line_Amount)
    else
      null
    end,0) Matched_amount
  ,invoice.INVOICE_ID
  -- ,Applied_amount_TEST
  ,nvl(pha.SEGMENT1,po.SEGMENT1) PO_NUMBER
  ,invoice.receipt_num
  ,invoice.bu_name
  ,invoice.line_number
  ,pla.LINE_NUM
from
  (
    SELECT distinct
      aia.INVOICE_NUM
      , aia.INVOICE_TYPE_LOOKUP_CODE
      , aia.PAYMENT_CURRENCY_CODE
      , aia.INVOICE_CURRENCY_CODE
      -- , po.SEGMENT1 PO_NUMBER
      ,aila.AMOUNT Invoice_Line_Amount
      , aila.DESCRIPTION
      , nvl(aia.invoice_amount,0) Invoice_Total
      ,AILA.LINE_TYPE_LOOKUP_CODE
      ,nvl(
      (
        SELECT
          sum( AILA1.AMOUNT)
        FROM
          AP_INVOICE_LINES_ALL AILA1
        WHERE
          AILA1.INVOICE_ID              =aia.INVOICE_ID
        AND AILA1.LINE_TYPE_LOOKUP_CODE ='AWT'),0)Withholding_Amount
      ,nvl(
      (
        SELECT
          sum(AILA1.AMOUNT)
        FROM
          AP_INVOICE_LINES_ALL AILA1
        WHERE
          AILA1.INVOICE_ID              =aia.INVOICE_ID
        AND AILA1.LINE_TYPE_LOOKUP_CODE ='TAX'
        AND AILA1.PREPAY_INVOICE_ID IS NULL ),0)VAT_AMOUNT
      ,AIA.INVOICE_ID
      ,
      CASE
      WHEN
        AIA.INVOICE_TYPE_LOOKUP_CODE='PREPAYMENT'
      THEN
        ap_prepay_utils_pkg.Get_PREPAY_AMOUNT_APPLIED(AIA.invoice_id)
      WHEN
        AIA.INVOICE_TYPE_LOOKUP_CODE='STANDARD'
      THEN
        (ap_invoices_pkg.get_prepaid_amount (AIA.invoice_id))
      END Applied_amount_TEST
      -- ,nvl(ap_prepay_utils_pkg.Get_PREPAY_AMOUNT_APPLIED(AIA.invoice_id),0) Applied_amount
                                  ,nvl(apsa.AMOUNT_REMAINING,0) Unpaid_amount
                                  ,AIA.INVOICE_DATE
                                  ,Decode( ap_invoices_pkg.Get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag, aia.invoice_type_lookup_code)
                                  , 'NEVER APPROVED', 'Never Validated'
          , 'NEEDS REAPPROVAL'    , 'Needs Revalidation'
            , 'FULL'              , 'Fully Applied'
              , 'CANCELLED'       , 'Cancelled'
                , 'UNAPPROVED'    , 'Unvalidated'
                  , 'UNPAID'      , 'Unpaid'
                    , 'AVAILABLE' , 'Available'
                      , 'APPROVED', 'Validated'
                        , ap_invoices_pkg.Get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag, aia.invoice_type_lookup_code)) invoice_status
      ,RcvShipHeaderInvLine.RECEIPT_NUM AS receipt_num
      ,(ap_invoices_pkg.get_prepaid_amount (aia.invoice_id))PAID_AMOUNT_TEST
      ,aia.AMOUNT_PAID
      ,fabuv.bu_name
      ,aa.Applied_amount
  ,AIA.PO_HEADER_ID
  ,aila.PO_HEADER_ID line_header_id
, aila.line_number
,AILA.po_line_id
    FROM
      AP_INVOICE_LINES_ALL aila
      , AP_INVOICES_ALL aia
 
      -- , PO_HEADERS_ALL po
      , RCV_TRANSACTIONS RcvTransInvLine
      , RCV_SHIPMENT_HEADERS RcvShipHeaderInvLine
      ,fun_all_business_units_v fabuv
      , ap_payment_schedules_all apsa
      ,Applied_amount aa
      
    WHERE
      aila.INVOICE_ID = aia.INVOICE_ID
     
    -- AND aia.PO_HEADER_ID                   = po.PO_HEADER_ID(                        +)
    AND aila.RCV_TRANSACTION_ID            = RcvTransInvLine.TRANSACTION_ID(         +)
    AND RcvTransInvLine.SHIPMENT_HEADER_ID = RcvShipHeaderInvLine.SHIPMENT_HEADER_ID(+)
    AND aia.org_id                         = fabuv.bu_id
     and aila.AMOUNT !=0
    and AIA.invoice_id = apsa.invoice_id(+)
    and aia.invoice_id = aa.invoice_id(  +)

    and AILA.LINE_TYPE_LOOKUP_CODE ='ITEM'
  
	  )invoice
	 ,PO_HEADERS_ALL PO
	 ,PO_HEADERS_ALL pha
,po_lines_all pla
-- ,po_line_locations_all pll
where 1=1
 AND Invoice.PO_LINE_ID     = pla.PO_LINE_ID(         +)
-- and nvl(pha.po_header_id,PO.po_header_id)=pla.po_header_id
-- and pla.po_line_id=pll.po_line_id
and invoice.po_header_id=PO.po_header_id(+)
AND Invoice.line_header_id   = pha.PO_HEADER_ID(     +)

-- and invoice.INVOICE_NUM in('Test_PO-IFI-100126_ppay1','4008080','4007594','100072')

group BY
  invoice.INVOICE_NUM
  -- ,(Invoice_Total-(Applied_amount))
  ,(ap_invoices_pkg.get_prepaid_amount (invoice.invoice_id))
  ,invoice.Applied_amount
  ,invoice.Unpaid_amount
  ,invoice.INVOICE_TYPE_LOOKUP_CODE
  ,invoice.PAYMENT_CURRENCY_CODE
  ,invoice.DESCRIPTION
  ,invoice.Invoice_Total
  ,invoice.Withholding_Amount
  ,invoice.VAT_AMOUNT
  ,invoice.INVOICE_DATE
  ,invoice.INVOICE_CURRENCY_CODE
  ,invoice.invoice_status
  ,invoice.INVOICE_ID
  ,nvl(pha.SEGMENT1,po.SEGMENT1)
  ,invoice.receipt_num
  ,nvl(invoice.AMOUNT_PAID,0)
  ,invoice.bu_name
  ,pla.LINE_NUM
  ,invoice.line_number
  order by 
   invoice.INVOICE_NUM
   )
   WHERE 1=1
    AND (
        (
          PO_NUMBER) IN (:P_PO_NUMBER)
      OR COALESCE(:P_PO_NUMBER, NULL) IS NULL )