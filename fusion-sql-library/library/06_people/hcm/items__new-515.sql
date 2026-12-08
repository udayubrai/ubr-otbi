-- ============================================================
-- REPORT  : Items (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 515.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
  , (
    SELECT
       itembasepeo.item_number
    FROM
      egp_system_items_b_v        itembasepeo
    , inv_org_parameters          itemorganizationparameterpeo
    , hr_all_organization_units_f organizationunitpeo
    , hr_organization_units_f_tl  organizationunittlpeo
    , hr_organization_units_f_tl  masterorgunittlpeo
    WHERE
      (
        itembasepeo.organization_id                  = itemorganizationparameterpeo.organization_id
        AND itembasepeo.organization_id              = itemorganizationparameterpeo.master_organization_id
        AND itembasepeo.organization_id              = organizationunitpeo.organization_id
        AND organizationunitpeo.organization_id      = organizationunittlpeo.organization_id
        AND organizationunitpeo.effective_start_date = organizationunittlpeo.effective_start_date
        AND organizationunitpeo.effective_end_date   = organizationunittlpeo.effective_end_date
        AND
        (
          userenv('LANG')
        )
                                                                = organizationunittlpeo.language
        AND itemorganizationparameterpeo.master_organization_id = masterorgunittlpeo.organization_id
        AND
        (
          userenv('LANG')
        )
        = masterorgunittlpeo.language
        AND
        (
          SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date
        )
        AND
        (
          SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date
        )
        AND
        (
          SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date
        )
      )
      AND
      (
        (
          (
            itembasepeo.template_item_flag = 'N'
          )
        )
      )
      AND itembasepeo.inventory_item_id = expenditureitempeo.inventory_item_id
     
  )
  AS ITEM_NAME