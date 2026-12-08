-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_MATERIAL_TXNS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TRANSFER_ORDER_SHIPMENTS_V, MSC_SR_LOOKUP_VALUES_VL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 964.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM
       (
            WITH ship_car_tab AS
                 (
                        SELECT
                               party.party_name
                             , wnd.service_level
                             , wnd.mode_of_transport
                             , wnd.delivery_id
                        FROM
                               wsh_new_deliveries wnd
                             , hz_parties         party
                        WHERE
                               1                  = 1
                               AND wnd.carrier_id = party.party_id
                 )
               , pick_slip_tab AS
                 (
                          SELECT
                                   LISTAGG(mmt.pick_slip_number,',') WITHIN GROUP( ORDER BY mmt.pick_slip_number) pick_slip_number
                                 , wdd.source_header_number
                                 ,
                                    -- mmt.pick_slip_number,
                                    wdd.delivery_detail_id
                                 , mmt.pick_slip_line_number
                                 , msik.item_number
                                 , mmt.transaction_quantity
                                 , mmt.transaction_uom requested_pick_qty_uom_code
                          FROM
                                   wsh_delivery_details wdd
                                 , inv_material_txns    mmt
                                 , egp_system_items_vl  msik
                          WHERE
                                   1                                   =1
                                   AND wdd.move_order_line_id          = mmt.move_order_line_id
                                   AND wdd.inventory_item_id           = msik.inventory_item_id(+)
                                   AND wdd.organization_id             = msik.organization_id(+)
                                   AND NVL(mmt.transaction_quantity,-1)<0
                          GROUP BY
                                   wdd.source_header_number
                                 , wdd.delivery_detail_id
                                 , mmt.pick_slip_line_number
                                 , msik.item_number
                                 , mmt.transaction_quantity
                                 , mmt.transaction_uom
                 )
               , WAREHOUSE_PACKING_CODES AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 STORE_PACKING_CODE_EACH
                             , ATTRIBUTE_CHAR2 STORE_PACKING_CODE_CASE
							 
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'WAREHOUSE_PACKING_CODES'
                 )
               , ORDER_LINE_NOTES AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR5 Gift_Registry_Message
                             , ATTRIBUTE_CHAR6 Gift_Message1
                             , ATTRIBUTE_CHAR7 Gift_Message2
                             , ATTRIBUTE_CHAR8 Gift_Message3
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'ORDER_LINE_NOTES'
                 )
               , VAS_DETAILS as
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 VAS_DETAILS
                             , FULFILL_LINE_ID
                        FROM
                               DOO_FULFILL_LINES_EFF_B
                        WHERE
                               CONTEXT_CODE = 'VAS_DETAILS'
                 )
            SELECT
                     iop.organization_name Organization
                   , iop.organization_code Facility
                   , NULL                  OrigOrdUser
                   , hou.name              SelectedBusinessUnit
                   , NULL                  OrigOrdActions
                   , NULL                  AesItn
                   , NULL                  AggregationAttribute
                   , NULL                  AllowFacilityCreatedLines
                   , NULL                  B13aTransactionNumber
                   ,(bill_loc.address1         ||
                     ' '                       ||
                              bill_loc.address2||
                     ' '                       ||
                              bill_loc.address3||
                     ' '                       ||
                              bill_loc.county  ||
                     ' '                       ||
                              bill_loc.city    ||
                     ' '                       ||
                              bill_loc.state   ||
                     ' '                       ||
                              bill_loc.postal_code) BillToAddress
                   , NULL                           BillToFacilityId
                   , NULL                           BillToIdentificationNumber
                   , NULL                           BillToIdentificationType
                   , prt.party_name                 BillToName
                   , NULL                           BillToTitle
                   , hza.account_number             BillingAccountNumber
                   , (
                            SELECT
                                   meaning
                            FROM
                                   msc_sr_lookup_values_vl mlv
                            WHERE
                                   mlv.lookup_type     = 'WSH_FREIGHT_CHARGE_TERMS'
                                   AND mlv.lookup_code = dha.freight_terms_code
                     )
                                                    BillingMethodId
                   , NULL                           BusinessUnitGroupId
                   , NULL                           OrigOrdBusinessUnitId
                   , NULL                           OrigOrdCancelled
                   , NULL                           CollectOnDeliveryFundsId
                   , NULL                           CompleteOrder
                   , NULL                           CreatedFromReleaseOrder
                   , prt.party_number               CustomerId
                   , NULL                           OrigOrdDeliveryEndDateTime
                   , NULL                           OrigOrdDeliveryStartDateTime
                   , NULL                           DeliveryTimeZone
                   , ship_car_tab.party_name        OrigOrdDesignatedCarrierId
                   , NULL                           OrigOrdDesignatedEquipmentTypeId
                   , NULL                           OrigOrdDesignatedModeId
                   , NULL                           OrigOrdDesignatedParcelRateShopGroupId
                   , NULL                           OrigOrdDesignatedServiceLevelId
                   , ship_car_tab.mode_of_transport OrigOrdDesignatedShipViaId
                   , NULL                           OrigOrdDesignatedShipmentBusinessUnitId
                   , NULL                           OrigOrdDesignatedShipmentId
                   , NULL                           OrigOrdDesignatedStaticRouteId
                   , NULL                           OrigOrdDesignatedStopId
                   , NULL                           OrigOrdDesignatedStopSequenceNumber
                   ,(ship_loc.address1         ||
                     ' '                       ||
                              ship_loc.address2||
                     ' '                       ||
                              ship_loc.address3||
                     ' '                       ||
                              ship_loc.county  ||
                     ' '                       ||
                              ship_loc.city    ||
                     ' '                       ||
                              ship_loc.state   ||
                     ' '                       ||
                              ship_loc.postal_code) DestinationAddress
                   , NULL                           DestinationDockId
                   , NULL                           DestinationFacilityAliasId
                   , NULL                           DestinationFacilityId
                   , NULL                           DestinationLatitude
                   , NULL                           DestinationLongitude
                   , NULL                           DocumentTemplateFormatXref
                   , NULL                           DocumentsOnly
                   , NULL                           DutyTaxPayer
                   , NULL                           EeiMethodId
                   , NULL                           ExportCodeId
                   , NULL                           ExportReasonId
                   , NULL                           OrigOrdExtended
                   , NULL                           ExternalOrgId
                   , NULL                           OrigOrdFacilityId
                   , NULL                           ForeignTradeStatisticsRegulationNumber
                   , NULL                           IncotermId
                   , NULL                           InternationalGoodsDescription
                   , NULL                           MaximumStatus
                   , NULL                           MinimumStatus
                   , NULL                           MultipleShipmentEligible
                   , NULL                           OrigOrdMustShipTogetherCode
                   , NULL                           OrigOrdMustShipTogetherRestricted
                   , dha.ordered_date               OrderPlacedDateTime
                   , (
                            SELECT
                                   meaning
                            FROM
                                   fnd_lookup_values
                            WHERE
                                   lookup_type     = 'ORA_DOO_ORDER_TYPES'
                                   AND lookup_code = dha.order_type_code
                                   AND LANGUAGE    = 'US'
                     )
                                                         OrderType
                   , NULL                                OrigOrdOrgId
                   , NULL                                OriginAddress
                   , NULL                                OriginDockId
                   , NULL                                OriginFacilityAliasId
                   , iop.organization_code               OriginFacilityId
                   , NULL                                OriginLatitude
                   , NULL                                OriginLongitude
                   , NULL                                OriginalOrderAccessorial
                   , NULL                                OriginalOrderAttributes
                   , NULL                                OriginalOrderContact
                   , pick_slip_tab.pick_slip_number      OriginalOrderId
                   , NULL                                OriginalOrderInstruction
                   , pick_slip_tab.pick_slip_line_number OriginalOrderLine
                   , NULL                                OriginalOrderNotes
                   , NULL                                OriginalOrderRequestedServices
                   , NULL                                OrigOrdPickupEndDateTime
                   , NULL                                OrigOrdPickupStartDateTime
                   , NULL                                PickupTimeZone
                   , NULL                                PlanningTypeId
                   , NULL                                PortExportationCode
                   , NULL                                PortUnladingCode
                   , NULL                                PostOfficeBoxDestination
                   , NULL                                PrePackTypeId
                   , NULL                                PrePlanTransportation
                   , NULL                                PreShipConfirmRequired
                   , NULL                                PreShipConfirmed
                   , NULL                                OrigOrdPriority
                   , NULL                                RelatedParties
                   , NULL                                ReservedFor
                   , NULL                                ResidentialDestination
                   , NULL                                TaxId
                   , NULL                                TransportationResponsibilityId
                     --OO Extended Attributes
                   , NULL MEDGFillOrKill
                     --Address
                   , ship_loc.address1    Address1
                   , ship_loc.address2    Address2
                   , ship_loc.address3    Address3
                   , ship_loc.city        City
                   , ship_loc.country     Country
                   , ship_loc.county      County
                   , NULL                 Email
                   , NULL                 FirstName
                   , NULL                 LastName
                   , NULL                 Phone
                   , ship_loc.postal_code PostalCode
                   , ship_loc.state       State
                   , NULL                 OrigOrdSize
                   , NULL                 Code
                   , NULL                 Description
                   , NULL                 Type
                     --OriginalOrderAccessorial (OriginalOrder:OriginalOrderAccessorial) Min 0, Max N
                   , NULL AccessorialId
                   , NULL OrigOrdAccessorialActions
                   , NULL OrigOrdAccessorialBusinessUnitId
                   , NULL OrigOrdAccessorialExtended
                   , NULL OrigOrdAccessorialFacilityId
                   , NULL OrigOrdAccessorialOriginalOrder
                     --OriginalOrderAttributes (OriginalOrder:OriginalOrderAttributes) Min 0, Max N
                   , NULL OrigOrdAttributesActions
                   , NULL OrigOrdAttributesAttributeName
                   , NULL OrigOrdAttributesAttributeValue
                   , NULL OrigOrdAttributesBusinessUnitId
                   , NULL OrigOrdAttributesExtended
                   , NULL OrigOrdAttributesFacilityId
                   , NULL OrigOrdAttributesOriginalOrder
                     --OriginalOrderContact (OriginalOrder:OriginalOrderContact) Min 0, Max N
                   , NULL OrigOrdContactActions
                   , NULL OrigOrdContactBusinessUnitId
                   , NULL OrigOrdContactContact
                   , NULL ContactTypeId
                   , NULL OrigOrdContactExtended
                   , NULL OrigOrdContactFacilityId
                   , NULL OrigOrdContactOriginalOrder
                   , NULL OriginalOrderContactInternational
                     --Contact (OriginalOrder:Contact) Min 0, Max N
                   , NULL OrigOrdContactAddress1
                   , NULL OrigOrdContactAddress2
                   , NULL OrigOrdContactAddress3
                   , NULL AlternateEmail
                   , NULL AlternateFirstName
                   , NULL AlternateLastName
                   , NULL OrigOrdContactCity
                   , NULL Company
                   , NULL OrigOrdContactCountry
                   , NULL OrigOrdContactCounty
                   , NULL Department
                   , NULL OrigOrdContactEmail
                   , NULL Fax
                   , NULL OrigOrdContactFirstName
                   , NULL OrigOrdContactLastName
                   , NULL MobilePhone
                   , NULL OrigOrdContactNotes
                   , NULL OrigOrdContactPhone
                   , NULL OrigOrdContactPostalCode
                   , NULL Prefix
                   , NULL OrigOrdContactState
                   , NULL Title
                     --OriginalOrderContactInternational (OriginalOrder:OriginalOrderContactInternational) Min 0, Max N
                   , NULL AccountNumber
                   , NULL OrigOrdContactInternationalActions
                   , NULL OrigOrdContactInternationalBusinessUnitId
                   , NULL OrigOrdContactInternationalExtended
                   , NULL OrigOrdContactInternationalFacilityId
                   , NULL IdentificationNumber
                   , NULL IdentificationTypeId
                     --OriginalOrderInstruction (OriginalOrder:OriginalOrderInstruction) Min 0, Max N
                   , NULL OrigOrdInstructionActions
                   , NULL OrigOrdInstructionBusinessUnitId
                   , NULL OrigOrdInstructionExtended
                   , NULL OrigOrdInstructionFacilityId
                   , NULL OrigOrdInstructionInstructionId
                   , NULL OrigOrdInstructionInstructionText
                   , NULL OrigOrdInstructionInstructionType
                   , NULL OrigOrdInstructionOriginalOrder
                   , NULL OrigOrdInstructionSequence
                     --OriginalOrderLine (OriginalOrder:OriginalOrderLine) Min 0, Max N
                   , NULL                                      Actions
                   , NULL                                      AllocateSingleBatch
                   , NULL                                      AllocationSourceId
                   , NULL                                      AllocationSourceTypeId
                   , NULL                                      AllowItemSub
                   , NULL                                      AssignedShipViaId
                   , NULL                                      AssortNumber
                   , NULL                                      BatchNumber
                   , NULL                                      OrigOrdLineBusinessUnitId
                   , NULL                                      CancelQuantity
                   , NULL                                      OrigOrdLineCancelled
                   , NULL                                      ClimateControlId
                   , NULL                                      CommodityCodeId
                   , NULL                                      ContainerTypeId
                   , NULL                                      CountryOfOriginId
                   , NULL                                      CubeMultipleQuantity
                   , esib.item_number                          CustomerItemNumber
                   , NULL                                      OrigOrdLineDeliveryEndDateTime
                   , NULL                                      OrigOrdLineDeliveryStartDateTime
                   , esib.description                          OrigOrdLineDescription
                   , ship_car_tab.party_name                   OrigOrdLineDesignatedCarrierId
                   , NULL                                      OrigOrdLineDesignatedEquipmentTypeId
                   , NULL                                      OrigOrdLineDesignatedModeId
                   , NULL                                      OrigOrdLineDesignatedParcelRateShopGroupId
                   , NULL                                      OrigOrdLineDesignatedServiceLevelId
                   , ship_car_tab.mode_of_transport            OrigOrdLineDesignatedShipViaId
                   , NULL                                      OrigOrdLineDesignatedShipmentBusinessUnitId
                   , NULL                                      OrigOrdLineDesignatedShipmentId
                   , NULL                                      OrigOrdLineDesignatedStaticRouteId
                   , NULL                                      OrigOrdLineDesignatedStopId
                   , NULL                                      DesignatedStopSequenceNumber
                   , NULL                                      DimensionUomId
                   , NULL                                      OrigOrdLineFacilityId
                   , NULL                                      Gift
                   , NULL                                      HazardousMaterial
                   , NULL                                      HazardousMaterialId
                   , NULL                                      Height
                   , NULL                                      InventoryTypeId
                   , NULL                                      ItemAttribute1
                   , NULL                                      ItemAttribute2
                   , NULL                                      ItemAttribute3
                   , NULL                                      ItemAttribute4
                   , NULL                                      ItemAttribute5
                   , pick_slip_tab.item_number                 ItemId
                   , NULL                                      Length
                   , NULL                                      MerchandizeGroupId
                   , NULL                                      MerchandizeTypeId
                   , NULL                                      MerchandizingDepartmentId
                   , NULL                                      OrigOrdLineMustShipTogetherCode
                   , NULL                                      OrigOrdLineMustShipTogetherRestricted
                   , NULL                                      NmfcFreightClassId
                   , NULL                                      OrderLineIds
                   , pick_slip_tab.transaction_quantity        OrderedQuantity
                   , NULL                                      OrigOrdLineOrgId
                   , NULL                                      OriginalOrderLineAttributes
                   , NULL                                      OriginalOrderLineFinancials
                   , pick_slip_tab.pick_slip_line_number       OriginalOrderLineId
                   , NULL                                      OriginalOrderLineInstruction
                   , NULL                                      OriginalOrderLineNotes
                   , NULL                                      OriginalOrderLineRequestedServices
                   , NULL                                      OriginalOrderLineSupplementalQuantity
                   , NULL                                      OrigOrdLinePickupEndDateTime
                   , NULL                                      OrigOrdLinePickupStartDateTime
                   , NULL                                      PrePackGroupCode
                   , NULL                                      PrePackQuantity
                   , NULL                                      OrigOrdLinePriority
                   , NULL                                      ProductClassId
                   , NULL                                      ProductStatusId
                   , pick_slip_tab.requested_pick_qty_uom_code QuantityUomId
                   , dfla.customer_po_number                   ReferenceOrder
                   , dfla.customer_po_line_number              ReferenceOrderLine
                   , NULL                                      RequestedInventoryAttributeName
                   , NULL                                      RequestedInventoryAttributeValue
                   , NULL                                      RequestedInventoryCaptureLevelUomId
                   , NULL                                      RequiredBundleQuantity
                   , NULL                                      RequiredLpnQuantity
                   , NULL                                      RequiredPackQuantity
                   , NULL                                      RequiredPalletQuantity
                   , NULL                                      RequiredShelfDays
                   , NULL                                      RequiredSubPackQuantity
                   , NULL                                      Splittable
                   , NULL                                      StoreDepartment
                   , NULL                                      Substitute
                   , NULL                                      SubstitutionRatio
                   , NULL                                      UnitCost
                   , dfla.unit_selling_price                   UnitPrice
                   , NULL                                      UnitTax
                   , NULL                                      UnitVolume
                   , NULL                                      UnitWeight
                   , NULL                                      Volume
                   , NULL                                      VolumeUomId
                   , NULL                                      Weight
                   , NULL                                      WeightUomId
                   , NULL                                      Width
                     --OOL Extended Attributes
                   , dha.order_number MEDGSaleOrderNumber
                   , dla.line_number  MEDGSaleOrderLineNumber
                     --OriginalOrderLineAttributes (OriginalOrder:OriginalOrderLineAttributes) Min 0, Max N
                   , NULL OrigOrdLineAttributesActions
                   , NULL OrigOrdLineAttributesAttributeName
                   , NULL OrigOrdLineAttributesAttributeValue
                   , NULL OrigOrdLineAttributesBusinessUnitId
                   , NULL OrigOrdLineAttributesFacilityId
                   , NULL OrigOrdLineAttributesOriginalOrderLine
                     --OriginalOrderLineFinancials (OriginalOrder: OriginalOrderLineFinancials) Min 0, Max N **** This section is Dependent on Export Clarification
                   , NULL OrigOrdLineFinancialsActions
                   , NULL OrigOrdLineFinancialsBusinessUnitId
                   , NULL CreatedBy
                   , NULL CurrencyCode
                   , NULL OrigOrdLineFinancialsFacilityId
                   , NULL OrderFinancialTypeId
                   , NULL OrigOrdLineFinancialsOrgId
                   , NULL OrigOrdLineFinancialsOriginalOrderLine
                   , NULL Value
                     --OriginalOrderLineInstruction (OriginalOrder:OriginalOrderLineInstruction) Min 0, Max N  ***Need to confirm if required
                   , NULL OrigOrdLineInstructionActions
                   , NULL OrigOrdLineInstructionBusinessUnitId
                   , NULL OrigOrdLineInstructionFacilityId
                   , NULL OrigOrdLineInstructionInstructionId
                   , NULL OrigOrdLineInstructionInstructionText
                   , NULL OrigOrdLineInstructionInstructionType
                   , NULL OrigOrdLineInstructionOriginalOrderLine
                   , NULL OrigOrdLineInstructionSequence
                     --OriginalOrderLineNotes (OriginalOrder:OriginalOrderLineNotes) Min 0, Max N  ***Need to confirm if required
                   , NULL OrigOrdLineNotesActions
                   , NULL OrigOrdLineNotesBusinessUnitId
                   , NULL OrigOrdLineNotesFacilityId
                   , NULL Messages
                   , NULL OrigOrdLineNotesNoteCodeId
                   , NULL OrigOrdLineNotesNoteSequence
                   , NULL OrigOrdLineNotesNoteText
                   , NULL OrigOrdLineNotesNoteTypeId
                   , NULL OrigOrdLineNotesOriginalOrderLine
                   , NULL OrigOrdLineNotesVisibilityId
                     --OriginalOrderLineRequestedServices (OriginalOrder:OriginalOrderLineRequestedServices) Min 0, Max N   ***Need to confirm if required
                   , NULL OrigOrdLineRequestedServicesActions
                   , NULL OrigOrdLineRequestedServicesBusinessUnitId
                   , NULL OrigOrdLineRequestedServicesExtended
                   , NULL OrigOrdLineRequestedServicesFacilityId
                   , NULL OrigOrdLineRequestedServicesOriginalOrderLine
                   , NULL OrigOrdLineRequestedServicesProvidedServiceId
                   , NULL OrigOrdLineRequestedServicesProvidedServiceInstruction
                   , NULL OrigOrdLineRequestedServicesSequence
                   , NULL OrigOrdLineRequestedServicesServiceTypeId
                   , NULL OrigOrdLineRequestedServicesServiceUomId
                     --OriginalOrderLineSupplementalQuantity (OriginalOrder:OriginalOrderLineSupplementalQuantity) Min 0, Max N
                   , NULL OrigOrdLineSupplementalQuantityActions
                   , NULL OrigOrdLineSupplementalQuantityBusinessUnitId
                   , NULL OrigOrdLineSupplementalQuantityFacilityId
                   , NULL OrigOrdLineSupplementalQuantityOriginalOrderLine
                   , NULL PlannedQuantity
                   , NULL UomId
                     --OriginalOrderNotes (OriginalOrder:OriginalOrderNotes) Min 0, Max N ***Need to Confirm
                   , NULL OrigOrdNotesActions
                   , NULL OrigOrdNotesBusinessUnitId
                   , NULL OrigOrdNotesFacilityId
                   , NULL OrigOrdNotesNoteCodeId
                   , NULL OrigOrdNotesNoteSequence
                   , NULL OrigOrdNotesNoteText
                   , NULL OrigOrdNotesNoteTypeId
                   , NULL OrigOrdNotesOriginalOrder
                   , NULL OrigOrdNotesVisibilityId
                     --OriginalOrderRequestedServices (OriginalOrder:OriginalOrderRequestedServices) Min 0, Max N
                   , NULL           OrigOrdRequestedServicesActions
                   , NULL           OrigOrdRequestedServicesBusinessUnitId
                   , NULL           OrigOrdRequestedServicesFacilityId
                   , NULL           OrigOrdRequestedServicesOriginalOrder
                   , NULL           OrigOrdRequestedServicesProvidedServiceId
                   , NULL           OrigOrdRequestedServicesProvidedServiceInstruction
                   , NULL           OrigOrdRequestedServicesSequence
                   , NULL           OrigOrdRequestedServicesServiceTypeId
                   , NULL           OrigOrdRequestedServicesServiceUomId
                   , 'SALES ORDERS' MainOrderType
                   , WPC.STORE_PACKING_CODE_EACH
                   , WPC.STORE_PACKING_CODE_CASE
                   , OLN.Gift_Registry_Message
                   , OLN.Gift_Message1
                   , OLN.Gift_Message2
                   , OLN.Gift_Message3
                   , VD.VAS_DETAILS
            FROM
                     doo_headers_all        dha
                   , doo_lines_all          dla
                   , doo_fulfill_lines_all  dfla
                   , hz_cust_accounts       hza
                   , hz_parties             hzp_ship_to
                   , doo_order_addresses    ship_doa
                   , hz_cust_site_uses_all  ship_su
                   , hz_party_sites         ship_ps
                   , hz_locations           ship_loc
                   , hz_cust_acct_sites_all ship_cas
                   ,
                      --hz_parties hzp_bill_to,
                      doo_order_addresses   bill_doa
                   , hz_cust_site_uses_all  bill_su
                   , hz_party_sites         bill_ps
                   , hz_locations           bill_loc
                   , hz_parties             prt
                   , hz_cust_acct_sites_all bill_cas
                   ,
                      --hz_cust_accounts bill_ca, 	
                     hr_operating_units             hou
                   , inv_organization_definitions_v iop
                   , egp_system_items_v             esib
                   , wsh_delivery_details           wdd
                   , wsh_delivery_assignments       wda
                   , wsh_new_deliveries             wnd
                   , ship_car_tab
                   , pick_slip_tab
                   , WAREHOUSE_PACKING_CODES WPC
                   , ORDER_LINE_NOTES        OLN
                   , VAS_DETAILS             VD
            WHERE
                     dha.header_id   = dla.header_id
                     AND dla.line_id = dfla.line_id
                     --AND dha.status_code !='DOO_REFERENCE'
                     AND dha.submitted_flag = 'Y'
                     AND prt.party_id       = dha.sold_to_party_id
                     AND dha.header_id      = ship_doa.header_id (+)
                     AND
                     (
                              ship_doa.address_use_type          = 'SHIP_TO'
                              OR ship_doa.address_use_type IS NULL
                     )
                     --AND ship_doa.party_site_id        = ship_ps.party_site_id (+)
                     AND hzp_ship_to.party_id(+)    = ship_doa.party_id
                     AND ship_cas.party_site_id (+) = ship_doa.party_site_id
                     AND ship_su.cust_acct_site_id  = ship_cas.cust_acct_site_id (+)
                     AND ship_su.site_use_code      = 'SHIP_TO'
                     AND hza.party_id               = hzp_ship_to.party_id
                     AND ship_cas.party_site_id (+) = ship_ps.party_site_id
                     AND ship_ps.party_id           = hzp_ship_to.party_id (+)
                     AND ship_cas.cust_account_id   = hza.cust_account_id (+)
                     AND ship_ps.location_id        = ship_loc.location_id (+)
                     --AND prt.party_id      = dha.sold_to_party_id
                     AND dha.header_id = bill_doa.header_id (+)
                     AND
                     (
                              bill_doa.address_use_type          = 'BILL_TO'
                              OR bill_doa.address_use_type IS NULL
                     )
                     AND bill_doa.cust_acct_id          = hza.cust_account_id (+)
                     AND bill_doa.cust_acct_site_use_id = bill_su.site_use_id(+)
                     AND bill_su.cust_acct_site_id      = bill_cas.cust_acct_site_id (+)
                     AND bill_cas.party_site_id         = bill_ps.party_site_id(+)
                     AND bill_ps.location_id            = bill_loc.location_id (+)
                     AND dha.change_version_number      =
                     (
                            SELECT
                                   MAX(doo.change_version_number)
                            FROM
                                   doo_headers_all doo
                            WHERE
                                   doo.order_number=dha.order_number
                     )
                     AND hou.organization_id            = dha.org_id
                     AND dfla.fulfill_org_id            = iop.organization_id
                     AND dfla.inventory_item_id         = esib.inventory_item_id
                     AND dfla.inventory_organization_id = esib.inventory_organization_id
                     AND dfla.fulfill_line_id           = wdd.source_shipment_id(+)
                     AND wdd.delivery_detail_id         = wda.delivery_detail_id(+)
                     AND wda.delivery_id                = wnd.delivery_id(+)
                     AND wnd.delivery_id                = ship_car_tab.delivery_id(+)
                     AND wdd.delivery_detail_id         = pick_slip_tab.delivery_detail_id(+)
                     and dha.HEADER_ID                  = WPC.HEADER_ID (+)
                     and dfla.FULFILL_LINE_ID           = oln.fulfill_line_id(+)
                     and dfla.FULFILL_LINE_ID           = VD.fulfill_line_id(+)
					 AND dha.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE 
					 and wdd.released_status in ('B','R')
                     --AND dha.order_number = '290'        	
            ORDER BY
                     dha.order_number
                   , line_number
                   , dfla.fulfill_line_number
       )
UNION
SELECT *
FROM
       (
            WITH carrier_tab AS
                 (
                        SELECT
                               party.party_name
                             , wnd.service_level
                             , wnd.mode_of_transport
                             , wnd.delivery_id
                        FROM
                               wsh_new_deliveries wnd
                             , hz_parties         party
                        WHERE
                               1                  = 1
                               AND wnd.carrier_id = party.party_id
                 )
            SELECT
                     iop.organization_name         Organization
                   , iop.organization_code         Facility
                   , NULL                          OrigOrdUser
                   , hou.name                      SelectedBusinessUnit
                   , NULL                          OrigOrdActions
                   , NULL                          AesItn
                   , NULL                          AggregationAttribute
                   , NULL                          AllowFacilityCreatedLines
                   , NULL                          B13aTransactionNumber
                   , NULL                          BillToAddress
                   , NULL                          BillToFacilityId
                   , NULL                          BillToIdentificationNumber
                   , NULL                          BillToIdentificationType
                   , dest_loc.location_name        BillToName
                   , NULL                          BillToTitle
                   , NULL                          BillingAccountNumber
                   , NULL                          BillingMethodId
                   , NULL                          BusinessUnitGroupId
                   , NULL                          OrigOrdBusinessUnitId
                   , NULL                          OrigOrdCancelled
                   , NULL                          CollectOnDeliveryFundsId
                   , NULL                          CompleteOrder
                   , NULL                          CreatedFromReleaseOrder
                   , NULL                          CustomerId
                   , NULL                          OrigOrdDeliveryEndDateTime
                   , NULL                          OrigOrdDeliveryStartDateTime
                   , NULL                          DeliveryTimeZone
                   , carrier_tab.party_name        OrigOrdDesignatedCarrierId
                   , NULL                          OrigOrdDesignatedEquipmentTypeId
                   , NULL                          OrigOrdDesignatedModeId
                   , NULL                          OrigOrdDesignatedParcelRateShopGroupId
                   , NULL                          OrigOrdDesignatedServiceLevelId
                   , carrier_tab.mode_of_transport OrigOrdDesignatedShipViaId
                   , NULL                          OrigOrdDesignatedShipmentBusinessUnitId
                   , NULL                          OrigOrdDesignatedShipmentId
                   , NULL                          OrigOrdDesignatedStaticRouteId
                   , NULL                          OrigOrdDesignatedStopId
                   , NULL                          OrigOrdDesignatedStopSequenceNumber
                   ,(dest_loc.address_line_1         ||
                     ' '                             ||
                              dest_loc.address_line_2||
                     ' '                             ||
                              dest_loc.address_line_3||
                     ' '                             ||
                              dest_loc.town_or_city  ||
                     ' '                             ||
                              dest_loc.region_2      ||
                     ' '                             ||
                              dest_loc.postal_code   ||
                     ' '                             ||
                              dest_loc.country)   DestinationAddress
                   , NULL                         DestinationDockId
                   , NULL                         DestinationFacilityAliasId
                   , iop_Tr_Org.organization_code DestinationFacilityId
                   , NULL                         DestinationLatitude
                   , NULL                         DestinationLongitude
                   , NULL                         DocumentTemplateFormatXref
                   , NULL                         DocumentsOnly
                   , NULL                         DutyTaxPayer
                   , NULL                         EeiMethodId
                   , NULL                         ExportCodeId
                   , NULL                         ExportReasonId
                   , NULL                         OrigOrdExtended
                   , NULL                         ExternalOrgId
                   , NULL                         OrigOrdFacilityId
                   , NULL                         ForeignTradeStatisticsRegulationNumber
                   , NULL                         IncotermId
                   , NULL                         InternationalGoodsDescription
                   , NULL                         MaximumStatus
                   , NULL                         MinimumStatus
                   , NULL                         MultipleShipmentEligible
                   , NULL                         OrigOrdMustShipTogetherCode
                   , NULL                         OrigOrdMustShipTogetherRestricted
                   , ith.ordered_date             OrderPlacedDateTime
                   , NULL                         OrderType
                   , NULL                         OrigOrdOrgId
                   , NULL                         OriginAddress
                   , NULL                         OriginDockId
                   , NULL                         OriginFacilityAliasId
                   , iop_Tr_Org.organization_code OriginFacilityId
                   , NULL                         OriginLatitude
                   , NULL                         OriginLongitude
                   , NULL                         OriginalOrderAccessorial
                   , NULL                         OriginalOrderAttributes
                   , NULL                         OriginalOrderContact
                   , NULL                         OriginalOrderId
                   , NULL                         OriginalOrderInstruction
                   , NULL                         OriginalOrderLine
                   , NULL                         OriginalOrderNotes
                   , NULL                         OriginalOrderRequestedServices
                   , NULL                         OrigOrdPickupEndDateTime
                   , NULL                         OrigOrdPickupStartDateTime
                   , NULL                         PickupTimeZone
                   , NULL                         PlanningTypeId
                   , NULL                         PortExportationCode
                   , NULL                         PortUnladingCode
                   , NULL                         PostOfficeBoxDestination
                   , NULL                         PrePackTypeId
                   , NULL                         PrePlanTransportation
                   , NULL                         PreShipConfirmRequired
                   , NULL                         PreShipConfirmed
                   , NULL                         OrigOrdPriority
                   , NULL                         RelatedParties
                   , NULL                         ReservedFor
                   , NULL                         ResidentialDestination
                   , NULL                         TaxId
                   , NULL                         TransportationResponsibilityId
                     --OO Extended Attributes
                   , NULL MEDGFillOrKill
                     --Address
                   , dest_loc.address_line_1 Address1
                   , dest_loc.address_line_2 Address2
                   , dest_loc.address_line_3 Address3
                   , dest_loc.town_or_city   City
                   , dest_loc.country        Country
                   , dest_loc.region_2       County
                   , NULL                    Email
                   , NULL                    FirstName
                   , NULL                    LastName
                   , NULL                    Phone
                   , dest_loc.postal_code    PostalCode
                   , NULL                    State
                   , NULL                    OrigOrdSize
                   , NULL                    Code
                   , NULL                    Description
                   , NULL                    Type
                     --OriginalOrderAccessorial (OriginalOrder:OriginalOrderAccessorial) Min 0, Max N
                   , NULL AccessorialId
                   , NULL OrigOrdAccessorialActions
                   , NULL OrigOrdAccessorialBusinessUnitId
                   , NULL OrigOrdAccessorialExtended
                   , NULL OrigOrdAccessorialFacilityId
                   , NULL OrigOrdAccessorialOriginalOrder
                     --OriginalOrderAttributes (OriginalOrder:OriginalOrderAttributes) Min 0, Max N
                   , NULL OrigOrdAttributesActions
                   , NULL OrigOrdAttributesAttributeName
                   , NULL OrigOrdAttributesAttributeValue
                   , NULL OrigOrdAttributesBusinessUnitId
                   , NULL OrigOrdAttributesExtended
                   , NULL OrigOrdAttributesFacilityId
                   , NULL OrigOrdAttributesOriginalOrder
                     --OriginalOrderContact (OriginalOrder:OriginalOrderContact) Min 0, Max N
                   , NULL OrigOrdContactActions
                   , NULL OrigOrdContactBusinessUnitId
                   , NULL OrigOrdContactContact
                   , NULL ContactTypeId
                   , NULL OrigOrdContactExtended
                   , NULL OrigOrdContactFacilityId
                   , NULL OrigOrdContactOriginalOrder
                   , NULL OriginalOrderContactInternational
                     --Contact (OriginalOrder:Contact) Min 0, Max N
                   , NULL OrigOrdContactAddress1
                   , NULL OrigOrdContactAddress2
                   , NULL OrigOrdContactAddress3
                   , NULL AlternateEmail
                   , NULL AlternateFirstName
                   , NULL AlternateLastName
                   , NULL OrigOrdContactCity
                   , NULL Company
                   , NULL OrigOrdContactCountry
                   , NULL OrigOrdContactCounty
                   , NULL Department
                   , NULL OrigOrdContactEmail
                   , NULL Fax
                   , NULL OrigOrdContactFirstName
                   , NULL OrigOrdContactLastName
                   , NULL MobilePhone
                   , NULL OrigOrdContactNotes
                   , NULL OrigOrdContactPhone
                   , NULL OrigOrdContactPostalCode
                   , NULL Prefix
                   , NULL OrigOrdContactState
                   , NULL Title
                     --OriginalOrderContactInternational (OriginalOrder:OriginalOrderContactInternational) Min 0, Max N
                   , NULL AccountNumber
                   , NULL OrigOrdContactInternationalActions
                   , NULL OrigOrdContactInternationalBusinessUnitId
                   , NULL OrigOrdContactInternationalExtended
                   , NULL OrigOrdContactInternationalFacilityId
                   , NULL IdentificationNumber
                   , NULL IdentificationTypeId
                     --OriginalOrderInstruction (OriginalOrder:OriginalOrderInstruction) Min 0, Max N
                   , NULL OrigOrdInstructionActions
                   , NULL OrigOrdInstructionBusinessUnitId
                   , NULL OrigOrdInstructionExtended
                   , NULL OrigOrdInstructionFacilityId
                   , NULL OrigOrdInstructionInstructionId
                   , NULL OrigOrdInstructionInstructionText
                   , NULL OrigOrdInstructionInstructionType
                   , NULL OrigOrdInstructionOriginalOrder
                   , NULL OrigOrdInstructionSequence
                     --OriginalOrderLine (OriginalOrder:OriginalOrderLine) Min 0, Max N
                   , NULL                                   Actions
                   , NULL                                   AllocateSingleBatch
                   , NULL                                   AllocationSourceId
                   , NULL                                   AllocationSourceTypeId
                   , NULL                                   AllowItemSub
                   , NULL                                   AssignedShipViaId
                   , NULL                                   AssortNumber
                   , NULL                                   BatchNumber
                   , NULL                                   OrigOrdLineBusinessUnitId
                   , NULL                                   CancelQuantity
                   , NULL                                   OrigOrdLineCancelled
                   , NULL                                   ClimateControlId
                   , NULL                                   CommodityCodeId
                   , NULL                                   ContainerTypeId
                   , NULL                                   CountryOfOriginId
                   , NULL                                   CubeMultipleQuantity
                   , esib.item_number                       CustomerItemNumber
                   , NULL                                   OrigOrdLineDeliveryEndDateTime
                   , NULL                                   OrigOrdLineDeliveryStartDateTime
                   , esib.description                       OrigOrdLineDescription
                   , carrier_tab.party_name                 OrigOrdLineDesignatedCarrierId
                   , NULL                                   OrigOrdLineDesignatedEquipmentTypeId
                   , NULL                                   OrigOrdLineDesignatedModeId
                   , NULL                                   OrigOrdLineDesignatedParcelRateShopGroupId
                   , NULL                                   OrigOrdLineDesignatedServiceLevelId
                   , carrier_tab.mode_of_transport          OrigOrdLineDesignatedShipViaId
                   , NULL                                   OrigOrdLineDesignatedShipmentBusinessUnitId
                   , NULL                                   OrigOrdLineDesignatedShipmentId
                   , NULL                                   OrigOrdLineDesignatedStaticRouteId
                   , NULL                                   OrigOrdLineDesignatedStopId
                   , NULL                                   DesignatedStopSequenceNumber
                   , NULL                                   DimensionUomId
                   , NULL                                   OrigOrdLineFacilityId
                   , NULL                                   Gift
                   , NULL                                   HazardousMaterial
                   , NULL                                   HazardousMaterialId
                   , NULL                                   Height
                   , NULL                                   InventoryTypeId
                   , NULL                                   ItemAttribute1
                   , NULL                                   ItemAttribute2
                   , NULL                                   ItemAttribute3
                   , NULL                                   ItemAttribute4
                   , NULL                                   ItemAttribute5
                   , esib.item_number                       ItemId
                   , NULL                                   Length
                   , NULL                                   MerchandizeGroupId
                   , NULL                                   MerchandizeTypeId
                   , NULL                                   MerchandizingDepartmentId
                   , NULL                                   OrigOrdLineMustShipTogetherCode
                   , NULL                                   OrigOrdLineMustShipTogetherRestricted
                   , NULL                                   NmfcFreightClassId
                   , NULL                                   OrderLineIds
                   , NVL(itl.shipped_qty,itl.requested_qty) OrderedQuantity
                   , NULL                                   OrigOrdLineOrgId
                   , NULL                                   OriginalOrderLineAttributes
                   , NULL                                   OriginalOrderLineFinancials
                   , itl.line_number                        OriginalOrderLineId
                   , NULL                                   OriginalOrderLineInstruction
                   , NULL                                   OriginalOrderLineNotes
                   , NULL                                   OriginalOrderLineRequestedServices
                   , NULL                                   OriginalOrderLineSupplementalQuantity
                   , NULL                                   OrigOrdLinePickupEndDateTime
                   , NULL                                   OrigOrdLinePickupStartDateTime
                   , NULL                                   PrePackGroupCode
                   , NULL                                   PrePackQuantity
                   , NULL                                   OrigOrdLinePriority
                   , NULL                                   ProductClassId
                   , NULL                                   ProductStatusId
                   , itl.qty_uom_code                       QuantityUomId
                   , NULL                                   ReferenceOrder
                   , NULL                                   ReferenceOrderLine
                   , NULL                                   RequestedInventoryAttributeName
                   , NULL                                   RequestedInventoryAttributeValue
                   , NULL                                   RequestedInventoryCaptureLevelUomId
                   , NULL                                   RequiredBundleQuantity
                   , NULL                                   RequiredLpnQuantity
                   , NULL                                   RequiredPackQuantity
                   , NULL                                   RequiredPalletQuantity
                   , NULL                                   RequiredShelfDays
                   , NULL                                   RequiredSubPackQuantity
                   , NULL                                   Splittable
                   , NULL                                   StoreDepartment
                   , NULL                                   Substitute
                   , NULL                                   SubstitutionRatio
                   , NULL                                   UnitCost
                   , itl.unit_price                         UnitPrice
                   , NULL                                   UnitTax
                   , NULL                                   UnitVolume
                   , NULL                                   UnitWeight
                   , NULL                                   Volume
                   , NULL                                   VolumeUomId
                   , NULL                                   Weight
                   , NULL                                   WeightUomId
                   , NULL                                   Width
                     --OOL Extended Attributes
                   , ith.header_number MEDGSaleOrderNumber
                   , itl.line_number   MEDGSaleOrderLineNumber
                     --OriginalOrderLineAttributes (OriginalOrder:OriginalOrderLineAttributes) Min 0, Max N
                   , NULL OrigOrdLineAttributesActions
                   , NULL OrigOrdLineAttributesAttributeName
                   , NULL OrigOrdLineAttributesAttributeValue
                   , NULL OrigOrdLineAttributesBusinessUnitId
                   , NULL OrigOrdLineAttributesFacilityId
                   , NULL OrigOrdLineAttributesOriginalOrderLine
                     --OriginalOrderLineFinancials (OriginalOrder: OriginalOrderLineFinancials) Min 0, Max N **** This section is Dependent on Export Clarification
                   , NULL OrigOrdLineFinancialsActions
                   , NULL OrigOrdLineFinancialsBusinessUnitId
                   , NULL CreatedBy
                   , NULL CurrencyCode
                   , NULL OrigOrdLineFinancialsFacilityId
                   , NULL OrderFinancialTypeId
                   , NULL OrigOrdLineFinancialsOrgId
                   , NULL OrigOrdLineFinancialsOriginalOrderLine
                   , NULL Value
                     --OriginalOrderLineInstruction (OriginalOrder:OriginalOrderLineInstruction) Min 0, Max N  ***Need to confirm if required
                   , NULL OrigOrdLineInstructionActions
                   , NULL OrigOrdLineInstructionBusinessUnitId
                   , NULL OrigOrdLineInstructionFacilityId
                   , NULL OrigOrdLineInstructionInstructionId
                   , NULL OrigOrdLineInstructionInstructionText
                   , NULL OrigOrdLineInstructionInstructionType
                   , NULL OrigOrdLineInstructionOriginalOrderLine
                   , NULL OrigOrdLineInstructionSequence
                     --OriginalOrderLineNotes (OriginalOrder:OriginalOrderLineNotes) Min 0, Max N  ***Need to confirm if required
                   , NULL OrigOrdLineNotesActions
                   , NULL OrigOrdLineNotesBusinessUnitId
                   , NULL OrigOrdLineNotesFacilityId
                   , NULL Messages
                   , NULL OrigOrdLineNotesNoteCodeId
                   , NULL OrigOrdLineNotesNoteSequence
                   , NULL OrigOrdLineNotesNoteText
                   , NULL OrigOrdLineNotesNoteTypeId
                   , NULL OrigOrdLineNotesOriginalOrderLine
                   , NULL OrigOrdLineNotesVisibilityId
                     --OriginalOrderLineRequestedServices (OriginalOrder:OriginalOrderLineRequestedServices) Min 0, Max N   ***Need to confirm if required
                   , NULL OrigOrdLineRequestedServicesActions
                   , NULL OrigOrdLineRequestedServicesBusinessUnitId
                   , NULL OrigOrdLineRequestedServicesExtended
                   , NULL OrigOrdLineRequestedServicesFacilityId
                   , NULL OrigOrdLineRequestedServicesOriginalOrderLine
                   , NULL OrigOrdLineRequestedServicesProvidedServiceId
                   , NULL OrigOrdLineRequestedServicesProvidedServiceInstruction
                   , NULL OrigOrdLineRequestedServicesSequence
                   , NULL OrigOrdLineRequestedServicesServiceTypeId
                   , NULL OrigOrdLineRequestedServicesServiceUomId
                     --OriginalOrderLineSupplementalQuantity (OriginalOrder:OriginalOrderLineSupplementalQuantity) Min 0, Max N
                   , NULL OrigOrdLineSupplementalQuantityActions
                   , NULL OrigOrdLineSupplementalQuantityBusinessUnitId
                   , NULL OrigOrdLineSupplementalQuantityFacilityId
                   , NULL OrigOrdLineSupplementalQuantityOriginalOrderLine
                   , NULL PlannedQuantity
                   , NULL UomId
                     --OriginalOrderNotes (OriginalOrder:OriginalOrderNotes) Min 0, Max N ***Need to Confirm
                   , NULL OrigOrdNotesActions
                   , NULL OrigOrdNotesBusinessUnitId
                   , NULL OrigOrdNotesFacilityId
                   , NULL OrigOrdNotesNoteCodeId
                   , NULL OrigOrdNotesNoteSequence
                   , NULL OrigOrdNotesNoteText
                   , NULL OrigOrdNotesNoteTypeId
                   , NULL OrigOrdNotesOriginalOrder
                   , NULL OrigOrdNotesVisibilityId
                     --OriginalOrderRequestedServices (OriginalOrder:OriginalOrderRequestedServices) Min 0, Max N
                   , NULL                 OrigOrdRequestedServicesActions
                   , NULL                 OrigOrdRequestedServicesBusinessUnitId
                   , NULL                 OrigOrdRequestedServicesFacilityId
                   , NULL                 OrigOrdRequestedServicesOriginalOrder
                   , NULL                 OrigOrdRequestedServicesProvidedServiceId
                   , NULL                 OrigOrdRequestedServicesProvidedServiceInstruction
                   , NULL                 OrigOrdRequestedServicesSequence
                   , NULL                 OrigOrdRequestedServicesServiceTypeId
                   , NULL                 OrigOrdRequestedServicesServiceUomId
                   , 'TRANSFER ORDERS'    MainOrderType
                   , NULL              AS STORE_PACKING_CODE_EACH
                   , NULL              AS STORE_PACKING_CODE_CASE
                   , NULL              AS Gift_Registry_Message
                   , NULL              AS Gift_Message1
                   , NULL              AS Gift_Message2
                   , NULL              AS Gift_Message3
                   , NULL              AS VAS_DETAILS
				    
            FROM
                     inv_transfer_order_headers     ith
                   , inv_transfer_order_lines       itl
                   , egp_system_items_vl            esib
                   , inv_organization_definitions_v iop
                   , inv_organization_definitions_v iop_Tr_Org
                   , hr_operating_units             hou
                   , hr_locations                   dest_loc
                   , inv_transfer_order_shipments_v itosv
                   , carrier_tab
            WHERE
                     1                                   =1
                     AND ith.header_id                   = itl.header_id
                     AND itl.inventory_item_id           = esib.inventory_item_id
                     AND esib.organization_id            = itl.source_organization_id
                     AND itl.source_organization_id      = iop.organization_id
                     AND itl.destination_organization_id = iop_Tr_Org.organization_id
                     AND hou.organization_id             = ith.req_bu_id
                     AND itl.destination_location_id     = dest_loc.location_id (+)
                     AND ith.header_id                   = itosv.header_id(+)
                     AND itl.line_id                     = itosv.line_id(+)
                     AND itosv.delivery_id               = carrier_tab.delivery_id(+)
                     --AND ith.header_number IN ('101062','80062')
					 AND ith.Last_Update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE 
            ORDER BY
                     MEDGSaleOrderNumber
                   , MEDGSaleOrderLineNumber --ith.header_number,itl.line_number
       )