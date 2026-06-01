/*********************************************************************************************************************
*   Author  : Manas Kumar Behera
    Date    : 26/May/2022
*   Purpose : Implements the Test Class for OpportunitySalesRegistration Class
*   Modification Log : 

------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------

**********************************************************************************************************************/

@isTest(seeAllData=false)
public with sharing class OpportunitySalesRegistrationTest {
    
    @TestSetup
    static void makeData(){
        //Create Account Record
        id accountRecordTypeId =String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '123456';
        accountList[0].Secret_Account__c = true;
        accountList[0].KIS_Number__c = '9031-07-09-18.49.18.916710';
        insert accountList;

         //Create MockBluePrism User Record
        Id profileId = [Select Id From Profile Where Name='Minimum Access - Salesforce' and CreatedBy.Name='Anonymized'].id;
        List<User> userList = TestDataFactory.createUserRecords(1,profileId);
        userList[0].MID__c='x99999888000';
        insert userList;
		//Assign the Blue Prism Permissionset to the created User
        List<PermissionSetAssignment> permissionSetList = new List<PermissionSetAssignment>();
		PermissionSetAssignment psa = new PermissionSetAssignment (PermissionSetId = '0PS3N000000h01z', AssigneeId = userList[0].Id);
        permissionSetList.add(psa);
       
        try{
            upsert permissionSetList;
        }catch(exception e){
            system.debug('exception caught' + e);
        }
        
        //Create Product List
        list<Product2> proList=new List<Product2> ();
        Product2 pro = new Product2(Product_Number__c = '12079001',Name='Prisaftale 17811 - WB Trin4',isActive = true);
        Product2 pro1 = new Product2(Product_Number__c = '12077002',Name='Prisaftale 17809 - WB Trin4',isActive = true);
        Product2 pro2 = new Product2(Product_Number__c = '12081003',Name='Prisaftale 17813 - WB Trin4',isActive = true);
        proList.add(pro);
        proList.add(pro1);
        proList.add(pro2);
        Insert proList;
        
		//Added to pass Opportunity Trigger
		PriceBook2 simpleSalesPB=new PriceBook2();
        simpleSalesPB.Name = 'Simple Sales Price Book';
        simpleSalesPB.IsActive = true;
        insert simpleSalesPB;

        PriceBook2 pb2=new PriceBook2();
        pb2.Name = 'Standard Price Book';
        pb2.IsActive = true;
        insert pb2;

        PricebookEntry ret = new PricebookEntry();
        ret.pricebook2Id = pb2.id;
        ret.product2id = proList[0].id;
        ret.unitprice = 300;
        ret.isActive = true;
        insert ret;

        PricebookEntry ret1 = new PricebookEntry();
        ret1.pricebook2Id = pb2.id;
        ret1.product2id = proList[1].id;
        ret1.unitprice = 50;
        ret1.isActive = true;
        insert ret1;

        PricebookEntry ret2 = new PricebookEntry();
        ret2.pricebook2Id = pb2.id;
        ret2.product2id = proList[2].id;
        ret2.unitprice = 50;
        ret2.isActive = true;
        insert ret2;

    }

    @isTest
    public static void doPostSuccessTest(){
        
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        String requestBody = getbaselineRequestBody('9031-07-09-18.49.18.916710','12077002','test.pdf','JVBE');

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        System.debug('requestBody ::'+requestBody);
        Test.startTest();
        OpportunitySalesRegistration.doPost();
        
        
        
        Test.stopTest();
		
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(200, res.statusCode);
        System.assertEquals(true, responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(true, responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));
       
    }
   
    @isTest
    public static void doPostWithoutAttachmentTest() {
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        String requestBody = getbaselineRequestBodyFile();
        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;
        
        System.debug('requestBody ::'+requestBody);
        Test.startTest();
        OpportunitySalesRegistration.doPost();
        Test.stopTest();
 		         
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(200, res.statusCode);
        System.assertEquals(true, responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));
    }
   
    @isTest
    public static void doPostInvalidAccountTest() {
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        String requestBody = getbaselineRequestBody('9031-07-09-18.49','12077002','test.pdf','JVBE');

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        System.runAs(userList[0]) {
        	OpportunitySalesRegistration.doPost();
        }
        Test.stopTest();
        
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(404, res.statusCode);
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));
        
    }
    @isTest
    public static void doPostInvalidProductTest() {
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        String requestBody = getbaselineRequestBody('9031-07-09-18.49.18.916710','ABC','test.pdf','JVBE');

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        OpportunitySalesRegistration.doPost();
        Test.stopTest();
        
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(404, res.statusCode);
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));
        
    }
   
	//Patch tests
	@isTest
    public static void doPatchUnSuccessfulTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        System.debug(accountList[0]);
        Opportunity opportunity = TestDataUtil.createOpportunity(false, accountList[0].Id, 'Default_Record_Type');
		
        String requestBody = getbaselinePATCHRequestBody('12077002','test.pdf','JVBE', opportunity.Id);

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        System.debug('requestBody ::'+requestBody);
        Test.startTest();
        System.runAs(userList[0]) {
        	OpportunitySalesRegistration.doPatch();
        }
        Test.stopTest();
		
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(404, res.statusCode);
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(false, responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));

    }
    
   
	@isTest
    public static void doPatchOpportunityIsClosedTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        
        Opportunity opportunity = TestDataUtil.createOpportunity(false, accountList[0].Id, 'Default_Record_Type');
        opportunity.StageName = 'Order Processed';
        insert opportunity;
        String requestBody = getbaselinePATCHRequestBody('12077002','test.pdf','JVBE', String.valueOf(opportunity.Id));

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
	
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(501, res.statusCode);
    }
    
    @isTest
    public static void doPatchOpportunityIsWrongRecordTypeTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        
        Opportunity opportunity = TestDataUtil.createOpportunity(true, accountList[0].Id, 'Simple_Sales_Opportunity');
        
        String requestBody = getbaselinePATCHRequestBody('12077002','test.pdf','JVBE', String.valueOf(opportunity.Id));

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
	
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(501, res.statusCode);
    }
    
  
    @isTest
    public static void doPatchSuccessfulTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        Opportunity opportunity = TestDataUtil.createOpportunity(true, accountList[0].Id, 'Default_Record_Type');
        String requestBody = getbaselinePATCHRequestBody('12077002','test.pdf','JVBE', String.valueOf(opportunity.Id));

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
	
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(200, res.statusCode);
        System.assertEquals(true, responseBodyString.toLowerCase().toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(true, responseBodyString.toLowerCase().toLowerCase().contains(('"FileAttached":true').toLowerCase()));
    }

    @isTest
    public static void doPatchSuccessfulNoAttachmentTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        Opportunity opportunity = TestDataUtil.createOpportunity(true, accountList[0].Id, 'Default_Record_Type');
        String requestBody = getbaselineRequestNoAttachmentBodyFile(String.valueOf(opportunity.Id));
        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
        
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(200, res.statusCode);
        System.debug('!!!!!!!!!!res.responseBody: '+ res.responseBody);
        System.assertEquals(true, responseBodyString.toLowerCase().toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(true, responseBodyString.toLowerCase().contains(('"FileAttached":false').toLowerCase()));
    }
   
 
    @isTest
    public static void doPatchOnBlacklistedAccounttTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        //Set Account as Blacklisted
        accountList[0].Contact_Payment_Terms__c = true;
        update accountList[0];
        
        Opportunity opportunity = TestDataUtil.createOpportunity(true, accountList[0].Id, 'Default_Record_Type');
        String requestBody = getbaselineRequestNoAttachmentBodyFile(opportunity.Id);

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        System.debug('requestBody :: '+requestBody);
        Test.startTest();        	
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
		
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(200, res.statusCode);
        System.assertEquals(true, responseBodyString.toLowerCase().toLowerCase().contains(('"success":true').toLowerCase()));
        System.assertEquals(true, responseBodyString.toLowerCase().contains(('"FileAttached":false').toLowerCase()));

    }
    
    @isTest
    public static void doPatchOnNonStandardtTest(){
        List<User> userList = [SELECT Id, MID__c FROM User WHERE MID__c='x99999888000' LIMIT 1];
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        List<Account> accountList = [SELECT Id, CVR__c, Secret_Account__c, KIS_Number__c FROM Account WHERE CVR__c = '123456'];
        
        Opportunity opportunity = TestDataUtil.createOpportunity(false, accountList[0].Id, 'Default_Record_Type');
        opportunity.WOW_Categorization__c = 'Non-standard';
        insert opportunity;
        String requestBody = getbaselinePATCHRequestBody('12077002','test.pdf','JVBE', String.valueOf(opportunity.Id));

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        OpportunitySalesRegistration.doPatch();
        Test.stopTest();
	
        String responseBodyString = res.responseBody.toString().replace('\\','');
        System.assertEquals(501, res.statusCode);
        
    }

    //post requests
    private static String getbaselineRequestBody(String  kisNum ,String productNumber,String fileName ,String base64String ) {     
        String baselineRequestBody ='{"kisNumber":"9031-07-09-18.49.18.916710","opportunityName":"Test Salesreg", "mId":"x99999888000","OppoProductLine":[ {"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12079001","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12077002","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12081003","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"}],"fileName":"test.pdf","base64String":"JVBE"}';
        return baselineRequestBody.replace('"kisNumber":"9031-07-09-18.49.18.916710"', '"kisNumber": "' + kisNum + '"').replace('"fileName":"test.pdf"', '"fileName":"'+fileName+'"').replace('"base64String":"JVBE"', '"base64String":"'+base64String+'"').replace('"productNumber":"12077002"' , '"productNumber":"'+productNumber+'"');
    }
    private static String getbaselineRequestBodyFile( ) {     
        String baselineRequestBody ='{"kisNumber":"9031-07-09-18.49.18.916710","opportunityName":"Test Salesreg", "mId":"x99999888000","OppoProductLine":[ {"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12079001","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12077002","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12081003","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"}]}';
        return baselineRequestBody;
    }
    //patch requests
    private static String getbaselinePATCHRequestBody(String productNumber,String fileName ,String base64String, String opportunityId ) {     
        String baselineRequestBody ='{"recordId" : "' + opportunityId + '", "mId":"x99999888000","OppoProductLine":[ {"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"'+productNumber+'","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"'+productNumber+'","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"'+productNumber+'","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"}],"fileName":"test.pdf","base64String":"JVBE"}';
        return baselineRequestBody.replace('"fileName":"test.pdf"', '"fileName":"'+fileName+'"').replace('"base64String":"JVBE"', '"base64String":"'+base64String+'"');
    }
    private static String getbaselineRequestNoAttachmentBodyFile(String opportunityId ) {     
        String baselineRequestBody ='{"recordId" : "' + opportunityId +'", "mId":"x99999888000","OppoProductLine":[ {"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12079001","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12077002","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"12081003","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"}]}';
        return baselineRequestBody;
    }
}