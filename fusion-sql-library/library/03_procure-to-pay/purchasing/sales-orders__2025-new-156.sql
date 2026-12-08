-- ============================================================
-- REPORT  : Sales Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_LINES_ALL, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, OKC_K_LINES_TL
-- PARAMS  : :P_CONTRACT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 156@2024-10-08_171513 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Contracts as
     (
              SELECT
                       Contracts.ID                     CID
                     , Contracts.CONTRACT_NUMBER        Contract_Number
                     , Contracts_lines.LINE_NUMBER      Contract_Line_Number
                     , Contracts_TL.ITEM_NAME           Product
                     , Contracts_lines.AGREED_QTY  Total_QTY
					 , Contracts.ORG_ID Organization
					 , max(Contracts_lines.MAJOR_VERSION) MAJOR_VERSION
              FROM
                       OKC_K_LINES_B       Contracts_lines
                     , OKC_K_HEADERS_ALL_B Contracts
                     , OKC_K_LINES_TL      Contracts_TL
              WHERE
                       (
                                Contracts_lines.MAJOR_VERSION     = Contracts.MAJOR_VERSION
                                AND Contracts_lines.DNZ_CHR_ID    = Contracts.ID
                                AND Contracts_lines.ID(+)         = Contracts_TL.ID
                                AND Contracts_lines.MAJOR_VERSION = Contracts_TL.MAJOR_VERSION
                                AND
                                (
                                         USERENV('LANG')
                                )
                                = Contracts_TL.LANGUAGE
                       )
           
              Group by
                       Contracts.ID
                     , Contracts.CONTRACT_NUMBER
                     , Contracts_lines.LINE_NUMBER
					 , Contracts_lines.AGREED_QTY 
                     , Contracts_TL.ITEM_NAME
					 , Contracts.ORG_ID)
	-- ,Relased_qty as (Select
                                            -- a.Agreement_header_Id ,
											-- sum(a.Unit_quantity) Rqty1
                                   -- from
                                            -- doo_fulfill_lines_all  a
                                   -- where
                                            -- 1                           =1
                                       
                                            -- and a.line_type_code     <>'ORA_RETURN'
											-- group by
                                            -- a.Agreement_header_Id
                                  
     -- )
	 
	 ,Relased_qty as (
SELECT
-- x.order_number,
x.Agreement_header_Id,
sum(x.Rqty) Rqty1
FROM
(
SELECT dha.order_number,dla.ORDERED_QTY Rqty ,dfla.Agreement_header_Id,dla.line_number 
FROM
DOO_HEADERS_ALL dha,
DOO_LINES_ALL dla,
doo_fulfill_lines_all dfla
WHERE 1=1
AND DHA.header_id = dla.header_id
and dfla.header_id = dha.header_id
and dfla.line_id = dla.line_id
and dha.ORDER_TYPE_CODE  <>'RETURN'
and dfla.category_code <>'RETURN'
and dha.STATUS_CODE ='OPEN'
group by 
dha.order_number,dla.ORDERED_QTY  ,dfla.Agreement_header_Id,dla.line_number 
)x
group BY
-- x.order_number,
x.Agreement_header_Id)
	 -- ,Return_qty AS (Select                  DFL.Agreement_header_Id,
                                            -- sum(DFL.Unit_quantity) Rqty
                                   -- from
                                            -- doo_fulfill_lines_all DFL 
                                   -- where
                                            -- 1                           =1
                                    
                                            -- and dfl.line_type_code      ='ORA_RETURN'
											    -- group by
                                            -- DFL.Agreement_header_Id)
	 ,Return_qty as (
SELECT
-- x.order_number,
x.Agreement_header_Id,
sum(x.Rqty) Rqty
FROM
(
SELECT dha.order_number,dla.ORDERED_QTY Rqty ,dfla.Agreement_header_Id,dla.line_number 
FROM
DOO_HEADERS_ALL dha,
DOO_LINES_ALL dla,
doo_fulfill_lines_all dfla
WHERE 1=1
AND DHA.header_id = dla.header_id
and dfla.header_id = dha.header_id
and dfla.line_id = dla.line_id
and dha.STATUS_CODE ='OPEN'
and (dha.ORDER_TYPE_CODE ='RETURN' or dfla.LINE_TYPE_CODE='ORA_RETURN')
group by 
dha.order_number,dla.ORDERED_QTY  ,dfla.Agreement_header_Id,dla.line_number 
)x
group BY
-- x.order_number,
x.Agreement_header_Id)
select
       x.CONTRACT_NUMBER
     , x.Contract_Line_Number
     , x.Product
     , nvl(x.Total_QTY,0)Total_QTY
	 , x.Organization
     , nvl(Y.Rqty1,0)Rqty1
     ,(nvl(x.Total_QTY,0)-nvl(Y.Rqty1,0) + NVL(Z.Rqty,0)) Avilable_qty
     , nvl(Z.Rqty,0)Rqty
	 -- , houft.name   BUSINESS_UNIT
from
      
-- hr_operating_units houft,
Contracts x,
Relased_qty Y,
Return_qty Z

   where x.cid  = Y.Agreement_header_Id(+)
   and x.cid  = z.Agreement_header_Id(+)
   -- and x.Organization  = houft.organization_id
   -- and  z.order_number='23'
   AND
                       (
                                x.CONTRACT_NUMBER IN (:P_Contract)
                                OR Coalesce(:P_Contract, NULL) IS NULL
                       )
					   -- AND (
      -- houft.name  IN (:P_BUSINESS_UNIT)
  -- OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )