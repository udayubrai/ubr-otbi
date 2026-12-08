-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 749.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?sum(current-group()/AMOUNT_DUE[../CLASS='PMT'])?>
<?sum(current-group()/AMOUNT_DUE[../CLASS!='PMT'])?>



<?IF:count(current-group()/CLASS[../CLASS='PMT'])>0?>

<?IF:Count(current-group()CLASS[../CLASS='PMT'])>0?>



<?IF:count(current-group()/CLASS[../CLASS='PMT'])>0?>

<?for-each-group:G_2;./CUST_NO./PARTY_SITE_NUMBER?>


<?END IF?>