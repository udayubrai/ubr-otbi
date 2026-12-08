-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, PO_HEADERS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 117.sql (last saved 2025-07-28)
-- FAMILY  : F312 (variant)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Packaging_Attributes AS ( SELECT *
FROM ( SELECT e.inventory_item_id
        , e.attribute_char1 FSC_Indicator
       -- , e.attribute_char2 Regional_Package_Type
       -- , e.attribute_char3 Consumer_Package_Type
        , e.attribute_char2 FSC_Claims
        , e.attribute_char7 MD_Piece_Count
        , e.category_code
    , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY version_start_date DESC ) AS row_num
  FROM EGO_ITEM_EFF_B e
  WHERE UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' ) AND implementation_date IS NOT NULL
    -- AND organization_id = :p_morg
    AND acd_type = 'PROD' AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
WHERE row_num = 1 )
SELECT attr.*,pha.segment1,pha.po_header_id
--inventory_item_id,count(*)
FROM Packaging_Attributes Attr
,po_lines_all pla
,po_headers_all pha
where 1=1
and attr.inventory_item_id = pla.item_id
and pha.po_header_id = pla.po_header_id
and TYPE_LOOKUP_CODE <> 'STANDARD'
and attr.FSC_Claims is not null
order by pha.creation_date desc
-- and inventory_item_id =100000006748147
--group by  inventory_item_id
--having count(*)>1