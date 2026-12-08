-- ============================================================
-- REPORT  : Invoices Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICES_ALL, EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 795.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T289186.C253722616 as c2
                 , T289186.C355652130 as c3
                 , T289186.C420517925 as c4
            from   (
                          SELECT
                                 V317609114.INVOICE_NUM      AS C253722616
                               , V317609114.LINE_NUMBER      AS C355652130
                               , V8750051.ITEM_NUMBER        AS C420517925
                               , V317609114.INVOICE_ID       AS C172505641
                               , V8750051.INVENTORY_ITEM_ID  AS C24381990
                               , V317609114.INVOICE_ID1      AS PKA_InvoiceHeaderInvoiceId0
                               , V8750051.ORGANIZATION_ID295 AS PKA_ItemBasePEOOrganizationId0
                          FROM   (
                                        SELECT
                                               InvoiceLine.INVENTORY_ITEM_ID
                                             , InvoiceLine.INVOICE_ID
                                             , InvoiceLine.LINE_NUMBER
                                             , InvoiceHeader.INVOICE_ID AS INVOICE_ID1
                                             , InvoiceHeader.INVOICE_NUM
                                             , PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID
                                        FROM   AP_INVOICE_LINES_ALL     InvoiceLine
                                             , AP_INVOICES_ALL          InvoiceHeader
                                             , POZ_SUPPLIER_SITES_ALL_M SupplierSite
                                             , PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameter
                                             , FUN_BU_PERF_V            BusinessUnit
                                        WHERE  (
                                                 InvoiceLine.INVOICE_ID           = InvoiceHeader.INVOICE_ID
                                                 AND InvoiceHeader.VENDOR_SITE_ID = SupplierSite.VENDOR_SITE_ID(        +)
                                                 AND SupplierSite.PRC_BU_ID       = PurchasingSystemParameter.PRC_BU_ID(+)
                                                 AND InvoiceLine.ORG_ID           = BusinessUnit.BU_ID)
                                        AND    (
                                                 (
                                                   EXISTS
                                                   (
                                                                SELECT
                                                                             NULL
                                                                FROM         fnd_grants gnt
                                                                WHERE exists
                                                                             (
                                                                                    SELECT
                                                                                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                           null
                                                                                    FROM   fnd_session_role_sets
                                                                                    WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                    and    role_guid            = gnt.grantee_key
                                                                                    
                                                                                    UNION ALL
                                                                                    
                                                                                    SELECT
                                                                                           fnd_global.user_guid AS path
                                                                                    FROM   dual
                                                                                    WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                AND          exists
                                                                             (
                                                                                    select
                                                                                           /*+ no_unnest */
                                                                                           null
                                                                                    from   fnd_compiled_menu_functions cmf
                                                                                    where  cmf.function_id = 300000000028128
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000021166
                                                                AND          gnt.grant_type    = 'ALLOW'
                                                                AND          gnt.instance_type = 'SET'
                                                                AND          gnt.start_date    <= SYSDATE
                                                                and          (
                                                                               gnt.end_date is null
                                                                               or gnt.end_date >= sysdate)
                                                                AND          (
                                                                               (
                                                                                 gnt.CONTEXT_NAME is NULL)
                                                                               or (
                                                                                 gnt.context_name is not null
                                                                                 and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                AND          (
                                                                               gnt.instance_set_id = 300000000024871
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             org1.pay_bu_id
                                                                                      FROM   fun_interco_organizations   org1
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS urd1
                                                                                      WHERE  urd1.USER_GUID               = FND_GLOBAL.USER_GUID
                                                                                      AND    urd1.ROLE_NAME               = GNT.ROLE_NAME
                                                                                      AND    urd1.ACTIVE_FLAG             !='N'
                                                                                      AND    TO_CHAR(org1.interco_org_id) = urd1.INTERCO_ORG_ID
                                                                                      
                                                                                      UNION
                                                                                      
                                                                                      SELECT
                                                                                             org2.rec_bu_id
                                                                                      FROM   fun_interco_organizations   org2
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS urd2
                                                                                      WHERE  urd2.USER_GUID               = FND_GLOBAL.USER_GUID
                                                                                      AND    urd2.ROLE_NAME               = GNT.ROLE_NAME
                                                                                      AND    urd2.ACTIVE_FLAG             !='N'
                                                                                      AND    TO_CHAR(org2.interco_org_id) = urd2.INTERCO_ORG_ID ) ))
                                                   OR EXISTS
                                                   (
                                                                SELECT
                                                                             NULL
                                                                FROM         fnd_grants gnt
                                                                WHERE exists
                                                                             (
                                                                                    SELECT
                                                                                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                           null
                                                                                    FROM   fnd_session_role_sets
                                                                                    WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                    and    role_guid            = gnt.grantee_key
                                                                                    
                                                                                    UNION ALL
                                                                                    
                                                                                    SELECT
                                                                                           fnd_global.user_guid AS path
                                                                                    FROM   dual
                                                                                    WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                AND          exists
                                                                             (
                                                                                    select
                                                                                           /*+ no_unnest */
                                                                                           null
                                                                                    from   fnd_compiled_menu_functions cmf
                                                                                    where  cmf.function_id = 300000000028128
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000021166
                                                                AND          gnt.grant_type    = 'ALLOW'
                                                                AND          gnt.instance_type = 'SET'
                                                                AND          gnt.start_date    <= SYSDATE
                                                                and          (
                                                                               gnt.end_date is null
                                                                               or gnt.end_date >= sysdate)
                                                                AND          (
                                                                               (
                                                                                 gnt.CONTEXT_NAME is NULL)
                                                                               or (
                                                                                 gnt.context_name is not null
                                                                                 and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                AND          (
                                                                               gnt.instance_set_id = 300000000025869
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             HR.ORGANIZATION_ID            BU_ID
                                                                                      FROM   HR_ORGANIZATION_INFORMATION_X HR
                                                                                           , GL_ACCESS_SET_LEDGERS         ASL
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS   URDA
                                                                                      WHERE  HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                                                                                      AND    HR.ORG_INFORMATION3        = TO_CHAR(ASL.LEDGER_ID)
                                                                                      AND    ASL.ACCESS_SET_ID          = URDA.ACCESS_SET_ID
                                                                                      AND    USER_GUID                  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME                  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG                !='N')))
                                                   OR EXISTS
                                                   (
                                                                SELECT
                                                                             NULL
                                                                FROM         fnd_grants gnt
                                                                WHERE exists
                                                                             (
                                                                                    SELECT
                                                                                           /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                           null
                                                                                    FROM   fnd_session_role_sets
                                                                                    WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                    and    role_guid            = gnt.grantee_key
                                                                                    
                                                                                    UNION ALL
                                                                                    
                                                                                    SELECT
                                                                                           fnd_global.user_guid AS path
                                                                                    FROM   dual
                                                                                    WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                AND          exists
                                                                             (
                                                                                    select
                                                                                           /*+ no_unnest */
                                                                                           null
                                                                                    from   fnd_compiled_menu_functions cmf
                                                                                    where  cmf.function_id = 300000000028128
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000021166
                                                                AND          gnt.grant_type    = 'ALLOW'
                                                                AND          gnt.instance_type = 'SET'
                                                                AND          gnt.start_date    <= SYSDATE
                                                                and          (
                                                                               gnt.end_date is null
                                                                               or gnt.end_date >= sysdate)
                                                                AND          (
                                                                               (
                                                                                 gnt.CONTEXT_NAME is NULL)
                                                                               or (
                                                                                 gnt.context_name is not null
                                                                                 and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                AND          (
                                                                               gnt.instance_set_id = 300000000021168
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             ORG_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG!='N')))))) V317609114
                               , (
                                        SELECT
                                               ItemBasePEO.INVENTORY_ITEM_ID
                                             , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID295
                                             , ItemBasePEO.INVENTORY_ORGANIZATION_ID
                                             , ItemBasePEO.ITEM_NUMBER
                                        FROM   EGP_SYSTEM_ITEMS_B_V ItemBasePEO
                                        WHERE  (
                                                 (
                                                   ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) V8750051
                          WHERE  (
                                   V317609114.INVENTORY_ITEM_ID             = V8750051.INVENTORY_ITEM_ID(        +)
                                   AND V317609114.INVENTORY_ORGANIZATION_ID = V8750051.INVENTORY_ORGANIZATION_ID(+))
                          AND    (
                                   (
                                     (
                                       V317609114.INVOICE_NUM = 'KR100023-test' ) ) )) T289186)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
from   (
                       select distinct
                                       0       as c1
                                     , D1.c2   as c2
                                     , D1.c3   as c3
                                     , D1.c4   as c4
                       from            SAWITH0 D1
                       order by        c2
                                     , c3
                                     , c4 ) D1
where  rownum <= 75001