-- ============================================================
-- REPORT  : Banks (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 935.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xml version = '1.0' encoding = 'UTF-8'?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.03" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
	<CstmrCdtTrfInitn>
		<GrpHdr>
			<MsgId>8001</MsgId>
			<CreDtTm>2023-01-23T18:28:54</CreDtTm>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>2185.91</CtrlSum>
			<InitgPty>
				<Nm>Verdesian Life Sciences, U.S., LLC</Nm>
				<Id>
					<OrgId>
						<Othr>
							<Id>1910778000</Id>
						</Othr>
					</OrgId>
				</Id>
			</InitgPty>
		</GrpHdr>
		<PmtInf>
			<PmtInfId>8001_7001</PmtInfId>
			<PmtMtd>TRF</PmtMtd>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>2185.91</CtrlSum>
			<PmtTpInf>
				<SvcLvl>
					<Cd>NURG</Cd>
				</SvcLvl>
				<LclInstrm>
					<Cd>CCD</Cd>
				</LclInstrm>
			</PmtTpInf>
			<ReqdExctnDt>2023-01-23</ReqdExctnDt>
			<Dbtr>
				<Nm>Verdesian Life Sciences, U.S., LLC</Nm>
				<PstlAdr>
					<StrtNm>1001 Winstead Drive</StrtNm>
					<PstCd>27513</PstCd>
					<TwnNm>Cary</TwnNm>
					<CtrySubDvsn>WakeNC</CtrySubDvsn>
					<Ctry>US</Ctry>
				</PstlAdr>
				<Id>
					<OrgId>
						<Othr>
							<Id>77-03343368</Id>
							<SchmeNm>
								<Prtry>JPMCOID</Prtry>
							</SchmeNm>
						</Othr>
					</OrgId>
				</Id>
			</Dbtr>
			<DbtrAcct>
				<Id>
					<Othr>
						<Id>807910778</Id>
					</Othr>
				</Id>
				<Ccy>USD</Ccy>
			</DbtrAcct>
			<DbtrAgt>
				<FinInstnId>
					<BIC>CHASUS33</BIC>
					<PstlAdr>
						<Ctry>US</Ctry>
					</PstlAdr>
				</FinInstnId>
				<BrnchId>
					<Id>021000021</Id>
				</BrnchId>
			</DbtrAgt>
			<CdtTrfTxInf>
				<PmtId>
					<InstrId>15</InstrId>
					<EndToEndId>2000002</EndToEndId>
				</PmtId>
				<Amt>
					<InstdAmt Ccy="USD">2185.91</InstdAmt>
				</Amt>
				<CdtrAgt>
					<FinInstnId>
						<ClrSysMmbId>
							<MmbId>123103729</MmbId>
						</ClrSysMmbId>
						<Nm>US BANK NA</Nm>
						<PstlAdr>
							<Ctry>US</Ctry>
						</PstlAdr>
					</FinInstnId>
					<BrnchId>
						<Id>123103729</Id>
					</BrnchId>
				</CdtrAgt>
				<Cdtr>
					<Nm>Norco Inc.</Nm>
					<PstlAdr>
						<StrtNm>PO Box 35144</StrtNm>
						<PstCd>98124</PstCd>
						<TwnNm>Seattle</TwnNm>
						<CtrySubDvsn>WA</CtrySubDvsn>
						<Ctry>US</Ctry>
					</PstlAdr>
					<Id>
						<OrgId>
							<Othr>
								<Id>501017</Id>
							</Othr>
						</OrgId>
					</Id>
				</Cdtr>
				<CdtrAcct>
					<Id>
						<Othr>
							<Id>153300513063</Id>
						</Othr>
					</Id>
				</CdtrAcct>
				<RmtInf>
					<Strd>
						<RfrdDocInf>
							<Tp>
								<CdOrPrtry>
									<Cd>CINV</Cd>
								</CdOrPrtry>
								<Issr>Norco Inc.</Issr>
							</Tp>
							<Nb>36544433</Nb>
							<RltdDt>2022-12-13</RltdDt>
						</RfrdDocInf>
						<RfrdDocAmt>
							<DuePyblAmt Ccy="USD">10.55</DuePyblAmt>
						</RfrdDocAmt>
					</Strd>
					<Strd>
						<RfrdDocInf>
							<Tp>
								<CdOrPrtry>
									<Cd>CINV</Cd>
								</CdOrPrtry>
								<Issr>Norco Inc.</Issr>
							</Tp>
							<Nb>36579752</Nb>
							<RltdDt>2022-12-19</RltdDt>
						</RfrdDocInf>
						<RfrdDocAmt>
							<DuePyblAmt Ccy="USD">275.11</DuePyblAmt>
						</RfrdDocAmt>
					</Strd>
					<Strd>
						<RfrdDocInf>
							<Tp>
								<CdOrPrtry>
									<Cd>CINV</Cd>
								</CdOrPrtry>
								<Issr>Norco Inc.</Issr>
							</Tp>
							<Nb>ACH_011823_01</Nb>
							<RltdDt>2023-01-18</RltdDt>
						</RfrdDocInf>
						<RfrdDocAmt>
							<DuePyblAmt Ccy="USD">2350.25</DuePyblAmt>
						</RfrdDocAmt>
					</Strd>
					<Strd>
						<RfrdDocInf>
							<Tp>
								<CdOrPrtry>
									<Cd>CREN</Cd>
								</CdOrPrtry>
								<Issr>Norco Inc.</Issr>
							</Tp>
							<Nb>ACH_011823_02</Nb>
							<RltdDt>2023-01-18</RltdDt>
						</RfrdDocInf>
						<RfrdDocAmt>
							<DuePyblAmt Ccy="USD">-450.00</DuePyblAmt>
						</RfrdDocAmt>
					</Strd>
				</RmtInf>
			</CdtTrfTxInf>
		</PmtInf>
	</CstmrCdtTrfInitn>
</Document>)
