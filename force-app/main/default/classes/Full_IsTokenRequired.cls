/*
*    @author	Vasantha Lakshmi - Nuuday
*    @Date		16/12/2019
*    @Purpose	Endpoint when called by external system verifies
*				whether 'Order Entitlement token  is present in Salesforce
*/

@RestResource(urlMapping='/v1/IsTokenRequired/*')
global with sharing class Full_IsTokenRequired {
	
    //Input paramters for rest service is taken and true/false is returned based on calling methods
    @HttpGet
    global static Boolean IsTokenRequired()
    {
        Boolean getToken = false;
        String inParType,inParVal,inParToken;
        
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
		inParType= req.params.get('par_type');
        inParVal= req.params.get('par_value');        
        if(inParType != null) {
            if(inParType.equalsIgnoreCase('cvr')) {
               getToken = verifyTokenWithCVR(inParVal);    
            }
            else if(inParType.equalsIgnoreCase('kis')) {
                getToken = verifyTokenWithKIS(inParVal);
            }
        }
		return getToken;
    }
    
    //Verify Order entitlement token for CVR number
    public static boolean verifyTokenWithCVR(String inParVal)
    {
        List<Account> accInCVR= [SELECT Id
                                 FROM Account 
                                 WHERE CVR__c = :inParVal AND Order_Entitlement_Token__c != NULL];
        if(!accInCVR.isEmpty()){
            return true;
        }else{
            return false;
        }
    }
    
    //Verify Order entitlement token for KIS number
    public static boolean verifyTokenWithKIS(String inParVal)
    {  
        List<Account> accInCVR= [SELECT id 
                                 FROM Account 
                                 WHERE KIS_Number__c = :inParVal AND Order_Entitlement_Token__c != NULL];
        if(!accInCVR.isEmpty()){
            return true;
        }else{
            return false;
        }
    }
}