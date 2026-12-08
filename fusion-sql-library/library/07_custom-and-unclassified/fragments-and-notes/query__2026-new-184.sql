-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 184.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?template:LOGOS?><?if:BUSINESS_UNIT='US Parking Solutions' or BUSINESS_UNIT='CA Parking Solutions'or BUSINESS_UNIT='AU Government Solutions'?><?call-template:T2_LOGO?><?else?><?call-template:GSI_LOGO?><?end if?><?end template?>

<?Choose:?><?when:BUSINESS_UNIT='US Parking Solutions' or BUSINESS_UNIT='CA Parking Solutions'?>
<?call:T2_LOGO?><?end when?>
<?otherwise?><?call:GSI_LOGO?>
<?end otherwise?>
<?end Choose?>

or BUSINESS_UNIT='AU Government Solutions'


<? choose:?>
<? when:BUSINESS_UNIT!='US Parking Solutions'or BUSINESS_UNIT!='CA Parking Solutions'?>
<? call:GSI?>
<? end when?>
<? when:BUSINESS_UNIT='US Parking Solutions'or BUSINESS_UNIT='CA Parking Solutions'?>
<? call:T2?>
<? end when?>
<? end choose?>

<?if:BUSINESS_UNIT='US Parking Solutions' or BUSINESS_UNIT='CA Parking Solutions'?>