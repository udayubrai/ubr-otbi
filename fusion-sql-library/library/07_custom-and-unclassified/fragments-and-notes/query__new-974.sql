-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 974.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 <?xml version = '1.0' encoding = 'UTF-8'?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.03" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
	<CstmrCdtTrfInitn>
		<GrpHdr>
			<MsgId>20001</MsgId>
			<CreDtTm>2023-02-02T20:42:45</CreDtTm>
			<NbOfTxs>2</NbOfTxs>
			<CtrlSum>3650.45</CtrlSum>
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
			<PmtInfId>20001_21001</PmtInfId>
			<PmtMtd>CHK</PmtMtd>
			<NbOfTxs>2</NbOfTxs>
			<CtrlSum>3650.45</CtrlSum>
			<PmtTpInf/>
			<ReqdExctnDt>2023-02-02</ReqdExctnDt>
			<Dbtr>
				<Nm>Verdesian Life Sciences, U.S., LLC</Nm>
				<PstlAdr>
					<StrtNm>1001 Winstead Drive</StrtNm>
					<PstCd>27513</PstCd>
					<TwnNm>Cary</TwnNm>
					<CtrySubDvsn>WakeNC</CtrySubDvsn>
					<Ctry>US</Ctry>
				</PstlAdr>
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
					<InstrId>76</InstrId>
					<EndToEndId>4000002</EndToEndId>
				</PmtId>
				<Amt>
					<InstdAmt Ccy="USD">1150.45</InstdAmt>
				</Amt>
				<ChqInstr>
					<ChqNb>4000002</ChqNb>
				</ChqInstr>
				<Cdtr>
					<Nm>Norco Inc.</Nm>
					<PstlAdr>
						<PstCd>98124</PstCd>
						<TwnNm>Seattle</TwnNm>
						<CtrySubDvsn>WA</CtrySubDvsn>
						<Ctry>US</Ctry>
						<AdrLine>PO Box 35144</AdrLine>
					</PstlAdr>
					<Id>
						<OrgId>
							<Othr>
								<Id>501017</Id>
							</Othr>
						</OrgId>
					</Id>
				</Cdtr>
			</CdtTrfTxInf>
			<CdtTrfTxInf>
				<PmtId>
					<InstrId>77</InstrId>
					<EndToEndId>4000003</EndToEndId>
				</PmtId>
				<Amt>
					<InstdAmt Ccy="USD">2500.00</InstdAmt>
				</Amt>
				<ChqInstr>
					<ChqNb>4000003</ChqNb>
				</ChqInstr>
				<Cdtr>
					<Nm>ABC Polymer Industries LLC</Nm>
					<PstlAdr>
						<PstCd>35080</PstCd>
						<TwnNm>Helena</TwnNm>
						<CtrySubDvsn>AL</CtrySubDvsn>
						<Ctry>US</Ctry>
						<AdrLine>PO Box 580/545 Elm Street</AdrLine>
					</PstlAdr>
					<Id>
						<OrgId>
							<Othr>
								<Id>63-1127539</Id>
							</Othr>
						</OrgId>
					</Id>
				</Cdtr>
			</CdtTrfTxInf>
		</PmtInf>
	</CstmrCdtTrfInitn>
</Document>
