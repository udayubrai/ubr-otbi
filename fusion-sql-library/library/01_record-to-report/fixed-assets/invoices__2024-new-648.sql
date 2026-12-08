-- ============================================================
-- REPORT  : Invoices (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ASSET_INVOICES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 648.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
          FAI.PO_NUMBER
          , FAI.ASSET_ID
          -- , PHA.CREATION_DATE
          -- , POV.vendor_name
          , fai.INVOICE_NUMBER
        FROM
          FA_ASSET_INVOICES FAI
          -- ,PO_HEADERS_ALL PHA
          -- , poz_suppliers_V POV
        WHERE
          1=1
		  and FAI.PO_NUMBER ='9-20121004143622'
          -- FAI.ASSET_ID  = FA.ASSET_ID
        -- AND PHA.SEGMENT1     =FAI.PO_NUMBER
        -- AND PHA.vendor_id = POV.vendor_id