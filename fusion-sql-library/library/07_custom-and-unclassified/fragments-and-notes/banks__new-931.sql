-- ============================================================
-- REPORT  : Banks (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 931.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xml version="1.0"?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.03" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
	<CstmrCdtTrfInitn>
		<GrpHdr>
			<MsgId>7001</MsgId>
			<CreDtTm>2023-01-23T16:32:58</CreDtTm>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>1015.79</CtrlSum>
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
			<PmtInfId>7001_6001</PmtInfId>
			<PmtMtd>TRF</PmtMtd>
			<NbOfTxs>1</NbOfTxs>
			<CtrlSum>1015.79</CtrlSum>
			<PmtTpInf>
				<SvcLvl>
					<Cd>URGP</Cd>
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
					<InstrId>14</InstrId>
					<EndToEndId>3000003</EndToEndId>
				</PmtId>
				<Amt>
					<InstdAmt Ccy="USD">1015.79</InstdAmt>
				</Amt>
				<IntrmyAgt1>
					<FinInstnId>
						<BIC>123</BIC>
					</FinInstnId>
					<FinInstnId>
						<PstlAdr>
							<Ctry>US</Ctry>
						</PstlAdr>
					</FinInstnId>
				</IntrmyAgt1>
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
			</CdtTrfTxInf>
		</PmtInf>
	</CstmrCdtTrfInitn>
</Document>