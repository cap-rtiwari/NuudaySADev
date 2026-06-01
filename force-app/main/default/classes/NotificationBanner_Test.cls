/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:02 April, 2018
* Purpose	:Test class for the apex controller for the lightning component named "NotificationBanner". Runs through  
* 			 three scenarios: Positive (returns records), Negative (does not return records), and Null (no records exist). 
********************************************************************************************************************/

@isTest
private class NotificationBanner_Test {

    // Positive Test setup - getNumOfRecords
    @isTest static void PositivegetNumOfRecords() {

        Account acc = [Select Id, Name from Account where Name = 'Test Account' LIMIT 1];

        system.assert(acc.id != null);
        Contact con1 = [Select Id, LastName, email from Contact where Name = 'Test Contact 1' LIMIT 1];
        con1.Email_Opt_In__c = true;
        update con1;
        Contact con2 = [Select Id, LastName, email from Contact where Name = 'Test Contact 2' LIMIT 1];
        con2.Email_Opt_In__c = false;
        update con2;
        system.assert(con1.id != null);
        system.assert(con2.id != null);

        test.startTest();
        Integer result = NotificationBanner.getNumOfRecords('Contact', 'Email_Opt_In__c = true', 'AccountId', acc.Id);
        system.assert(result == 1);
        system.debug('end of Postive Test');
        test.stopTest();
    }

    // Negative Test setup - getNumOfRecords
    @isTest static void NegativegetNumOfRecords() {

        //test data - Account and two Contacts - Not hits
        Account acc = [Select Id, Name from Account where Name = 'Test Account' LIMIT 1];

        system.assert(acc.id != null);
        Contact con1 = [Select Id, LastName, email from Contact where Name = 'Test Contact 1' LIMIT 1];
        Contact con2 = [Select Id, LastName, email from Contact where Name = 'Test Contact 2' LIMIT 1];

        system.assert(con1.id != null);
        system.assert(con2.id != null);

        test.startTest();
        Integer result = NotificationBanner.getNumOfRecords('Contact', 'Email_Opt_In__c = true', 'AccountId', acc.Id);
        system.assert(result == 0);
        system.debug('end of Negative Test');
        test.stopTest();
    }

    //Null Test setup - getNumOfRecords
    @isTest static void NullgetNumOfRecords() {

        //test data - Account and no Contacts -
        Account acc = [Select Id, Name from Account where Name = 'Test Account' LIMIT 1];
        system.assert(acc.id != null);

        test.startTest();
        Integer result = NotificationBanner.getNumOfRecords('Contact', 'Email_Opt_In__c = true', 'AccountId', acc.Id);
        system.assert(result == 0);
        system.debug('end of Negative Test');
        test.stopTest();
    }

    @testSetup static void makeData() {

        //test data - Account and two Contacts - Not hits 
        List<Account> createAccount = TestDataUtil.createNewAccount(1);
        createAccount[0].Name = 'Test Account';
        createAccount[0].Segment_Level2__c = 'B';
        insert createAccount;
        Contact con1 = TestDataFactory.createContact(true, createAccount[0].Id, 'Test Contact 1', 'tester@tdc.dk.example');
        Contact con2 = TestDataFactory.createContact(true, createAccount[0].Id, 'Test Contact 2', 'tester1@tdc.dk.example');

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_TDC_SALES_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);
        Id operatorRecTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Contract', 'Operator_Contract_Type');
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        for (Opportunity opp : createoppys) {
            opp.AccountId = createAccount[0].Id;
            opp.Old_ACV_value__c = 1;
            opp.Duration__c = 24;
            opp.WOW_Categorization__c = 'Standard';
        }
        Insert createoppys;
        // Create contract
        Contract contract = TestDataUtil.createContract(false, createAccount[0].Id);
        contract.CompanySignedId = testUsersList[0].Id;
        contract.CustomerSignedId = con1.Id;
        contract.RecordtypeId = operatorRecTypeId;
        contract.SBQQ__Opportunity__c = createoppys[0].Id;
        insert contract;
        Subsidy__c subs = new Subsidy__c();
        subs.Account_Name__c = createAccount[0].Id;
        subs.Opportunity__c = createoppys[0].Id;
        subs.Contract_Start_Date__c = Date.today();
        subs.Contract_duration__c = '3';
        insert subs;
    }

    @isTest static void GetSubsidyDetailsTest() {
        Contract c = [Select Id, AccountId from Contract limit 1];
        Subsidy__c sub = NotificationBanner.getSubsidyRecordDetails(String.valueOf(c.Id));
        system.assertNotEquals(sub.Id, null, 'Subsidy details not available!');
    }
}