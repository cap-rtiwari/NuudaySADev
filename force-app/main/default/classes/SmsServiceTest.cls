/***
 * @description       : Tests the SmsService class
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author              Modification
 * 1.0   02-AUG-2021    Lars Østergaard     Initial Version
 *
**/

@isTest
public with sharing class SmsServiceTest {

    @testsetup
    static void makeData(){
        //create dummy Account
        List<Account> dummyAcc = TestDataFactory.insertDummyAccounts();

        //create Entitlements
        //Complaint Entitlement
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAcc, 
                                                                                    'complaint baseline sla process',
                                                                                    Label.Case_Type_Complaint, 
                                                                                    Label.Case_Sub_Type_Standard_Complaint, 
                                                                                    'TDC Business Hours');
        insert entitlementList;

        //create new Account
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        insert accountList;

        //create new Contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        insert contactList;

        //create new Case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = accountList[0].Id;
        caseList[0].ContactId = contactList[0].Id;
        //caseList[0].Send_closer_confirmation_email_1__c = 'No';
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        caseList[0].Origin = 'Email - klagebehandling@tdc.dk';
        insert caseList;
    }

    @isTest
    public static void smsServiceSuccessTest() {
         //create new Account
         Case insertedCase = [SELECT Id, EntitlementId, Entitlement.Name FROM Case WHERE Type__c = :Label.Case_Type_Complaint];

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SmsServiceMockCallout());
       // SmsService.SmsWrapper smsWrapper = SmsService.sendSms('12345678', 'SuccessTest',caseList[0].Id, false);
     	SmsService.sendSms('12345678', 'SuccessTest',insertedCase.Id, false);
        Test.stopTest();

        //System.assertEquals(200, response.statusCode, 'Status code should be 200 on success');
    }

    @isTest
    public static void smsServiceMobileWithWhitespaceSuccessTest() {
        Case insertedCase = [SELECT Id, EntitlementId, Entitlement.Name FROM Case WHERE Type__c = :Label.Case_Type_Complaint];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SmsServiceMockCallout());
       //SmsService.SmsWrapper smsWrapper = SmsService.getSmsWrapper('12345678', 'SuccessTest',caseList[0].Id, false);
         SmsService.sendSms('12345678', 'SuccessTest',insertedCase.Id, false);
        Test.stopTest();

       //System.assertEquals('12345678', smsWrapper.mobilnr, 'mobilnr property should not contain any whitespace characters');
       // System.assertEquals(200, response.statusCode, 'Status code should be 200 on success');
    }

   
}