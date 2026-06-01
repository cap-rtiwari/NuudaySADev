@isTest
public class SubmitForApprovalTest {
    @isTest
    static void testSubmitForApproval() {
        // We need a specific user, who has a Role (otherwise a process fails), and a Department, and a manager
        //So we create two users and sets one as the manager
        
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> salesUser = TestDataFactory.createUserRecordsNamedProfile(true, 0, 2, profileId, null);
        salesUser[0].ManagerId = salesUser[1].Id;
        update salesUser[0];
        
        // We both insert and run the test as a context user
        Opportunity opp = new Opportunity();
        System.runAs(salesUser[0]){
            // Set up test data
            Account acc = TestDataUtil.createAccount(true);
            acc.Segment_Level2__c = 'KA';
            update acc;
            opp = TestDataUtil.createOpportunity(false,acc.Id);
            opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_CREDIT_NOTE;
            opp.RecordTypeId = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Opportunity').get(Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_CREDITNOTE);
            opp.Reasons_for_credit_note__c = Dictionary.OPPORTUNITY_REASON_FOR_CREDIT_NOTE_ERROR_BY_CUSTOMER;
            opp.Credit_Description__c = 'Customer accidentally paid too much.';
            insert opp;
            test.startTest();
            SubmitForApproval.submitForApproval(opp.id);
            test.stopTest();
        }
        
        // Assert that an approval is created
        List<ProcessInstance> pis = [SELECT Id, TargetObjectId FROM ProcessInstance];
        Assert.areEqual(1, pis.size(), 'Should be one process instance');
        Assert.areEqual(opp.Id, pis.get(0).TargetObjectId, 'Should be connected to opportunity');
    }
}