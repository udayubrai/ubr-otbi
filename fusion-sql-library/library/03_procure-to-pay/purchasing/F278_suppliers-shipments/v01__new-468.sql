-- ============================================================
-- REPORT  : Suppliers Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FUN_FIN_BUSINESS_UNITS_V, HZ_LOCATIONS, HZ_PARTIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 468.sql (last saved 2025-07-28)
-- FAMILY  : F278 (variant)
-- TAGS    : suppliers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
-- Vendor communicaiton
--
WITH Supplier_Details AS
  (
    SELECT
      hp.party_name
    , hp.party_id
    , ss.vendor_site_code
    , s.vendor_id
    , ss.vendor_site_id
    , ss.location_id
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
    WHERE
      1                              =1
      AND s.party_id                 = hp.party_id
      AND ss.vendor_id               = s.vendor_id
      AND s.vendor_type_lookup_code != 'INDIRECT'
  )
  --
  -- Main Query
  --	
, raw_data as
  (
    select
      pll.attribute7 "KEY"
    ,'Details' "TEMPLATE"
    ,'HTML' "OUTPUT_FORMAT"
      /*  use below segment for file split
      ,'FILE' "DEL_CHANNEL"
      ,'Vendor_Comm' PARAMETER1
      ,pll.attribute7 || '_file' PARAMETER2
      */
    ,'EMAIL' "DEL_CHANNEL"
    ,'user@example.com'       PARAMETER1
    , NULL                             PARAMETER2
    , 'user@example.com' PARAMETER3
    , 'Booking Details for: ' ||
        pll.attribute7 PARAMETER4
    , 'Booking Details for: ' ||
        pll.attribute7        ||
      ' attached'      PARAMETER5
    , 'false'           PARAMETER6
    , Null             PARAMETER7
    , Null             PARAMETER8
    , bu.bu_name       PROC_BU    -- Not on layout
    , ph.segment1      PO         -- Not on layout
    , pl.line_num      PO_LINE_NUM-- Not on layout
    , pll.shipment_num SHIP_NUM   -- Not on layout
    , ( ph.segment1 ||
      '.'           ||
        pl.line_num ||
      '.'           ||
        pll.shipment_num )                                         unique_id -- Same as POID in sample
    , sd.party_name                                                SUPPLIER
    , PO_BIP_HELPER.get_formatted_supplier_address(sd.LOCATION_ID) sup_addr
    , sd.vendor_site_code                                          SUPPLIER_SITE
    ,'Not in Oracle'                                               shipment
    , pll.attribute7                                               booking_number
    , pll.attribute2                                               freight_forwarder
    , pll.attribute5                                               port_of_loading
    , pll.attribute4                                               port_of_arrival
    , pll.attribute9                                               container_size
    , pll.promised_date                                            ETD
    , to_date(null)                                                ETA -- ship methods?
    , 'Not in Oracle'                                              truck_co
    , 'Not in Oracle'                                              req_load_date
    , 'Not in Oracle'                                              port_cutoff_date
    , i.item_number                                                product
    , translate(pl.item_description,chr(10) ||
        chr(11)                             ||
        chr(13),' ') prod_desc
    , pll.quantity   qty
    , pl.unit_price  Unit_price
    , DECODE(PLL.MATCHING_BASIS
             , 'QUANTITY', nvl(Pll.quantity ,0)*nvl(pl.unit_price,0)
             , PLL.AMOUNT) total_price
    , 'Cartons'            Cartons
    , 'Not in Oracle'      CBM    -- Carton size LxWxH in meters?
    , 'kg'                 Weight -- Weight of cartons
    FROM
      po_headers_all           PH
    , po_lines_all             PL
    , po_line_locations_all    PLL
    , fun_fin_business_units_v bu
    , Supplier_Details         sd
    , hz_locations             loc
    , egp_system_items_vl      i
    , PO_SYSTEM_PARAMETERS_ALL param
    WHERE
      1                                   =1
      AND PH.po_header_id                 = PL.po_header_id
      AND pl.po_line_id                   = pll.po_line_id
      AND pll.po_header_id                = ph.po_header_id
      AND bu.Bu_id                        = pll.prc_bu_id
      AND ph.type_lookup_code            <> 'BLANKET'
      AND ph.vendor_site_id               = sd.vendor_site_id(+)
      AND ph.vendor_id                    = sd.vendor_id(+)
      and pll.attribute7        is not null -- booking id filled
      and sd.location_id                  = loc.location_id (+)
      and ph.prc_bu_id                    = param.prc_bu_id
      and pl.item_id                      = i.inventory_item_id(+)
      and param.inventory_organization_id = i.organization_id(+)
  )
--
-- Main query
--
select
  rd.*
  -- for bursting
, booking_number brk_by
, booking_number split_by
  -- For total row
, count(unique_id) over (partition by booking_number)                     cnt
, sum(qty) over (partition by booking_number)                             sum_qty_units
, sum(total_price) over (partition by booking_number)                     sum_total_price
, count(container_size) over (partition by booking_number,container_size) cnt_cont_size
  -- , sum(cartons) over (partition by booking_number) sum_cartons
  -- , sum(weight) over (partition by booking_number) sum_weight
from
  raw_data rd
order by
  rd.booking_number
, rd.unique_id