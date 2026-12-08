-- ============================================================
-- REPORT  : Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 592.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Document delivery failed
[INSTANCE_ID=bip.bi_server1] [DELIVERY_ID=-1]Exception happened when delivery document to email
deliver API call throw ProcessingException

Email delivery failed with Exception
Email delivery failed with DeliveryException
javax.mail.internet.AddressException: Illegal semicolon, not in group in string ``user@example.com; user@example.com' at position 27
oracle.xdo.service.delivery.DeliveryException: javax.mail.internet.AddressException: Illegal semicolon, not in group in string ``user@example.com; user@example.com' at position 27
at oracle.xdo.service.delivery.impl.DeliveryServiceImpl.deliverToEmailUtil(DeliveryServiceImpl.java:571)
at oracle.xdo.service.delivery.impl.DeliveryServiceImpl.d



886.0121