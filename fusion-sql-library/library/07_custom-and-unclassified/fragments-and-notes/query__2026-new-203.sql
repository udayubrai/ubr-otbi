-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 203.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?template:Header?>
<?if: BUSINESS_UNIT ='AU Government Solutions' or BUSINESS_UNIT ='CA Commercial Services' or BUSINESS_UNIT ='CA Government Solutions' or BUSINESS_UNIT ='GB Government Solutions' or BUSINESS_UNIT ='US Commercial Services' or BUSINESS_UNIT ='US Corporate'or BUSINESS_UNIT ='US Government Solutions'?>
<?end if?>
<?if: BUSINESS_UNIT ='US Parking Solutions' or BUSINESS_UNIT ='CA Parking Solutions'?>
<?end if?>
<?end template?>

'AU Government Solutions'
OR 'CA Commercial Services'
OR 'CA Government Solutions'
OR 'GB Government Solutions'
OR 'US Commercial Services'
OR 'US Corporate'
OR 'US Government Solutions'
'US Parking Solutions'
'CA Parking Solutions'
