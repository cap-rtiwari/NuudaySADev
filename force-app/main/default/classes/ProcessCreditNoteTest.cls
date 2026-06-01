/*********************************************************************************************************************
* Author    :Robbert Dekker
* Date      :19 July, 2019
* Purpose   :Test class for the apex controller for the lightning component named "ProcessCreditNote". 
********************************************************************************************************************/

@IsTest
public class ProcessCreditNoteTest {

    @TestSetup static void createTestData() {

        // Test data consists of an Account, a Contacts and an Opportunity of record type Credit Note
        // First we create the contact (and within, the account)
        Contact con = TestDataUtil.createContact(false);
        con.Email_Opt_In__c = true;
        insert con;

        // Then we create the opportunity
        Map<String, Id> mapOfRecordTypeIdByDeveloperName = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Opportunity');
        Id creditNoteRecordTypeId = mapOfRecordTypeIdByDeveloperName.get(Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_CREDITNOTE);

        Opportunity oppty = TestDataUtil.createOpportunity(false, con.AccountId);
        oppty.RecordTypeId = creditNoteRecordTypeId;
        oppty.StageName = Dictionary.OPPORTUNITY_STAGENAME_CREDIT_NOTE_NOT_APPROVED;
        oppty.Payment_equalization__c = 'Payout';
        oppty.Business_Area__c = 'Cloud Solution';
        oppty.Bank_Account_Number__c = '123';
        insert oppty;
    }

    @IsTest static void testUpdateCreditNote() {
        // We get the opportunity, which is not yet approved
        List<Opportunity> oppList = [SELECT Id, StageName FROM Opportunity LIMIT 1];
        Opportunity oppty = oppList.get(0);

        // we just assert, that the oppty stage name has not changed due to a process
        Assert.areEqual(Dictionary.OPPORTUNITY_STAGENAME_CREDIT_NOTE_NOT_APPROVED, oppty.StageName, 'Stage should be same as in Dictionary');

        // We create the running user

        //List<User> testUsersList= TestDataUtil.getUsers(1,null,Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name = :Dictionary.PROFILE_NAME_TDC_STANDARD_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);

        // Execute the action
        Test.startTest();
        System.runAs(testUsersList[0]) {
            ProcessCreditNote.updateCreditNote(oppty.Id);
        }
        Test.stopTest();

        // Assert that the opportunity has changed stage
        List<Opportunity> oppListAfterAction = [SELECT Id, StageName FROM Opportunity WHERE Id = :oppty.Id];
        Assert.areEqual(Dictionary.OPPORTUNITY_STAGENAME_CREDIT_NOTE_PROCESSED, oppListAfterAction.get(0).StageName, 'Stage should be same as in Dictionary');
    }
}