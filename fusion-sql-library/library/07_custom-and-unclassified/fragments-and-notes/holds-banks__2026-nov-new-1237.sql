-- ============================================================
-- REPORT  : Holds Banks (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1237.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : holds, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xml version = '1.0' encoding = 'UTF-8'?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.03" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
   <CstmrCdtTrfInitn>
      <GrpHdr>
         <MsgId>65005</MsgId>
         <CreDtTm>2026-10-22T07:41:30</CreDtTm>
         <NbOfTxs>1</NbOfTxs>
         <CtrlSum>120.00</CtrlSum>
         <InitgPty>
            <Nm>Compass Management Holdings, LLC</Nm>
         </InitgPty>
      </GrpHdr>
      <PmtInf>
         <PmtInfId>65005_46005</PmtInfId>
         <PmtMtd>TRF</PmtMtd>
         <BtchBookg>true</BtchBookg>
         <NbOfTxs>1</NbOfTxs>
         <CtrlSum>120.00</CtrlSum>
         <ReqdExctnDt>2026-10-22</ReqdExctnDt>
         <Dbtr>
            <Nm>Compass Management Holdings, LLC</Nm>
            <PstlAdr>
               <StrtNm>110 5th Avenue</StrtNm>
               <PstCd>10011</PstCd>
               <TwnNm>New York</TwnNm>
               <CtrySubDvsn>New York NY</CtrySubDvsn>
               <Ctry>US</Ctry>
            </PstlAdr>
         </Dbtr>
         <DbtrAcct>
            <Id>
               <Othr>
                  <Id>000000820021886</Id>
               </Othr>
            </Id>
            <Ccy>USD</Ccy>
         </DbtrAcct>
         <DbtrAgt>
            <FinInstnId>
               <ClrSysMmbId>
                  <MmbId>021000021</MmbId>
               </ClrSysMmbId>
               <PstlAdr>
                  <Ctry>US</Ctry>
               </PstlAdr>
            </FinInstnId>
         </DbtrAgt>
         <CdtTrfTxInf>
            <PmtId>
               <InstrId>6000009</InstrId>
               <EndToEndId>227</EndToEndId>
            </PmtId>
            <PmtTpInf>
               <SvcLvl>
                  <Cd>URGP</Cd>
               </SvcLvl>
            </PmtTpInf>
            <Amt>
               <InstdAmt Ccy="USD">120.00</InstdAmt>
            </Amt>
            <CdtrAgt>
               <FinInstnId>
                  <ClrSysMmbId>
                     <MmbId>121000358</MmbId>
                  </ClrSysMmbId>
                  <Nm>Bank Of America</Nm>
                  <PstlAdr>
                     <Ctry>US</Ctry>
                  </PstlAdr>
               </FinInstnId>
            </CdtrAgt>
            <CdtrAcct>
               <Id>
                  <Othr>
                     <Id>155667786</Id>
                  </Othr>
               </Id>
            </CdtrAcct>
            <RmtInf/>
         </CdtTrfTxInf>
      </PmtInf>
   </CstmrCdtTrfInitn>
</Document>