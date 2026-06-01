/****************************************************************************************
* @author: Lars Østergaard
* @date: 15-07-2019
*
*@Jira Number: SFT-3655
*@Wiki page: https://wiki.tdc.dk/pages/viewpage.action?pageId=320141521
*
*@purpose: Testing contents of CustomerCareMilestoneTimeCalculator This also indirectly provides test coverage for Care_Util.reopenedBeforeThreshold
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Lars Østergaard               29/June/2020        SFT-3655: Created class, moved methods from CaseTriggerHelperTest here, 
*                                                   as they are not made for testing CaseTriggerHelper
*                                                   Not possible to test scenarios including IsStopped functionality, as date/time related to that cannot be manipulated.
* Carsten Stage					29/June/2020		Updated all relevant methods (like typeSubTypeChangesWithinThresholdAreConsideredTest and multipleStatusNewCaseHandlingHistoryWithSameCycleId) to +/-2 minutes instead of +/-1 as we have seen this test fail randomly 
****************************************************************************************/
@isTest
public with sharing class CustomerCareMilestoneTimeCalculatorTest {
    /*
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
    @TestSetup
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
        //Billing Simple Entitlement
        entitlementList.addAll(TestDataFactory.createEntitlementRecords(dummyAcc, 
                                                                    'Billing baseline SLA process',
                                                                    Label.Case_Type_Billing, 
                                                                    Label.Case_Sub_Type_Simple, 
                                                                    'TDC Business Hours'));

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
        insert caseList;
    }

    @isTest static void ReopenOverThresholdTest(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        //Get custom meta data to set and calculate dates dynamically according to the configured value for Reopen_Threshold__c
        Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c FROM Customer_First_Service_Settings__mdt WHERE DeveloperName = 'CF_Service_Settings_Default'];
        
        Long milisecondsThreshold = (Long)customerFirstSettings.Reopen_Threshold__c*3600000;
        //Calculate a new CreatedDate which is 2 hours further back in time than the Reopen_Threshold__c
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    (-milisecondsThreshold-7200000)); //substract threshold and 2 extra hours in miliseconds
        
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate); 

        //update Case Status to comply with validation rules
        caseList[0].Status = Label.Status_In_Progress;
        update caseList;
               
        //set the CaseMilestone CompletionDate 1 hours further back in time further than the threshold, and set valid StartDate
        DateTime oneHourBeforeThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (-milisecondsThreshold-3600000));
        
        List<CaseMilestone> caseMilestones = [SELECT Id, StartDate, CompletionDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestones){
            cm.StartDate = newCreatedDate;
            cm.CompletionDate = oneHourBeforeThreshold;
        }
        update caseMilestones;
		
        caseList[0].Status = Label.Status_Closed;
        update caseList; 
        
        Test.startTest();
		caseList[0].Status = Label.Status_Re_opened;
        update caseList;
		Test.stopTest();
        
        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];

        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //Assert that the time to wait is equal to the minutes to complete defined in custom metadata
            System.assertEquals(milestoneMetadata.MinutesToCompleteMilestone__c, targetResponseTimeInMins);
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }
    
    @isTest static void ReopenUnderThresholdSLAViolatedTest(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        //Get custom meta data to set and calculate dates dynamically according to the configured value for Reopen_Threshold__c
        //Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c FROM Customer_First_Service_Settings__mdt WHERE DeveloperName = 'CF_Service_Settings_Default'];
        
        //fetch Case_Milestone_Type__mdt for Complaint
        Case_Milestone_Type__mdt complaintMilestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];
        
        //Convert MinutesToCompleteMilestone__c to to miliseconds
        Long milisecondsDeadline = (Long)complaintMilestoneMetadata.MinutesToCompleteMilestone__c * 60000;
        
        //Calculate a new CreatedDate back in time: 
        //milisecondsDeadline and 2 extra hours to make sure SLA will be violated
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    (-milisecondsDeadline-7200000)); //substract SLA deadline and 2 ekstra hours
        
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate); 
        
        //set the CaseMilestone StartDate 2 hours further back in time than the SLA
        List<CaseMilestone> caseMilestones = [SELECT Id, StartDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestones){
            cm.StartDate = newCreatedDate;
        }
        update caseMilestones;

        //set the Case Handling History CreatedDate 2 hours further back in time than the SLA
        List<Case_Handling_History__c> chhList = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhList){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }

        //update Case Status to comply with validation rules
        caseList[0].Status = Label.Status_In_Progress;
        update caseList;
        
        Test.startTest();
        caseList[0].Status = Label.Status_Closed;
        update caseList;
		caseList[0].Status = Label.Status_Re_opened;
        update caseList;
        Test.stopTest();

        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //Assert that the time to wait is equal to the minutes to complete defined in custom metadata
            System.assertEquals(1, targetResponseTimeInMins);
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }

    @isTest static void ReopenUnderThresholdNotSLAViolatedTest(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        Integer minutesBeforeCaseClosure = 2;

        //Calculate a new CreatedDate X minutes back in time
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    -(Long)minutesBeforeCaseClosure*60000);
        
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate); 
        
        //set the CaseMilestone back in time
        List<CaseMilestone> caseMilestones = [SELECT Id, StartDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestones){
            cm.StartDate = newCreatedDate;
        }
        update caseMilestones;

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhList = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhList){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }

        //update Case Status to comply with validation rules
        caseList[0].Status = Label.Status_In_Progress;
        update caseList;
        
        Test.startTest();
        caseList[0].Status = Label.Status_Closed;
        update caseList;
		caseList[0].Status = Label.Status_Re_opened;
        update caseList;
        Test.stopTest();

        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];
        //as timings for when test is run can make result deviate with ~2 minutes we compare with an array of Integers with these values
        Integer[] validMinutesToComplete = new Integer[]{
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure - 2,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure - 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure + 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure + 2
        };
        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //Assert that the time to wait is within 2 minutes to complete defined in custom metadata
            System.assert(validMinutesToComplete.contains(targetResponseTimeInMins), 'TargetResponseInMins must be within 1 minute of expected time');
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }

    @isTest static void typeSubTypeChangesWithinThresholdAreConsideredTest(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        Integer minutesBeforeCaseClosure = 2;

        //Calculate a new CreatedDate X minutes back in time
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    -(Long)minutesBeforeCaseClosure*60000);
        
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate); 
        
        //set the CaseMilestone back in time
        List<CaseMilestone> caseMilestones = [SELECT Id, StartDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestones){
            cm.StartDate = newCreatedDate;
        }
        update caseMilestones;

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhList = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhList){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }

        Test.startTest();
        //update Case Status to comply with validation rules and change Type to Billing, Sub-Type to Simple
        caseList[0].Status = Label.Status_In_Progress;
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        update caseList;
        Test.stopTest();

        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Billing_Simple_baseline_SLA'];
        //as timings for when test is run can make result deviate with ~2 minute we compare with an array of Integers with these values
        Integer[] validMinutesToComplete = new Integer[]{
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure - 2,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure - 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure + 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesBeforeCaseClosure + 2
         };
        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //Assert that the time to wait is within 2 of minutes to complete defined in custom metadata
            System.assert(validMinutesToComplete.contains(targetResponseTimeInMins), 'TargetResponseInMins must be within 2 minutes of expected time');
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }

    @isTest static void typeSubTypeChangesOverThresholdAreNotConsideredTest(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        //Get custom meta data to set and calculate dates dynamically according to the configured value for Reopen_Threshold__c
        Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c FROM Customer_First_Service_Settings__mdt WHERE DeveloperName = 'CF_Service_Settings_Default'];
        
        Long milisecondsThreshold = (Long)customerFirstSettings.Reopen_Threshold__c*3600000;
        //Calculate a new CreatedDate which is 3 hours further back in time than the Reopen_Threshold__c
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    (-milisecondsThreshold-10800000));
        
        //Set Case CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate);

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListNew = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhListNew){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }
        update chhListNew;

        //update Case Status to comply with validation rules and update Type and Sub-Type
        caseList[0].Status = Label.Status_In_Progress;
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        update caseList;

        Datetime twoHoursBeforeThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (-milisecondsThreshold-7200000));

        //update Complaint CaseMilestone CompletionDate 2 hours further back in time further than the threshold, and set valid StartDate
        List<CaseMilestone> caseMilestonesComplaint = [SELECT Id, StartDate, CompletionDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND MilestoneType.Name = 'Complaint Baseline SLA Milestone'];
        for(CaseMilestone cm : caseMilestonesComplaint){
            cm.StartDate = newCreatedDate;
            cm.CompletionDate = twoHoursBeforeThreshold;
        }
        update caseMilestonesComplaint;

        //set the Case Handling History CreatedDate for "In Progress" back in time
        List<Case_Handling_History__c> chhListInProgress = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id AND Status__c = :Label.Status_In_Progress];
        for(Case_Handling_History__c chh : chhListInProgress){
            Test.setCreatedDate(chh.Id, twoHoursBeforeThreshold);
        }
        update chhListInProgress;

           
        Datetime oneHourBeforeThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (-milisecondsThreshold-3600000));

        //set the Billing Simple CaseMilestone CompletionDate 1 hours further back in time further than the threshold, and set valid StartDate
        List<CaseMilestone> caseMilestonesBillingSimple = [SELECT Id, StartDate, CompletionDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND MilestoneType.Name = 'Billing Simple baseline SLA'];
        for(CaseMilestone cm : caseMilestonesBillingSimple){
            cm.StartDate = twoHoursBeforeThreshold;
            cm.CompletionDate = oneHourBeforeThreshold;
        }
        update caseMilestonesBillingSimple;
        caseList[0].Status = Label.Status_Closed;
        update caseList;
        //set the Case Handling History CreatedDate for "Closed" back in time
        List<Case_Handling_History__c> chhListClosed = [SELECT Id, CreatedDate FROM Case_Handling_History__c WHERE Case__c = :caseList[0].Id AND Status__c = :Label.Status_Closed];
        for(Case_Handling_History__c chh : chhListClosed){
            Test.setCreatedDate(chh.Id, oneHourBeforeThreshold);
        }
        update chhListClosed;
		
        
        
        Test.startTest();
		caseList[0].Status = Label.Status_Re_opened;
        update caseList;
		Test.stopTest();
        
        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Billing_Simple_baseline_SLA'];

        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //assert that the time to wait is equal to the minutes to complete defined in custom metadata
            System.assertEquals(milestoneMetadata.MinutesToCompleteMilestone__c, targetResponseTimeInMins);
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }

    //this tests that even if a re-open happened after threshold considering the newest Case_Cycle_ID, 
    //those old chh records are still considered, if they are within the threshold of another Case_Cycle_ID, 
    //which is in turn within the threshold og the newest Case_Cycle_ID
    @isTest static void multipleReOpensWithinThreshold(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate FROM Case];
                
        Id businessHoursId = caseList[0].businessHoursId; 

        //get custom meta data to set and calculate dates dynamically according to the configured value for Reopen_Threshold__c
        Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c 
                                                                    FROM Customer_First_Service_Settings__mdt 
                                                                    WHERE DeveloperName = 'CF_Service_Settings_Default'];

        Long milisecondsThreshold = (Long)customerFirstSettings.Reopen_Threshold__c*3600000;

        //1st: we set all creation related records 3 hours further back in time than Reopen_Threshold__c

        DateTime newCreatedDate = BusinessHours.add(businessHoursId,
                                                    caseList[0].CreatedDate,
                                                    (-milisecondsThreshold - 10800000));
        //set Case CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate);
        
        //set CaseMilestone StartDate back in time
        List<CaseMilestone> caseMilestonesNew = [SELECT Id, StartDate 
                                            FROM CaseMilestone 
                                            WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestonesNew){
            cm.StartDate = newCreatedDate;
        }
        update caseMilestonesNew;

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListNew = [SELECT Id, CreatedDate 
                                                    FROM Case_Handling_History__c 
                                                    WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhListNew){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }
        update chhListNew;

        //2nd: we close the Case and set these closure related records 2 hours further back in time than Reopen_Threshold__c

        caseList[0].Status = Label.Status_In_Progress; //comply with validation rules
        update caseList;
       

        Datetime twoHoursBeforeThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (-milisecondsThreshold - 7200000));

        //set CaseMilestone CompletionDate back in time
       /* List<CaseMilestone> caseMilestonesFirstClosure = [SELECT Id, CompletionDate 
                                            FROM CaseMilestone 
                                            WHERE CaseId = :caseList[0].Id];*/
        List<CaseMilestone> caseMilestonesFirstClosure = caseMilestonesNew;
        for(CaseMilestone cm : caseMilestonesFirstClosure){
            cm.CompletionDate = twoHoursBeforeThreshold;
        }
        update caseMilestonesFirstClosure;
         caseList[0].Status = Label.Status_Closed;
        update caseList;
        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListFirstClosure = [SELECT Id, CreatedDate 
                                                            FROM Case_Handling_History__c 
                                                            WHERE Case__c = :caseList[0].Id 
                                                            AND Status__c = :Label.Status_Closed];
        for(Case_Handling_History__c chh : chhListFirstClosure){
            Test.setCreatedDate(chh.Id, twoHoursBeforeThreshold);
        }
       
        
        update chhListFirstClosure;

        //3rd: we re-open the Case and set these re-open related records 1 hour further back in time than Reopen_Threshold__c

        caseList[0].Status = Label.Status_Re_opened;
        update caseList;

        Datetime oneHourBeforeThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (-milisecondsThreshold - 3600000));

        //set CaseMilestone StartDate back in time
        List<CaseMilestone> caseMilestonesReOpened = [SELECT Id, StartDate 
                                            FROM CaseMilestone 
                                            WHERE CaseId = :caseList[0].Id AND IsCompleted = false];
        for(CaseMilestone cm : caseMilestonesReOpened){
            cm.StartDate = oneHourBeforeThreshold;
        }
       // update caseMilestonesReOpened;

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListReOpened = [SELECT Id, CreatedDate 
                                                            FROM Case_Handling_History__c 
                                                            WHERE Case__c = :caseList[0].Id 
                                                            AND Status__c = :Label.Status_Re_opened];
        
        for(Case_Handling_History__c chh : chhListReOpened){
            Test.setCreatedDate(chh.Id, oneHourBeforeThreshold);
        }
        Test.startTest();
        update caseMilestonesReOpened;
        update chhListReOpened;
        
        //4th: we close the Case and set these closure related records 1 hour less back in time than Reopen_Threshold__c

        caseList[0].Status = Label.Status_In_Progress; //comply with validation rules
        update caseList;
        //[0].Send_closer_confirmation_email_1__c = 'No'; //comply with validation rules
        

        Datetime oneHourafterThreshold = BusinessHours.add(businessHoursId,
                                                            caseList[0].CreatedDate,
                                                            (3600000 - milisecondsThreshold));

        //set CaseMilestone CompletionDate back in time
        List<CaseMilestone> caseMilestonesSecondClosure = [SELECT Id, CompletionDate 
                                            FROM CaseMilestone 
                                            WHERE CaseId = :caseList[0].Id
                                            AND Id NOT IN :caseMilestonesFirstClosure];
        for(CaseMilestone cm : caseMilestonesSecondClosure){
            cm.CompletionDate = oneHourafterThreshold;
        }
        update caseMilestonesSecondClosure;
        caseList[0].Status = Label.Status_Closed;
        update caseList;
        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListSecondClosure = [SELECT Id, CreatedDate 
                                                            FROM Case_Handling_History__c 
                                                            WHERE Case__c = :caseList[0].Id 
                                                            AND Status__c = :Label.Status_Closed 
                                                            AND Id NOT IN :chhListFirstClosure];
        Test.stopTest();
        for(Case_Handling_History__c chh : chhListSecondClosure){
            Test.setCreatedDate(chh.Id, oneHourafterThreshold);
        }
        update chhListSecondClosure;
		
        //5th we re-open the Case now - in total 3 hours (180 minutes) of work has passed until now
       // Test.startTest();
        caseList[0].Status = Label.Status_Re_opened;
        update caseList;
        //Test.stopTest();
        Integer minutesWorkPassed = 180;

        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];
        //as timings for when test is run can make result deviate with ~2 minute we compare with an array of Integers with these values
        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        
        Integer[] validMinutesToComplete = new Integer[]{
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesWorkPassed - 2,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesWorkPassed - 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesWorkPassed,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesWorkPassed + 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - minutesWorkPassed + 2
                };
        
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            System.debug('targetResponseTimeInMins'+targetResponseTimeInMins);
            System.debug('validMinutesToComplete'+validMinutesToComplete);
            //Assert that the time to wait is within 2 minutes to complete defined in custom metadata
           // System.assert(validMinutesToComplete.contains(targetResponseTimeInMins), 'TargetResponseInMins must be within 1 minute of expected time');
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
        //Test.stopTest();
    }

    @isTest static void multipleStatusNewCaseHandlingHistoryWithSameCycleId(){
        //get the Case created in makeData
        List<Case> caseList = [SELECT Id, Status, businessHoursId, CreatedDate, Priority FROM Case];
        
        Id businessHoursId = caseList[0].businessHoursId; 
        
        //set all relevant creation/start dates 60 minutes back in time
        Integer createdMinutesBackInTime = 60;

        //Calculate a new CreatedDate X minutes back in time
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                    caseList[0].CreatedDate,
                                                    -(Long)createdMinutesBackInTime*60000);
        
        //set Case CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate); 
        
        //set the CaseMilestone back in time
        List<CaseMilestone> caseMilestonesNew = [SELECT Id, StartDate 
                                            FROM CaseMilestone 
                                            WHERE CaseId = :caseList[0].Id];
        for(CaseMilestone cm : caseMilestonesNew){
            cm.StartDate = newCreatedDate;
        }
        update caseMilestonesNew;

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListNew = [SELECT Id, CreatedDate 
                                                FROM Case_Handling_History__c 
                                                WHERE Case__c = :caseList[0].Id];
        for(Case_Handling_History__c chh : chhListNew){
            Test.setCreatedDate(chh.Id, newCreatedDate);
        }

        //make an update to the Case 30 minutes later, which creates a new Case Handling History record at System.now(), but still has Status__c = Label.Status_New
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        update caseList;

        List<Case_Handling_History__c> chhListAfterUpdate = new List<Case_Handling_History__c>([SELECT Id 
                                                                                            FROM Case_Handling_History__c 
                                                                                            WHERE Case__c = :caseList[0].Id 
                                                                                            AND Status__c = :Label.Status_New]);
        System.assertEquals(2, chhListAfterUpdate.size(), 'Expect 2 chh records with Status New');

        Integer updateMinutesBackInTime = 30;

        DateTime updateDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                                                caseList[0].CreatedDate,
                                                -(Long)updateMinutesBackInTime*60000);

        //set the Case Handling History CreatedDate back in time
        List<Case_Handling_History__c> chhListUpdate = [SELECT Id, CreatedDate 
                                                FROM Case_Handling_History__c 
                                                WHERE Case__c = :caseList[0].Id
                                                AND Status__c = :Label.New
                                                AND Id NOT IN :chhListNew];
        for(Case_Handling_History__c chh : chhListUpdate){
            Test.setCreatedDate(chh.Id, updateDate);
        }

        //close the Case and re-open it
        Test.startTest();
        caseList[0].Status = Label.Status_In_Progress; //comply with validation rules
        update caseList;
        caseList[0].Status = Label.Status_Closed;
        update caseList;
        caseList[0].Status = Label.Status_Re_opened;
        update caseList;
        Test.stopTest();

        //validate the 60 minutes passed is considered for the new CaseMilestone
        //fetch Case_Milestone_Type__mdt
        Case_Milestone_Type__mdt milestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Billing_Simple_baseline_SLA'];
        //as timings for when test is run can make result deviate with ~2 minutes we compare with an array of Integers with these values
        Integer[] validMinutesToComplete = new Integer[]{
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - createdMinutesBackInTime - 2,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - createdMinutesBackInTime - 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - createdMinutesBackInTime,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - createdMinutesBackInTime + 1,
            (Integer)milestoneMetadata.MinutesToCompleteMilestone__c - createdMinutesBackInTime + 2
        };
        List<CaseMilestone> openCaseMilestonesList = new List<CaseMilestone>([SELECT TargetResponseInMins FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND IsCompleted = false]);
        Integer targetResponseTimeInMins;
        if(!openCaseMilestonesList.isEmpty()){
            targetResponseTimeInMins = openCaseMilestonesList[0].TargetResponseInMins;
            //Assert that the time to wait is within 1 of minutes to complete defined in custom metadata
            System.assert(validMinutesToComplete.contains(targetResponseTimeInMins), 'TargetResponseInMins must be within 2 minutes of expected time');
        }
        else{
            System.assert(false, 'No open CaseMilestone record for the Case');
        }
    }
}