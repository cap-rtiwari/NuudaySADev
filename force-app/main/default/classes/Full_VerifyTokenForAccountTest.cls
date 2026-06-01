@isTest
public class Full_VerifyTokenForAccountTest {
    
    Static String servicesPath = '/services/apexrest/v1/VerifyTokenForAccount';
  	Static String URIPath = System.Url.getSalesforceBaseURL().toExternalForm() + servicesPath;
    
    @TestSetup
    static void makeData(){
        
        List<Account> listAccount = TestDataUtil.createNewAccount(6);
        Insert listAccount;
        //Accounts with KIS having token
        listAccount[0].KIS_Number__c = '123456789-1';           
        listAccount[0].Order_Entitlement_Token__c = 'Token01';
        listAccount[1].KIS_Number__c = '123456789-2';
        listAccount[1].Order_Entitlement_Token__c = 'Token02';
        listAccount[2].KIS_Number__c = '123456789-3';
        listAccount[3].KIS_Number__c = '123456789-4';
        listAccount[3].Order_Entitlement_Token__c = 'NotMatch';
        update listAccount;
    }
  	
    //Test to verify token matches in Salesforce
    @isTest
    static void testKISMatchingToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = URIPath;  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-1');
    req.addParameter('par_token','Token01');	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_IsTokenRequired.IsTokenRequired(); 
    System.assertEquals(true, results,'Order Entitlement Token match in Salesforce');		
	}
    
    //Test to verify token does not matches in Salesforce
    @isTest
    static void testKISNoMatchingToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = URIPath;  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-4');
    req.addParameter('par_token','Match');	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_VerifyTokenForAccount.verifyTokenforAccount();      
	System.assertEquals(false,results,'Order Entitlement Token does not match in Salesforce');	
	}
    
    //Test to verify token is empty in Salesforce and in request
    @isTest
    static void testKISNoToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = URIPath;  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-3');

        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_VerifyTokenForAccount.verifyTokenforAccount();      
	System.assertEquals(true,results,'Order Entitlement Token is empty in Salesforce and selfservice');	
	}
    
    //Test to verify token is available in Salesforce and empty in request
    @isTest
    static void testKISWithTokenInSalesforceOnly() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = URIPath;  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-4');

        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_VerifyTokenForAccount.verifyTokenforAccount();      
	System.assertEquals(false,results,'Order Entitlement Token is available in Salesforce and empty in selfservice');	
	}
    
}