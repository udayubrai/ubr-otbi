-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_UNITS_OF_MEASURE_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 161.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with base_uom as
  (
    select
      (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 1
          and base_uom_flag = 'Y'
      )
      base_uom_dim
    , (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 4
          and base_uom_flag = 'Y'
      )
      base_uom_vol
    , (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 5
          and base_uom_flag = 'Y'
      )
      base_uom_weight
    from
      dual
    where
      1=1
  )
  select * from base_uom