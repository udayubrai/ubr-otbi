-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 475.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?choose:?>
	<?when:FUNC_CURRENCY_CODE=UPC_CODE?>
		<?if@inlines:FUNC_CURRENCY_SYMBOL!=''?>
			<?FUNC_CURRENCY_SYMBOL?>
		<?end if?>
		<?format-currency:FUNC_AMOUNT; FUNC_CURRENCY_CODE?>
		<?if@inlines:FUNC_CURRENCY_SYMBOL=''?>
			<?' '?><?FUNC_CURRENCY_CODE?>
		<?end if?>
	<?end when?>
	<?otherwise:?>
		<?format-currency:FUNC_AMOUNT; FUNC_CURRENCY_CODE?><?' '?><?FUNC_CURRENCY_CODE?>
	<?end otherwise?>
<?end choose?>




<?if@inlines:BILL_TO_ADDRESS2!=''?>
			<?BILL_TO_ADDRESS2?>
		<?end if?>

<?BILL_TO_ADDRESS2?>