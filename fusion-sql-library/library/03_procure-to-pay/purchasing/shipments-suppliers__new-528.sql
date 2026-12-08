-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 528.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with  PO_ORIG_LINE_LOCATIONS AS
(
  select
    po_header_id
  , line_location_id
  , (
      select
        min(promised_date)
      from
        po_line_locations_archive_all pllaa
      where
        pllaa.entity_co_disposition = 'ACCEPTED'
        and pollv.line_location_id  = pllaa.line_location_id
        and pllaa.from_co_seq       =
        (
          select
            min(from_co_seq)
          from
            po_line_locations_archive_all plla
          where
            plla.line_location_id            = pllaa.line_location_id
            and plla.entity_co_disposition   = 'ACCEPTED'
            and plla.promised_date is not null
        )
    )
                        promised_date
  , pollv.promised_date xx_promised_date
  from
    po_orig_line_locations_all_v pollv
)

  SELECT
    pl.item_description
  , ph.po_header_id
  , pl.po_line_id
  , pll.line_location_id
  ,
     -- pda.po_distribution_id,
     ph.ship_to_location_id
  , pll.ship_to_organization_id
  , pl.item_id
  , ph.vendor_id
  , ph.vendor_site_id
  , pll.quantity                                 ordered_qty
  , To_char(ph.segment1)                         po_number
  , To_char(pl.line_num)                         po_line_num
  , To_char(pll.shipment_num)                    shipment_line_num
  , ph.attribute6                                import_source
  , pl.attribute_date1                           planned_arrival_date
  , pll.attribute_date4                          actual_cargo_ready_date
  , pll.attribute1                               qap_status_flag
  , pll.attribute_date5                          qap_date
  , pll.attribute2                               freight_forwarder
  , pll.attribute3                               container_number
  , pll.attribute4                               port_of_arrival
  , pll.attribute5                               port_of_shipment
  , pll.attribute7                               booking_number
  , pll.attribute10                              vessel_voyage_info
  , pll.attribute13                              ocean_carrier
  -- , NVL(pll.attribute_date6, orig.promised_date) orig_committed_ship_date
  , orig.promised_date org_promised_date
  , pll.promised_date
  , pll.attribute14 delay_reason
  , ph.attribute4
  , ph.creation_date
  , iop.organization_code
  ,
     --17Jun2022 requested rate_shipment_type column to add in the report--
    pll.attribute8 rate_shipment_type
  , ( To_char(ph.segment1) ||
    '.'                    ||
      To_char(pl.line_num) ||
    '.'                    ||
      To_char(pll.shipment_num) ) to_order_unique_id
    --28Jun2022-newly requested columns
  , ph.attribute5                                   Legacy_Customer_PO
  , ph.attribute_date1                              ship_window_start_dt
  , ph.attribute_date1                              ship_window_end_dt
  , ph.note_to_vendor                               note_to_supplier
  , pll.attribute6                                  pdc
  , NVL(pll.attribute_date6-7,ORIG.PROMISED_DATE-7) signed_actual_cargo_ready_date
  , orig.promised_date                              committed_ship_date
  FROM
    po_headers_all        ph
  , po_lines_all          pl
  , po_line_locations_all pll
  ,
     -- po_distributions_all pda,
     inv_org_parameters    iop
  , po_orig_line_locations orig
  WHERE
    1                   = 1
    AND ph.po_header_id = pl.po_header_id
    AND pl.po_line_id   = pll.po_line_id
    -- AND pll.line_location_id = pda.line_location_id
    AND pll.ship_to_organization_id = iop.organization_id
    AND pll.line_location_id        = orig.line_location_id(+)
and segment1='SK-1619-D'