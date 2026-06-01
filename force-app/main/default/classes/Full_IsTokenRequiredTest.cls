@isTest
public class Full_IsTokenRequiredTest {
    
    Static String servicesPath = '/services/apexrest/v1/IsTokenRequired';
  	Static String URIPath = System.Url.getSalesforceBaseURL().toExternalForm() + servicesPath;   
	
    @TestSetup
    static void makeData(){
        
        List<Account> listAccount = TestDataUtil.createNewAccount(20);
        Insert listAccount;
        //Accounts with KIS having token
        listAccount[0].KIS_Number__c = '123456789-1';           
        listAccount[0].Order_Entitlement_Token__c = 'Token01';
        //Account with no token
        listAccount[1].KIS_Number__c = '123456789-2';
      	//Accounts with CVR Number having only one account which has token.    	
        listAccount[2].CVR__c = '1234567890';
        listAccount[3].CVR__c = '1234567890';
        listAccount[4].CVR__c = '1234567890';
        listAccount[5].CVR__c = '1234567890';
        listAccount[6].CVR__c = '1234567890';
        listAccount[3].KIS_Number__c = '1234567891';
        listAccount[3].Order_Entitlement_Token__c = 'Code001';
        //Accounts with CVR Number having only one account which has token.    	
        listAccount[7].CVR__c = '1234567891';
        listAccount[8].CVR__c = '1234567891';
        listAccount[9].CVR__c = '1234567891';
        listAccount[10].CVR__c = '1234567891';
        listAccount[11].CVR__c = '1234567891';
        listAccount[3].KIS_Number__c = '123456777';
        update listAccount;
    }
    
    //Test to verify token match in Salesforce based on KIS Nr
    @isTest
    static void testKISMatchingToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = 'https://tdcerhverv--fulfilment.lightning.force.com/services/apexrest/v1/IsTokenRequired';  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-1');
    	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_IsTokenRequired.IsTokenRequired(); 
    System.assertEquals(true, results,'Order Entitlement Token present in Salesforce');		
	}
    
    //Test to verify token match in Salesforce based on KIS Nr
    @isTest
    static void testKISEmptyToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = 'https://tdcerhverv--fulfilment.lightning.force.com/services/apexrest/v1/IsTokenRequired';  
    req.addParameter('par_type','kis');
    req.addParameter('par_value','123456789-2');
    	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_IsTokenRequired.IsTokenRequired(); 
    System.assertEquals(false, results,'Order Entitlement Token empty in Salesforce');		
	}
    
    //Test to verify token found in Salesforce based on CVR Nr
    @isTest
    static void testCVRFoundToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = 'https://tdcerhverv--fulfilment.lightning.force.com/services/apexrest/v1/IsTokenRequired';  
    req.addParameter('par_type','cvr');
    req.addParameter('par_value','1234567890');
    	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_IsTokenRequired.IsTokenRequired(); 
    System.assertEquals(true, results,'Order Entitlement Token present in Salesforce');		
	}
    
    //Test to verify token not found in Salesforce based on CVR Nr
    @isTest
    static void testCVRNotFoundToken() {    
   
    RestRequest req = new RestRequest(); 
	RestResponse res = new RestResponse();    
	
	req.requestURI = 'https://tdcerhverv--fulfilment.lightning.force.com/services/apexrest/v1/IsTokenRequired';  
    req.addParameter('par_type','cvr');
    req.addParameter('par_value','1234567891');
    	 
        
    req.httpMethod = 'GET';
	RestContext.request = req;
	RestContext.response = res;
        
	boolean results = Full_IsTokenRequired.IsTokenRequired(); 
    System.assertEquals(false, results,'Order Entitlement Token not present in Salesforce');		
	}
}