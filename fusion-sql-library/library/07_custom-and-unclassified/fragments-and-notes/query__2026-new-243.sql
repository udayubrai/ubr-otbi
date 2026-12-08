-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 243.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Current Price > 50 AND
Market Capitalization > 200 AND
Current Price > DMA 50 AND
 DMA 50 > DMA 200 AND
Current Price > DMA 200 AND

Volume > 1.5 * SMA(Volume, 20) AND

Close > 0.90 * High_52Weeks AND
Close < High_52Weeks AND

(High - Low) < 1.5 * (SMA(High, 20) - SMA(Low, 20)) AND
Close > SMA(Low, 20) AND

Return on investment (3 months) > 0 AND
Return on investment (6 months) > 0 AND

Sales Growth (3 years) > 5 AND
Profit Growth (3 years) > 5 AND
Debt to Equity < 2 AND
Interest Coverage Ratio > 1.5
