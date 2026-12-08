-- ============================================================
-- REPORT  : Tax Banks (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 41.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xml version="1.0"?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.03" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
	<CstmrCdtTrfInitn>
		<GrpHdr>
			<MsgId>122003</MsgId>
			<CreDtTm>2023-02-21T17:06:43</CreDtTm>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>210.00</CtrlSum>
			<InitgPty>
				<Nm>Milwaukee Electric Tool Corporation</Nm>
				<Id>
					<OrgId>
						<Othr>
							<Id>20713</Id>
						</Othr>
					</OrgId>
				</Id>
			</InitgPty>
		</GrpHdr>
		<PmtInf>
			<PmtInfId>122003_45001</PmtInfId>
			<PmtMtd>TRF</PmtMtd>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>210.00</CtrlSum>
			<PmtTpInf>
				<SvcLvl>
					<Cd>NURG</Cd>
				</SvcLvl>
				<LclInstrm>
					<Cd>CCP</Cd>
				</LclInstrm>
				<CtgyPurp>
					<Cd>SUPP</Cd>
				</CtgyPurp>
			</PmtTpInf>
			<ReqdExctnDt>2023-02-21</ReqdExctnDt>
			<Dbtr>
				<Nm>Milwaukee Electric Tool Corporation</Nm>
				<PstlAdr>
					<StrtNm>13135 W LISBON RD</StrtNm>
					<PstCd>53005</PstCd>
					<TwnNm>Brookfield</TwnNm>
					<CtrySubDvsn>WaukeshaWI</CtrySubDvsn>
					<Ctry>US</Ctry>
				</PstlAdr>
				<Id>
					<OrgId>
						<Othr>
							<Id>1133366161</Id>
						</Othr>
					</OrgId>
				</Id>
			</Dbtr>
			<DbtrAcct>
				<Id>
					<Othr>
						<Id>54129109</Id>
					</Othr>
				</Id>
				<Tp>
					<Cd>CACC</Cd>
				</Tp>
				<Ccy>USD</Ccy>
			</DbtrAcct>
			<DbtrAgt>
				<FinInstnId>
					<ClrSysMmbId>
						<MmbId>031100209</MmbId>
					</ClrSysMmbId>
					<PstlAdr>
						<Ctry>US</Ctry>
					</PstlAdr>
				</FinInstnId>
			</DbtrAgt>
			<CdtTrfTxInf>
				<PmtId>
					<InstrId>376</InstrId>
					<EndToEndId>1000054</EndToEndId>
				</PmtId>
				<Amt>
					<InstdAmt Ccy="USD">210.00</InstdAmt>
				</Amt>
				<IntrmyAgt1>
					<BIC/>
					<Ctry/>
					<IntrmyAgt1Acct>
						<IBANNumber/>
					</IntrmyAgt1Acct>
				</IntrmyAgt1>
				<CdtrAgt>
					<FinInstnId>
						<ClrSysMmbId>
							<MmbId>075000022</MmbId>
						</ClrSysMmbId>
						<Nm>WELLS FARGO BANK</Nm>
						<PstlAdr>
							<Ctry>US</Ctry>
						</PstlAdr>
					</FinInstnId>
					<BrnchId>
						<Id>075000022</Id>
					</BrnchId>
				</CdtrAgt>
				<Cdtr>
					<Nm>Bihler Of America Inc</Nm>
					<PstlAdr>
						<AdrLine/>
						<AdrLine>85 INDUSTRIAL DR,08865,PHILLIPSBURG</AdrLine>
						<AdrLine>,WARREN,NJ,,US</AdrLine>
					</PstlAdr>
					<Id>
						<OrgId>
							<Othr>
								<Id>22-2134763</Id>
							</Othr>
						</OrgId>
					</Id>
				</Cdtr>
				<CdtrAcct>
					<Id>
						<Othr>
							<Id>4121566509</Id>
						</Othr>
					</Id>
				</CdtrAcct>
				<Tax>
					<Dbtr>
						<TaxId>993-45-4561</TaxId>
					</Dbtr>
				</Tax>
				<RmtInf>
					<Ustrd>CINV,Bihler Of America Inc,TEST-121</Ustrd>
				</RmtInf>
			</CdtTrfTxInf>
		</PmtInf>
	</CstmrCdtTrfInitn>
</Document>