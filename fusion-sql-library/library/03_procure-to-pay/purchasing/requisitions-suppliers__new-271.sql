-- ============================================================
-- REPORT  : Requisitions Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, HZ_PARTIES, HZ_PARTY_SITES, PO_AGENT_ACCESSES, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 271.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T289244.C42562645  as c2
    , T289244.C282981021 as c3
    , T289244.C462279763 as c4
    , T289244.C94778461  as c5
    from
      (
        SELECT
          V85699499.PRC_ITEM_NUMBER        AS C42562645
        , V492164244.PARTY_NAME1           AS C282981021
        , V250398895.PARTY_SITE_NAME       AS C462279763
        , V85699499.REQUISITION_NUMBER     AS C94778461
        , V85699499.REQUISITION_LINE_ID    AS PKA_RequisitionLineId0
        , V85699499.REQUISITION_HEADER_ID1 AS PKA_RequisitionHeaderRequisit0
        , V250398895.PARTY_SITE_ID965      AS PKA_PartySitePartySiteId0
        , V492164244.PARTY_ID824           AS PKA_PartyPartyId0
        FROM
          (
            SELECT
              RequisitionLine.ITEM_DESCRIPTION
            , RequisitionLine.ITEM_ID
            , RequisitionLine.REQUISITION_LINE_ID
            , RequisitionLine.SUGGESTED_SUPPLIER_ITEM_NUMBER
            , RequisitionLine.SUGGESTED_VENDOR_NAME
            , RequisitionLine.VENDOR_SITE_ID
            , RequisitionHeader.REQUISITION_HEADER_ID AS REQUISITION_HEADER_ID1
            , RequisitionHeader.REQUISITION_NUMBER
            , Category.CATEGORY_NAME AS C_CATEGORY_NAME
            , Item.ITEM_NUMBER       AS I_ITEM_NUMBER
            , (DECODE(RequisitionLine.ITEM_ID
                      , NULL, DECODE(RequisitionLine.SUGGESTED_SUPPLIER_ITEM_NUMBER
                                     , NULL,(RequisitionLine.ITEM_DESCRIPTION ||
                                       '['                                    ||
                                         Category.CATEGORY_NAME               ||
                                       ']')
                                     , (RequisitionLine.SUGGESTED_SUPPLIER_ITEM_NUMBER ||
                                       '['                                             ||
                                         RequisitionLine.SUGGESTED_VENDOR_NAME         ||
                                       ']'))
                      , Item.ITEM_NUMBER)) AS PRC_ITEM_NUMBER
            FROM
              POR_REQUISITION_LINES_ALL   RequisitionLine
            , POR_REQUISITION_HEADERS_ALL RequisitionHeader
            , EGP_CATEGORIES_VL           Category
            , EGP_SYSTEM_ITEMS_VL         Item
            WHERE
              (
                RequisitionLine.REQUISITION_HEADER_ID           = RequisitionHeader.REQUISITION_HEADER_ID
                AND RequisitionLine.CATEGORY_ID                 = Category.CATEGORY_ID
                AND RequisitionLine.ITEM_ID                     = Item.INVENTORY_ITEM_ID(+)
                AND RequisitionLine.DESTINATION_ORGANIZATION_ID = Item.ORGANIZATION_ID(+)
              )
              AND
              (
                (
                  (
                    EXISTS
                    (
                      SELECT
                        'user has valid access to prc bu'
                      FROM
                        PO_AGENT_ACCESSES PoAgentAccess
                      WHERE
                        PoAgentAccess.agent_id               = HRC_SESSION_UTIL.get_user_personid
                        AND PoAgentAccess.PRC_BU_ID          = RequisitionLine.PRC_BU_ID
                        AND PoAgentAccess.access_action_code = 'MANAGE_REQUISITIONS'
                        AND PoAgentAccess.active_flag        = 'Y'
                        AND PoAgentAccess.allowed_flag       = 'Y'
                        AND
                        (
                          PoAgentAccess.access_others_level_code IN ('VIEW'
                                                                   , 'FULL')
                          OR RequisitionLine.assigned_buyer_id = HRC_SESSION_UTIL.get_user_personid
                        )
                    )
                  )
                  OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE
                      exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                          and role_guid        = gnt.grantee_key
                        UNION ALL
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key
                      )
                      AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000011927
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000007571
                      AND gnt.grant_type    = 'ALLOW'
                      AND gnt.instance_type = 'SET'
                      AND gnt.start_date   <= SYSDATE
                      and
                      (
                        gnt.end_date is null
                        or gnt.end_date   >= sysdate
                      )
                      AND
                      (
                        (
                          gnt.CONTEXT_NAME is NULL
                        )
                        or
                        (
                          gnt.context_name is not null
                          and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                        )
                      )
                      AND
                      (
                        gnt.instance_set_id = 300000015823891
                        AND RequisitionLine.REQ_BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID       = FND_GLOBAL.USER_GUID
                            AND ROLE_NAME   = GNT.ROLE_NAME
                            AND ACTIVE_FLAG = 'Y'
                        )
                      )
                  )
                )
              )
          )
          V85699499
        , (
            SELECT
              SupplierSite.VENDOR_SITE_ID
            , PartySite.PARTY_SITE_ID AS PARTY_SITE_ID965
            , PartySite.PARTY_SITE_NAME
            , Supplier.VENDOR_ID AS VENDOR_ID2164
            FROM
              POZ_SUPPLIER_SITES_ALL_M SupplierSite
            , HZ_PARTY_SITES           PartySite
            , POZ_SUPPLIERS            Supplier
            WHERE
              SupplierSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)
              AND SupplierSite.VENDOR_ID = Supplier.VENDOR_ID(+)
          )
          V250398895
        , (
            SELECT
              Supplier.VENDOR_ID AS VENDOR_ID557
            , Party.PARTY_ID     AS PARTY_ID824
            , Party.PARTY_NAME   AS PARTY_NAME1
            FROM
              POZ_SUPPLIERS Supplier
            , HZ_PARTIES    Party
            WHERE
              (
                Supplier.PARTY_ID = Party.PARTY_ID
              )
              AND
              (
                (
                  1=1
                )
              )
          )
          V492164244
        WHERE
          V85699499.VENDOR_SITE_ID     = V250398895.VENDOR_SITE_ID(+)
          AND V250398895.VENDOR_ID2164 = V492164244.VENDOR_ID557(+)
      )
      T289244
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    from
      SAWITH0 D1
    order by
      c5
    , c2
    , c3
    , c4
  )
  D1
where
  rownum <= 250001