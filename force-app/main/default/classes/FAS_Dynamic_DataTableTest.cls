@IsTest
private class FAS_Dynamic_DataTableTest {
    @TestSetup static void setup() {
        Account acc = new Account(Name='Test Account',KIS_Number__c = '11234-123',UltimateMotherKIS__c ='11234-123', TT_Hierarchy__c = true,Segment_Level2__c = 'KA');
        
        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          MID__c='909090',
                          UserName=uniqueUserName);
        System.runAs(u) {
        	insert acc;
        }
        
    }
    @IsTest static void testFetchRecordsForException() {
         
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, KIS_Number__c,UltimateMotherKIS__c,TT_Hierarchy__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1];
         
         Test.startTest();
         system.debug('test started***');
         FAS_DataTableCtrl.fetchRecords('OPEN','true','abcd-123','abcd-123',(String)acc.Id);
         FAS_DataTableCtrl.updateAccount(acc.Id, 'false');
         Test.stopTest();
    }
     @IsTest static void testFetchRecordsForNormalOPENTickets() {
         
         // Set mock callout class 
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
         Account acc = [SELECT id, Name, KIS_Number__c,UltimateMotherKIS__c,TT_Hierarchy__c
                        FROM Account 
                        WHERE Name = 'Test Account' limit 1];
         // Create a unique UserName
         String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
         // This code runs as the system user
         Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
         User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           MID__c='909091',
                           UserName=uniqueUserName);
         Test.startTest();
         system.debug('test started***');
         FAS_DataTableCtrl.fetchRecords('OPEN','true','11234-123','11234-123',(String)acc.Id);
         FAS_DataTableCtrl.updateAccount(acc.Id, 'false');
         Test.stopTest();
    }
    
    @IsTest static void testFetchRecordsForClosed() {
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Account acc = [SELECT id, Name, KIS_Number__c,UltimateMotherKIS__c,TT_Hierarchy__c
                       FROM Account 
                       WHERE Name = 'Test Account' limit 1];
        //Testing closed tickets 
        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          MID__c='909092',
                          UserName=uniqueUserName);
        Test.startTest();
        FAS_DataTableCtrl.fetchRecords('CLOSED','true','11234-123','11234-123',(String)acc.Id);
        Test.stopTest();
    }
    @IsTest static void testFetchRecordsForNoFaso() {
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Account acc = [SELECT id, Name, KIS_Number__c,UltimateMotherKIS__c,TT_Hierarchy__c
                       FROM Account 
                       WHERE Name = 'Test Account' limit 1];
        //Testing no fasos
        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          MID__c='909093',
                          UserName=uniqueUserName);
        Test.startTest();
        FAS_DataTableCtrl.fetchRecords('OPEN','true','NoFASO','NoFASO',(String)acc.Id);
        Test.stopTest();
    }
    @IsTest static void testFetchRecordsForZeroFaso() {
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Account acc = [SELECT id, Name, KIS_Number__c,UltimateMotherKIS__c,TT_Hierarchy__c
                       FROM Account 
                       WHERE Name = 'Test Account' limit 1];
        //Testing 0 fasos
        // Create a unique UserName
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        // This code runs as the system user
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          MID__c='909094',
                          UserName=uniqueUserName);
        Test.startTest();
        FAS_DataTableCtrl.fetchRecords('OPEN','true','ZeroFASO','ZeroFASO',(String)acc.Id);
        Test.stopTest();
    }
}