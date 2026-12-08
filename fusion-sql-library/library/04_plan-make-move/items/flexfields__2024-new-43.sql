-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 43.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with custom_codes AS
(
        select
                *
        from
                (
                        SELECT
                                e.inventory_item_id
                              , e.organization_id
                              , e.attribute_char1 source_country_code
                              , e.attribute_char2 destination_country_code
                              , e.attribute_char3 customs_code_type
                              , e.attribute_char4 customs_code
                              , e.attribute_char5 duty
                              , e.attribute_number1 additional_tariff
                              , e.attribute_number2 total
                              , e.attribute_number3 VAT
                              , e.attribute_number4 Freight
                              , e.attribute_number6 product_class
                              , e.category_code
                              , row_number() over
                                                  (
                                                          partition by e.organization_id
                                                                , e.inventory_item_id
                                                          order by e.creation_date
                                                  )
                                rno
                        FROM
                                EGO_ITEM_EFF_B e
                              , inv_org_parameters iop
                        WHERE
                                1                   =1
                        and     iop.organization_id = e.organization_id
                        and     iop.organization_id = iop.master_organization_id
                        and     UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
                        AND     acd_type = 'PROD'
                        AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                        and     e.attribute_char2        like 'US%'
                        and     upper(e.attribute_char3) = upper('Harmonized Tariff Schedule') )
        where
                1   =1
        and     rno = 1 -- HTS code is same and dependent on item and destination country irrespective of source country. Pick first record
)
select * from custom_codes where product_class is not null