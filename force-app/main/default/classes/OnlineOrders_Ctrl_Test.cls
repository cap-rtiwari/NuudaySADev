/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:27 February, 2018
* Purpose	:Test class for the apex controller for the lightning component named "Online Orders". Simulates 5 types
* 			 of responses from webservice: bundles, zero results, handsets only, subscriptions only, and exception 
********************************************************************************************************************/

@isTest
public class OnlineOrders_Ctrl_Test {
  @testSetup static void setup() {
        Account acc = new Account(Name='Test Account',Segment_Level2__c = 'KA');
      	insert acc;
        system.assert(acc.id != null);
      
  }
    @isTest static void testFetchBundle(){
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new OnlineOrders_MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, CVR__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1]; 
         system.assert(acc != null && acc.id != null);
         acc.CVR__c = '30354389';
        
        
         Test.startTest();
         system.debug('test started***');
         list<OnlineOrders_OnlineOrders> APIresponse = OnlineOrders_Ctrl.makeAPICall(acc.Id,acc.CVR__c);
         system.assert(APIresponse != null);
         system.assert(APIresponse.size() == 1);
         Test.stopTest();
    }
    @isTest static void testFetchRecordsZeroResults(){  
        // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new OnlineOrders_MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, CVR__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1]; 	
         acc.CVR__c = '30354390';
        
         Test.startTest();
         system.debug('test started***');
         list<OnlineOrders_OnlineOrders> APIresponse = OnlineOrders_Ctrl.makeAPICall(acc.Id,acc.CVR__c);
         system.assert(APIresponse != null);
         system.assert(APIresponse.size() == 0);
         Test.stopTest();  
    }
    @isTest static void testFetchHandset(){
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new OnlineOrders_MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, CVR__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1]; 	
         acc.CVR__c = '30354391';

         Test.startTest();
         system.debug('test started***');
         list<OnlineOrders_OnlineOrders> APIresponse = OnlineOrders_Ctrl.makeAPICall(acc.Id,acc.CVR__c);
         system.assert(APIresponse != null);
         system.assert(APIresponse.size() == 1);
         Test.stopTest();
        
    }
        @isTest static void testFetchSubscription(){
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new OnlineOrders_MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, CVR__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1]; 	
         acc.CVR__c = '30354392';
        
         Test.startTest();
         system.debug('test started***');
         list<OnlineOrders_OnlineOrders> APIresponse = OnlineOrders_Ctrl.makeAPICall(acc.Id,acc.CVR__c);
         system.assert(APIresponse != null);
         system.assert(APIresponse.size() == 1);
         Test.stopTest();
        
    }
    @isTest static void testException(){
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new OnlineOrders_MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, CVR__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1]; 	
         acc.CVR__c = '30354393';
        
         Test.startTest();
         system.debug('test started***');
         list<OnlineOrders_OnlineOrders> APIresponse = OnlineOrders_Ctrl.makeAPICall(acc.Id,acc.CVR__c);
         system.assert(APIresponse != null);
         system.assert(APIresponse.size() == 0);
         Test.stopTest();
        
    }
}