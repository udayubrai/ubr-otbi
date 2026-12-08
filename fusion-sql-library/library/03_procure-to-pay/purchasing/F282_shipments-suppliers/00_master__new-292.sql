-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, HR_LOCATIONS_ALL_F, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PER_EMAIL_ADDRESSES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS, WSH_TRANSIT_TIME_VALUES, WSH_TRANSIT_TIMES
-- PARAMS  : :P_END_DATE, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 292.sql (last saved 2025-07-28)
-- FAMILY  : F282 (master)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--E50
with transit_time as
  (
    SELECT
      -- wtt.TRANSIT_TIME_ID
      wtt.ORIGIN_TYPE
    , wttv.INTRANSIT_TIME
    , wtt.DESTINATION_TYPE
    , wtt.TO_LOCATION_ID
    , wtt.FROM_LOCATION_ID
    , iop.ORGANIZATION_ID
    , (
        select
          INTERNAL_LOCATION_CODE
        from
          fusion.HR_LOCATIONS_ALL_F hla
        WHERE
          hla.location_id =wtt.FROM_LOCATION_ID
          and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      )
      as FROM_LOCATION
    , (
        select
          INTERNAL_LOCATION_CODE
        from
          fusion.HR_LOCATIONS_ALL_F hla
        WHERE
          hla.location_id =wtt.TO_LOCATION_ID
          and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      )
      as TO_LOCATION
    , DEFAULT_FLAG
    , wttv.carrier_id         ||
        wttv.mode_of_transport||
        wttv.service_level transit_shipping_method
    FROM
      WSH_TRANSIT_TIMEs       wtt
    , WSH_TRANSIT_TIME_VALUES wttv
    , inv_org_parameters      iop
    , HR_LOCATIONS_ALL_F      hlaf
    where
      1                       =1
      and wtt.TRANSIT_TIME_ID = wttv.transit_time_id
      -- and iop.organization_id           = RT.ORGANIZATION_ID
      and hlaf.INVENTORY_ORGANIZATION_ID = iop.ORGANIZATION_ID
      and hlaf.LOCATION_ID               = wtt.FROM_LOCATION_ID
      and sysdate between EFFECTIVE_START_DATE and EFFECTIVE_END_DATE
      -- and DEFAULT_FLAG = 'Y'
      AND iop.attribute1 = 'VIRTUAL'
      /*and iop.organization_code in ('VTW'
      , 'VCW'
      , 'VHW')*/
  )
select
  A.INTERFACEBATCHNUMBER
, A.SUPPLYREQUESTSTATUS
, A.SUPPLYREQUESTDATE
, A.SUPPLYORDERSOURCE
, A.SUPPLYORDERREFERENCENUMBER
, A.SUPPLYORDERREFERENCEID
, A.PROCESSREQUESTFLAG
, ROW_NUMBER() OVER (PARTITION BY A.SUPPLYORDERREFERENCENUMBER order by
                     PONUMBER, POLINENUMBER) SUPPLYORDERREFERENCELINENUMBER
, ROW_NUMBER() OVER (PARTITION BY A.SUPPLYORDERREFERENCENUMBER order by
                     PONUMBER, POLINENUMBER) SUPPLYORDERREFERENCELINEID
, A.DESTINATIONORGANIZATIONCODE
, A.SOURCEORGANIZATIONCODE
, A.ITEMNUMBER
, MAX(A.NEEDBYDATE) NEEDBYDATE
, SUM(A.QUANTITY)   QUANTITY
, A.UOMCODE
, A.SUPPLYTYPE
, MAX(A.PREPAREREMAIL)           PREPAREREMAIL
, MAX(A.DELIVERTOREQUESTEREMAIL) DELIVERTOREQUESTEREMAIL
, A.DESTINATIONTYPECODE
, A.FLEX_CONTEXT
, A.PONUMBER
, A.POLINENUMBER
, A.POSCHEDULENUMBER
, A.SUPPLIERNAME
, A.SUPPLIERSITE
, A.CONTAINERNUMBER
, A.PORTOFARRIVAL
, A.FREIGHTFORWARDER
, A.PORTOFSHIPMENT
, A.QA_STATUS
, A.QA_DATE
, A.PO_SCHEDULE_QUANTITY
, A.PDC
, A.ATTRIBUTE1
, A.ATTRIBUTE2
, A.ATTRIBUTE3
, A.ATTRIBUTE4
, A.ATTRIBUTE5
, A.BOOKING_NUMBER
, A.RATE_SHIPMENT_TYPE
, A.CONTAINER_SIZE
, A.VESSEL_AND_VOYAGE_INFORMATION
from
  (
    SELECT
      to_char(sysdate,'yyyymmddhh24miss')||
        pll.ATTRIBUTE3            INTERFACEBATCHNUMBER
    , 'NEW'                       SUPPLYREQUESTSTATUS
    , to_char(sysdate,'yyyymmdd') SUPPLYREQUESTDATE
    , 'EXT'                       SUPPLYORDERSOURCE
    , to_char(sysdate,'yyyymmddhh24miss')||
        pll.ATTRIBUTE3 SUPPLYORDERREFERENCENUMBER
      --, pll.ATTRIBUTE3 SUPPLYORDERREFERENCENUMBER
    , 1   SUPPLYORDERREFERENCEID
    , 'Y' PROCESSREQUESTFLAG
      --, ROW_NUMBER() OVER (PARTITION BY pll.ATTRIBUTE3 order by 1) SUPPLYORDERREFERENCELINENUMBER
      --, ROW_NUMBER() OVER (PARTITION BY pll.ATTRIBUTE3 order by 1) SUPPLYORDERREFERENCELINEID
    , (
        SELECT
          attribute2
        FROM
          inv_org_parameters iop
        WHERE
          iop.organization_id = RT.ORGANIZATION_ID
      )
      DESTINATIONORGANIZATIONCODE
    , (
        SELECT
          organization_code
        FROM
          inv_org_parameters iop
        WHERE
          iop.organization_id = RT.ORGANIZATION_ID
      )
      SOURCEORGANIZATIONCODE
    , (
        SELECT
          esib.item_number
        FROM
          egp_system_items_b esib
        WHERE
          1                          =1
          AND esib.inventory_item_id = PLA.ITEM_ID
        FETCH FIRST 1 rows only
      )
      ITEMNUMBER
      --, TO_CHAR(NVL(pll.promised_date,SYSDATE)+NVL(INTRANSIT_TIME,0),'yyyy-mm-dd') NEEDBYDATE
    , TO_CHAR(NVL(rt.transaction_date,SYSDATE)+NVL(INTRANSIT_TIME,0),'yyyy-mm-dd') NEEDBYDATE
    , RSL.QUANTITY_RECEIVED                                                        QUANTITY
    , RSL.UOM_CODE                                                                 UOMCODE
    , 'TRANSFER'                                                                   SUPPLYTYPE
    , (
        select
          PersonEmailAddress.EMAIL_ADDRESS
        from
          PER_EMAIL_ADDRESSES PersonEmailAddress
        where
          RSL.employee_id = PersonEmailAddress.PERSON_ID
        FETCH FIRST 1 rows only
      )
      PREPAREREMAIL
    , (
        select
          PersonEmailAddress.EMAIL_ADDRESS
        from
          PER_EMAIL_ADDRESSES PersonEmailAddress
        where
          RSL.employee_id = PersonEmailAddress.PERSON_ID
        FETCH FIRST 1 rows only
      )
                                                DELIVERTOREQUESTEREMAIL
    , PLL.DESTINATION_TYPE_CODE                 DESTINATIONTYPECODE
    , 'XFER ORDER MANAGEMENT'                   FLEX_CONTEXT
    , PHA.SEGMENT1                              PONUMBER
    , PLA.LINE_NUM                              POLINENUMBER
    , PLL.SHIPMENT_NUM                          POSCHEDULENUMBER
    , hp.party_name                             SUPPLIERNAME
    , pvsa.vendor_site_code                     SUPPLIERSITE
    , pll.attribute3                            CONTAINERNUMBER
    , pll.attribute4                            PORTOFARRIVAL
    , pll.attribute2                            FREIGHTFORWARDER
    , pll.attribute5                            PORTOFSHIPMENT
    , pll.attribute1                            QA_STATUS
    , TO_CHAR(pll.attribute_date5,'yyyy-mm-dd') QA_DATE
    , pll.quantity                              PO_SCHEDULE_QUANTITY
      --, REGEXP_REPLACE (RT.attribute1, '[^0-9A-Za-z]', '') PDC
    , REGEXP_REPLACE
      (pll.attribute6
      , '[^0-9A-Za-z]'
      , '') PDC
    , NULL  ATTRIBUTE1
    , NULL  ATTRIBUTE2
    , NULL  ATTRIBUTE3
    , NULL  ATTRIBUTE4
    , NULL  ATTRIBUTE5
      -- ,RSL.SHIPMENT_HEADER_ID
      -- ,RSL.SHIPMENT_line_ID
      ---------
      --  , PHA.PO_HEADER_ID
      --, PLA.PO_LINE_ID
      -- , tt.INTRANSIT_TIME
      -- , to_char(pll.promised_ship_date,'yyyy-mm-dd')
    , pha.carrier_id
    , tt.DEFAULT_FLAG
    , RT.ORGANIZATION_ID RT_ORGANIZATION_ID
    , TT.ORGANIZATION_ID TT_ORGANIZATION_ID
    , pha.carrier_id         ||
        pha.mode_of_transport||
        pha.service_level PHA_shipping_method
    , tt.transit_shipping_method
    , pll.attribute7  Booking_Number
    , pll.attribute8  Rate_Shipment_Type
    , pll.attribute9  Container_Size
    , pll.attribute10 Vessel_and_Voyage_Information
    FROM
      RCV_SHIPMENT_HEADERS     RSH
    , RCV_SHIPMENT_LINES       RSL
    , RCV_TRANSACTIONS         RT
    , PO_HEADERS_ALL           PHA
    , PO_LINES_ALL             PLA
    , PO_LINE_LOCATIONS_ALL    PLL
    , poz_suppliers            psv
    , hz_parties               hp
    , poz_supplier_sites_all_m pvsa
    , Transit_time             tt
    , inv_org_parameters       iopa
    where
      1                                       =1
      AND RT.PO_HEADER_ID                     = PHA.PO_HEADER_ID
      and RT.PO_LINE_ID                       = PLA.PO_LINE_ID
      and pha.po_header_id                    = pla.po_header_id
      and RSH.SHIPMENT_HEADER_ID              = RT.SHIPMENT_HEADER_ID
      and RSH.SHIPMENT_HEADER_ID              = RSL.SHIPMENT_HEADER_ID
      AND RT.SHIPMENT_LINE_ID                 = RSL.SHIPMENT_LINE_ID
      AND pll.line_location_id                = RSL.PO_LINE_LOCATION_ID
      AND pha.po_header_id                    = rsl.po_header_id
      AND PLA.PO_LINE_ID                      = PLL.PO_LINE_ID
      AND PSV.VENDOR_ID                       = PHA.VENDOR_ID
      AND PSV.PARTY_ID                        = HP.PARTY_ID
      AND PVSA.VENDOR_SITE_ID                 = PHA.VENDOR_SITE_ID
      AND iopa.organization_id                = RT.ORGANIZATION_ID
      AND iopa.attribute1                     = 'VIRTUAL'
      AND pll.destination_type_code          <> 'EXPENSE'
      AND pll.destination_type_code IS NOT NULL
      and upper(pha.TYPE_LOOKUP_CODE)         = 'STANDARD'
      AND RT.subinventory           IS NOT NULL
      and tt.ORGANIZATION_ID(+)               = RT.ORGANIZATION_ID
      AND RSL.QUANTITY_RECEIVED               > 0
      and
      (
        (
          RSH.CREATION_DATE between :P_START_DATE and :P_END_DATE
        )
        OR
        (
          RSH.last_update_date between :P_START_DATE and :P_END_DATE
        )
        OR
        (
          PLL.last_update_DATE between :P_START_DATE and :P_END_DATE
        )
      )
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          inv_transfer_order_headers itoh
        , inv_transfer_order_lines   itol
        WHERE
          pha.segment1            = itol.attribute_char1
          AND pla.line_num        = itol.attribute_char2
          AND pll.shipment_num    = itol.attribute_char3
          AND itoh.header_id      = itol.header_id
          AND pll.attribute3      = itoh.attribute_char1
          AND itol.STATUS_LOOKUP <> 'CANCELED'
      )
    ORDER BY
      pll.attribute3
    , PHA.SEGMENT1
    , PLA.LINE_NUM
  )
  A
where
  1=1
  and
  (
    (
      carrier_id         is null
      and a.DEFAULT_FLAG       = 'Y'
      AND A.RT_ORGANIZATION_ID = A.TT_ORGANIZATION_ID
    )
    or
    (
      carrier_id      is not null
      and a.PHA_shipping_method = a.transit_shipping_method
    )
  )
  --and a.PONUMBER in ('PO11010000900') --,'PO110001473')
GROUP BY
  A.INTERFACEBATCHNUMBER
, A.SUPPLYREQUESTSTATUS
, A.SUPPLYREQUESTDATE
, A.SUPPLYORDERSOURCE
, A.SUPPLYORDERREFERENCENUMBER
, A.SUPPLYORDERREFERENCEID
, A.PROCESSREQUESTFLAG
, A.DESTINATIONORGANIZATIONCODE
, A.SOURCEORGANIZATIONCODE
, A.ITEMNUMBER
  --, A.NEEDBYDATE
, A.UOMCODE
, A.SUPPLYTYPE
  --, A.PREPAREREMAIL
  --, A.DELIVERTOREQUESTEREMAIL
, A.DESTINATIONTYPECODE
, A.FLEX_CONTEXT
, A.PONUMBER
, A.POLINENUMBER
, A.POSCHEDULENUMBER
, A.SUPPLIERNAME
, A.SUPPLIERSITE
, A.CONTAINERNUMBER
, A.PORTOFARRIVAL
, A.FREIGHTFORWARDER
, A.PORTOFSHIPMENT
, A.QA_STATUS
, A.QA_DATE
, A.PO_SCHEDULE_QUANTITY
, A.PDC
, A.ATTRIBUTE1
, A.ATTRIBUTE2
, A.ATTRIBUTE3
, A.ATTRIBUTE4
, A.ATTRIBUTE5
, A.BOOKING_NUMBER
, A.RATE_SHIPMENT_TYPE
, A.CONTAINER_SIZE
, A.VESSEL_AND_VOYAGE_INFORMATION
ORDER BY
  SUPPLYORDERREFERENCENUMBER
, 8 --SUPPLYORDERREFERENCELINENUMBER