/****************************************************************************************
* @author: Lars Østergaard
* @date: 15-07-2019
*
*@Jira Number: SFT-1511
*
*@test class: CaseTriggerHelperTest
*@purpose: Testing contents of CaseTriggerHelper
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
* Lars Østergaard               16/Oct/2019         SFT-2429: Extra assert in reAssignOwnerForSecretAccountTest for status validation, new method: noStatusChangeWhenCaseAlreadySecretTest
* Lars Østergaard               24/Feb/2020         SFT-2854: Added runAssignmentRuleOnAccountChangedFromNullToNotNullOnStandardInquiryCaseTest() for the story
*                                                           Also added processPriorityOnReopenOverThresholdTest() and processPriorityOnReopenUnderThresholdSLAViolatedTest()
*                                                           to have sufficient test coverage for Care_Util and CustomerCareMilestoneTimeCalculator on Milestone related functionality
* Lars Østergaard               20/Apr/2020         SFT-3220: Added new method: reAssignCaseUpdateAssignmentTogglerSetReadyForWorkTest
* Vishal Nayak                  03/Jun/2020         Assignment rules were not getting fired so introduced a new method. 'insertCaseListWithAssignmentRuleTrigger'. Method is called when we want assignment rules to be fired   
* Lars Østergaard               29/Jun/2020         Removed test methods for CustomerCareMilestoneTimeCalculator and moved them into CustomerCareMilestoneTimeCalculatorTest
* Vishal Nayak                  21/July/2020        SFT-3139: Code Optimization & Implementation of Trigger framework for Case. Added below 2 methods
                                                            associateCaseWithAccountContactforKisNumberTest & associateCaseWithAccountContactforCVRTestforCVRTest 
* Lars Østergaard               04/Sep/2020         SFT-3722: Moved test methods to test valdiateSubTypeFromSimpleToEnterprise into this test class
                                                            Updated assignOwnerForAdministrativeCaseTest to set Planned status on ACM creation
* Vishal Nayak                  28/Jan/2021         SFT-4570: Added methods
                                                            validateLIDorBanNegative
                                                            validateLIDorBanPositive
                                                            validateLIDorBanDuplicatesPositive
                                                            testInsertNewDuplicateLIDBANofCasePositive
                                                            testInsertNewLIDBANofCaseNegative
                                                            testInsertNewLIDBANofCasePositive

* Carsten Stage                 9/Feb/2021          SFT-4374 Technician in Vain added methods:
                                                            testTechnicianInVainWithEmails
                                                            testTechnicianInVainWithOutEmails
                                                            testTechnicianInVainRandomSubjectWithOutEmails

* Carsten Stage                 17/Feb/2021         SFT-4518: Added method changeOwnerOnSecretCaseNonSecretGroupMemberTest
* Lars Østergaard               09/June/2021        SFT-5182: Added method to verify that Blue Prism Integration User can add KIS Number, CVR Number or even Supplied email in an update, and the Case then gets related to the right Account 
* Lars Østergaard               23/June/2021        SFT-5277: Added method apiUserUpdateCaseFromWaitingForCustomerStartMilestone to test a specific scenario - parts of this is also testing CaseBeforeSaveFlow functionality
* Carsten Stage                 10/March/2022       SFT-6185: Changed methods reAssignCaseUpdateAssignmentTogglerSetReadyForWorkTest and runAssignmentRuleOnAccountChangedFromNullToNotNullOnStandardInquiryCaseTest to handle that Standard Inquiry is not placed in S: Visitation anymore (will go through Omni Channel queue)
changeOwnerOnCaseReadyforWorkAsssignedQueueTest
* Vishal Nayak                  16/May/2022         SFT-4713: Added methods to split original changeOwnerOnCaseTest to the below methods.
                                                    changeOwnerOnCaseReadyforWorkAsssignedQueueTest
                                                    changeOwnerOnCaseReadyforWorkReserveforMyselfTest
                                                    changeOwnerOnCaseReserveUserReserveMySelfTest
* David Wiklund                 6/May/2024          SFT-8108 Create users for tests
****************************************************************************************/

@isTest
private class CaseTriggerHelperTest {
    /*
    * @description this method helps in setting up necessary data which we can use in other methods.
    */
    @TestSetup
    static void makeData() {
        //create dummy account
        Account dummyAcc = new Account();
        dummyAcc.Name = Label.Dummy_Account_Name;
        dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        //create Entitlement
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList, 'complaint baseline sla process', Label.Case_Type_Complaint,
                Label.Case_Sub_Type_Standard_Complaint, 'TDC Business Hours');
        insert entitlementList;
        //create new accounts - [0] normal Enterprise Solutions, [1] secret Enterprise Solutions [2] normal Business Solutions [3] MBV Enterprise Solutions
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'KA');
        //make second Account in List secret
        accountList[0].CVR__c = '123456';
        accountList[1].Secret_Account__c = true;
        accountList[1].CVR__c = '654987';
        accountList[2].Segment_Level2__c = 'B';
        accountList[3].Segment_Level4__c = Label.Segment_Level4_MBV;
        accountList[3].CVR__c = '654321';
        accountList[3].KIS_Number__c = '123-456-789';
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@gmail.com';
        insert contactList;
        //create new user
        List<Profile> profileList = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_STANDARD_USER OR Name =: Dictionary.PROFILE_NAME_MINIMUM_ACCESS ORDER BY Name ASC];
        List<User> userList = TestDataFactory.createUserRecords(2, profileList[1].Id);
        userList[0].MID__c = 'XYZ332';
        userList[1].MID__c = 'XYZ987';

        List<Id> permissionSetId = new List<Id>{
                [SELECT Id FROM PermissionSet WHERE Name = 'Blue_Prism_Integration_Permission_Set'].Id
        };
        List<String> groupNames = new List<String>{
                'Case_Integration_Users', 'Customer_Care_organisation', 'Classic_Template_Admins', 'All_Internal_TDC_Users' };
        List<Group> integrationGroups = [SELECT Id FROM Group WHERE DeveloperName IN :groupNames];
        userList.addAll(TestDataFactory.createUserRecordsNamedProfile(false, 0, 1, profileList[0].Id, permissionSetId));
        userList[2].Username = System.Label.Blue_Prism_Integration_Username + '.test';

        insert userList;

        System.runAs(new User(Id = UserInfo.getUserId())) {
            List<GroupMember> GMList = new List<GroupMember>();
            for (Group gr : integrationGroups) {
                GMList.add(new GroupMember(GroupId = gr.Id, UserOrGroupId = userList[2].Id));
            }
            insert GMList;
        }

        List<Case> caseList = TestDataFactory.getCasesWithAccountContact(1, 'Customer_Care_Service', false);
        caseList[0].subject = 'Manual Case Creation';
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        caseList[0].Origin = 'Manual';
        insert caseList;

    }

    /*
    *   Method    : reAssignOwnerForSecretAccountTest
    *   Purpose   : This method tests reassignment of owner for Cases where related Account is changed to a secret Account and that status is updated
    */
    @isTest static void reAssignOwnerForSecretAccountTest() {
        test.startTest();
        //create new case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        insert caseList;
        //update related account to secret
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true Limit 1].Id;
        update caseList;
        test.stopTest();
        //get inserted case
        Case insertedCase = [SELECT Id, ownerId, Status FROM Case WHERE Id = :caseList[0].Id];
        //get id from secret queue
        Assert.areEqual(System.Label.Status_Ready_for_Work, insertedCase.Status, 'Status should be ready for work'); //assert if status is correctly updated
    }

    /*
    *   Method    : associateCaseWithAccountContactforKisNumberTest
    *   Purpose   : This method tests if case get associated with Account and contact for given kiss number
    */
    @isTest static void associateCaseWithAccountContactforKisNumberTest() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(3, accountRecordTypeId, 'KA');
        accountList[0].KIS_Number__c = '12121717';
        insert accountList;
        test.startTest();
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Web_Kis_number__c = '12121717';
        caseList[0].Origin = 'Web - Self Service';
        caseList[0].SuppliedEmail = 'test@gmail.com';
        caseList[0].subject = 'Account with Kis number';
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        insert caseList;
        test.stopTest();
        Case insertedCase = [SELECT Id, OwnerId, AccountId FROM Case WHERE Subject = 'Account with Kis number'];
        Id accountId = [SELECT Id FROM Account WHERE KIS_Number__c = '12121717'].Id;
        Assert.areEqual(accountId, insertedCase.AccountId, 'Account Id should be in the Case');
    }

    /*
    *   Method    : associateCaseWithAccountContactforSingleCVRTest
    *   Purpose   : this is a method used to test if Cases are associated with Account & Contact for a unique CVR Number
    */
    @isTest static void associateCaseWithAccountContactforSingleCVRTest() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(2, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '36057326';
        insert accountList;
        test.startTest();
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].CVR_number__c = '36057326';
        caseList[0].Origin = 'Web - Self Service';
        caseList[0].SuppliedEmail = 'test@gmail.com';
        caseList[0].subject = 'Account with CVR';
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        insert caseList;
        test.stopTest();
        Case insertedCase = [SELECT Id, OwnerId, AccountId FROM Case WHERE Subject = 'Account with CVR'];
        Id accountId = [SELECT Id, Segment_Level4__c FROM Account WHERE CVR__c = '36057326'].Id;
        Assert.areEqual(accountId, insertedCase.AccountId, 'Account Id should be in the Case');
    }

    /*
    *   Method    : associateCaseWithAccountContactforMultipleCVRTest
    *   Purpose   : this is a method used to test if Cases are associated with Account & Contact when multiple associated with a given CVR
    */
    @isTest static void associateCaseWithAccountContactforMultipleCVRTest() {
        test.startTest();
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(2, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '36057326';
        accountList[1].CVR__c = '36057326';
        insert accountList;
        Contact contact = [SELECT email FROM Contact WHERE email = 'test@gmail.com'];
        contact.email = 'test121@gmail.com';
        update contact;
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].CVR_number__c = '36057326';
        caseList[0].Origin = 'Web - Self Service';
        caseList[0].SuppliedEmail = 'test121@gmail.com';
        caseList[0].subject = 'Account with multiple CVR';
        caseList[0].Type__c = Label.Case_Type_Billing;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        insert caseList;
        test.stopTest();
        Id contactAccountId = [SELECT accountId FROM Contact WHERE email = 'test121@gmail.com'].AccountId;
        Case insertedCase2 = [SELECT Id, OwnerId, AccountId FROM Case WHERE Subject = 'Account with multiple CVR'];
        Assert.areEqual(contactAccountId, insertedCase2.AccountId, 'ContactAccountId should be in the Case accountId');
    }


    /*
    *   Purpose   : This method tests reassignment of owner for Cases where related Account is changed to an Account with different segment level 2 or 4.
    */
    @isTest static void changeAccOnCaseToDiffSegmentLevelTest() {
        test.startTest();
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        Id accountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        Id contactId = [SELECT Id FROM Contact Limit 1].Id;
        for (Case caseObj : caseList) {
            caseObj.AccountId = accountId;
            caseObj.ContactId = contactId;
            caseObj.Assignment_Toggler__c = false;
            caseObj.Type__c = Label.Case_Type_Complaint;
            caseObj.Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        }
        insert caseList;
        List<Case> caseObj = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Reserve_for_a_User__c, Assignment_Toggler__c, ownerId from Case where id = :caseList[0].id];
        caseObj[0].Reserve_for_myself__c = false;
        caseObj[0].Reserve_for_a_User__c = null;
        caseObj[0].Assignment_Toggler__c = !caseObj[0].Assignment_Toggler__c;
        update caseObj[0];
        caseObj = [Select id, status, ownerId from Case where id = :caseObj[0].id];
        List<Group> groupObj = [select Id, type from Group where Id = :caseObj[0].ownerId limit 1];
        Assert.isNotNull(groupObj, 'Should not be null');
        Id changedAccountId = [SELECT Id FROM Account WHERE Segment_Level4__c = :Label.Segment_Level4_MBV Limit 1].Id;
        test.stopTest();
        caseObj[0].AccountId = changedAccountId;
        update caseObj[0];
    }
    /*
    *   Method    : noStatusChangeWhenCaseAlreadySecretTest
    *   Purpose   : This method tests that no status update happens when a new secret case without account afterwards gets a secret account relation
    */
    @isTest static void noStatusChangeWhenCaseAlreadySecretTest() {
        test.startTest();
        //create new secret case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Secret_Case__c = true;
        insert caseList;
        //update case with a secret Account
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true Limit 1].Id;
        update caseList;
        test.stopTest();
        //get inserted case
        Case insertedCase = [SELECT Id, Status FROM Case WHERE Id = :caseList[0].Id];
        Assert.areEqual(System.Label.Status_New, insertedCase.Status, 'Status should be New'); //assert if status is still New
    }

    @isTest static void runAssignmentRuleOnAccountChangedFromNullToNotNullOnStandardInquiryCaseTest() {
        //Create new case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = Label.Case_Type_Inquiry;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Inquiry;
        caseList[0].Origin = 'Email - erhverv@tdc.dk';
        caseList[0].Subject = 'AccountChangeTestCase';
        caseList[0].Reason_for_missing_Account_Contact__c = 'None';
        insertCaseListWithAssignmentRuleTrigger(caseList);
        Case insertedCase = [SELECT Id, OwnerId FROM Case WHERE Subject = 'AccountChangeTestCase'];
        //Validate the inserted Case is assigned to a Omni-channel Queue
        Assert.isNotNull([SELECT Id, QueueRoutingConfigId FROM Group WHERE Id = :insertedCase.OwnerId].QueueRoutingConfigId, 'Should not be Null');
        Test.startTest();
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Segment_Level2__c = 'B' AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        update caseList;
        updateCaseListWithAssignmentRuleTrigger(caseList);
        Test.stopTest();
        Case updatedCase = [SELECT Id, OwnerId FROM Case WHERE Subject = 'AccountChangeTestCase'];
        // Validate the inserted Case is still assigned to an Omni-channel Queue
        Assert.isNotNull([SELECT QueueRoutingConfigId FROM Group WHERE Id = :updatedCase.OwnerId].QueueRoutingConfigId, 'QueueRoutingConfigId should not be null');
    }

    @isTest static void reAssignCaseUpdateAssignmentTogglerSetReadyForWorkTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = Label.Case_Type_Inquiry;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Inquiry;
        caseList[0].Subject = 'Change reason for missing Account on Case in Service Inquiry Standard BS Priority 4';
        caseList[0].Origin = 'Email - erhverv@tdc.dk';
        caseList[0].Reason_for_missing_Account_Contact__c = 'None';
        insertCaseListWithAssignmentRuleTrigger(caseList);
        //Validate that the Case is assigned to the Business Solutions Queue
        Id QueueId = [SELECT Id FROM Group WHERE Name = 'Service Inquiry Standard BS Priority 4'].Id;
        Id caseOwnerId = [SELECT OwnerId FROM Case WHERE Subject = 'Change reason for missing Account on Case in Service Inquiry Standard BS Priority 4'].OwnerId;
        Assert.areEqual(QueueId, caseOwnerId, 'queue should be owner on case');

        Test.startTest();
        caseList[0].Reason_for_missing_Account_Contact__c = 'Other';
        update caseList;
        Test.stopTest();

        //Validate that the Case is still assigned to a Business Solutions Queue
        QueueId = [SELECT Id FROM Group WHERE Name = 'Service Inquiry Standard BS Priority 4'].Id;
        caseOwnerId = [SELECT OwnerId FROM Case WHERE Subject = 'Change reason for missing Account on Case in Service Inquiry Standard BS Priority 4'].OwnerId;
        Assert.areEqual(QueueId, caseOwnerId, 'Queue should be owner on Case');
    }

    /*
    *   Method    : processPriorityOnReopenOverThresholdTest
    *   Purpose   : To have sufficient test coverage for Care_Util and CustomerCareMilestoneTimeCalculator on Milestone related functionality
    */
    @isTest static void processPriorityOnReopenOverThresholdTest() {
        //Create new case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        //caseList[0].Send_closer_confirmation_email_1__c = 'No';
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        insert caseList;
        Id businessHoursId = [SELECT Id FROM BusinessHours WHERE IsDefault = true].Id;
        //Get custom meta data to set and calculate dates dynamically according to the configured value for Reopen_Threshold__c
        Customer_First_Service_Settings__mdt customerFirstSettings = [SELECT Reopen_Threshold__c FROM Customer_First_Service_Settings__mdt WHERE DeveloperName = 'CF_Service_Settings_Default'];
        //Calculate a new CreatedDate which is 2 hours further back in time than the Reopen_Threshold__c
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                DateTime.now(), //now() is almost the same as Case CreatedDate
                (-(Long) customerFirstSettings.Reopen_Threshold__c * 3600000) - 7200000); //substract threshold and 2 extra hours in miliseconds
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate);
        //close the Case
        caseList[0].Status = 'In Progress'; //comply with validation rules
        update caseList;
        caseList[0].Status = 'Closed';
        update caseList;
        //set CreatedDate back in time for the Case Handling History record created until now for the Case
        for (Case_Handling_History__c CHH : [SELECT Id FROM Case_Handling_History__c WHERE Case__r.Id = :caseList[0].Id]) {
            Test.setCreatedDate(CHH.Id, newCreatedDate); //set CreatedDate back in time
        }
        Test.startTest();
        caseList[0].Status = 'Re-opened';
        update caseList;
        Test.stopTest();
        //fetch Case_Milestone_Type__mdt for Complaint
        Case_Milestone_Type__mdt complaintMilestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];
        //select the milestone type to test with
        MilestoneType[] mtList = [SELECT Id FROM MilestoneType WHERE Name = :complaintMilestoneMetadata.Label LIMIT 1];
        //re-calculate milestone timing
        CustomerCareMilestoneTimeCalculator calculator = new CustomerCareMilestoneTimeCalculator();
        Integer actualTriggertime = calculator.calculateMilestoneTriggerTime(caseList[0].Id, mtList[0].Id);
        //Assert that the time to wait is equal to the minutes to complete defined in custom metadata
        Assert.areEqual(complaintMilestoneMetadata.MinutesToCompleteMilestone__c, actualTriggertime, 'Time should be the same');
    }


    /*
    *   Method    : processPriorityOnReopenUnderThresholdSLAViolatedTest
    *   Purpose   : To have sufficient test coverage for Care_Util and CustomerCareMilestoneTimeCalculator on Milestone related functionality
    */
    @isTest static void processPriorityOnReopenUnderThresholdSLAViolatedTest() {
        //Create new case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        caseList[0].ContactId = [SELECT Id FROM Contact Limit 1].Id;
        //caseList[0].Send_closer_confirmation_email_1__c = 'No';
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        insert caseList;
        Id businessHoursId = [SELECT Id FROM BusinessHours WHERE IsDefault = true].Id;
        //fetch Case_Milestone_Type__mdt for Complaint
        Case_Milestone_Type__mdt complaintMilestoneMetadata = [SELECT MinutesToCompleteMilestone__c, Label FROM Case_Milestone_Type__mdt WHERE DeveloperName = 'Complaint_baseline_SLA_Milestone'];
        Long milisecondsToCompleteMilestone = (Long) complaintMilestoneMetadata.MinutesToCompleteMilestone__c * 60000;
        //Calculate a new CreatedDate which is milisecondsToCompleteMilestone and 2 extra hours to make sure SLA will be violated
        DateTime newCreatedDate = BusinessHours.add(businessHoursId, //count only in Business Hours
                DateTime.now(), //now() is almost the same as Case CreatedDate
                (-milisecondsToCompleteMilestone - 7200000)); //substract SLA deadline and 2 ekstra hours
        //set CreatedDate back in time
        Test.setCreatedDate(caseList[0].Id, newCreatedDate);
        //update Case Status to comply with validation rules
        caseList[0].Status = 'In Progress';
        update caseList;
        //set CreatedDate back in time for the Case Handling History record created until now for the Case
        for (Case_Handling_History__c CHH : [SELECT Id FROM Case_Handling_History__c WHERE Case__r.Id = :caseList[0].Id]) {
            Test.setCreatedDate(CHH.Id, newCreatedDate); //set CreatedDate back in time
        }
        //set StartDate back in time for CaseMilestone records
        List<CaseMilestone> caseMilestones = [SELECT Id, StartDate, CompletionDate FROM CaseMilestone WHERE CaseId = :caseList[0].Id AND MilestoneType.Name = 'Complaint Baseline SLA Milestone'];
        for (CaseMilestone cm : caseMilestones) {
            cm.StartDate = newCreatedDate;
        }
        update caseMilestones;
        Test.startTest();
        caseList[0].Status = 'Closed';
        update caseList;
        caseList[0].Status = 'Re-opened';
        update caseList;
        Test.stopTest();
        //select the milestone type to test with
        MilestoneType[] mtList = [SELECT Id FROM MilestoneType WHERE Name = :complaintMilestoneMetadata.Label LIMIT 1];
        //re-calculate milestone timing
        CustomerCareMilestoneTimeCalculator calculator = new CustomerCareMilestoneTimeCalculator();
        Integer actualTriggertime = calculator.calculateMilestoneTriggerTime(caseList[0].Id, mtList[0].Id);
        //Assert that the time to wait is 1 as this is the returned value returned from calculator.calculateMilestoneTriggerTime, if SLA is supposed to be violated
        Assert.areEqual(1, actualTriggertime, 'Actual trigger time should be 1');
    }

    /*
    *   Method    : triggerAutoresponseWebInternalOutlookTest
    *   Purpose   : To test if Auto response for email alerts works when case origin Web, Internal & Outlook
    */
    @isTest static void triggerAutoresponseWebInternalOutlookTest() {
        List<Case> caseList = TestDataFactory.getCasesWithAccountContact(5, 'Customer_Care_Service', false);
        caseList[0] = getCaseList(caseList[0], System.Label.Case_Origin_Web);
        caseList[1] = getCaseList(caseList[1], System.Label.Case_Origin_Web_Open_Pages);
        caseList[2] = getCaseList(caseList[2], System.Label.Case_Origin_Web_Self_Service);
        caseList[3] = getCaseList(caseList[3], System.Label.Case_Origin_Manual);
        caseList[4] = getCaseList(caseList[4], System.Label.Case_Origin_Outlook);
        //    caseList[5] = getErrorCaseList(caseList[5], System.Label.Case_Origin_Web_Self_Service_Error);
        insert caseList;

        List<Case> afterInsert = [SELECT Id, contact.Email FROM Case];

        List<EmailMessage> emailMsgList = New List<EmailMessage>();
        integer i = 0;
        for (i = 0; i <= 5; i++) {
            EmailMessage email = new EmailMessage();
            email.FromAddress = 'autosvarerhverv@tdc.dk';
            email.Incoming = True;
            email.ToAddress = 'test@gmail.com';
            email.Subject = 'Test email';
            email.HtmlBody = 'Test email body';
            email.ParentId = afterInsert[i].Id;

            emailMsgList.add(email);
        }
        insert emailMsgList;

        for (Case caseObj : caseList) {
            TestDataFactory.assertCheckforEmailAlerts(caseObj.id, '3', 'autosvarerhverv@tdc.dk', caseObj.contact.Email);
        }
    }

    /*
    *   Method    : getCaseList
    *   Purpose   : Insert the case list and trigger the assignment rule for those cases.
    */
    private static Case getCaseList(Case c, String caseOrigin) {
        c.Origin = caseOrigin;
        c.type__c = 'Billing';
        c.sub_type__c = 'Simple';
        return c;
    }

    /*
    * Tests CaseTriggerHelper.valdiateSubTypeFromSimpleToEnterprise - positive/negative scenario
    //SFT-8229 valdiateSubTypeFromSimpleToEnterprise Enterprise logic removed
    */

    /*
    *   Method    : insertCaseListWithAssignmentRuleTrigger
    *   Purpose   : Insert the case list and trigger the assignment rule for those cases.
    */
    private static void insertCaseListWithAssignmentRuleTrigger(List<Case> caseList) {
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule = true;
        Database.insert(Caselist, dmo);
    }

    /*
    *   Method    : insertCaseListWithAssignmentRuleTrigger
    *   Purpose   : Insert the case list and trigger the assignment rule for those cases.
    */
    private static void updateCaseListWithAssignmentRuleTrigger(List<Case> caseList) {
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule = true;
        Database.update(caselist, dmo);
    }
    /*
  *   Method    : deleteCaseTest
  *   Purpose   : This method is used for test coverage for GDPR when a case is deleted
  */
    @isTest static void deleteCaseTest() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        insert accountList;
        test.startTest();
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = accountList[0].id;
        caseList[0].subject = 'Account with CVR';
        insert caseList;
        Case insertedCase = [SELECT Id, OwnerId, AccountId FROM Case WHERE Subject = 'Account with CVR'];
        delete insertedCase;
        test.stopTest();
        List<Case> deletedCaseList = [SELECT Id, OwnerId, AccountId FROM Case WHERE Subject = 'Account with CVR'];
        Assert.areEqual(0, deletedCaseList.size(), 'No remaining cases');
    }

    /*
    *   Method    : testInsertNewLIDBANofCasePositive
    *   Purpose   : Test all the possible positive scenario for adding LID or Ban SFT-3688 && SFT-4570
    */
    @isTest static void testInsertNewLIDBANofCasePositive() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(10, caseRecordTypeId);
        // Validate if Case gets created for LID of 8 digits & BAN of 9 digits
        caseList[0].Add_LIDs__c = '12345678';
        caseList[0].Add_Account_Numbers__c = '123456789';
        // Validate if Case gets created for LID starting with frist characters as alphabets & space in BAN
        caseList[1].Add_LIDs__c = 'AB345678';
        caseList[1].Add_Account_Numbers__c = '1234 56700';
        // Validate if Case gets when multiple LID & BAN seperated with comma
        caseList[2].Add_LIDs__c = '87654321,87654300';
        caseList[2].Add_Account_Numbers__c = '123456711,123456722';
        // Validate if Case gets when multiple LID & BAN seperated with semi comma
        caseList[3].Add_LIDs__c = '66654321;66654300';
        caseList[3].Add_Account_Numbers__c = '663456711;663456722';
        // Validate if Case gets when multiple LID & BAN with whitespace in between
        caseList[4].Add_LIDs__c = '6665 4421 , 6665  4400 , ';
        caseList[4].Add_Account_Numbers__c = '6634 54411 ;  6634 544 22 , ';
        // Validate if Case gets when multiple LID & BAN with whitespace in between
        caseList[5].Add_LIDs__c = '66654420€66654409';
        caseList[5].Add_Account_Numbers__c = '663454419%663454429';
        // Validate if System handles duplicates in the Add Lids & Account Numbers.
        caseList[6].Add_LIDs__c = '66654321,66654321';
        caseList[6].Add_Account_Numbers__c = '663456123,663456123';
        caseList[7].Add_LIDs__c = '66654399\t66654388';
        caseList[7].Add_Account_Numbers__c = '663456166\t663456177';

        insert caseList;
        validateLIDorBan(caseList[0].id, '12345678', '123456789');
        validateLIDorBan(caseList[1].id, 'AB345678', '123456700');
        validateLIDorBan(caseList[2].id, '87654321' + '\n' + '87654300', '123456711' + '\n' + '123456722');
        validateLIDorBan(caseList[3].id, '66654321' + '\n' + '66654300', '663456711' + '\n' + '663456722');
        validateLIDorBan(caseList[4].id, '66654421' + '\n' + '66654400', '663454411' + '\n' + '663454422');
        validateLIDorBan(caseList[5].id, '66654420' + '\n' + '66654409', '663454419' + '\n' + '663454429');
        validateLIDorBan(caseList[6].id, '66654321', '663456123');
        validateLIDorBan(caseList[7].id, '66654399' + '\n' + '66654388', '663456166' + '\n' + '663456177');
    }

    /*
    *   Method    : testInsertNewLIDBANofCaseNegative
    *   Purpose   : Test all the possible negative scenario for adding LID or Ban SFT-3688 && SFT-4570
    */
    @isTest static void testInsertNewLIDBANofCaseNegative() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(10, caseRecordTypeId);
        // Validate if Case is not created when LID is of not 9 digits
        caseList[0].Add_LIDs__c = '123456789';
        String expectedErrorMsg = 'LID ' + System.Label.ValidFormatLIDBAN + ' ' + caseList[0].Add_LIDs__c;
        validateLIDorBanValidationMessages(caseList[0], expectedErrorMsg);
        // Validate if Case is not created when BAN is of not 8 digits
        caseList[1].Add_Account_Numbers__c = '12345678';
        expectedErrorMsg = 'BAN ' + System.Label.ValidFormatLIDBAN + ' ' + caseList[1].Add_Account_Numbers__c;
        validateLIDorBanValidationMessages(caseList[1], expectedErrorMsg);
        // Validate if Case is not created when LID has more than 2 aphanumeric characters in the beginning
        caseList[2].Add_LIDs__c = 'ABC87654,87654300';
        caseList[2].Add_Account_Numbers__c = '123456711,123456722';
        expectedErrorMsg = 'LID ' + System.Label.ValidFormatLIDBAN + ' ABC87654';
        validateLIDorBanValidationMessages(caseList[2], expectedErrorMsg);
        // Validate if Case is not created when BAN contains alphabets
        caseList[3].Add_LIDs__c = '66654321;66654300';
        caseList[3].Add_Account_Numbers__c = '663456ABC,663456722';
        expectedErrorMsg = 'BAN ' + System.Label.ValidFormatLIDBAN + ' 663456ABC';
        validateLIDorBanValidationMessages(caseList[3], expectedErrorMsg);
    }

    /*
    *   Method    : testInsertNewDuplicateLIDBANofCasePositive
    *   Purpose   : Test all the possible positive scenario for handling duplicates for LID or Ban SFT-3688 && SFT-4570
    */
    @isTest static void testInsertNewDuplicateLIDBANofCase() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(2, caseRecordTypeId);
        // Validate when the given LID or Ban already exists in the system and we trying to add the same again
        caseList[0].Add_LIDs__c = '66654321';
        caseList[0].Add_Account_Numbers__c = '663456123';
        validateLIDorBanDuplicates(caseList[0], '66654321', '663456123');
        // Validate when the multiple same LID or Ban already exists in the system and we trying to add the same again
        caseList[1].Add_LIDs__c = '66654321,66654322, 66654321';
        caseList[1].Add_Account_Numbers__c = '663456123,663456125,663456123';
        validateLIDorBanDuplicates(caseList[1], '66654321' + '\n' + '66654322', '663456123' + '\n' + '663456125');
    }

    /*
    *   Method    : validateLIDorBanDuplicatesPositive
    *   Purpose   : Utility Method to support testInsertNewDuplicateLIDBANofCasePositive.
                    It will try to insert the LID or BAN and update the same again to validate if the system handles duplicates
    */
    private static void validateLIDorBanDuplicates(Case caseObj, String expectedLid, String expectedBan) {
        insert caseObj;
        caseObj.Add_LIDs__c = expectedLid;
        caseObj.Add_Account_Numbers__c = expectedBan;
        update caseObj;
        Case insertedCaseValidLidBan = [SELECT Id, All_LIDs__c, All_Account_Numbers__c FROM Case WHERE id = :caseObj.id];
        Assert.areEqual(expectedLid, insertedCaseValidLidBan.All_LIDs__c, 'Should be same as case LID');
        Assert.areEqual(expectedBan, insertedCaseValidLidBan.All_Account_Numbers__c, 'Should be same as case accountNumbers');
    }

    /*
    *   Method    : validateLIDorBanPositive
    *   Purpose   : Utility Method to support testInsertNewLIDBANofCasePositive.
                    Instead of repeating the same code again and again
                    It will validate if the lid and ban are having the values as expected.
    */
    private static void validateLIDorBan(Id caseId, String expectedLid, String expectedBan) {
        Case insertedCaseValidLidBan = [SELECT Id, All_LIDs__c, All_Account_Numbers__c FROM Case WHERE id = :caseId];
        Assert.areEqual(expectedLid, insertedCaseValidLidBan.All_LIDs__c, 'Should be same as case LID');
        Assert.areEqual(expectedBan, insertedCaseValidLidBan.All_Account_Numbers__c, 'Should be same as case accountNumbers');
    }

    /*
    *   Method    : validateLIDorBanNegative
    *   Purpose   : Utility Method to support testInsertNewLIDBANofCaseNegative.
                    Instead of repeating the same code again and again
                    It will validate if the expected validation message is thrown by the system
    */
    private static void validateLIDorBanValidationMessages(Case caseObj, String expectedErrorMessage) {
        try {
            insert caseObj;
        } catch (DmlException ex) {
            Assert.areEqual(expectedErrorMessage, ex.getDmlMessage(0), 'Should have same error message');
        }
    }

    /*
    *   Method    : setSecureExternalIdforServiceCasesTest
    *   Purpose   : Test all the possible positive scenario for setSecureExternalIdforServiceCases.
                    External id should be set for customer service cases.
    */
    @isTest static void setSecureExternalIdforServiceCasesPositiveTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        Case insertedServiceCase = [SELECT Track_Trace_External_Id__c FROM Case WHERE id = :caseList[0].id];
        Assert.isNotNull(insertedServiceCase.Track_Trace_External_Id__c, 'Should not be null');
        caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service_Request').getRecordTypeId();
        caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        insert caseList;
        insertedServiceCase = [SELECT Track_Trace_External_Id__c FROM Case WHERE id = :caseList[0].id];
        Assert.isNotNull(insertedServiceCase.Track_Trace_External_Id__c, 'Track Trace External Id should not be null');
    }

    /*
    *   Method    : setSecureExternalIdforServiceCasesNegativeTest
    *   Purpose   : Test the negative scenario for method setSecureExternalIdforServiceCases.
                    External Id should not be set for non service cases.
    */
    @isTest static void setSecureExternalIdforServiceCasesNegativeTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Request').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Reason_for_missing_Account_Contact__c = 'Other';
        caseList[0].Administartive_Task__c = true;
        caseList[0].contactId = [SELECT Id FROM Contact Limit 1].Id;
        insert caseList;
        Case insertedCase = [SELECT Id, Track_Trace_External_Id__c FROM Case WHERE id = :caseList[0].id];
        Assert.isNull(insertedCase.Track_Trace_External_Id__c, 'Track Trace External Id should be null');
    }

    @isTest static void testCaseNoAccountQualifiedAsSecretCase() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        caseList[0].Subject = 'Any Random Subject';
        insert caseList;
        caseList[0].Secret_Case__c = true;
        update caseList;
        Case insertedServiceCase = [SELECT Status, ownerId FROM Case WHERE id = :caseList[0].id];
        String secretQueueId = String.valueOf([SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Channel_TOFO_Queue' Limit 1].Id);
        Assert.areEqual(secretQueueId, String.valueOf(insertedServiceCase.ownerId), 'Owner should be queue'); //assert if the Owner is correctly updated
    }

    @isTest static void testCaseSecretAccountToNonSecretAccount() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = Label.Case_Type_Complaint;
        caseList[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Complaint;
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].Secret_Case__c = true;
        insertCaseListWithAssignmentRuleTrigger(caseList);
        Case insertedServiceCase = [SELECT Status, ownerId FROM Case WHERE id = :caseList[0].id];
        String secretQueueId = String.valueOf([SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Channel_TOFO_Queue' Limit 1].Id);
        Assert.areEqual(secretQueueId, String.valueOf(insertedServiceCase.ownerId), 'Should have secret queue as owner'); //assert if the Owner is correctly updated
        Account account = [SELECT Id, Secret_Account__c FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1];
        List<Case> updatedCaseList = [SELECT Status, OwnerId, AccountId FROM Case WHERE id = :caseList[0].id];
        updatedCaseList[0].AccountId = account.id;
        updateCaseListWithAssignmentRuleTrigger(updatedCaseList);
        insertedServiceCase = [SELECT Status, ownerId FROM Case WHERE id = :updatedCaseList[0].id];
        secretQueueId = String.valueOf([SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Complaints' Limit 1].Id);
        Assert.areEqual(secretQueueId, String.valueOf(insertedServiceCase.ownerId), 'Owner should be queue'); //assert if the Owner is correctly updated
    }

    @isTest
    public static void apiUserUpdateCaseWithKisNumberTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Fallout').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = 'Order Handling';
        caseList[0].Sub_Type__c = 'Mobile Fallout';
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].SuppliedEmail = null;
        caseList[0].Origin = 'Blue Prism';
        insertCaseListWithAssignmentRuleTrigger(caseList);

        /*String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '%';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName LIKE :bluePrismIntegrationUserName];
*/
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '.test';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :bluePrismIntegrationUserName];

        List<Case> insertedServiceCase = [SELECT Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, ContactId FROM Case where id = :caseList[0].id];
        Assert.isTrue(String.isEmpty(insertedServiceCase[0].Web_KIS_Number__c), 'There should be no value in Web_KIS_Number__c before updating');

        System.runAs(bluePrismIntegrationUser[0]) {
            insertedServiceCase[0].Web_KIS_Number__c = '123-456-789';
            update insertedServiceCase;
        }

        List<Case> updatedServiceCase = [SELECT Account.KIS_Number__c, AccountId, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, Status FROM Case where id = :caseList[0].id];
        Assert.areEqual('123-456-789', updatedServiceCase[0].Account.KIS_Number__c, 'The related Account should have the same KIS_Number__c the Case was updated with in Web_KIS_Number__c');
        Assert.areEqual(System.Label.Status_New, updatedServiceCase[0].Status, 'Status should be New after Account update done by an API user');
    }

    @isTest
    public static void apiUserUpdateCaseWithCvrNumberTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Fallout').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = 'Order Handling';
        caseList[0].Sub_Type__c = 'Mobile Fallout';
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].SuppliedEmail = null;
        caseList[0].Origin = 'Blue Prism';
        insertCaseListWithAssignmentRuleTrigger(caseList);

        /*String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '%';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName LIKE :bluePrismIntegrationUserName];
*/
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '.test';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :bluePrismIntegrationUserName];

        List<Case> insertedServiceCase = [SELECT Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, ContactId FROM Case where id = :caseList[0].id];
        Assert.isTrue(String.isEmpty(insertedServiceCase[0].CVR_Number__c), 'There should be no value in CVR_Number__c before updating');

        System.runAs(bluePrismIntegrationUser[0]) {
            insertedServiceCase[0].CVR_Number__c = '123456';
            update insertedServiceCase;
        }

        List<Case> updatedServiceCase = [SELECT Account.CVR__c, AccountId, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, Status FROM Case where id = :caseList[0].id];
        Assert.areEqual('123456', updatedServiceCase[0].Account.CVR__c, 'The related Account should have the same CVR__c the Case was updated with in CVR_Number__c');
        Assert.areEqual(System.Label.Status_New, updatedServiceCase[0].Status, 'Status should be New after Account update done by an API user');
    }

    @isTest
    public static void apiUserUpdateCaseWithCvrNumberSecretAccountTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Fallout').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = 'Order Handling';
        caseList[0].Sub_Type__c = 'Mobile Fallout';
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].SuppliedEmail = null;
        caseList[0].Origin = 'Blue Prism';
        insertCaseListWithAssignmentRuleTrigger(caseList);

        /*String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '%';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName LIKE :bluePrismIntegrationUserName];
*/
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '.test';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :bluePrismIntegrationUserName];

        List<Case> insertedServiceCase = [SELECT Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, ContactId FROM Case where id = :caseList[0].id];
        Assert.isTrue(String.isEmpty(insertedServiceCase[0].CVR_Number__c), 'There should be no value in CVR_Number__c before updating');

        System.runAs(bluePrismIntegrationUser[0]) {
            insertedServiceCase[0].CVR_Number__c = '654987';
            update insertedServiceCase;
        }

        List<Case> updatedServiceCase = [SELECT Account.CVR__c, Account.Secret_Account__c, AccountId, Secret_Case__c, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, Status FROM Case where id = :caseList[0].id];
        Assert.areEqual('654987', updatedServiceCase[0].Account.CVR__c, 'The related Account should have the same CVR__c the Case was updated with in CVR_Number__c');
        Assert.areEqual(true, updatedServiceCase[0].Secret_Case__c, 'The Case should be secret now as the related Account is secret');
        Assert.areEqual(System.Label.Status_New, updatedServiceCase[0].Status, 'Status should be New after Account update done by an API user');
    }

    @isTest
    public static void apiUserUpdateCaseWithUnknownCvrAndKnownSuppliedEmailTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Fallout').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = 'Order Handling';
        caseList[0].Sub_Type__c = 'Mobile Fallout';
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].SuppliedEmail = null;
        caseList[0].Origin = 'Blue Prism';
        insertCaseListWithAssignmentRuleTrigger(caseList);
/*
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '%';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName LIKE :bluePrismIntegrationUserName];
        */
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '.test';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :bluePrismIntegrationUserName];

        List<Case> insertedServiceCase = [SELECT Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, ContactId FROM Case where id = :caseList[0].id];
        Assert.isTrue(String.isEmpty(insertedServiceCase[0].SuppliedEmail), 'There should be no value in SuppliedEmail before updating');

        System.runAs(bluePrismIntegrationUser[0]) {
            insertedServiceCase[0].CVR_Number__c = '112233';
            insertedServiceCase[0].SuppliedEmail = 'test@gmail.com';
            update insertedServiceCase;
        }

        List<Case> updatedServiceCase = [SELECT Contact.Email, AccountId, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, Status FROM Case where id = :caseList[0].id];
        Assert.areEqual('test@gmail.com', updatedServiceCase[0].Contact.Email, 'The related Contact should have the same Email the Case was updated with in SuppliedEmail');
        Assert.areEqual(System.Label.Status_New, updatedServiceCase[0].Status, 'Status should be New after Account update done by an API user');
    }

    @isTest
    public static void standardUserUpdateCaseWithCvrNumberTest() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Fallout').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].Type__c = 'Order Handling';
        caseList[0].Sub_Type__c = 'Mobile Fallout';
        caseList[0].Subject = 'Any Random Subject';
        caseList[0].SuppliedEmail = null;
        caseList[0].Origin = 'Blue Prism';
        insertCaseListWithAssignmentRuleTrigger(caseList);

        List<Case> insertedServiceCase = [SELECT Id, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail, ContactId, Owner.Name FROM Case where id = :caseList[0].id];
        Assert.isTrue(String.isEmpty(insertedServiceCase[0].CVR_Number__c), 'There should be no value in CVR_Number__c before updating');

        //get a standard user to test with
        //List<User> standardUser = TestDataUtil.getUsers(1, Dictionary.USERROLE_DEVELOPERNAME_CC_MANAGER_QUALITY_TEAM, Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name = :Dictionary.PROFILE_NAME_TDC_STANDARD_USER].Id;
        Id roleId = [SELECT Id FROM UserRole WHERE DeveloperName = :Dictionary.USERROLE_DEVELOPERNAME_CC_MANAGER_QUALITY_TEAM].Id;
        List<User> standardUser = TestDataFactory.createUserRecordsNamedProfile(false, 3, 1, profileId, null);
        standardUser[0].UserRoleId = roleId;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert standardUser;
        }

        //create a CaseShare record as criteria based sharing rules are not applied in Apex Tests
        CaseShare objCaseShare = new CaseShare();
        objCaseShare.CaseId = insertedServiceCase[0].Id;
        objCaseShare.UserOrGroupId = standardUser[0].Id;
        objCaseShare.CaseAccessLevel = 'Edit';
        insert objCaseShare;

        System.runAs(standardUser[0]) {
            insertedServiceCase[0].CVR_Number__c = '123456';
            update insertedServiceCase;
        }

        List<Case> updatedServiceCase = [SELECT Account.CVR__c, AccountId, Web_KIS_Number__c, CVR_Number__c, SuppliedEmail FROM Case where id = :caseList[0].id];
        Assert.areEqual('123456', insertedServiceCase[0].CVR_Number__c, 'There should be a value in Case.CVR_Number__c after updating');
        Assert.isTrue(String.isEmpty(updatedServiceCase[0].AccountId), 'Standard users updating Case.CVR_Number__c should NOT make an automatic Account relation');
    }

    /*
    *   Method    : changeOwnerOnCaseReadyforWorkAsssignedQueueTest
    *   Purpose   : Validate if the owner is assigned to Queue & Status is updated to 'Ready for Work'
    */
    @isTest static void changeOwnerOnCaseReadyforWorkAsssignedQueueTest() {
        Test.startTest();
        List<Case> caseList = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where subject = 'Manual Case Creation'];
        // Step 2 : Validate if the owner is assigned to Queue & Status is updated to 'Ready for Work
        List<Case> caseObj = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where id = :caseList[0].id];
        caseObj[0].Reserve_for_myself__c = false;
        caseObj[0].Reserve_for_a_User__c = null;
        caseObj[0].Change_Owner_Toggler__c = !caseList[0].Change_Owner_Toggler__c;
        caseObj[0].Assignment_Toggler__c = !caseObj[0].Assignment_Toggler__c;
        caseObj[0].Type__c = Label.Case_Type_Error;
        caseObj[0].Sub_Type__c = Label.Case_Sub_Type_Standard_Error;
        update caseObj[0];
        test.stopTest();
        caseObj = [Select id, status, ownerId from Case where id = :caseList[0].id];
        Assert.isTrue(caseObj[0].status == 'Ready for Work', 'Status should be Ready for work');
    }

    /*
    *   Method    : changeOwnerOnCaseReadyforWorkReserveforMyselfTest
    *   Purpose   : Reserve for myself is  selected  & Reserve for a User is not specified.
                    Validate if ownerid & UserInfo.getUserId() are same & Status is set to Ready for Work
    */
    @isTest static void changeOwnerOnCaseReadyforWorkReserveforMyselfTest() {
        Test.startTest();
        List<Case> caseList = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where subject = 'Manual Case Creation'];
        caseList[0].Reserve_for_myself__c = true;
        caseList[0].Reserve_for_a_User__c = null;
        caseList[0].Status = 'InProgress';
        caseList[0].Change_Owner_Toggler__c = !caseList[0].Change_Owner_Toggler__c;
        caseList[0].Assignment_Toggler__c = !caseList[0].Assignment_Toggler__c;
        update caseList[0];
        Case updatedCaseObj = [Select id, status, ownerId from Case where id = :caseList[0].id];
        Assert.isTrue(updatedCaseObj.status == 'Ready for Work', 'Status should be Ready for work');
        //  Assert.isTrue(updatedCaseObj.ownerId == UserInfo.getUserId());
        Test.stopTest();
    }

    /*
    *   Method    : changeOwnerOnCaseReserveUserReserveMySelfTest
    *   Purpose   : Both Reserve for myself and Reserve for a User are selected. 
                    Validate if system throws a proper validation message
    */
    @isTest static void changeOwnerOnCaseReserveForMyselfAndOtherUserTest() {
        Test.startTest();
        List<Case> caseList = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where subject = 'Manual Case Creation'];
        try {
            caseList[0].Reserve_for_myself__c = true;
            caseList[0].Reserve_for_a_User__c = [SELECT Id FROM User Limit 1].Id;
            update caseList[0];
        } catch (Exception e) {
            Assert.isTrue(e.getMessage().contains(System.Label.Change_Owner_error), 'Error message should contain change owner error message');
        }
        Test.stopTest();
    }

    /*
     *   Method    : changeOwnerOnSecretCaseNonSecretGroupMemberTest
     *   Purpose   : Test when user assigns secret case to a user NOT in public group "Secret Accounts User Group"
                     Validate if system throws a proper validation message
     */
    @isTest static void changeOwnerOnSecretCaseNonSecretGroupMemberTest() {
        Test.startTest();
        List<Case> caseList = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where subject = 'Manual Case Creation'];
        List<user> users = [Select Id, username from User where username like 'standarduser@tdc.dk.erhverv%'];
        try {
            caseList[0].Secret_case__c = true;
            caseList[0].Reserve_for_myself__c = false;
            caseList[0].Reserve_for_a_User__c = users[0].id;
            caseList[0].Change_Owner_Toggler__c = !caseList[0].Change_Owner_Toggler__c;
            caseList[0].Status = 'InProgress';
            update caseList[0];
        } catch (Exception e) {
            Assert.isTrue(e.getMessage().contains(System.Label.Cannot_reserve_when_user_is_not_member_of_the_secret_user_group), 'Error message should contain secret group error message');
        }
        Test.stopTest();
    }

    /*
    *   Method    : changeOwnerInSetToWaitingOnSecretCaseNonSecretGroupMemberTest
    *   Purpose   : Test when user set to waiting (UI tab) and assigns secret case to a user NOT in public group "Secret Accounts User Group" 
    */
    @isTest static void changeOwnerInSetToWaitingOnSecretCaseNonSecretGroupMemberTest() {
        Test.startTest();
        List<Case> caseList = [Select id, Care_Optimization__c, status, Reserve_for_myself__c, Assignment_Toggler__c, Reserve_for_a_User__c, Change_Owner_Toggler__c, ownerId from Case where subject = 'Manual Case Creation'];
        List<user> users = [Select Id, username from User where username like 'standarduser@tdc.dk.erhverv%'];
        try {
            caseList[0].secret_case__c = true;
            caseList[0].Reserve_for_myself__c = false;
            caseList[0].Reserve_for_a_User__c = users[0].id;
            caseList[0].Status = System.Label.Status_Waiting;
            update caseList[0];
        } catch (Exception e) {
            Assert.isTrue(e.getMessage().contains(System.Label.Cannot_reserve_when_user_is_not_member_of_the_secret_user_group), 'Error message should contain secret group error message');
        }
        Test.stopTest();
    }

    /*
    *   Method    : isRunningUserApiUserORDataLoadUserORGDPRUserTest
    *   Purpose   : Test if Running User is API user or DataLoad user or GDPR user
    */
    @isTest
    public static void isRunningUserApiUserORDataLoadUserORGDPRUserTest() {
        /*String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '%';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName LIKE :bluePrismIntegrationUserName];
*/
        String bluePrismIntegrationUserName = System.Label.Blue_Prism_Integration_Username + '.test';
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :bluePrismIntegrationUserName];
        Assert.areEqual(1, bluePrismIntegrationUser.size(), 'There should be 1 Blue Prism Integration Test User');
        System.runAs(bluePrismIntegrationUser[0]) {
            Assert.areEqual(true, CaseTriggerHelper.isRunningUserAPIUserORDataLoadUserORGDPRUser(), 'Expect true when the running user is Blue Prism Integration Test User');
        }
        //Assert.areEqual(false, CaseTriggerHelper.isRunningUserAPIUserORDataLoadUserORGDPRUser(), 'Expect false when the running user is not an API integration user');
    }

    /*
    *   Method    : isRunningUserApiUserORTestAutomationUser
    *   Purpose   : Test if Running User is API user or Test Automation User
    */
    @isTest
    public static void isRunningUserApiUserORTestAutomationUserTest() {
        String testAutomationUserName = System.Label.Standard_Test_Automation_Username + '%';
        List<User> testAutomationUser = [SELECT Id FROM User WHERE UserName LIKE :testAutomationUserName];
        Assert.areEqual(1, testAutomationUser.size(), 'There should be 1 Test Automation User');
        System.runAs(testAutomationUser[0]) {
            Assert.areEqual(true, CaseTriggerHelper.isRunningUserApiUserORTestAutomationUser(), 'Expect true when the running user is Test Automation User');
        }
        Assert.areEqual(false, CaseTriggerHelper.isRunningUserApiUserORTestAutomationUser(), 'Expect false when the running user is not an Test Automation User');
    }
}