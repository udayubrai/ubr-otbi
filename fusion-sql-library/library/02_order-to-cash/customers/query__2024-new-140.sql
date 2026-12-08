-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 140.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                        /*+ MATERIALIZE FULL PARALLEL(35) */
                        OriginalSystemReference.ORIG_SYSTEM_REF_ID
                      , OriginalSystemReference.ORIG_SYSTEM_REFERENCE
                      , OriginalSystemReference.OWNER_TABLE_ID
                      , OriginalSystemReference.OWNER_TABLE_NAME
                      , OrigSystem.ORIG_SYSTEM_ID
                      , OrigSystem.ORIG_SYSTEM_NAME
                FROM
                        HZ_ORIG_SYS_REFERENCES OriginalSystemReference
                      , HZ_ORIG_SYSTEMS_VL OrigSystem
                WHERE
                        OriginalSystemReference.ORIG_SYSTEM     = OrigSystem.ORIG_SYSTEM(+)
                and     OriginalSystemReference.OWNER_TABLE_NAME='HZ_PARTIES'