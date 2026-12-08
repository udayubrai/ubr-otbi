-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORCHESTRATION_GROUPS, DOO_PROCESS_STEP_INSTANCES, DOO_TASK_DEFINITIONS_B, DOO_TASK_INSTANCES, DOO_WAIT_TASK_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 970.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
         f.creation_date
       , f.last_update_date
       , f.schedule_ship_date
       , h.order_number
       , h.source_order_number
       , l.line_number
       , l.display_line_number
       , f.fulfill_line_number
       , req.doc_user_key reqNumber
       , po.doc_user_key  poNumber
       , f.status_code F_status_code
       , f.fulfill_line_id
       , td.task_code
       , ti.status_code
       , h.order_type_code
FROM
         fusion.doo_headers_all            h
       , fusion.doo_fulfill_lines_all      f
       , fusion.doo_lines_all              l
       , fusion.doo_orchestration_groups   grp
       , fusion.doo_process_step_instances psi
       , fusion.doo_task_instances         ti
       , fusion.doo_task_definitions_b     td
       , fusion.DOO_DOCUMENT_REFERENCES    req
       , fusion.DOO_DOCUMENT_REFERENCES    po
WHERE
         h.header_id           =l.header_id
         AND h.submitted_flag  ='Y'
         AND l.line_id         =f.line_id
         AND f.fulfill_line_id =grp.fulfillment_line_id
         AND grp.status        ='ACTIVE'
         AND
         (
                  f.root_parent_fulfill_line_id IS NULL
                  OR f.root_parent_fulfill_line_id    =f.fulfill_line_id
                  OR NOT EXISTS
                  (
                         SELECT
                                1
                         FROM
                                fusion.doo_orchestration_groups g1
                         WHERE
                                g1.group_id                =grp.group_id
                                AND g1.fulfillment_line_id = f.root_parent_fulfill_line_id
                                AND g1.status              ='ACTIVE'
                  )
         )
         AND grp.group_id                     = psi.group_id
         AND psi.actual_start_date  IS NOT NULL
         AND psi.actual_completion_date IS NULL
         AND ti.task_instance_id              = psi.task_instance_id
         AND ti.task_id                       = td.task_id
         AND f.open_flag                      ='Y'
         --AND f.creation_date>= sysdate - 100
         ---AND f.status_code NOT IN ('NOT_STARTED')
         AND f.fulfill_line_id    = req.fulfill_line_id (+)
         AND req.doc_ref_type (+) = 'DROPSHIP_REQ_REFERENCE'
         AND f.fulfill_line_id    = po.fulfill_line_id (+)
         AND po.doc_ref_type (+)  = 'DROPSHIP_PO_REFERENCE'
         AND NOT EXISTS
         (
                SELECT
                       OrchestrationGroupEO.TRANSACTION_ENTITY_ID
                FROM
                       fusion.DOO_WAIT_TASK_DETAILS    WaitTaskDetailsEO
                     , fusion.DOO_ORCHESTRATION_GROUPS OrchestrationGroupEO
                WHERE
                       WaitTaskDetailsEO.GROUP_ID       = OrchestrationGroupEO.GROUP_ID
                       AND WaitTaskDetailsEO.STATUS_CODE='Active'
                       AND OrchestrationGroupEO.STATUS  ='ACTIVE'
                       AND TRANSACTION_ENTITY_NAME      ='DOO_ORDER_FLINES_V'
                       AND transaction_entity_id        =f.fulfill_line_id
         )
ORDER BY
         h.order_number
       , f.schedule_ship_date