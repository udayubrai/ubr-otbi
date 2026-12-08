-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICES_ALL, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_LINES
-- PARAMS  : :P_GTDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 272.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
--  Direct procurement since go live stats
--
with gt as
  (
    select
      trunc(cast (:P_gtdate as date)) gtdate
    , bu.bu_id
    , bu.bu_name
    from
      dual
    , (
        select
          bu.bu_id
        , bu.bu_name
        from
          FUN_ALL_BUSINESS_UNITS_V bu
        , (
            select
              business_unit_id bu_id
              /* MnD LLC BU has maximkum number of warehouse */
            from
              INV_ORG_PARAMETERS
            group by
              business_unit_id
            order by
              count(*) desc
            fetch first 1 row only
          )
          IOP
        WHERE
          1             =1
          and iop.bu_id = bu.bu_id
      )
      bu
    where
      1=1
  )
, vendorsitebulk as
  /* Direct Bulk are identified with hyphen in site code */
  (
    select
      site.vendor_id
    , site.vendor_site_id
    from
      POZ_SUPPLIER_SITES_ALL_M site
    , poz_suppliers            sup
    where
      1                                =1
      and sup.VENDOR_TYPE_LOOKUP_CODE  = 'DIRECT'
      and sup.vendor_id                = site.vendor_id
      and instr(vendor_site_code,'-') != 0 -- identified as Bulk Direct (hyphen in between)
      and upper(vendor_site_code) not in ('OFFICE-CHINA'
                                        ,'OFFICE-SHENZHEN')
      and upper(vendor_site_code) not like 'REMIT%'
      and upper(vendor_site_code) not like 'SITE%'
  )
, shiptoorg as
  (
    select
      pha.po_header_id
    , iop.organization_code
    , iop.organization_id
    , iop.attribute1
    from
      inv_org_parameters    iop
    , po_headers_all        pha
    , po_line_locations_all pll
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.po_header_id            = pll.po_header_id
      and pll.ship_to_organization_id = iop.organization_id
    group by
      pha.po_header_id
    , iop.organization_code
    , iop.organization_id
    , iop.attribute1
  )
  --
, postats as
  (
    select
      sum(po_dir) po_dir
      -- , sum(po_indir)      po_indir
    , sum(po_other)          po_other
    , sum(po_blueridge)      po_blueridge
    , sum(po_century)        po_century
    , sum(po_nonimport)      po_nonimport
    , sum(po_directship)     po_directship
    , sum(po_stkpurchase)    po_stkpurchase
    , sum(po_directshipbulk) po_directshipbulk
    from
      (
        select
          case
            when sup.VENDOR_TYPE_LOOKUP_CODE = 'DIRECT'
              then 1
              else 0
          end po_dir
        , case
            when sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
              then 1
              else 0
          end po_indir
        , case
            when sup.VENDOR_TYPE_LOOKUP_CODE not in ('INDIRECT'
                                                   ,'DIRECT')
              then 1
              else 0
          end po_other
        , case
            when upper(pha.attribute6) = 'BLUERIDGE'
              then 1
              else 0
          end po_blueridge
        , case
            when upper(pha.attribute6) = 'CENTURY'
              then 1
              else 0
          end po_century
        , case
            when nvl(upper(pha.attribute6),'@@') not in ('CENTURY'
                                                       ,'BLUERIDGE')
              then 1
              else 0
          end po_nonimport
        , case
            when nvl(upper(shiptoorg.attribute1),'@@') = 'LOGICAL'
              then 1
              else 0
          end po_directship
        , case
            when nvl(upper(shiptoorg.attribute1),'@@') = 'VIRTUAL'
              then 1
              else 0
          end po_stkpurchase
        , case
            when nvl( vsb.vendor_site_id,-9999) != -9999
              then 1
              else 0
          end po_directshipbulk
        from
          po_headers_all pha
        , poz_suppliers  sup
        , gt
        , shiptoorg      shiptoorg
        , vendorsitebulk vsb
        where
          1                        =1
          and pha.prc_bu_id        = gt.bu_id
          and pha.type_lookup_code = 'STANDARD'
          and pha.vendor_id        = sup.vendor_id
          and pha.po_header_id     = shiptoorg.po_header_id(+)
          and pha.vendor_id        = vsb.vendor_id(+)
          and pha.vendor_site_id   = vsb.vendor_site_id(+)
          --  and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
          and trunc(pha.creation_date) >= trunc(gt.gtdate)
      )
  )
--
-- Main query
--
select
  gt.bu_name bu
, ps.po_dir
, ps.po_other
, ps.po_directship
, ps.po_directshipbulk po_directshipbulk
, ps.po_stkpurchase    po_stkpurchase
, ps.po_blueridge
, ps.po_century
, ps.po_nonimport
, (
    select
      count(*)
    from
      po_headers_all pha
    , poz_suppliers  sup
    , gt
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'DIRECT'
      and trunc(pha.approved_date)   >= trunc(gt.gtdate)
      and pha.approved_date is not null
  )
  tot_dirpo_appr
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                            =1
      and rsl.to_organization_id   = iop.organization_id
      and iop.organization_code    = 'DRO'
      and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      -- and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  po_rcpt_direct
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                            =1
      and rsl.to_organization_id   = iop.organization_id
      and iop.organization_code   != 'DRO'
      and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      -- and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  po_rcpt_nondirect
, (
    select
      count(distinct toh.header_id) to_tot
      --     ,count(distinct tol.line_id) tol_tot
    FROM
      inv_transfer_order_headers toh
    , inv_transfer_order_lines   tol
    , inv_org_parameters         dorg
    WHERE
      1                                   =1
      AND tol.header_id                   = toh.header_id
      AND tol.destination_organization_id = dorg.organization_id
      and trunc(tol.creation_date)       >= gt.gtdate
  )
  to_tot
, (
    select
      count( distinct toh.header_id) to_tot
      --     ,count(distinct tol.line_id) tol_tot
    FROM
      inv_transfer_order_headers toh
    , inv_transfer_order_lines   tol
    , inv_org_parameters         dorg
    WHERE
      1                                   =1
      AND tol.header_id                   = toh.header_id
      AND tol.destination_organization_id = dorg.organization_id
      and dorg.organization_code          = 'CRA'
      and trunc(tol.creation_date)       >= trunc(gt.gtdate)
  )
  to_CRA
, (
    select
      count(distinct toh.header_id) to_tot
      --     ,count(distinct tol.line_id) tol_tot
    FROM
      inv_transfer_order_headers toh
    , inv_transfer_order_lines   tol
    , inv_org_parameters         dorg
    WHERE
      1                                   =1
      AND tol.header_id                   = toh.header_id
      AND tol.destination_organization_id = dorg.organization_id
      and dorg.organization_code          = 'TRA'
      and trunc(tol.creation_date)       >= trunc(gt.gtdate)
  )
  to_TRA
, (
    select
      count(distinct toh.header_id) to_tot
      --     ,count(distinct tol.line_id) tol_tot
    FROM
      inv_transfer_order_headers toh
    , inv_transfer_order_lines   tol
    , inv_org_parameters         dorg
    WHERE
      1                                   =1
      AND tol.header_id                   = toh.header_id
      AND tol.destination_organization_id = dorg.organization_id
      and dorg.organization_code          = 'HED'
      and trunc(tol.creation_date)       >= trunc(gt.gtdate)
  )
  to_HED
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                          =1
      and rsl.to_organization_id = iop.organization_id
      -- and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  to_dcrcpt_tot
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                          =1
      and rsl.to_organization_id = iop.organization_id
      and iop.organization_code  = 'CRA'
      -- and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  to_dcrcpt_CRA
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                          =1
      and rsl.to_organization_id = iop.organization_id
      and iop.organization_code  = 'TRA'
      -- and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  to_dcrcpt_TRA
, (
    select
      count(*)
      -- , SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
      -- , iop.attribute1
    from
      RCV_SHIPMENT_LINES rsl
    , inv_org_parameters iop
    where
      1                          =1
      and rsl.to_organization_id = iop.organization_id
      and iop.organization_code  = 'HED'
      -- and rsl.SOURCE_DOCUMENT_CODE = 'PO'
      and rsl.SOURCE_DOCUMENT_CODE  = 'TRANSFER ORDER'
      and trunc(rsl.creation_date) >= trunc(gt.gtdate)
      -- group by
      -- SOURCE_DOCUMENT_CODE
      -- , to_organization_id
      -- , iop.organization_code
  )
  to_dcrcpt_HED
, (
    select
      count(*)
      --    , sup.VENDOR_TYPE_LOOKUP_CODE
    from
      ap_invoices_all inv
    , poz_suppliers   sup
    , gt
    where
      1                             =1
      and inv.vendor_id             = sup.vendor_id
      and inv.invoice_num        like 'ERS%'
      and VENDOR_TYPE_LOOKUP_CODE   = 'DIRECT'
      and trunc(inv.creation_date) >= gt.gtdate
  )
  inv_ERS
, (
    select
      count(*)
      --    , sup.VENDOR_TYPE_LOOKUP_CODE
    from
      ap_invoices_all inv
    , poz_suppliers   sup
    , gt
    where
      1                             =1
      and inv.vendor_id             = sup.vendor_id
      and inv.invoice_num    not like 'ERS%'
      and VENDOR_TYPE_LOOKUP_CODE   = 'DIRECT'
      and trunc(inv.creation_date) >= gt.gtdate
  )
  inv_NONERS
from
  dual
, postats ps
, gt
where
  1=1