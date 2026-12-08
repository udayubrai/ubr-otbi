-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_B, EGP_COMPONENTS_B, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_ITEM_CLASSES_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, GL_PERIODS
-- PARAMS  : :P_START_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 864.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH period_seed AS
     (
            SELECT
                   gp.period_name
                 , gp.period_set_name
                 , gp.period_year
                 , gp.period_num
                 , gp.start_date
                 , gp.end_date
            FROM   gl_periods gp
            WHERE  gp.period_name = :P_START_PERIOD_NAME )
   , period_window AS
     (
            SELECT
                   gp.period_name
                 , gp.period_year
                 , gp.period_num
                 , gp.start_date
                 , gp.end_date
                 , ROW_NUMBER() OVER (ORDER BY gp.period_year, gp.period_num) AS period_seq
            FROM   gl_periods                                                 gp
                 , period_seed                                                ps
            WHERE  gp.period_set_name = ps.period_set_name
            AND    (
                     (
                       gp.period_year    = ps.period_year
                       AND gp.period_num >= ps.period_num)
                     OR gp.period_year > ps.period_year)
            AND    ROWNUM <= 24 )
   , curr_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year =
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) )
   , next_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year =
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) + 1 )
   , third_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year >=
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) + 2 )
   , item_cat AS
     (
       /* Enterprise Product Catalog: Category Name + Category Manager DFF
       FIX: EGP_CATEGORIES_VL has no CATALOG_CODE.  Join to EGP_CATEGORY_SETS_B. */
       SELECT
              eic.inventory_item_id
            , eic.organization_id
            , ecv.category_name AS inventory_class
            , ecv.attribute1    AS category_manager
              /* <-- Replace with actual DFF seg */
       FROM   egp_item_categories       eic
            , egp_categories_vl         ecv
            , egp_category_sets_b       ecsb
            , egp_default_category_sets edcs
       WHERE  eic.category_id         = ecv.category_id
       AND    eic.category_set_id     = ecsb.category_set_id
       AND    ecsb.catalog_code       = 'Enterprise_Product_Catalog'
       AND    eic.category_set_id     = edcs.category_set_id
       AND    edcs.functional_area_id = 5 )
   , die_line AS
     (
       /* Child Item with Item Class = 'Die Specification' from Primary structure */
       SELECT
              TO_NUMBER(bs.pk1_value) AS parent_inventory_item_id
            , TO_NUMBER(bs.pk2_value) AS parent_organization_id
            , child_msib.item_number  AS die_line_item
       FROM   egp_structures_b        bs
            , egp_components_b        bc
            , egp_system_items_vl     child_msib
            , egp_item_classes_b      eic
       WHERE  bs.common_bill_sequence_id = bc.bill_sequence_id
       AND    TO_NUMBER(bc.pk1_value)    = child_msib.inventory_item_id
       AND    TO_NUMBER(bc.pk2_value)    = child_msib.organization_id
              -- AND    child_msib.item_class_id    = eic.item_class_id
       AND    child_msib.item_catalog_group_id = eic.item_catalog_group_id
       AND    eic.item_class_code              = 'Die_Specifications'
       AND    bs.alternate_bom_designator      = 'Primary' )
SELECT
       *
FROM die_line