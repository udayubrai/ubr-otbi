-- ============================================================
-- REPORT  : Unapplied Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :ADJ_MAX_ID, :CONVERT_FLAG, :SORT_OPTION
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 23.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : unapplied, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
bug 2262966 : moved the entire query to BUILD_CUSTOMER_SELECT to improve performance
by moving query to a function, parsing Q_CUSTOMER will not occur unless report is run
with Summary Option = Customer
*/
SELECT
       rpad('a',50,'-')                                                                                                                                             short_cust_name
     , 0                                                                                                                                                            cust_id
     , rpad('a',30,'-')                                                                                                                                             cust_no
     , rpad('a',500,'-')                                                                                                                                            sort_field1
     , rpad('a',40,'-')                                                                                                                                             sort_field2
     , 0                                                                                                                                                            payment_sched_id
     , rpad('a',32,'-')                                                                                                                                             class
     , To_Char(sysdate,'YYYY-MM-DD')                                                                                                                                due_date
     , 0                                                                                                                                                            amt_due_remaining
     , 0                                                                                                                                                            days_past_due
     , 0                                                                                                                                                            amount_adjusted
     , 0                                                                                                                                                            amount_applied
     , 0                                                                                                                                                            amount_credited
     , To_Char(sysdate,'YYYY-MM-DD')                                                                                                                                gl_date
     , 'x'                                                                                                                                                          data_converted
     , 0                                                                                                                                                            ps_exchange_rate
     , 0                                                                                                                                                            b0
     , 0                                                                                                                                                            b1
     , 0                                                                                                                                                            b2
     , 0                                                                                                                                                            b3
     , 0                                                                                                                                                            b4
     , 0                                                                                                                                                            b5
     , 0                                                                                                                                                            b6
     , rpad('a',25,'-')                                                                                                                                             bal_segment_value
     , rpad('a',500,'-')                                                                                                                                            inv_tid
     , rpad('a',32,'-')                                                                                                                                             invoice_type
     , AR_ARXAGMW_XMLP_PKG.c_label_2formula(rpad('a',40,'-'),rpad('a',500,'-'))                                                                                     C_label_2
     , 'GL#'                                                                                                                                                        flex_type_desc
     , 'GL#'                                                                                                                                                        flex_type
     , AR_ARXAGMW_XMLP_PKG.d_cust_nameformula(rpad('a',50,'-'))                                                                                                     D_Cust_Name
     , AR_ARXAGMW_XMLP_PKG.sel_addressformula(0)                                                                                                                    Sel_Address
     , AR_ARXAGMW_XMLP_PKG.sel_contactformula()                                                                                                                     Sel_Contact
     , AR_ARXAGMW_XMLP_PKG.C_contact_site_id_p                                                                                                                      C_contact_site_id
     , AR_ARXAGMW_XMLP_PKG.C_cust_state_p                                                                                                                           C_cust_state
     , AR_ARXAGMW_XMLP_PKG.C_Cust_City_p                                                                                                                            C_Cust_City
     , AR_ARXAGMW_XMLP_PKG.C_Cust_City_State_p                                                                                                                      C_Cust_City_State
     , AR_ARXAGMW_XMLP_PKG.C_Contact_Name_p                                                                                                                         C_Contact_Name
     , AR_ARXAGMW_XMLP_PKG.C_Contact_Phone_p                                                                                                                        C_Contact_Phone
     , AR_ARXAGMW_XMLP_PKG.C_Contacts_p                                                                                                                             C_Contacts
     , AR_ARXAGMW_XMLP_PKG.OnAcc_Conv_Cr_Cust_p                                                                                                                     OnAcc_Conv_Cr_Cust
     , AR_ARXAGMW_XMLP_PKG.OnAcc_Conv_Ch_Cust_p                                                                                                                     OnAcc_Conv_Ch_Cust
     , AR_ARXAGMW_XMLP_PKG.comp_amt_due_remainingformula(0,0,0,0,rpad('a',32,'-'), :CONVERT_FLAG, 0,0,0,0,0,0,0,0,rpad('a',32,'-'), :SORT_OPTION, :Adj_Max_id, 'x') Comp_Amt_Due_Remaining
     , AR_ARXAGMW_XMLP_PKG.c_cust_balanceformula()                                                                                                                  C_Cust_Balance
     , AR_ARXAGMW_XMLP_PKG.c_comp_balanceformula(rpad('a',32,'-'))                                                                                                  C_Comp_Balance
     , AR_ARXAGMW_XMLP_PKG.C_Data_Converted_flag_p                                                                                                                  C_Data_Converted_flag
     , AR_ARXAGMW_XMLP_PKG.C_Amt_Due_Remaining_p                                                                                                                    C_Amt_Due_Remaining
     , AR_ARXAGMW_XMLP_PKG.C_On_Account_Amount_Cash_p                                                                                                               C_On_Account_Amount_Cash
     , AR_ARXAGMW_XMLP_PKG.C_On_Account_Amount_Credit_p                                                                                                             C_On_Account_Amount_Credit
     , AR_ARXAGMW_XMLP_PKG.C_On_Account_Amount_Risk_p                                                                                                               C_On_Account_Amount_Risk
     , AR_ARXAGMW_XMLP_PKG.C_Cust_Amount_Claim_p                                                                                                                    C_Cust_Amount_Claim
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B0_p                                                                                                                              C_Cust_B0
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B1_p                                                                                                                              C_Cust_B1
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B2_p                                                                                                                              C_Cust_B2
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B3_p                                                                                                                              C_Cust_B3
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B4_p                                                                                                                              C_Cust_B4
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B5_p                                                                                                                              C_Cust_B5
     , AR_ARXAGMW_XMLP_PKG.C_Cust_B6_p                                                                                                                              C_Cust_B6
     , rpad('a',240,'-')                                                                                                                                            cust_acct_description
FROM
       dual
WHERE
       1=2
       &L_CUS_SEL1_1
       &L_CUS_SEL1
       &L_CUS_SEL2_1
       &L_CUS_SEL2
       &L_CUS_SEL3_1
       &L_CUS_SEL3
       &L_CUS_SEL5_1
       &L_CUS_SEL5
       &LP_ORDER_BY