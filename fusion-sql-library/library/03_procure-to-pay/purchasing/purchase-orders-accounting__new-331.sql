-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION_HISTORY, PO_HEADERS_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 331.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
            select
              pah.ACTION_DATE
                        , row_number() over (partition by pah.OBJECT_ID, pah.po_version_id,pah.OBJECT_TYPE_CODE, pah.OBJECT_SUB_TYPE_CODE order by
                                 SEQUENCE_NUM desc) rn
			,pah.object_id
			,pah.po_version_id
			,SEQUENCE_NUM
            from
              po_action_history pah
			  ,po_headers_all ph
            WHERE
              1                            =1
              -- and PH.CURRENT_VERSION_ID    = pah.PO_VERSION_ID
              and pah.object_id            = ph.po_header_id
              and pah.object_type_code     = 'PO'
              and pah.OBJECT_SUB_TYPE_CODE = 'STANDARD'
              and pah.ACTION_CODE          ='COMMUNICATION'
			  and  segment1='PO11010000870'
          -- )
        -- where
          -- 1      =1
          -- and rn = 1 -- fetch latest communication action date for given PO and version combination  ERP-ITSM-0310
      
	  
	   SELECT
          Version.CHANGE_ORDER_DESC,
		  row_number() over (partition by Version.VERSION_ID order by version.creation_date desc) Rn
        FROM
          PO_VERSIONS Version
		  ,po_headers_all ph
        WHERE
          -- PH.CURRENT_VERSION_ID = Version.VERSION_ID
          AND PH.PO_HEADER_ID   = Version.PO_HEADER_ID
		  and  segment1='PO11010000870'