-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 985.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T6910186.C69738944 as c1
            from   (
                          SELECT
                                 V125975606.MODE_OF_TRANSPORT_ AS C69738944
                               , V125975606.s_k_5000           AS PKA_s_k_50000
                          FROM   (
                                        SELECT
                                               /*+ qb_name(POLineDFFPublicBIVO) */
                                               BIFlexfieldEO.PO_LINE_ID AS s_k_5000
                                             , BIFlexfieldEO.ATTRIBUTE1 AS MODE_OF_TRANSPORT_
                                        FROM   PO_LINES_ALL             BIFlexfieldEO) V125975606) T6910186)
select
       D1.c1 as c1
     , D1.c2 as c2
from   (
                       select distinct
                                       0       as c1
                                     , D1.c1   as c2
                       from            SAWITH0 D1
                       order by        c2 ) D1
where  rownum <= 75001