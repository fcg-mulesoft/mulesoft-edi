%dw 2.0
output application/json
var filteredRecords =
    vars.invoiceData.value
        filter ((item) ->
            (item.date_last_modified as DateTime) >= vars.httpOperation.queryParams.lastModified
        )
var invoiceItems =
    filteredRecords groupBy ($.invoice_no ++ "_" ++ $.order_no)
 
---
invoiceItems pluck ((items, invoiceNo) -> {
	b2bMessage: {
		header: {
            senderId: Mule::p('fcg.edi_id'),
			receiverId: if(Mule::p('mule.env')!= "prod") (((items[0].TP_edi_isa05_id default "") as String) ++ "T") else ((items[0].TP_edi_isa05_id default "") as String),
			fcgOrderNo: items[0].order_no,
			invoiceNumber: items[0].BIG02_InvNo,
			invoiceDate: items[0].BIG01_InvDate,
			purchaseOrderNumber: items[0].BIG04_PurchaseOrderNo,
			purchaseOrderDate: items[0].BIG03_OrderDate,
			transactionTypeCode: items[0].BIG07_TransTypeCode,
			// ADDED (Vistra) - BIG08 invoice type ("00")
			invoiceTypeCode: items[0].BIG08_InvoiceType,
			// ADDED (Apex) - CUR02 (CUR01 "BY" set in APM)
			currencyCode: items[0].CUR02_CurrencyCode,
			// ADDED - CUR01 from the view (optional; APM currently uses the constant "BY")
			currencyEntityCode: items[0].CUR01_EntityIdCode,
			// ADDED (Apex) - REF02 values (qualifiers BM / CO / IA set in APM)
			billOfLadingNumber: items[0].REF_BM_BillOfLading,
			customerOrderNumber: items[0].REF02_CO_Value,
			vendorNumber: items[0].REF_IA_InternalVendorNo,
			// ADDED - REF01 qualifiers from the view (optional; APM currently uses constants)
			billOfLadingQualifier: items[0].REF01_BM_Qual,
			customerOrderQualifier: items[0].REF01_CO_Qual,
			vendorNumberQualifier: items[0].REF01_IA_Qual,
			references: [{
				qualifier: "PO",
				referenceNumber: items[0].REF_PO_Value
			},
 
                {
				qualifier: "PK",
				referenceNumber: items[0].REF_PK_Value
			},
 
                {
				qualifier: "ZZ",
				referenceNumber: (if (items[0].N104_SF_ID != null) (items[0].N104_SF_ID as String) else null)
			}] filter ($.referenceNumber != null),
			// Vantage parties only (VN / BY / ST / SF) - unchanged, so the Vantage output stays the same
			partyInformation: [{
				qualifier: items[0].N101_VN_Qual,
				name: items[0].N102_VN_Name,
				idQualifier: items[0].N103_VN_Qual,
				idCode: (if (items[0].N104_VN_ID != null) (items[0].N104_VN_ID as String) else null),
				address1: items[0].N301_VN_Addr,
				city: items[0].N401_VN_City,
				state: items[0].N402_VN_State,
				country: "US",
				zipCode: items[0].N403_VN_postal_code
			},
 
                {
				qualifier: items[0].N101_BY_Qual,
				name: items[0].N102_BY_Name,
				idQualifier: items[0].N103_BY_Qual,
				idCode: (if (items[0].N104_BY_ID != null) (items[0].N104_BY_ID as String) else null),
				address1: items[0].N301_BY_Addr,
				city: items[0].N401_BY_City,
				state: items[0].N402_BY_State,
				country: "US",
				zipCode: items[0].N403_BY_postal_code
			},
 
                {
				qualifier: items[0].N101_ST_Qual,
				name: items[0].N102_ST_Name,
				idQualifier: items[0].N103_ST_Qual,
				idCode: (if (items[0].N104_ST_ID != null) (items[0].N104_ST_ID as String) else null),
				address1: items[0].N301_ST_Addr,
				city: items[0].N401_ST_City,
				state: items[0].N402_ST_State,
				country: "US",
				zipCode: items[0].N403_ST_postal_code
 
			},
 
                {
				qualifier: items[0].N101_SF_Qual,
				name: items[0].N102_SF_Name,
				idQualifier: items[0].N103_SF_Qual,
				idCode: (if (items[0].N104_SF_ID != null) (items[0].N104_SF_ID as String) else null),
				address1: items[0].N301_SF_Addr,
				city: items[0].N401_SF_City,
				state: items[0].N402_SF_State,
				country: "US",
				zipCode: items[0].N403_SF_postal_code
 
			}] filter ($.qualifier != null),
			// ADDED (Magnatex) - ST N302 second address line. Kept outside partyInformation because
			// the Vantage EDI map writes N302 from partyInformation.address2 (would change Vantage output)
			shipToAddress2: items[0].N302_ST_Addr2,
			// CHANGED - BT / SO / FR / RI moved out of partyInformation into their own list,
			// so Vantage invoices do not get extra N1 loops
			additionalParties: [
                // ADDED (Magnatex) - N1*BT loop
                {
				qualifier: items[0].N101_BT_Qual,
				name: items[0].N102_BT_Name,
				idQualifier: items[0].N103_BT_Qual,
				idCode: (if (items[0].N104_BT_ID != null) (items[0].N104_BT_ID as String) else null),
				address1: items[0].N301_BT_Addr,
				// ADDED - N302 second address line
				address2: items[0].N302_BT_Addr2,
				city: items[0].N401_BT_City,
				state: items[0].N402_BT_State,
				country: "US",
				zipCode: items[0].N403_BT_postal_code
			},
                // ADDED (Magnatex) - N1*SO loop
                {
				qualifier: items[0].N101_SO_Qual,
				name: items[0].N102_SO_Name,
				idQualifier: items[0].N103_SO_Qual,
				idCode: (if (items[0].N104_SO_ID != null) (items[0].N104_SO_ID as String) else null),
				address1: items[0].N301_SO_Addr,
				// ADDED - N302 second address line
				address2: items[0].N302_SO_Addr2,
				city: items[0].N401_SO_City,
				state: items[0].N402_SO_State,
				country: "US",
				zipCode: items[0].N403_SO_postal_code
			},
                // ADDED (Magnatex) - N1*FR loop
                {
				qualifier: items[0].N101_FR_Qual,
				name: items[0].N102_FR_Name,
				idQualifier: items[0].N103_FR_Qual,
				idCode: (if (items[0].N104_FR_ID != null) (items[0].N104_FR_ID as String) else null),
				address1: items[0].N301_FR_Addr,
				city: items[0].N401_FR_City,
				state: items[0].N402_FR_State,
				country: "US",
				zipCode: items[0].N403_FR_postal_code
			},
                // ADDED (Magnatex) - N1*RI loop
                {
				qualifier: items[0].N101_RI_Qual,
				name: items[0].N102_RI_Name,
				idQualifier: items[0].N103_RI_Qual,
				idCode: (if (items[0].N104_RI_ID != null) (items[0].N104_RI_ID as String) else null),
				address1: items[0].N301_RI_Addr,
				city: items[0].N401_RI_City,
				state: items[0].N402_RI_State,
				country: "US",
				zipCode: items[0].N403_RI_postal_code,
				// ADDED (Magnatex) - REF02 inside the N1*RI loop (REF01 "BAA" set in APM)
				reference: items[0].REF_BAA_Value,
				// ADDED - REF01 from the view (optional; APM currently uses the constant "BAA")
				referenceQualifier: items[0].REF01_BAA_Qual
			}]
			// CHANGED - also drop a party with no name and no ID (the view sends FR with only N101/N103,
			// which would give an invalid N1*FR**92)
			filter ($.qualifier != null and ($.name != null or $.idCode != null)),
			// ADDED (Apex) - ITD
			terms: {
				typeCode: items[0].ITD01_TermsTypeCode,
				basisDateCode: items[0].ITD02_TermsBasisDateCode,
				discountPercent: items[0].ITD03_TermsDiscountPercent,
				discountDueDate: items[0].ITD04_TermsDiscountDueDate,
				discountDaysDue: items[0].ITD05_TermsDiscountDaysDue,
				netDueDate: items[0].ITD06_TermsNetDueDate,
				netDays: items[0].ITD07_TermsNetDays,
				discountAmount: items[0].ITD08_TermsDiscountAmount,
				description: items[0].ITD12_TermsDescription
			},
			dates: [{
				dateQualifier: items[0].DTM01_Qual,
				date: items[0].DTM02_ShipDate
			}] filter ($.dateQualifier != null and $.date != null),
			// ADDED (Vistra) - DTM*003 invoice date. Own list so Vantage does not get an extra DTM
			additionalDates: [{
				dateQualifier: items[0].DTM01_InvDate_Qual,
				date: items[0].DTM02_InvoiceDate
			}] filter ($.dateQualifier != null and $.date != null)
		},
		detail: {
			lineItems: items map (item) -> {
				lineNo: item.IT101_LineID default "",
				lineNoPadded : item.PO1_01_LineID_Padded default "",
				qtyInvoiced: item.IT102_Qty default 0,
				uom: item.IT103_UOM default "",
				unitPrice: item.IT104_Price default 0,
				basisCode: item.IT105_Basis default "",
				productIds: [{
					qualifier: item.IT106_CustPartQual,
					id: item.IT107_CustPart
				},
 
                    {
					qualifier: item.IT108_VendPartQual,
					id: item.IT109_VendPart
				},
 
                    // CHANGED - UPC moved to IT112 / IT113 in the updated view
                    {
					qualifier: item.IT112_UPCQual,
					id: item.IT113_UPC_Fallback
				}] filter ($.qualifier != null and $.id != null),
				// CHANGED - VP buyer part moved out of productIds into its own list,
				// so Vantage invoices do not get an extra IT1 ID pair
				additionalProductIds: [
                    // ADDED (Magnatex) - IT1 VP buyer part
                    {
					qualifier: item.IT110_BuyerPartQual,
					id: item.IT111_BuyerPart
				}] filter ($.qualifier != null and $.id != null),
				// ADDED (Magnatex) - PAM05 extended line amount (PAM04 "1" set in APM)
				extendedAmount: item.PAM05_ExtendedLineAmount,
				// ADDED - PAM04 from the view (optional; APM currently uses the constant "1")
				extendedAmountQualifier: item.PAM04_AmountQualifier,
				pricing: {
					priceCode: item.CTP02_PriceCode,
					unitPrice: item.CTP03_UnitPrice,
					quantity: item.CTP04_Qty,
					uom: item.CTP05_UOM
				},
				productDescription: [{
					descriptionType: item.PID01_Type,
					// ADDED (Apex) - PID02 "08" (Apex needs PID*F*08)
					processCharacteristicCode: item.PID02_ProcessChar,
					description: item.PID05_Description
				}] filter ($.description != null)
			}
		},
		summary: {
			// CHANGED - field renamed in the updated view (was TDS01_TotalAmountNoDecimal)
			totalAmount: items[0].TDS01_TotalAmountImpliedCents,
			// ADDED (Apex) - TDS02
			subtotalAmount: items[0].TDS02_TaxSubtotalImpliedCents,
			// ADDED (Apex) - CAD
			carrier: {
				transportMethodCode: items[0].CAD01_TransMethodCode,
				routing: items[0].CAD05_Routing
			},
			// ADDED (Magnatex) - AMT02 total amount with decimals (AMT01 "1" / "N" / "BAP" set in APM)
			totalAmountDecimal: items[0].AMT02_TotalAmountDecimal,
			// ADDED - AMT01 from the view (optional; APM currently uses constants)
			totalAmountQualifier: items[0].AMT01_TotalAmountQual,
			// ADDED (Apex) - SAC05 / SAC15 freight (SAC01 "C", SAC02 "D240" set in APM)
			freightCharge: {
				amount: items[0].SAC05_FreightCharge,
				description: items[0].SAC15_FreightDescription,
				// ADDED - SAC01 / SAC02 from the view (optional; APM currently uses constants)
				indicator: items[0].SAC01_AllowanceChargeIndicator,
				code: items[0].SAC02_FreightChargeCode
			},
			// ADDED (Magnatex) - SAC05 / SAC15 tax + TXI02 (SAC01 "C", SAC02 "H850", TXI01 "TX" set in APM)
			taxCharge: {
				amount: items[0].SAC05_TaxCharge,
				description: items[0].SAC15_TaxDescription,
				taxAmount: items[0].TXI02_TaxAmount,
				// ADDED - SAC01 / SAC02 / TXI01 from the view (optional; APM currently uses constants.
				// Note: the view sends TXI01 "ZZ" (Vistra sample uses ZZ, EM sample uses TX))
				indicator: items[0].SAC01_AllowanceChargeIndicator,
				code: items[0].SAC02_TaxChargeCode,
				taxType: items[0].TXI01_TaxType
			},
			// ADDED (Apex) - ISS
			shipmentSummary: {
				quantity: items[0].ISS01_Quantity,
				uom: items[0].ISS02_UnitOfMeasure
			},
			totalLineItems: sizeOf(items)
		}
	}
})