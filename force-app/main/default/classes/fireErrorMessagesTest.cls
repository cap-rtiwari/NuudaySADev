/*************************************************************************************************************
* @Author: Shakti Prasanna Mohanty, Consultant, TCS
* @purporse: Test class for fireErrorMessages
* @Created: 26 November 2019

* @JIRA ref#: SFT-2339 

***************************************************************************************************************/
@IsTest
public class fireErrorMessagesTest {

    @TestSetup
    static void makeData() {
        //create dummy account
        Account dummyAcc = TestDataUtil.createAccount(false);
        dummyAcc.Name = Label.Dummy_Account_Name;
        dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        //create Entitlement
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList,
                'complaint baseline sla process',
                'Complaint',
                '',
                'TDC Business Hours');
        insert entitlementList;
        //create new accounts - [0] normal, [1] secret
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(2, accountRecordTypeId, 'KA');
        //make second Account in List secret
        accountList[1].Secret_Account__c = true;
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        insert contactList;
    }
    @IsTest
    static void testAssertIfFaultyRecords() {
        //create a faulty case which can be pulled by the batch class during test run
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        User u = [select id from user where name = 'Data Migration User'];

        List<Case> caseList = TestDataFactory.createCaseRecords(5, caseRecordTypeId);
        caseList[0].sub_type__c = '';
        caseList[0].type__c = 'Error';
        insert caseList;
        Test.startTest();
        caseList[3].Status = 'In Progress';
        caseList[3].Reason_for_missing_Account_Contact__c = 'Other';
        update caseList;
        caseList[3].Expected_date_to_continue__c = System.now() - 5;
        caseList[3].Status = 'Waiting';
        caseList[3].Sub_Status__c = 'Waiting for Customer';
        caseList[4].Status = 'New';
        caseList[4].Ownerid = U.id;
        update caseList;

        fireErrorMessages obj = new fireErrorMessages();
        Database.executeBatch(obj);
        Test.stopTest();
        Assert.areEqual('', caseList[0].Sub_Type__c);
        Assert.areEqual('Waiting', caseList[3].Status);
    }
}