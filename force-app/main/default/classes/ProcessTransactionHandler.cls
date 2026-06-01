public class ProcessTransactionHandler{ 
	public static void createProcessTransaction(ProcessTransaction__c processtrans){
		try{
			insert processtrans;
		}
		catch(Exception ex){
			system.debug('ex....processtrans..>'+ex);
		}
   	}

   	public static String getFormattedTMQuoteRequest(TilbudmodulAPI.TMQuote tmquote){
   		String reqParamMsg = 'Request : \n';
   		reqParamMsg = reqParamMsg + 'opportunityNumber : '+tmquote.opportunityNumber + '\n';
   		reqParamMsg = reqParamMsg + 'quoteId : '+tmquote.opportunityNumber + '\n';
   		reqParamMsg = reqParamMsg + 'productList : '+tmquote.productList + '\n';
   		return reqParamMsg;
   	}
   	
   	public static String getFormattedAPIResponse(TilbudmodulAPI.APIResponse apiResponse){
   		String resMsg = 'Response : \n';
   		resMsg = resMsg + 'errorCode : '+apiResponse.errorCode + '\n';
   		resMsg = resMsg + 'message : '+apiResponse.message + '\n';
   		resMsg = resMsg + 'isSuccess : '+apiResponse.isSuccess + '\n';
   		return resMsg;
   	}
}