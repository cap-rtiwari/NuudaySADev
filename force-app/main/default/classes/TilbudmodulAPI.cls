/**********************************************************************************************************************
 * @author Pradnya Sabnis
 * @date 22-Sept-2015
 * @description - This class includes all the web services written for Tilbudmodul(TM)
 * <B>Sprint:</B>Wave 1</BR>
 * <B>History</B><BR/>
 * <TABLE border="1" cellpadding="4">
 * <TR><TD>VERSION</TD><TD>AUTHOR</TD><TD>DATE</TD><TD>RELEASE/REQUIREMENT</TD></TR>
 * <TR><TD>1.0</TD><TD>Pradnya Sabnis</TD><TD>22-Sept-2015</TD><TD></TD></TR>
 * </TABLE>
 **********************************************************************************************************************/
global class TilbudmodulAPI 
{	
	public static Map<String,PricebookEntry> mPriceBookEntryByProductNumber = new map<String,PricebookEntry>();
	
	global class TMQuote {
		WebService String opportunityNumber;
		WebService String quoteId;            
		WebService List< TMProduct> productList;
	}
	
	global class TMProduct {
		WebService String productNumber;
	    WebService Double quantity;
	    WebService Double unitPrice;
	    WebService Double recurringCharge;
	    WebService String tmForecastType;
	    WebService String productAccount;//Not in use
	    WebService String productAccountDescription;//Not in use
	    webservice String description;
    }
    
    global class APIResponse {
    	WebService String errorCode;
    	WebService String message;
    	WebService Boolean isSuccess;
    }
    
    /***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : 
    * @return : APIResponse
    * @description : This method populate TMQuote Id on Opportunity and create Opportunity line item for each product received from TM
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	WebService static APIResponse updateOpportunity(TMQuote tmquote) 
	{
		APIResponse response = new APIResponse();
		ProcessTransaction__c processtran = new ProcessTransaction__c();
		processtran.Request_Details__c = ProcessTransactionHandler.getFormattedTMQuoteRequest(tmquote);
		processtran.Process__c = 'Salesforce TM Integration';
		if(tmquote != null && String.isNotBlank(tmquote.opportunityNumber)){
			if(String.isNotBlank(tmquote.quoteId)){
				//Validate productList in TMQuote request data
				//Pradnya : 29-Oct-2015 - Release - Wave 1a - Defect #19701 - Leave the prisberegning blank - commented below IF clause
				//if(tmquote.productList != null && !tmquote.productList.isEmpty()){
					if((tmquote.productList == null || tmquote.productList.isEmpty()) || 
					(tmquote.productList != null && !tmquote.productList.isEmpty() && isValidTMProductList(tmquote.productList)))
					{
						//Fetch existing opportunity & opportunity line item 
						List<Opportunity> lExisitngOpportunity = fetchOpportunityWithLineItem(tmquote.opportunityNumber);
						String errMsg = '';
						if(!lExisitngOpportunity.isEmpty()){
							Opportunity existingOpportunity = lExisitngOpportunity[0];
								if(existingOpportunity.HasOpportunityLineItem){
							  		errMsg = deleteExistingOppLineItem(existingOpportunity.OpportunityLineItems);
								}
								if(String.isBlank(errMsg)){
									errMsg = populateTMQuoteDetails(existingOpportunity, tmquote.quoteId);
									if(String.isBlank(errMsg)){
										errMsg = createNewOppLineItem(tmquote.productList,existingOpportunity.Id);
										if(String.isBlank(errMsg)){
											processtran.IsSuccessTransaction__c = true;
											processtran.Status_Code__c = StatusCodeConstants.SUCCESS_TM_QUOTE_UPDATE_IN_SF;
											processtran.Success_Message__c = Label.Success_UpdateTMQuoteDetails;
											response = createAPIResponse(StatusCodeConstants.SUCCESS_TM_QUOTE_UPDATE_IN_SF ,Label.Success_UpdateTMQuoteDetails,  true);
										}else{
											processtran.Error_Message__c = errMsg;
											processtran.Status_Code__c = StatusCodeConstants.DML_ERROR_OPPLINEITEM_INSERT;
											processtran.Solution__c = Label.Sol_InsertOppLineItem;
											response = createAPIResponse(StatusCodeConstants.DML_ERROR_OPPLINEITEM_INSERT, Label.Err_InsertOppLineItem,  false);
										}
									}else{
										processtran.Error_Message__c = errMsg;
										processtran.Status_Code__c = StatusCodeConstants.DML_ERROR_OPP_UPDATE;
										processtran.Solution__c = Label.Sol_UpdateOpportunity;
										response = createAPIResponse(StatusCodeConstants.DML_ERROR_OPP_UPDATE, Label.Err_UpdateOpportunity,  false);
									}
								}else{
									processtran.Error_Message__c = errMsg;
									processtran.Status_Code__c = StatusCodeConstants.DML_ERROR_OPPLINEITEM_DELETE;
									processtran.Solution__c = Label.Sol_DeleteOppLineItem;
									response = createAPIResponse(StatusCodeConstants.DML_ERROR_OPPLINEITEM_DELETE, Label.Err_DeleteOppLineItem,  false);
								}
						}else{
							processtran.Error_Message__c = Label.Err_NoOpportunityExist;
							processtran.Status_Code__c = StatusCodeConstants.OPP_RECORD_NOT_FOUND;
							processtran.Solution__c = Label.Sol_NoOpportunityExist;
							response = createAPIResponse(StatusCodeConstants.OPP_RECORD_NOT_FOUND, Label.Err_NoOpportunityExist,  false);
	  					}
					}else{
						processtran.Error_Message__c = Label.Err_InvalidProductList;
						processtran.Status_Code__c = StatusCodeConstants.INVALID_TMPRODUCT_LIST;
						processtran.Solution__c = Label.Sol_InvalidProductList;
						response = createAPIResponse(StatusCodeConstants.INVALID_TMPRODUCT_LIST, Label.Err_InvalidProductList,  false);
					}
						
				/*}else{
					processtran.Error_Message__c = Label.Err_EmptyProductList;
					processtran.Status_Code__c = StatusCodeConstants.NO_TMPRODUCT_IN_LIST;
					processtran.Solution__c = Label.Sol_EmptyProductList;
					response = createAPIResponse(StatusCodeConstants.NO_TMPRODUCT_IN_LIST, Label.Err_EmptyProductList,  false);
				}*/
			}else{
				processtran.Error_Message__c = Label.Err_QuoteIdMissing;
				processtran.Status_Code__c = StatusCodeConstants.NO_TMQUOTEID_IN_REQUEST;
				processtran.Solution__c = Label.Sol_QuoteIdMissing;
				response = createAPIResponse(StatusCodeConstants.NO_TMQUOTEID_IN_REQUEST, Label.Err_QuoteIdMissing,  false);
			}
		}else{
			processtran.Error_Message__c = Label.Err_OppoNumMissing;
			processtran.Status_Code__c = StatusCodeConstants.NO_OPP_NUMBER_IN_REQUEST;
			processtran.Solution__c = Label.Sol_OppoNumMissing;
			response = createAPIResponse(StatusCodeConstants.NO_OPP_NUMBER_IN_REQUEST, Label.Err_OppoNumMissing,  false);
		}
		processtran.Response_Details__c = ProcessTransactionHandler.getFormattedAPIResponse(response);
		ProcessTransactionHandler.createProcessTransaction(processtran);
		system.debug('updateOpportunity---------->response : '+response);
		return response;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : String errCode => return code, String errMsg => error message, Boolean isSuccess => transaction reuslt-True/False
    * @return : APIResponse
    * @description : This method create APIResponse instance
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static APIResponse createAPIResponse(String errCode, String errMsg, Boolean isSuccess){
		APIResponse response = new APIResponse();
		response.errorCode = errCode;
		response.message = errMsg;
		response.isSuccess = isSuccess;
		return response;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : String opportunityNumber
    * @return : List<Opportunity>
    * @description : This method fetch opportunity depending on opportunityNumber.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static List<Opportunity> fetchOpportunityWithLineItem(String opportunityNumber){
		
		List<Opportunity> lExisitngOpportunity = [select Type, TotalOpportunityQuantity, TM_Quote_ID__c, StageName, SKI_Number__c, Probability, Name, 
										  KIS_Number__c, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, Amount, 
										  AccountId, Opportunity_Number__c, (Select Id, PricebookEntryId, Product2Id, ProductCode, Name, Quantity, Discount, 
										  TotalPrice, UnitPrice, ListPrice, ServiceDate, Description, Recurring_Charge__c, TM_Forecast_Type__c From OpportunityLineItems) from Opportunity 
										  where Opportunity_Number__c =: opportunityNumber];
	  	system.debug('fetchOpportunityWithLineItem---------->lExisitngOpportunity : '+lExisitngOpportunity);
	  	return lExisitngOpportunity;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : List< TMProduct> lTmproduct
    * @return : 
    * @description : This method iterate over list of tmproducts received from TM and validates that each related product exist in salesforce.
    				 If product does not exist in salesforce then false will be returned.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static Boolean isValidTMProductList(List< TMProduct> lTmproduct){
			Boolean hasValidTmproductList = true;
			set<String> sProductNumber = new set<String>();
			for(TMProduct currTmproduct : lTmproduct){
				//Create set of product number 
				sProductNumber.add(currTmproduct.productNumber);
			}
			system.debug('isValidTMProductList---------->sProductNumber : '+sProductNumber);
			ID standardPricebookId = getStandardPriceBookId();
			if(!sProductNumber.isEmpty()){
				List<PricebookEntry> lPricebookEntry = [SELECT Product2.Product_Number__c, Product2.IsActive, Product2Id, Pricebook2.IsStandard, Pricebook2.Id, 
														Pricebook2Id, IsActive, Id FROM PricebookEntry WHERE Pricebook2Id =: standardPricebookId
														AND Product2.IsActive = true AND Product2.Product_Number__c IN : sProductNumber];
	    	system.debug('isValidTMProductList---------->lPricebookEntry : '+lPricebookEntry);
	    	if(!lPricebookEntry.isEmpty()){
		    	for(PricebookEntry currPriceBookEntry : lPricebookEntry){
		    		mPriceBookEntryByProductNumber.put(currPriceBookEntry.Product2.Product_Number__c,currPriceBookEntry);
		    	}
		    }
		    if(!mPriceBookEntryByProductNumber.isEmpty()){
		    	for(String prodNum : sProductNumber){
		    		if(!mPriceBookEntryByProductNumber.containsKey(prodNum)){
		    			hasValidTmproductList = false;
		    			break;
		    		}
		    	}
		    }else{
		    	hasValidTmproductList = false;
		    }
	    	system.debug('isValidTMProductList---------->mPriceBookEntryByProductNumber : '+mPriceBookEntryByProductNumber);
		}
		return hasValidTmproductList;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : 
    * @return : String => This return standard pricebook id
    * @description : This method query the standard price book id.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static String getStandardPriceBookId(){
		ID standardPricebookId;
		List<Pricebook2> standardPricebook = [ SELECT Id, Name, IsStandard, IsActive FROM Pricebook2 WHERE IsStandard = true];
		if(Test.isRunningTest()){
			standardPricebookId = Test.getStandardPricebookId();
		}else if(!standardPricebook.isEmpty()){
			standardPricebookId = standardPricebook[0].Id;
		}
		system.debug('getStandardPriceBookId---------->standardPricebookId : '+standardPricebookId);
		return standardPricebookId;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : List<TMProduct> lTmProduct, ID opportunityId
    * @return : List<OpportunityLineItem>
    * @description : This method prepare list of new opportunity line item for each tmproduct of lTmProduct list.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static List<OpportunityLineItem> prepareNewOpportunityLineItem(List<TMProduct> lTmProduct, ID opportunityId){
		//Create new opportunity line item 
		List<OpportunityLineItem> lOpportunitylineitem = new list <OpportunityLineItem>();
		system.debug('prepareNewOpportunityLineItem---------->lTmProduct : '+lTmProduct);
		system.debug('prepareNewOpportunityLineItem---------->opportunityId : '+opportunityId);
		if(lTmProduct != null && !lTmProduct.isEmpty()) {
	    	for(TMProduct currTMProduct : lTmProduct){
				PricebookEntry currPricebookEntry = mPriceBookEntryByProductNumber.get(currTMProduct.productNumber);
				//Pradnya : 30-Nov-2015 - Release - Wave 1a - Do not create line item for products with 0 quantity - added below check 
				if(currPricebookEntry != null && currTMProduct.quantity > 0){
					OpportunityLineItem newOppLineItem = new OpportunityLineItem();
					newOppLineItem.PricebookEntryId = currPricebookEntry.Id;
					newOppLineItem.OpportunityId = opportunityId;
					//newOppLineItem.Quantity = currTMProduct.quantity; SFT-3092
					newOppLineItem.Quantity = 1 ; 
					newOppLineItem.Quantity_Reporting__c = currTMProduct.quantity;
					//Pradnya : 4-Nov-2015 - Release - Wave 1a - After discussion with Dakang Commented line 270
					//In TM, line item price = recurringCharge * quantity + unitPrice * quantity
					//newOppLineItem.UnitPrice = currTMProduct.unitPrice + 4 * currTMProduct.recurringCharge;
					//Below custom field is used to save sales price on opprtunity line item 
					newOppLineItem.Sales_Price__c = currTMProduct.unitPrice * currTMProduct.quantity; // Multiplied by Quantity as we insert record for all products ,SFT-3092
					newOppLineItem.Recurring_Charge__c = currTMProduct.recurringCharge * currTMProduct.quantity; // Multiplied by Quantity as we insert record for all products , SFT-3092
					//newOppLineItem.Sales_Price__c = currTMProduct.unitPrice; Commented as part of fix SFT-3092
					//newOppLineItem.Recurring_Charge__c = currTMProduct.recurringCharge; Commented as part of fix SFT-3092
					newOppLineItem.TM_Forecast_Type__c = currTMProduct.tmForecastType;
					newOppLineItem.Description = currTMProduct.description;
					lOpportunityLineItem.add(newOppLineItem );
				}  		 	
		  	}
		}
	  	system.debug('prepareNewOpportunityLineItem---------->lOpportunityLineItem : '+lOpportunityLineItem);
	  	return lOpportunityLineItem;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : 
    * @return :  String errMsg => It returns error message if any.
    * @description : This method populate TM quote id on opportunity that receives from TM.
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static String populateTMQuoteDetails(Opportunity existingOpportunity, String tmQuoteId){
		system.debug('populateTMQuoteDetails---------->existingOpportunity: '+existingOpportunity);
		system.debug('populateTMQuoteDetails---------->tmQuoteId: '+tmQuoteId);
		String errMsg = '';
		try{
			if(String.isBlank(existingOpportunity.TM_Quote_ID__c) ||
	           (String.isNotBlank(existingOpportunity.TM_Quote_ID__c) && !existingOpportunity.TM_Quote_ID__c.equalsIgnoreCase(tmQuoteId))){
				existingOpportunity.TM_Quote_ID__c = tmQuoteId;
				//Pradnya : 20-Nov-2015 - Release - Wave 1a - Defect #20459 - Manuel TDC Pricebook working together with TM
				//Added below line to assign price book to opportunity 
				existingOpportunity.Pricebook2Id = getStandardPriceBookId();
				
				Database.SaveResult saveUpdateRes = Database.update(existingOpportunity);
			    if(!saveUpdateRes.isSuccess()){
			       system.debug('updateOpportunity---------->Error: '+ ''+saveUpdateRes.getErrors());
			       errMsg = saveUpdateRes.getErrors() +' \n';
		    	}
			}
		}catch(Exception exc){
			errMsg = exc.getMessage();
		}
		system.debug('populateTMQuoteDetails---------->errMsg: '+errMsg);
		return errMsg;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : 
    * @return :  String errMsg => It returns error message if any.
    * @description : This method delete existing line item
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static String deleteExistingOppLineItem(List<OpportunityLineItem> oldOppLineItem){
		system.debug('deleteExistingOppLineItem---------->oldOppLineItem: '+oldOppLineItem);
		String errMsg = '';
		try{
			//Delete existing opportunity line item 
	  		Database.DeleteResult[] delRes = Database.delete(oldOppLineItem, true);
	  		for(Integer num=0; num<delRes.size(); num++){
			    if(!delRes[num].isSuccess()){
			       system.debug('updateOpportunity---------->Error: '+ ''+delRes[num].getErrors());
			       errMsg = delRes[num].getErrors() +' \n';
		    	}
			}
			system.debug('deleteExistingOppLineItem---------->errMsg: '+errMsg);
		}catch(Exception exc){
			errMsg = exc.getMessage();
		}
		return errMsg;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 7-Oct-2015
    * @param : List< TMProduct> lTmproduct => List of tm products selected in quote, String oppId => Opportunity Id
    * @return : String errMsg => It returns error message if any.
    * @description : This method prepare and create opportunity line item for each product included in lTmproduct list
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static String createNewOppLineItem(List< TMProduct> lTmproduct, String oppId){
		system.debug('createNewOppLineItem---------->oppId: '+oppId);
		system.debug('createNewOppLineItem---------->lTmproduct: '+lTmproduct);
		String errMsg = '';
		try{
			List<OpportunityLineItem> lNewOpportunityLineitem = prepareNewOpportunityLineItem(lTmproduct, oppId);
			if(lNewOpportunityLineitem != null && !lNewOpportunityLineitem.isEmpty()){
				Database.SaveResult[] saveRes = Database.insert(lNewOpportunityLineitem, true);
				for(Integer num=0;num<saveRes.size();num++){
				    if(!saveRes[num].isSuccess()){
				      system.debug('updateOpportunity---------->Error: '+ ''+saveRes[num].getErrors());
				      errMsg = saveRes[num].getErrors() +' \n';
				    }
				}
			}
		}catch(Exception exc){
			errMsg = exc.getMessage();
		}
		system.debug('createNewOppLineItem---------->errMsg: '+errMsg);
		return errMsg;
	}
	
	
}