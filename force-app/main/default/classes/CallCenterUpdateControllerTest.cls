/**********************************************************
Author: Accenture
Date: 09 Oct 2019
Description: This is a test class for CallCenterUpdateController.
**********************************************************/
@isTest
private class CallCenterUpdateControllerTest {
    private static testMethod void callcenterclassicupdatetest() {	
       Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Sales User'];
       User u = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName='testpermissionsetuser1@testorg.com', MID__c = 'XXX000', CallCenterId =System.Label.Lightning_CallCenter);
        insert u;   
        system.runas(u)
         {
            CallCenterUpdateController cu = new CallCenterUpdateController();
            CallCenterUpdateController.isInSalesforceClassic = true;
            Test.startTest();
            System.debug('Classic user: callcenter before:' +u.CallCenterId);	 
            cu.docallcenterUpdate();
            List<User> UpdatedSalesUsersId = [SELECT Id, CallCenterId FROM User WHERE Id = :u.id limit 1]; 
            System.debug('Classic user: callcenter after:' +UpdatedSalesUsersId[0].CallCenterId);
            System.assertEquals(UpdatedSalesUsersId[0].CallCenterId ,System.Label.Classic_CallCenter);    
            Test.stopTest(); 
         }
	} 
    private static testMethod void callcenterlightningLexupdatetest() {	
     Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Sales User'];
       User u1 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName='testpermissionsetuser1@testorg.com', MID__c = 'XXX000', CallCenterId =System.Label.Classic_CallCenter, UserPreferencesLightningExperiencePreferred = true);
        insert u1;   
        system.runas(u1)
         {
            CallCenterUpdateController cu = new CallCenterUpdateController();
      		CallCenterUpdateController.isInSalesforceLEX1 = true;
            Test.startTest();
            System.debug('LEX1 user: callcenter before' +u1.CallCenterId);	 
            cu.docallcenterUpdate();
            List<User> UpdatedSalesUsersId1 = [SELECT Id, CallCenterId FROM User WHERE Id = :u1.id limit 1];
            System.debug('LEX1 user: callcenter after' +UpdatedSalesUsersId1[0].CallCenterId);
            System.assertEquals(UpdatedSalesUsersId1[0].CallCenterId ,System.Label.Lightning_CallCenter);  
            Test.stopTest();     
          }        
	} 
    private static testMethod void callcenterlightningconsoleupdatetest() {	
     Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Sales User'];
       User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName='testpermissionsetuser1@testorg.com', MID__c = 'XXX000', CallCenterId =System.Label.Classic_CallCenter, UserPreferencesLightningExperiencePreferred = true);
        insert u2;   
        system.runas(u2)
         {
            CallCenterUpdateController cu = new CallCenterUpdateController();
      		CallCenterUpdateController.isInSalesforceconsole1 = true;
            Test.startTest();
            System.debug('LEX console user: callcenter before' +u2.CallCenterId);	 
            cu.docallcenterUpdate();
            List<User> UpdatedSalesUsersId2 = [SELECT Id, CallCenterId FROM User WHERE Id = :u2.id limit 1];
            System.debug('LEX console user: callcenter after' +UpdatedSalesUsersId2[0].CallCenterId);
            System.assertEquals(UpdatedSalesUsersId2[0].CallCenterId ,System.Label.Lightning_CallCenter); 
            Test.stopTest();     
          }        
	} 
    
     private static testMethod void callcenterlightningmobileupdatetest() {	
     Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Sales User'];
       User u3 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName='testpermissionsetuser1@testorg.com', MID__c = 'XXX000', CallCenterId =System.Label.Classic_CallCenter, UserPreferencesLightningExperiencePreferred = true);
        insert u3;   
        system.runas(u3)
         {
            CallCenterUpdateController cu = new CallCenterUpdateController();
      		CallCenterUpdateController.isInSalesforceMobile1 = true;
            Test.startTest();
            System.debug('LEX mobile user: callcenter before' +u3.CallCenterId);	 
            cu.docallcenterUpdate();
            List<User> UpdatedSalesUsersId3 = [SELECT Id, CallCenterId FROM User WHERE Id = :u3.id limit 1];
            System.debug('LEX mobile user: callcenter after' +UpdatedSalesUsersId3[0].CallCenterId);
            System.assertEquals(UpdatedSalesUsersId3[0].CallCenterId ,System.Label.Lightning_CallCenter); 
            Test.stopTest();     
          }        
	}  
    private static testMethod void callcentercatchalltest() {	
     Profile p = [SELECT Id FROM Profile WHERE Name='TDC: Sales User'];
       User u4 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles',     
                          UserName='testpermissionsetuser1@testorg.com', MID__c = 'XXX000', CallCenterId =System.Label.Classic_CallCenter, UserPreferencesLightningExperiencePreferred = true);
        insert u4;   
        system.runas(u4)
         {
            CallCenterUpdateController cu = new CallCenterUpdateController();
      		CallCenterUpdateController.isInSalesforceClassic =  false;
            CallCenterUpdateController.isInSalesforceMobile1 =  false;
            CallCenterUpdateController.isInSalesforceconsole1 =  false;
            CallCenterUpdateController.isInSalesforceLEX1 = false;
            Test.startTest();
            System.debug('catch all user callcenter before' +u4.CallCenterId);	 
            cu.docallcenterUpdate();
            List<User> UpdatedSalesUsersId4 = [SELECT Id, CallCenterId FROM User WHERE Id = :u4.id limit 1];
            System.debug('catch all user callcenter after' +UpdatedSalesUsersId4[0].CallCenterId);
            System.assertEquals(UpdatedSalesUsersId4[0].CallCenterId , System.Label.Classic_CallCenter); 
            Test.stopTest();     
          }        
	} 
}