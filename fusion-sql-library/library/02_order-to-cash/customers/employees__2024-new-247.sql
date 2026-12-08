-- ============================================================
-- REPORT  : Employees (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_PARTY_USG_ASSIGNMENTS, HZ_PARTY_USG_FR_B, HZ_PARTY_USG_FR_MEMBERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 247.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
        (
                select
                        T1518077.C122930609   as c1
                        , T1518077.C364329523 as c2
                        , T1518077.C407036844 as c3
                        , T1518077.C156954509 as c4
                        , T1518077.C475698187 as c5
                from
                        (
                                SELECT
                                        V451212430.ADDRESS2     AS C122930609
                                        , V451212430.CITY       AS C364329523
                                        , V451212430.PARTY_NAME AS C407036844
                                        , V451212430.STATE      AS C156954509
                                        , V451212430.ADDRESS1   AS C475698187
                                        , V108392660.PARTY_ID   AS C296568527
                                        , V451212430.PARTY_ID   AS PKA_PartyId0
                                FROM
                                        (
                                                SELECT
                                                        PartyPEO.ADDRESS1
                                                        , PartyPEO.ADDRESS2
                                                        , PartyPEO.CITY
                                                        , PartyPEO.PARTY_ID
                                                        , PartyPEO.PARTY_NAME
                                                        , PartyPEO.STATE
                                                FROM
                                                        HZ_PARTIES PartyPEO
                                                WHERE
                                                        (
                                                                (
                                                                        1=1))
                                                AND     (
                                                                (
                                                                        (
                                                                                PartyPEO.STATUS = 'A' ) ) )) V451212430
                                        , (
                                                SELECT distinct
                                                        PUA.party_id
                                                FROM
                                                        HZ_PARTY_USG_ASSIGNMENTS PUA
                                                WHERE
                                                        PUA.status_flag = 'A'
                                                AND     PUA.party_usage_code IN
                                                        (
                                                                SELECT
                                                                        PUFM.party_usage_code
                                                                FROM
                                                                        hz_party_usg_fr_members PUFM
                                                                WHERE
                                                                        party_usage_fr_id =
                                                                        (
                                                                                SELECT
                                                                                        party_usage_fr_id
                                                                                FROM
                                                                                        hz_party_usg_fr_b
                                                                                WHERE
                                                                                        party_usage_fr_code='ELIGIBLE_CUSTOMERS' )
                                                                AND     PUFM.party_usage_fr_mem_type       = 'INCLUDED_PARTY_USAGE'
                                                                AND     PUFM.party_usage_asg_sel_crteria   = 'ACTIVE' )
                                                AND     PUA.effective_start_date                           <= sysdate
                                                AND     PUA.effective_end_date                             > sysdate) V108392660
                                WHERE
                                        (
                                                V451212430.PARTY_ID = V108392660.PARTY_ID)
                                AND     (
                                                (
                                                        NOT (
                                                                (
                                                                        V108392660.PARTY_ID IS NULL ) ) ) )) T1518077)
select
        D1.c1   as c1
        , D1.c2 as c2
        , D1.c3 as c3
        , D1.c4 as c4
        , D1.c5 as c5
        , D1.c6 as c6
from
        (
                select distinct
                        0       as c1
                        , D1.c1 as c2
                        , D1.c2 as c3
                        , D1.c3 as c4
                        , D1.c4 as c5
                        , D1.c5 as c6
                from
                        SAWITH0 D1
                order by
                        c6
                        , c4
                        , c2
                        , c3
                        , c5 ) D1
where
        rownum <= 75001