-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : XLE_ENTITY_PROFILES
-- PARAMS  : :P_FROM_DATE, :P_LE_ID, :P_TO_DATE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1114.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    29/09/26        Anil                Initial Version 1.0
-- **************************************************************************
*/
SELECT
       'From: '
       ||TO_CHAR(:P_FROM_DATE,'DD-MM-YYYY') from_date
     , 'To: '
       ||TO_CHAR(:P_TO_DATE,'DD-MM-YYYY') to_date
     ,
       CASE
       WHEN
         COALESCE(:P_LE_ID, NULL) IS NULL
       THEN
         'All'
       ELSE
         (
                SELECT
                       LISTAGG(xep.name, ', ') WITHIN GROUP (ORDER BY xep.name)
                FROM   xle_entity_profiles xep
                WHERE  xep.legal_entity_id IN (:P_LE_ID) )
       END                                    AS le_name
     , :xdo_user_name                         AS USER_name
     , TO_CHAR(sysdate,'mm-dd-yyyy HH:MM:SS') AS Rn_Date
FROM dual