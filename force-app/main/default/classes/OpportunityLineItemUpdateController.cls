/* Author :Uday Kumar Karekallu
 *  Date   :22/Jan/2020
 *  Purpose:Update the Duration field on the Opportunity Products from Opportunity.
 */

public class OpportunityLineItemUpdateController {

	public static boolean validationCheck = true;
	public static boolean updateDurationCheck = true;
	public static boolean runOnce = true;
	public static boolean updateCustomflag = true;
	public static boolean updateTCVfromPLI = true;
	public static String OPPORTUNITYRECORDTYPE_PROVISION = 'Provision'; // Developername 
	public static String OPPORTUNITYRECORDTYPE_CREDITNOTE = 'Credit_note'; // Developername
	//method to validate the TCV value and Duration, shouldn't modified and required for Contract and Product Line

	public static Boolean Opportunity_BidGovernanceSignoffValidationCheck(Opportunity op, Account acc) {
		Decimal totalContractValue_TCV_Formula = NULL;
		
		totalContractValue_TCV_Formula = (op.SBQQ__PrimaryQuote__c == NULL ? op.Total_Contract_Value_TCV__c : op.Amount);
		
		if (totalContractValue_TCV_Formula == NULL) {
			return false;
		} else {
			if ((TotalContractValue_TCV_Formula > 1000000 && acc.Segment_Level2__c == 'SEL') ||
				(TotalContractValue_TCV_Formula > 1000000 && acc.Segment_Level2__c == 'B'  ) ||
				(TotalContractValue_TCV_Formula > 5000000 && acc.Segment_Level2__c == 'KA' )
			) {
				return false;
			}
		} // else closed	 
		return true;
	} // Opportunity_BidGovernanceSignoffValidationCheck Closed

	public static void validateDurationAndTCV(MAP < Id, Opportunity > oppyMap, MAP < Id, Opportunity > OldoppyMap) {
		String provisionId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(OpportunityLineItemUpdateController.OPPORTUNITYRECORDTYPE_PROVISION).getRecordTypeId();
		String creditnoteId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(OpportunityLineItemUpdateController.OPPORTUNITYRECORDTYPE_CREDITNOTE).getRecordTypeId();
		Set < Id > accountIds = new Set < Id > ();
		system.debug('Method: ValidationDurationAndTCV');
		validationCheck = false;
		MAP < Id, Decimal > OpportunityWithTCVTotal = new MAP < Id, Decimal > ();
		MAP < Id, Decimal > OpportunityWithDuration = new MAP < Id, Decimal > (); //Map holding Opportunity Id and Duration.
		String[] arrRectypes = System.Label.Oppy_Recordtypes_for_Duration_Validation.split(',');
		Map < Id, RecordType > recordTypeMap = new Map < Id, RecordType > ();
		List < OpportunityLineItem > OPLIslist = new List < OpportunityLineItem > ();
		Boolean fromdelete = false;

		for (RecordType rec: [Select Id from RecordType where DeveloperName IN: arrRectypes]) {
			recordTypeMap.put(rec.Id, rec);
		}

		//retrieving all Opportunity Line items to validate the TCV Value
		for (OpportunityLineItem opli: [Select Id, OpportunityId, TM_Forecast_Type__c, Product_TCV__c, Duration__c, IsDeleted FROM OpportunityLineItem
				WHERE Is_Not_Closed_opportunity__c = TRUE AND OpportunityId IN: oppyMap.keySet()
				AND Opportunity.RecordTypeId IN: recordTypeMap.keySet()
			]) {
			OPLIslist.add(opli);
			//OpportunityWithDuration.put(opli.OpportunityId, opli.Duration__c);//Map holding Opportunity Id and Duration.
			if (OpportunityWithTCVTotal.get(opli.OpportunityId) == NULL) {
				OpportunityWithTCVTotal.put(opli.OpportunityId, opli.Product_TCV__c);
			} else {
				OpportunityWithTCVTotal.put(opli.OpportunityId, OpportunityWithTCVTotal.get(opli.OpportunityId) + opli.Product_TCV__c);
			}
		}
		System.debug('OpportunityWithTCVTotal: ' + OpportunityWithTCVTotal);
		//List holds the Opportunty's primary quoteId                                
		List < Id > OptyPrimaryQuoteId = new List < Id > ();
		//Iterate through Trigger.New and add values to above List
		for (Opportunity op: oppyMap.values()) {

			if ((op.SBQQ__PrimaryQuote__c != OldoppyMap.get(op.Id).SBQQ__PrimaryQuote__c || op.Duration__c != OldoppyMap.get(op.Id).Duration__c) && op.SBQQ__PrimaryQuote__c != null) {
				OptyPrimaryQuoteId.add(op.SBQQ__PrimaryQuote__c);
			}
		}

		if (!OptyPrimaryQuoteId.isEmpty()) {
			for (SBQQ__Quote__c q: [Select Id, SBQQ__Opportunity2__c, SBQQ__SubscriptionTerm__c from SBQQ__Quote__c where id =: OptyPrimaryQuoteId]) {
				OpportunityWithDuration.put(q.SBQQ__Opportunity2__c, q.SBQQ__SubscriptionTerm__c); // add Opportunity Id and Quote duration to a map.
			}
		}
		//retrieving all Account records from the opporunity record(s)        
		for (Opportunity opp: oppyMap.values()) {
			accountIds.add(opp.AccountId);
		}
		Map < Id, Account > accountMap = new Map < Id, Account > ([SELECT Id, Segment_Level2__c FROM Account WHERE Id IN: accountIds]);
		//
		for (Opportunity op: oppyMap.values()) {

			if (recordTypeMap.ContainsKey(op.RecordTypeId) && op.Is_Not_Closed_opportunity__c) {

				if (op.SBQQ__PrimaryQuote__c != null && OpportunityWithDuration.containsKey(op.Id) && op.Duration__c != OpportunityWithDuration.get(op.Id)) { //Check for Opportunities with primary quote and duration of Opportuntiy and Optylines are different.
					op.Duration__c = OpportunityWithDuration.get(op.Id); //Update the Opportunity Duration to OpportunityLineItem Duration 
				}

				if ((OpportunityWithTCVTotal.get(op.Id) != null || op.ContractId != null) && (op.Duration__c == null || String.valueOf(op.Duration__c) == '' || String.isEmpty(String.valueOf(op.Duration__c)))) {
					if (op.SBQQ__PrimaryQuote__c == null) { //Opportunities without Primary quote i.e Opportunities not using salesforce cpq
						op.addError(System.Label.Duration_is_Mandatory); //Throwing error if Duration is null for Line Item and Contract
					}
				} else if ((String.valueOf(OldoppyMap.get(op.Id).Duration__c) == '' || OldoppyMap.get(op.Id).Duration__c == null) && (String.valueOf(op.Duration__c) != '' || op.Duration__c != null)) {
					break;
				} else if (OpportunityWithTCVTotal.get(op.Id) != null && oplisList.size() == op.No_Of_OPLIs__c && op.Total_TCV__c != op.Total_Contract_Value_TCV__c && (op.No_Of_OPLIs__c == OldoppyMap.get(op.id).No_Of_OPLIs__c)) {
					//if(op.SBQQ__PrimaryQuote__c == null || op.SBQQ__PrimaryQuote__c == OldoppyMap.get(op.Id).SBQQ__PrimaryQuote__c){//Opportunities without Primary quote i.e Opportunities not using salesforce cpq or Primary quote is not updated.
					if (op.SBQQ__PrimaryQuote__c == null) {
						op.addError(System.Label.Opportunity_TCV_should_not_be_modified + OpportunityWithTCVTotal.get(op.Id)); //Throwing error if TCV is different to Rollup of Product line items
					}
				} else if (OpportunityWithTCVTotal.get(op.Id) != null && (op.No_Of_OPLIs__c != OldoppyMap.get(op.id).No_Of_OPLIs__c) && op.Total_TCV__c != op.Total_Contract_Value_TCV__c) {
					system.debug('TCV value: ' + OpportunityWithTCVTotal.get(op.Id));
					op.Total_Contract_Value_TCV__c = OpportunityWithTCVTotal.get(op.Id);
				}
			} // if condition closed
			if (
				op.RecordTypeId != ProvisionId &&
				op.RecordTypeId != creditnoteId &&
				op.Bid_Governance_Sign_off__c == TRUE &&
				op.Total_Contract_Value_TCV__c != OldoppyMap.get(op.id).Total_Contract_Value_TCV__c
			) {
                 Account acc = accountMap.get(op.AccountId); 
                op.Bid_Governance_Sign_off__c = OpportunityLineItemUpdateController.Opportunity_BidGovernanceSignoffValidationCheck(op,acc);
			} // outer if closed 
			// BidGovernanceSignoff checkbox logic -- End
		} // for closed

	} // validateDurationAndTCV function Closed 

	public static void createBCMCase(MAP < Id, Opportunity > oppyMap, MAP < Id, Opportunity > OldoppyMap) {

		MAP < Id, Opportunity > filteredOppyMap = new MAP < Id, Opportunity > ();
		MAP < Id, List < Case >> caseMap = new MAP < Id, List < Case >> ();
		MAP < String, List < Contract >> ContractMap = new MAP < String, List < Contract >> ();
		Set < Id > ContractIds = new Set < Id > ();
		Set < String > OppyNumbers = new Set < String > ();

		String BCMCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('BCM_Implementation_Handling').getRecordTypeId();
		String BidIntelligenceCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Bid_Intelligence_Handling').getRecordTypeId();

		for (Opportunity Opp: oppyMap.values()) {
			if (opp.Non_standard_Economy_and_Pricing_case__c != null && opp.ContractId != null && opp.StageName == 'Closed Won' && OldoppyMap.get(opp.Id).StageName != 'Closed Won') {
				filteredOppyMap.put(opp.Id, opp);
				ContractIds.add(opp.ContractId);
				OppyNumbers.add(opp.Opportunity_Number__c);
			}
		}

		for (Case ca: [SELECT Id, Cancellation_Term_approval__c, Opportunity__c, Subject, RecordTypeId, General_Salesforce_Terms_Update__c, BusinessHoursId From Case
				WHERE(RecordTypeID =: BCMCaseRecordTypeId OR RecordTypeID =: BidIntelligenceCaseRecordTypeId)
				AND Opportunity__c IN: filteredOppyMap.keySet()
			]) {

			if (!caseMap.isEmpty()) {
				if (caseMap.containskey(ca.Opportunity__c) && caseMap.get(ca.Opportunity__c) != null) {
					List < Case > caseList = caseMap.get(ca.Opportunity__c);
					caseList.add(ca);
					caseMap.put(ca.Opportunity__c, caseList);
				}
			} else {
				caseMap.put(ca.Opportunity__c, new List < Case > {
					ca
				});
			}
		}

		for (Contract con: [SELECT Id, ContractNumber, SourceOpportunity__c FROM Contract
				WHERE ID IN: ContractIds
				AND SourceOpportunity__c IN: OppyNumbers
			]) {

			if (!ContractMap.isEmpty()) {
				if (ContractMap.containskey(con.SourceOpportunity__c) && caseMap.get(con.SourceOpportunity__c) != null) {
					List < Contract > contractList = ContractMap.get(con.SourceOpportunity__c);
					contractList.add(con);
					ContractMap.put(con.SourceOpportunity__c, contractList);
				}
			} else {
				ContractMap.put(con.SourceOpportunity__c, new List < Contract > {
					con
				});
			}
		}

		Map < Id, Case > MapOfBCMNewCases = new Map < Id, Case > ();

		for (Opportunity Opp: filteredOppyMap.values()) {

			if (!caseMap.isEmpty() && !ContractMap.isEmpty() && caseMap.get(opp.Id) != null && ContractMap.get(Opp.Opportunity_Number__c) != null) {
				for (Case c: caseMap.get(opp.Id)) {
					if (c.RecordTypeId == BCMCaseRecordTypeId && c.Subject == 'OPSI - Non-standard opsigelsesvarsel') {
						if (!MapOfBCMNewCases.isEmpty() && MapOfBCMNewCases.get(Opp.id) != Null) {
							MapOfBCMNewCases.remove(Opp.id);
						}
						system.debug('test entered');
						break;
					} else {
						if (c.RecordTypeId == BidIntelligenceCaseRecordTypeId && c.Cancellation_Term_approval__c == 'Yes' && c.General_Salesforce_Terms_Update__c == 'Yes') {
							Case BCMCase = new Case();
							BCMCase.Subject = 'OPSI - Non-standard opsigelsesvarsel';
							BCMCase.Opportunity__c = Opp.Id;
							BCMCase.AccountId = Opp.AccountId;
							BCMCase.BusinessHoursId = c.BusinessHoursId;
							BCMCase.Description = 'Der er godkendt Non standard opsigelsesvarsel, denne skal oprettes på OPSI i CU';
							BCMCase.Order_Handling_Pool2__c = 'BCM – Implementering';
							BCMCase.RecordTypeId = BCMCaseRecordTypeId;
							BCMCase.Status = 'New';
							//BCMCase.OwnerId = ; 
							//BCMCase.BusinessHoursId = c.BusinessHoursId;
							//BCMCase.Contract_No__c = ContractMap.get(Opp.Opportunity_Number__c).ContractNumber;
							//BCMCase.Subject = 'OPSI - Non-standard opsigelsesvarsel';
							MapOfBCMNewCases.put(Opp.id, BCMCase);
						}
					}

				}
			}

		}
		if (!MapOfBCMNewCases.isEmpty()) {
			Insert MapOfBCMNewCases.values();
		}
	}


	//method to update Duration and TCV value from opportunity to Contarct and Opportunity Line items
	public static void updateDurationfromOpportunity(MAP < Id, Opportunity > NewoppyMap, MAP < Id, Opportunity > OldoppyMap) {
		system.debug('Method: updateDurationfromOpportunity');
		updateDurationCheck = false;
		updateCustomflag = false;
		runOnce = false;

		List < OpportunityLineItem > updateOPLIs = new List < OpportunityLineItem > ();
		List < Contract > updateCont = new List < Contract > ();
		List < Contract > ContractListforUpdate = new List < Contract > ();
		Contract c = new Contract();

		MAP < Id, List < OpportunityLineItem >> OppyLineItems = new MAP < Id, List < OpportunityLineItem >> ();
		MAP < Id, Contract > MapofContracts = new MAP < Id, Contract > ();
		MAP < Id, Id > ContractNOppyIds = new MAP < Id, Id > ();
		List < OpportunityLineItem > opls = new List < OpportunityLineItem > ();

		//getting all the OPLis to updtae the Duration if not equal to Oppy based on condition
		for (OpportunityLineItem opli: [Select id, OpportunityId, Opportunity.Duration__c, Duration__c, Is_New_Line_Profit__c, Is_Duration_UserDefined__c
				FROM OpportunityLineItem
				WHERE OpportunityId IN: NewoppyMap.keySet() AND Opportunity_Status__c NOT IN('Closed Won', 'Closed Lost', 'Order Processed')
				AND Opportunity.Is_Not_Closed_opportunity__c = TRUE
			]) {

			if (!OppyLineItems.containsKey(opli.OpportunityId)) {
				OppyLineItems.put(opli.OpportunityId, new List < OpportunityLineItem > {
					opli
				});
			} else {
				OppyLineItems.get(opli.OpportunityId).add(opli);
			}
		}


		//update line item if it is modified when opportunity was closed earlier and updating now with different status
		if (!OppyLineItems.isEmpty()) {
			for (Opportunity op: NewoppyMap.values()) {
				if (OppyLineItems.Containskey(op.Id)) {
					for (OpportunityLineItem opli: OppyLineItems.get(op.Id)) {

						if (opli.Duration__c == NULL || opli.Duration__c == 0 || String.valueOf(opli.Duration__c) == '') {
							opli.Duration__c = op.Duration__c;
							opli.Is_New_Line_Profit__c = true;
							updateOPLIs.add(opli);
						} else if (!opli.Is_Duration_UserDefined__c && op.SBQQ__PrimaryQuote__c == null && op.Duration__c != OldoppyMap.get(op.id).Duration__c && (op.Duration__c != opli.Duration__c)) {
							opli.Duration__c = op.Duration__c;
							opli.Is_New_Line_Profit__c = true;
							updateOPLIs.add(opli);
						}
					}
				}
			}
		}

		UtilityController.UpdateSObjectRecords(updateOPLIs, 'Updating OPLIs for Duration', false);

		//getting all the Contracts to updtae the Duration if not equal to Oppy based on condition
		for (Opportunity op: NewoppyMap.values()) {
			if (op.Is_Not_Closed_opportunity__c && (op.StageName != 'Closed Won' || op.StageName != 'Closed Lost' || op.StageName != 'Order Processed')) {
				ContractNOppyIds.put(op.ContractId, op.id);
			}
		}

		for (Contract con: [Select Id, ContractTerm, Is_Update_from_Opportunity__c, Total_Contract_Value__c, Evergreen__c from Contract WHERE Id IN: ContractNOppyIds.keyset()]) {
			MapofContracts.put(ContractNOppyIds.get(con.Id), con);
		}


		//Querying Opportunity to get updated TCV value for non CPQ quotes i.e. for those where primary Quote is not populated.
		if (!MapofContracts.isEmpty()) {
			for (Opportunity op: [Select Id, Total_Contract_Value_TCV__c, Duration__c, Is_Not_Closed_opportunity__c, SBQQ__PrimaryQuote__c, TCV__c FROM Opportunity Where ID IN: NewoppyMap.keySet()]) {
				if (op.Is_Not_Closed_opportunity__c) {
					c = new Contract();
					//updating the Duration and TCV value on Contract
					if (op.SBQQ__PrimaryQuote__c == null && (MapofContracts.get(op.Id) != null) && ((op.Duration__c != null && MapofContracts.get(op.Id).ContractTerm != op.Duration__c) || (MapofContracts.get(op.Id).Total_Contract_Value__c != op.Total_Contract_Value_TCV__c))) {
						c = MapofContracts.get(op.Id);
						if (!c.Evergreen__c) {
							c.ContractTerm = Integer.valueOf(op.Duration__c);
						}
						c.Is_Update_from_Opportunity__c = TRUE;
						c.Total_Contract_Value__c = op.TCV__c;
						ContractListforUpdate.add(c);
					}
				}
			}
		}

		UtilityController.UpdateSObjectRecords(ContractListforUpdate, 'Updating Contracts for Duration and TCV', false);

	}

	//method to update Duration flag if Duration is manually entered at Opportunity Product level
	public static void udpateCustomDurationflag(MAP < Id, OpportunityLineItem > NewoppyLIMap, MAP < Id, OpportunityLineItem > OldoppyLIMap) {

		updateCustomflag = false;

		SET < ID > OppyIds = new SET < ID > ();

		for (OpportunityLineItem opli: NewoppyLIMap.Values()) {
			OppyIds.add(opli.OpportunityId);
		}

		Map < Id, Opportunity > OppyMap = new Map < Id, Opportunity > ();

		for (Opportunity opp: [Select Id, Duration__c from Opportunity where ID IN: OppyIds]) {
			OppyMap.put(opp.Id, opp);
		}

		List < OpportunityLineItem > OPLIsList = new List < OpportunityLineItem > ();

		for (OpportunityLineItem opli: NewoppyLIMap.Values()) {

			if (opli.Is_Not_Closed_opportunity__c && (opli.Opportunity_Status__c != 'Closed Won' || opli.Opportunity_Status__c != 'Closed Lost' || opli.Opportunity_Status__c != 'Order Processed') && (!opli.Is_Duration_UserDefined__c) && OldoppyLIMap.get(opli.Id).Duration__c != opli.Duration__c) {
				opli.Is_Duration_UserDefined__c = true;
			} else if (opli.Is_Not_Closed_opportunity__c && (opli.Opportunity_Status__c != 'Closed Won' || opli.Opportunity_Status__c != 'Closed Lost' || opli.Opportunity_Status__c != 'Order Processed') && !opli.Is_Duration_UserDefined__c && OldoppyLIMap.get(opli.Id).Is_Duration_UserDefined__c) {
				opli.Duration__c = OppyMap.get(opli.OpportunityId).Duration__c;
			}
		}
	}

	//method to Insert Duration value from opportunity to Opportunity Line items if there is no manual entery
	public static void insertDurationfromOpportunity(List < OpportunityLineItem > oppyLineitemslist) {

		Map < Id, RecordType > recordTypeMap = new Map < Id, RecordType > ();
		String[] arrRectypes = System.Label.Oppy_Recordtypes_for_Duration_Validation.split(',');
		MAP < Id, Opportunity > oppyMap = new MAP < Id, Opportunity > ();
		List < OpportunityLineItem > updateOPLIs = new List < OpportunityLineItem > ();
		MAP < Id, List < OpportunityLineItem >> OppyLineItems = new MAP < Id, List < OpportunityLineItem >> ();

		for (RecordType rec: [Select id from RecordType where DeveloperName IN: arrRectypes]) {
			recordTypeMap.put(rec.Id, rec);
		}

		for (OpportunityLineItem opli: oppyLineitemslist) {
			List < OpportunityLineItem > opls = new List < OpportunityLineItem > ();

			if (opli.Is_Not_Closed_opportunity__c && (opli.Opportunity_Status__c != 'Closed Won' || opli.Opportunity_Status__c != 'Closed Lost' || opli.Opportunity_Status__c != 'Order Processed')) {
				if (!OppyLineItems.containsKey(opli.OpportunityId)) {
					opls.add(opli);
					OppyLineItems.put(opli.OpportunityId, opls);
				} else {
					opls = OppyLineItems.get(opli.OpportunityId);
					opls.add(opli);
					OppyLineItems.put(opli.OpportunityId, opls);
				}
			}
		}

		for (Opportunity Opp: [Select id, Duration__c, RecordTypeId, SBQQ__PrimaryQuote__c FROM Opportunity WHERE Is_Not_Closed_opportunity__c = TRUE AND Id IN: OppyLineItems.keySet()]) {
			oppyMap.put(Opp.id, Opp);
		}

		if (!oppyMap.isEmpty()) {

			for (Opportunity op: oppyMap.values()) {

				for (OpportunityLineItem opli: OppyLineItems.get(op.Id)) {

					if (recordTypeMap.ContainsKey(op.RecordTypeId) && op.SBQQ__PrimaryQuote__c == NULL && (op.Duration__c == NULL || op.Duration__c == 0 || String.valueOf(op.Duration__c) == '')) {
						opli.addError(System.Label.Duration_is_Mandatory_for_Product_creation);
					} else if (!opli.Is_Duration_UserDefined__c && recordTypeMap.ContainsKey(op.RecordTypeId) && (opli.Duration__c == NULL || opli.Duration__c == 0 || String.valueOf(opli.Duration__c) == '')) {
						opli.Duration__c = op.Duration__c;
						opli.Is_New_Line_Profit__c = true;
					} else if (recordTypeMap.ContainsKey(op.RecordTypeId) && !opli.Is_Duration_UserDefined__c && opli.Duration__c != op.Duration__c) {
						opli.Is_Duration_UserDefined__c = true;
						opli.Is_New_Line_Profit__c = true;
					}
				}
			}
		}
	}

	//method to update TCV value after SUM of all Opportunity Products Product TCV to Opportunity and Contract
	public static void updateTCVfromOpportunityProduct(MAP < Id, OpportunityLineItem > oppyLineitemsMap) {
        String provisionId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(OpportunityLineItemUpdateController.OPPORTUNITYRECORDTYPE_PROVISION).getRecordTypeId();
        String creditnoteId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(OpportunityLineItemUpdateController.OPPORTUNITYRECORDTYPE_CREDITNOTE).getRecordTypeId();
        Set < Id > accountIds = new Set < Id > ();
		updateTCVfromPLI = false;
		MAP < Id, Opportunity > oppyMap = new MAP < Id, Opportunity > ();
		Contract c = new Contract();
		SET < Opportunity > updateOPPYs = new SET < Opportunity > ();
		MAP < Id, List < OpportunityLineItem >> OppyLineItems = new MAP < Id, List < OpportunityLineItem >> ();
		SET < Contract > ContractListforUpdate = new SET < Contract > ();
		MAP < Id, Id > ContractIds = new MAP < Id, Id > ();
		MAP < Id, Contract > MapofContracts = new MAP < Id, Contract > ();
		Decimal SUMofTCV = 0.0;
		Set < Id > OppyIds = new Set < Id > ();

		for (OpportunityLineItem opli: [Select id, OpportunityId FROM OpportunityLineItem
				WHERE Id IN: oppyLineitemsMap.keySet() AND Opportunity_Status__c NOT IN('Closed Won', 'Closed Lost', 'Order Processed')
				AND Is_Not_Closed_opportunity__c = TRUE
			]) {
			OppyIds.add(opli.OpportunityId);
		}
		if (!OppyIds.isEmpty()) {
			//query to get all the line items associated opportuntiy for calculation
			for (OpportunityLineItem opli: [Select id, OpportunityId, Product_TCV__c, Duration__c, OpportunityLineTCV__c FROM OpportunityLineItem where OpportunityId IN: OppyIds]) {
				List < OpportunityLineItem > opls = new List < OpportunityLineItem > ();
				if (!OppyLineItems.containsKey(opli.OpportunityId)) {
					opls.add(opli);
					OppyLineItems.put(opli.OpportunityId, opls);
				} else {
					opls = OppyLineItems.get(opli.OpportunityId);
					opls.add(opli);
					OppyLineItems.put(opli.OpportunityId, opls);
				}

			}
			for (Opportunity Opp: [Select id, Total_Contract_Value_TCV__c,Bid_Governance_Sign_off__c,recordtypeId,AccountId,SBQQ__PrimaryQuote__c, ContractId, Duration__c 
                                   FROM Opportunity 
					               WHERE Is_Not_Closed_opportunity__c = TRUE AND 
                                   Id IN: OppyLineItems.keySet()]) {				
				oppyMap.put(Opp.id, Opp);
			}
            for (Opportunity opp: oppyMap.values()) {
			 accountIds.add(opp.AccountId);
		   }
		   Map < Id, Account > accountMap = new Map < Id, Account > ([SELECT Id, Segment_Level2__c FROM Account WHERE Id IN: accountIds]); 
			for (Opportunity op: oppyMap.values()) {
				ContractIds.put(op.ContractId, op.id);
			}

			for (Contract con: [Select id, Total_Contract_Value__c, ContractTerm, Is_Update_from_Opportunity__c from Contract WHERE Id IN: ContractIds.keyset()]) {
				MapofContracts.put(ContractIds.get(con.Id), con);
			}

			//Calculating sum of TCV and updating to Oppy and Contract     
			for (Opportunity op: oppyMap.values()) {

				for (OpportunityLineItem oplis: OppyLineItems.get(op.Id)) {
					//SUMofTCV = SUMofTCV + oplis.Product_TCV__c;
					SUMofTCV = SUMofTCV + oplis.OpportunityLineTCV__c;
				}
				op.Total_Contract_Value_TCV__c  = SUMofTCV;
                if ( op.RecordTypeId != ProvisionId && op.RecordTypeId != creditnoteId && op.Bid_Governance_Sign_off__c == TRUE ) 
			    {
                  
                 Account acc = accountMap.get(op.AccountId); 
                op.Bid_Governance_Sign_off__c = OpportunityLineItemUpdateController.Opportunity_BidGovernanceSignoffValidationCheck(op,acc);
               }
				updateOPPYs.add(op);
 
				if (MapofContracts.get(op.Id) != null) {
					c = new Contract();
					c = MapofContracts.get(op.Id);
					c.Total_Contract_Value__c = SUMofTCV;
					c.Is_Update_from_Opportunity__c = TRUE;
					ContractListforUpdate.add(c);
				}

			}
		}

		List < Opportunity > oppys = new List < Opportunity > ();
		oppys.addAll(updateOPPYs);

		List < Contract > Contracts = new List < Contract > ();
		Contracts.addAll(ContractListforUpdate);

		Update oppys;
		Update Contracts;

	}

	//Method to stop the deletion on Opportunity line item when Opportunity is Closed Won or Closed Lost
	public static void OpportunityStatusCheckOnDelete(Map < Id, OpportunityLineItem > oppyLineitemsMap) {
		for (OpportunityLineItem opli: [Select Id, Opportunity.StageName From OpportunityLineItem Where Id IN: oppyLineitemsMap.keySet()]) {
			if (opli.Opportunity.StageName == 'Closed Won' || opli.Opportunity.StageName == 'Closed Lost' || opli.Opportunity.StageName == 'Order Processed') {
				oppyLineitemsMap.get(opli.Id).addError(Label.OpportunityLineItemDeleteOnClosedOpportunity);
			}
		}

	}
}