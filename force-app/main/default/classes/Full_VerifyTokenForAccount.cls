/*
*    @author	Vasantha Lakshmi - Nuuday
*    @Date		16/12/2019
*    @Purpose	Endpoint when called by external system verifies
				whether 'Order Entitlement token'  matches in Salesforce
*/
@RestResource(urlMapping='/v1/VerifyTokenForAccount/*')
global with sharing class Full_VerifyTokenForAccount {
  
    //Input paramters for rest service is taken and true/false is returned based on calling methods
    @HttpGet
    global static Boolean verifyTokenforAccount() {
        Boolean getToken,hasToken = false;
        String inParType,inParVal,inParToken;
   
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        inParType= req.params.get('par_type');
        inParVal= req.params.get('par_value');
        inParToken = req.params.get('par_token');
        if(inParType != null){      
            if(inParType.equalsIgnoreCase('kis')) {
                getToken = verifyTokenWithKIS(inParVal,inParToken);
            } 
        } 
        return getToken;
    }    
    
    public static boolean verifyTokenWithKIS(String inParVal,String inParToken)
    {
        List<Account> accInKIS= [Select id,Name, Order_Entitlement_Token__c from Account where KIS_Number__c =:inParVal LIMIT 1];        
        if(!accInKIS.isEmpty() && accInKIS[0].Order_Entitlement_Token__c!=NULL && accInKIS[0].Order_Entitlement_Token__c.equals(inParToken)) {
            return true;
        } else if(!accInKIS.isEmpty() && accInKIS[0].Order_Entitlement_Token__c==NULL && inParToken==NULL){
            return true;
        } else {
            return false;
                 }
    }
 }