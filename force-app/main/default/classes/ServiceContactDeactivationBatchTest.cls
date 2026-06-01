/**
 * @description       : Tests ServiceContactDeactivationBatch
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified on  : 07-16-2020
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author            Modification
 * 1.0   14-Juli-2020   Lars Østergaard   Initial Version, SFT-1172
**/
@isTest
public without sharing class ServiceContactDeactivationBatchTest {
    @TestSetup
    public static void makeData(){
        //insert dummyAccount used for Entitlement
        List<Account> dummyAccountList = TestDataFactory.insertDummyAccounts();

        //insert Entitlement used for Case
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccountList, 
                                                                                    'Billing baseline SLA process', 
                                                                                    Label.Case_Type_Billing, 
                                                                                    Label.Case_Sub_Type_Simple, 
                                                                                    'TDC Business Hours');
        insert entitlementList;        

        List<Account> accountList = TestDataFactory.createAccountRecords(1, Schema.SObjectType.Account.RecordTypeInfosByName.get('Large Accounts').RecordTypeId ,'KA');
        insert accountList;
        
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId(), 1);
        contactList[0].Created_by_assisted_contact_creation__c = true;
        insert contactList;

        List<Case> caseList = TestDataFactory.createCaseRecords(1, Schema.SObjectType.Case.getRecordTypeInfosByName().get('Customer Care Service').getRecordTypeId());
        caseList[0].ContactId = contactList[0].Id;
        insert caseList;
    }

    @isTest
    public static void contactAndRelatedChildRecordOverThreshold(){
        List<Contact> contactBeforeRunList = [SELECT Id, Inactive__c FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactBeforeRunList[0].Inactive__c, 'Make sure Contact is not Inactive before');
        
        List<Case> caseList = [SELECT Id FROM Case];

        //in test scope we use CreatedDate instead of LastModifiedDate - set this back in time
        Test.setCreatedDate(contactBeforeRunList[0].Id, TestDataFactory.daysBackInTime(10));
        Test.setCreatedDate(caseList[0].Id, TestDataFactory.daysBackInTime(10));
        
        Test.startTest();
        ServiceContactDeactivationBatch batch = new ServiceContactDeactivationBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        List<Contact> contactAfterRunList = [SELECT Id, Inactive__c, CreatedDate, LastModifiedDate FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(true, contactAfterRunList[0].Inactive__c, 'Make sure Contact is Inactive after');
    }

    @isTest
    public static void contactAndRelatedChildRecordUnderThreshold(){
        List<Contact> contactBeforeRunList = [SELECT Id, Inactive__c FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactBeforeRunList[0].Inactive__c, 'Make sure Contact is not Inactive before');
        
        Test.startTest();
        ServiceContactDeactivationBatch batch = new ServiceContactDeactivationBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        List<Contact> contactAfterRunList = [SELECT Id, Inactive__c, CreatedDate, LastModifiedDate FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactAfterRunList[0].Inactive__c, 'Make sure Contact is not Inactive after');
    }

    @isTest
    public static void contactOverThresholdAndRelatedChildRecordUnderThreshold(){
        List<Contact> contactBeforeRunList = [SELECT Id, Inactive__c FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactBeforeRunList[0].Inactive__c, 'Make sure Contact is not Inactive before');

        //in test scope we use CreatedDate instead of LastModifiedDate - set this back in time
        Test.setCreatedDate(contactBeforeRunList[0].Id, TestDataFactory.daysBackInTime(10));
        
        Test.startTest();
        ServiceContactDeactivationBatch batch = new ServiceContactDeactivationBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        List<Contact> contactAfterRunList = [SELECT Id, Inactive__c, CreatedDate, LastModifiedDate FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactAfterRunList[0].Inactive__c, 'Make sure Contact is not Inactive after');
    }

    @isTest
    public static void contactUnderThresholdAndRelatedChildRecordOverThreshold(){
        List<Contact> contactBeforeRunList = [SELECT Id, Inactive__c FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactBeforeRunList[0].Inactive__c, 'Make sure Contact is not Inactive before');
        
        List<Case> caseList = [SELECT Id FROM Case];

        //in test scope we use CreatedDate instead of LastModifiedDate - set this back in time
        Test.setCreatedDate(caseList[0].Id, TestDataFactory.daysBackInTime(10));
        
        Test.startTest();
        ServiceContactDeactivationBatch batch = new ServiceContactDeactivationBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        List<Contact> contactAfterRunList = [SELECT Id, Inactive__c, CreatedDate, LastModifiedDate FROM Contact WHERE Account.Name != :Label.Dummy_Account_Name];
        System.assertEquals(false, contactAfterRunList[0].Inactive__c, 'Make sure Contact is not Inactive before');
    }
}