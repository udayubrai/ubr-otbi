-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_VL, IEX_DUNNING_TRANSACTIONS, IEX_DUNNINGS, IEX_QUESTIONNAIRE_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 526.sql (last saved 2026-11-25)
-- FAMILY  : F229 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       dunning_id        AS "KEY"
     , dm_version_number AS "ATTACHMENT_ID"
FROM   (
                SELECT
                         id.dunning_id
                       , fnddoc.dm_version_number
                       , RANK() over
                                     (
                                       PARTITION BY id.dunning_id
                                       ORDER BY psa.trx_number
                                       , psa.due_date
                                     )
                                                  attachment_rank
                FROM     iex_dunnings             id
                       , iex_dunning_transactions idt
                       , ar_payment_schedules_all psa
                       , fnd_documents_vl         fnddoc
                       , fnd_attached_documents   fndatt
                       , (
                                  SELECT
                                           fndatt.pk2_value
                                         , MAX(fndatt.creation_date) AS latest_date
                                  FROM     iex_dunnings              id
                                         , iex_dunning_transactions  idt
                                         , fnd_documents_vl          fnddoc
                                         , fnd_attached_documents    fndatt
                                  WHERE    id.dunning_id           = idt.dunning_id
                                  AND      idt.payment_schedule_id = fndatt.pk2_value
                                  AND      fndatt.document_id      = fnddoc.document_id
                                  AND      fndatt.entity_name      = 'RA_CUSTOMER_TRX_ALL'
                                  AND      fndatt.Category_Name    = 'PRINTED_TRX_COPY'
                                  AND      fndatt.pk2_value IS NOT NULL
                                  AND      fnddoc.dm_version_number IS NOT NULL
                                  GROUP BY fndatt.pk2_value ) distinct_attach
                WHERE    id.dunning_id           = idt.dunning_id
                AND      idt.payment_schedule_id = fndatt.pk2_value
                AND      fndatt.pk2_value        = psa.payment_schedule_id
                AND      fndatt.pk2_value        = distinct_attach.pk2_value
                AND      fndatt.creation_date    = distinct_attach.latest_date
                AND      fndatt.document_id      = fnddoc.document_id
                AND      fndatt.pk2_value IS NOT NULL
                AND      fnddoc.dm_version_number IS NOT NULL
                ORDER BY id.dunning_id
                       , psa.trx_number )
WHERE  attachment_rank <=
       (
              SELECT
                     NVL(questionnaire_number_value, 0)
              FROM   iex_questionnaire_items
              WHERE  questionnaire_code = 'SEND_DUNNING_TRX_THRESHOLD'
              AND    set_id             = 0)