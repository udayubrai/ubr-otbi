-- ============================================================
-- REPORT  : Payments Aging (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :C_SITE_CREDITS, :C_SITE_PAYMENTS, :GSUM_INV_AMT, :GSUM_INV_B0, :GSUM_INV_B1, :GSUM_INV_B2, :GSUM_INV_B3, :GSUM_INV_B4, :GSUM_INV_B5, :GSUM_INV_B6, :SORT_OPTION, :SUM_CLAIM_INV, :SUM_ONACC_CH_INV, :SUM_ONACC_CR_INV, :SUM_ONACC_RISK_INV, :TOTAL_INV_AMT, :TOTAL_INV_B0, :TOTAL_INV_B1, :TOTAL_INV_B2, :TOTAL_INV_B3, :TOTAL_INV_B4, :TOTAL_INV_B5, :TOTAL_INV_B6, :TOTAL_INV_INV_AMT, :TOTAL_INV_INV_B0, :TOTAL_INV_INV_B1, :TOTAL_INV_INV_B2, :TOTAL_INV_INV_B3, :TOTAL_INV_INV_B4, :TOTAL_INV_INV_B5, :TOTAL_INV_INV_B6, :TOTAL_SITE_AMT, :TOTAL_SITE_B0, :TOTAL_SITE_B1, :TOTAL_SITE_B2, :TOTAL_SITE_B3, :TOTAL_SITE_B4, :TOTAL_SITE_B5, :TOTAL_SITE_B6
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 626.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  rpad('a',50,'-')                              cust_name_inv
, rpad('a',30,'-')                              cust_no_inv
, rpad('a',4000,'-')                            sort_field1_inv
, rpad('a',4000,'-')                            sort_field2_inv
, 0                                             inv_tid_inv
, 0                                             contact_site_id_inv
, AR_ARXAGMW_XMLP_PKG.sel_contact_invformula(0) CONTACT_NAME
, NULL                                          CONTACT_PHONE
, rpad('a',60,'-')                              cust_state_inv
, rpad('a',60,'-')                              cust_city_inv
, 0                                             addr_id_inv
, 0                                             cust_id_inv
, 0                                             payment_sched_id_inv
, rpad('a',20,'-')                              class_inv
, To_Char(sysdate,'YYYY-MM-DD')                 due_date_inv
, 0                                             amt_due_remaining_inv
, rpad('a',30,'-')                              invnum
, 0                                             days_past_due
, To_Char(sysdate,'YYYY-MM-DD')                 LAST_UPDATE_DATE
, rpad('a',60,'-')                              LAST_UPDATED_BY
, To_Char(sysdate,'YYYY-MM-DD')                 CREATION_DATE
, rpad('a',60,'-')                              CREATED_BY
, rpad('a',60,'-')                              LAST_UPDATE_LOGIN
, 0                                             amount_adjusted_inv
, 0                                             amount_applied_inv
, 0                                             amount_credited_inv
, To_Char(sysdate,'YYYY-MM-DD')                 gl_date_inv
, 'x'                                           data_converted_inv
, 0                                             ps_exchange_rate_inv
, 0                                             b0_inv
, 0                                             b1_inv
, 0                                             b2_inv
, 0                                             b3_inv
, 0                                             b4_inv
, 0                                             b5_inv
, 0                                             b6_inv
, rpad('a',25,'-')                              company_inv
, rpad('a',30,'-')                              cons_billing_number
, rpad('a',32,'-')                              invoice_type_inv
, 0                                             trx_id
, 0                                             amt_due_remaining_currency
, 0                                             amount_due_original
, rpad('a',20,'-')                              invoice_currency_code
,
   --AR_ARXAGMW_XMLP_PKG.SET_BUCKET_TITLESFORMULA
  AR_ARXAGMW_XMLP_PKG.set_gpercent_invformula(:GSum_Inv_B0, :GSum_Inv_B1, :GSum_Inv_B2, :GSum_Inv_B3, :GSum_Inv_B4, :GSum_Inv_B5, :GSum_Inv_B6, :GSum_Inv_Amt)                                            Set_GPercent_Inv
, AR_ARXAGMW_XMLP_PKG.c_label2_invformula(rpad ( 'a' , 4000 , '-' ), rpad ( 'a' , 4000 , '-' ))                                                                                                           C_label2_inv
, AR_ARXAGMW_XMLP_PKG.c_label3_invformula()                                                                                                                                                               C_label3_inv
, 'GL#'                                                                                                                                                                                                   flex_type_inv
, 'GL#'                                                                                                                                                                                                   flex_type_inv_desc
, AR_ARXAGMW_XMLP_PKG.set_percent_inv_invformula(:Total_Inv_Inv_B0, :Total_Inv_Inv_B1, :Total_Inv_Inv_B2, :Total_Inv_Inv_B3, :Total_Inv_Inv_B4, :Total_Inv_Inv_B5, :Total_Inv_Inv_B6, :Total_Inv_Inv_Amt) Set_Percent_Inv_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B0_Inv_p                                                                                                                                                                Sum_Percent_B0_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B1_Inv_p                                                                                                                                                                Sum_Percent_B1_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B2_Inv_p                                                                                                                                                                Sum_Percent_B2_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B3_Inv_p                                                                                                                                                                Sum_Percent_B3_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B4_Inv_p                                                                                                                                                                Sum_Percent_B4_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B5_Inv_p                                                                                                                                                                Sum_Percent_B5_Inv
, AR_ARXAGMW_XMLP_PKG.Sum_Percent_B6_Inv_p                                                                                                                                                                Sum_Percent_B6_Inv
, AR_ARXAGMW_XMLP_PKG.d_cust_name_invformula(rpad ( 'a' , 50 , '-' ))                                                                                                                                     D_Cust_Name_inv
, AR_ARXAGMW_XMLP_PKG.sum_inv_balanceformula(:Sum_OnAcc_Cr_Inv, :Sum_OnAcc_Ch_Inv, :Sum_OnAcc_Risk_Inv, :Sum_Claim_Inv, :Total_Inv_Amt)                                                                   Sum_Inv_Balance
, AR_ARXAGMW_XMLP_PKG.sel_percent_invformula(:Total_Inv_B0, :Total_Inv_B1, :Total_Inv_B2, :Total_Inv_B3, :Total_Inv_B4, :Total_Inv_B5, :Total_Inv_B6, :Total_Inv_Amt)                                     Sel_Percent_Inv
, AR_ARXAGMW_XMLP_PKG.OnAcc_Conv_Ch_Inv_p                                                                                                                                                                 OnAcc_Conv_Ch_Inv
, AR_ARXAGMW_XMLP_PKG.OnAcc_Conv_Cr_Inv_p                                                                                                                                                                 OnAcc_Conv_Cr_Inv
, AR_ARXAGMW_XMLP_PKG.OnAcc_Conv_Risk_Inv_p                                                                                                                                                               OnAcc_Conv_Risk_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B0_Inv_p                                                                                                                                                                    Percent_B0_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B1_Inv_p                                                                                                                                                                    Percent_B1_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B2_Inv_p                                                                                                                                                                    Percent_B2_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B3_Inv_p                                                                                                                                                                    Percent_B3_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B4_Inv_p                                                                                                                                                                    Percent_B4_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B5_Inv_p                                                                                                                                                                    Percent_B5_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B6_Inv_p                                                                                                                                                                    Percent_B6_Inv
, AR_ARXAGMW_XMLP_PKG.set_percent_addrformula(:Total_Site_B0, :Total_Site_B1, :Total_Site_B2, :Total_Site_B3, :Total_Site_B4, :Total_Site_B5, :Total_Site_B6, :Total_Site_Amt)                            Set_Percent_Addr
, AR_ARXAGMW_XMLP_PKG.c_site_balanceformula(:C_site_credits, :Total_Site_Amt, :C_site_payments)                                                                                                           C_Site_Balance
, AR_ARXAGMW_XMLP_PKG.sel_contact_invformula(0)                                                                                                                                                           Sel_Contact_Inv
, AR_ARXAGMW_XMLP_PKG.Percent_B0_Addr_p                                                                                                                                                                   Percent_B0_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B1_Addr_p                                                                                                                                                                   Percent_B1_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B2_Addr_p                                                                                                                                                                   Percent_B2_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B3_Addr_p                                                                                                                                                                   Percent_B3_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B4_Addr_p                                                                                                                                                                   Percent_B4_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B5_Addr_p                                                                                                                                                                   Percent_B5_Addr
, AR_ARXAGMW_XMLP_PKG.Percent_B6_Addr_p                                                                                                                                                                   Percent_B6_Addr
, AR_ARXAGMW_XMLP_PKG.C_Contact_Name_inv_p                                                                                                                                                                C_Contact_Name_inv
, AR_ARXAGMW_XMLP_PKG.C_Contact_Phone_Inv_p                                                                                                                                                               C_Contact_Phone_Inv
, AR_ARXAGMW_XMLP_PKG.C_Contacts_Inv_p                                                                                                                                                                    C_Contacts_Inv
, AR_ARXAGMW_XMLP_PKG.cons_bill_dispformula(rpad ( 'a' , 30 , '-' ), rpad ( 'a' , 30 , '-' ))                                                                                                             cons_bill_disp
, AR_ARXAGMW_XMLP_PKG.comp_amt_due_rem_invformula(0, 0, 0, 0, rpad ( 'a' , 20 , '-' ), 0, 0, 0, 0, 0, 0, 0, 0, rpad ( 'a' , 32 , '-' ), 0, :SORT_OPTION, rpad ( 'a' , 30 , '-' ), 'x')                    Comp_Amt_Due_Rem_Inv
, AR_ARXAGMW_XMLP_PKG.c_inv_balanceformula()                                                                                                                                                              C_Inv_Balance
, AR_ARXAGMW_XMLP_PKG.c_comp_bal_invformula(rpad ( 'a' , 20 , '-' ))                                                                                                                                      C_Comp_Bal_Inv
, AR_ARXAGMW_XMLP_PKG.C_data_conv_flag_inv_p                                                                                                                                                              C_data_conv_flag_inv
, AR_ARXAGMW_XMLP_PKG.C_Amt_Due_Rem_Inv_p                                                                                                                                                                 C_Amt_Due_Rem_Inv
, AR_ARXAGMW_XMLP_PKG.C_Amount_Ch_Inv_p                                                                                                                                                                   C_Amount_Ch_Inv
, AR_ARXAGMW_XMLP_PKG.C_Amount_Cr_Inv_p                                                                                                                                                                   C_Amount_Cr_Inv
, AR_ARXAGMW_XMLP_PKG.C_Amount_Risk_Inv_p                                                                                                                                                                 C_Amount_Risk_Inv
, AR_ARXAGMW_XMLP_PKG.C_Amount_Claim_Inv_p                                                                                                                                                                C_Amount_Claim_Inv
, AR_ARXAGMW_XMLP_PKG.C_Inv_B0_p                                                                                                                                                                          C_Inv_B0
, AR_ARXAGMW_XMLP_PKG.C_Inv_B1_p                                                                                                                                                                          C_Inv_B1
, AR_ARXAGMW_XMLP_PKG.C_Inv_B2_p                                                                                                                                                                          C_Inv_B2
, AR_ARXAGMW_XMLP_PKG.C_Inv_B3_p                                                                                                                                                                          C_Inv_B3
, AR_ARXAGMW_XMLP_PKG.C_Inv_B4_p                                                                                                                                                                          C_Inv_B4
, AR_ARXAGMW_XMLP_PKG.C_Inv_B5_p                                                                                                                                                                          C_Inv_B5
, AR_ARXAGMW_XMLP_PKG.C_Inv_B6_p                                                                                                                                                                          C_Inv_B6
, rpad('a',360,'-')                                                                                                                                                                                       sold_to_acct_name
, rpad('a',50,'-')                                                                                                                                                                                        slingshot_id
, rpad('a',150,'-')                                                                                                                                                                                       campaign_name
, rpad('a',150,'-')                                                                                                                                                                                       biiling_period
, rpad('a',150,'-')                                                                                                                                                                                       bill_to_contact_email
, rpad('a',30,'-')                                                                                                                                                                                        collector_name
, rpad('a',30,'-')                                                                                                                                                                                        sales_rep
, rpad('a',30,'-')                                                                                                                                                                                        comm_cb_flag
, rpad('a',4000,'-')                                                                                                                                                                                      notes_txt
, rpad('a',240,'-')                                                                                                                                                                                       inv_acct_description
FROM
  dual
WHERE
  1=2
  &L_INV_SEL1_1
  &L_INV_SEL1
  &L_INV_SEL2_1
  &L_INV_SEL2
  &L_INV_SEL3_1
  &L_INV_SEL3
  &L_INV_SEL5_1
  &L_INV_SEL5
  &LP_ORDER_BY