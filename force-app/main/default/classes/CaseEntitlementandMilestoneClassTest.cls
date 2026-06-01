/*********************************************************************************
* @author Vinay Tej
* @date 06-12-2018
*
*@Jira Number# SFT-923
*
*@test class:CaseEntitlementandMilestoneClassTest
*@purpose test class for milestoneclosures and Casetriggerhandler classes 
* 
* Modified by:              Date:           Comment:
* -------------------------------------------------------------------------------------
* Srinath Vallab            11/1/2019       SFT-1000
* Vinay Tej                 28/3/2019       SFT-1305
* Lars Østergaard           9/8/2019        SFT-1808
* Lars Østergaard           2/6/2020        SFT-3655: Updated/refactored to use TestDataFactory and added completeMilestonesTest method
****************************************************************************************/
@isTest
private class CaseEntitlementandMilestoneClassTest {
    /*
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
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
    /*
    * @description this method tests the entitlement assignment to case and milestone closure on case closure.
    */
    @isTest static void testEntitlementAssignmentAndMilestoneClosure() {
        //get entitlement
        Entitlement entitlement = [SELECT id,name,SlaProcess.name FROM Entitlement WHERE Type__c = :Label.Case_Type_Complaint];
        //get case information after insert
        Case insertedCase = [SELECT Id, EntitlementId, Entitlement.Name FROM Case WHERE Type__c = :Label.Case_Type_Complaint];
        CaseMilestone CmId = [SELECT id,iscompleted FROM CaseMilestone WHERE caseid =:insertedCase.id];
        //compare if same entitlement is associated with the case
        System.assertEquals(entitlement.id,insertedCase.EntitlementId);
        //Close the case by updating the status and necessary information.
        insertedCase.Status = Label.Status_In_Progress;
        update insertedCase;
        insertedCase.Status = Label.Status_Closed;
        update insertedCase;
        //get the case milestone associated with the case
        CaseMilestone Cm = [SELECT Id, IsCompleted FROM CaseMilestone WHERE caseid =:insertedCase.id];
        //Compare if milestone on case is completed.
        System.assertEquals(Cm.iscompleted,true);
    }
    
    /*
    * @description this method tests the default entitlement assignment to case when there is no account added.
    */
    @isTest
    static void testEntitlementAssignmentwithNoAccount() {
        //get entitlement
        Entitlement entitlement = [SELECT Id, Name, SlaProcess.Name FROM Entitlement WHERE Type__c = :Label.Case_Type_Complaint];
        //get case information after insert
        Case insertedCase = [SELECT Id, EntitlementId, Entitlement.Name FROM Case WHERE Type__c = :Label.Case_Type_Complaint];
        System.assertEquals(entitlement.Id,insertedCase.EntitlementId);   
    }

    /*
    *@description: This method tests Entitlements from non-dummy Account added to a Case 
    */
    @isTest
    static void entitlementAddedFromNonDummyAccountTest(){
        List<Account> accountsList = new List<Account>([SELECT Id FROM Account WHERE Name != :Label.Dummy_Account_Name]);
        //Create Entitlement for the actual Account
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(accountsList, 
                                                                                    'complaint baseline sla process',
                                                                                    Label.Case_Type_Complaint, 
                                                                                    Label.Case_Sub_Type_Standard_Complaint, 
                                                                                    'TDC Business Hours');
        insert entitlementList;

        //create new Case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = accountsList[0].Id;
        //caseList[0].Send_closer_confirmation_email_1__c = 'No';
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        insert caseList;

        List<Entitlement> entitlementsList = [SELECT Id FROM Entitlement WHERE AccountId = :accountsList[0].Id AND Type__c = :Label.Case_Type_Complaint];
        List<Case> casesList = [SELECT EntitlementId FROM Case WHERE Id IN :caseList];

        System.assertEquals(entitlementsList[0].Id, casesList[0].EntitlementId);
    }

    /*
    *@description: This method tests completeMilestones method in the CaseEntitlementHandler Class
    */
    @isTest
    static void completeMilestonesTest(){
        List<Case> casesList = new List<Case>([SELECT Id FROM Case WHERE Type__c = :Label.Case_Type_Complaint]);

        List<CaseMilestone> caseMilestonesListBeforeComplete = new List<CaseMilestone>([SELECT Id, IsCompleted 
                                                                                        FROM CaseMilestone 
                                                                                        WHERE CaseId = :casesList[0].Id]);

        System.assert(!caseMilestonesListBeforeComplete.isEmpty());

        for(CaseMilestone cm : caseMilestonesListBeforeComplete){
            System.assert(!cm.IsCompleted);
        }

        Set<Id> caseIdsSet = (new Map<Id,SObject>(casesList)).keySet();
        CaseEntitlementHandler.completeMilestones(caseIdsSet, System.now());

        List<CaseMilestone> caseMilestonesListAfterComplete = new List<CaseMilestone>([SELECT Id, IsCompleted
                                                                                    FROM CaseMilestone 
                                                                                    WHERE Id IN :caseMilestonesListBeforeComplete]);

        for(CaseMilestone cm : caseMilestonesListAfterComplete){
            System.assert(cm.IsCompleted);
        }
    }
}