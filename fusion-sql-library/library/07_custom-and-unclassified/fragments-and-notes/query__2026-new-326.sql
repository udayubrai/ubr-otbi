-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 326.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:normalize-space(DESCRIPTION)!=''?>
<?xdofx:
    if (upper(DESCRIPTION)='D') then 'Milk'
    else if (upper(DESCRIPTION)='W') then 'Wheat'
    else if (upper(DESCRIPTION)='S') then 'Soy'
    else if (upper(DESCRIPTION)='E') then 'Egg'
    else if (upper(DESCRIPTION)='T') then 'Sesame'
    else if (upper(DESCRIPTION)='A') then 'Almond'  
    else if (upper(DESCRIPTION)='Y') then 'Pecan'
    else if (upper(DESCRIPTION)='L') then 'Walnut'
    else if (upper(DESCRIPTION)='Z') then 'Cashew'
    else if (upper(DESCRIPTION)='N') then 'Coconut'
    else if (upper(DESCRIPTION)='K') then 'Hazelnut'
    else if (upper(DESCRIPTION)='U') then 'Macadamia'
    else if (upper(DESCRIPTION)='C') then 'Celery'
    else if (upper(DESCRIPTION)='V') then 'Mustard'
    else if (upper(DESCRIPTION)='P') then 'Peanut'
    else if (upper(DESCRIPTION)='9') then 'Soy Lecithin'
    else DESCRIPTION
  ?>
<?end if?>
<?end for-each-group?>