-- ============================================================
-- REPORT  : Tax (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 193.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
8900 Keystone Crossing
Suite 700
Indianapolis IN 46240
Phone: 1.800.434.1502 
Tax Reg Number: 75-2533642

T2 Systems Canada Inc. 
3480 Gilmore Way, Suite 300
Burnaby, BC V5G 4Y1
Phone: 800.434.1502
GST# 86910 7094 RT0001, US Tax ID #: 98-0603996


<?if: BillToBuName='US Parking Solutions'?>T2 Systems, Inc. 
8900 Keystone Crossing
Suite 700
Indianapolis IN 46240
Phone: 1.800.434.1502 
Tax Reg Number: 75-2533642<?end if?><?if: BillToBuName='CA Parking Solutions'?>T2 Systems Canada Inc. 
3480 Gilmore Way, Suite 300
Burnaby, BC V5G 4Y1
Phone: 800.434.1502
GST# 86910 7094 RT0001, US Tax ID #: 98-0603996<?end if?>


<?template:LE_Address?>
<?if: BillToBuName='US Parking Solutions'?>
T2 Systems, Inc. 
8900 Keystone Crossing
Suite 700
Indianapolis IN 46240
Phone: 1.800.434.1502 
Tax Reg Number: 75-2533642
<?end if?>
<?if: BillToBuName='CA Parking Solutions'?>
T2 Systems Canada Inc. 
3480 Gilmore Way, Suite 300
Burnaby, BC V5G 4Y1
Phone: 800.434.1502
GST# 86910 7094 RT0001, US Tax ID #: 98-0603996<?end if?>
<?end template?>


<?if:BillToBuName='CA Parking Solutions'?>T2 Systems Canada Inc
3480 Gilmore Way, Suite 300
Burnaby, BC V5G 4Y1
Phone: 800.434.1502
GST# 86910 7094 RT0001
US Tax ID #: 98-0603996<?end if?>
