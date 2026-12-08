-- ============================================================
-- REPORT  : Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X, HZ_LOCATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : ship from.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T3785742.C308528241 as c1
    from
      (
        SELECT
          V361590915.SHIP_FROM_LOCATION_NAME AS C308528241
        FROM
          (
            SELECT
              InvoiceLine.INVOICE_ID
              , InvoiceLine.LINE_NUMBER
              , ShipFromLocation.ADDRESS1                                                                                                                                                               AS ADDRESS5
              , ShipFromLocation.ADDRESS2                                                                                                                                                               AS ADDRESS6
              , ShipFromLocation.ADDRESS3                                                                                                                                                               AS ADDRESS7
              , ShipFromLocation.ADDRESS4                                                                                                                                                               AS ADDRESS8
              , ShipFromLocation.CITY                                                                                                                                                                   AS CITY1
              , ShipFromLocation.POSTAL_CODE                                                                                                                                                            AS POSTAL_CODE1
              , (ShipFromLocation.address1 || ShipFromLocation.address2 || ShipFromLocation.address3 || ShipFromLocation.address4 || ','|| ShipFromLocation.city || ','|| ShipFromLocation.postal_code) AS SHIP_FROM_LOCATION_NAME
            FROM
              AP_INVOICE_LINES_ALL InvoiceLine
              , HZ_LOCATIONS ShipFromLocation
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                InvoiceLine.SHIP_FROM_LOCATION_ID = ShipFromLocation.LOCATION_ID(+)
              AND InvoiceLine.ORG_ID              = BusinessUnit.BU_ID)
            AND (
                (
                  EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000026594
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000019537
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000026678
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            org1.pay_bu_id
                          FROM
                            fun_interco_organizations org1
                            , FUN_USER_ROLE_DATA_ASGNMNTS urd1
                          WHERE
                            urd1.USER_GUID                 = FND_GLOBAL.USER_GUID
                          AND urd1.ROLE_NAME               = GNT.ROLE_NAME
                          AND urd1.ACTIVE_FLAG             !='N'
                          AND TO_CHAR(org1.interco_org_id) = urd1.INTERCO_ORG_ID
                          
                          UNION
                          
                          SELECT
                            org2.rec_bu_id
                          FROM
                            fun_interco_organizations org2
                            , FUN_USER_ROLE_DATA_ASGNMNTS urd2
                          WHERE
                            urd2.USER_GUID                 = FND_GLOBAL.USER_GUID
                          AND urd2.ROLE_NAME               = GNT.ROLE_NAME
                          AND urd2.ACTIVE_FLAG             !='N'
                          AND TO_CHAR(org2.interco_org_id) = urd2.INTERCO_ORG_ID ) ))
                OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000026594
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000019537
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000029318
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            HR.ORGANIZATION_ID BU_ID
                          FROM
                            HR_ORGANIZATION_INFORMATION_X HR
                            , GL_ACCESS_SET_LEDGERS ASL
                            , FUN_USER_ROLE_DATA_ASGNMNTS URDA
                          WHERE
                            HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                          AND HR.ORG_INFORMATION3      = TO_CHAR(ASL.LEDGER_ID)
                          AND ASL.ACCESS_SET_ID        = URDA.ACCESS_SET_ID
                          AND USER_GUID                = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME                = GNT.ROLE_NAME
                          AND ACTIVE_FLAG              !='N')))
                OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000026594
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000019537
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000019539
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V361590915) T3785742)
select
  D1.c1   as c1
  , D1.c2 as c2
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
    from
      SAWITH0 D1
    order by
      c2 ) D1
where
  rownum <= 75001