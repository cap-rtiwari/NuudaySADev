// Testclass
@IsTest
private class OpportunityTriggerHandlerTest {

    @TestSetup
    static void testSetup() {
        Opportunity opp = TestDataUtil.createOpportunity(true);
    }

    @IsTest
    static void afterDeleteTest() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

        Test.startTest();
        delete opp;
        Test.stopTest();

        Assert.areEqual(0, [SELECT Id FROM Opportunity WHERE Id = :opp.Id].size(), 'Should be zero opportunities');
    }

    @IsTest
    static void afterUnDeleteTest() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        delete opp;
        Test.startTest();
        undelete opp;
        Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM Opportunity WHERE Id = :opp.Id].size(), 'Should be one opportunity');
    }

    @IsTest
    static void afterUpdateTest() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        opp.WOW_Categorization__c = Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD;
        update opp;
        opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        Test.startTest();
        update opp;
        Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM Opportunity WHERE Id = :opp.Id AND WOW_Categorization__c = :Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD].size());
    }

    @IsTest
    static void openSubsidyOppClosuretest() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        opp.WOW_Categorization__c = Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD;
        opp.Duration__c = 24;
        update opp;

        Subsidy__c subs = TestDataUtil.createSubsidy(true, opp.AccountId, opp.Id, 'Subsidy_SMB_Customers', '3',1)[0];
        opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        try {
            update opp;
        } catch (Exception ex) {
            Boolean expectedExceptionThrown = ex.getMessage().contains('opportunity as closed won') ? true : false;
            Assert.areEqual(expectedExceptionThrown, true);
        }
    }

    @IsTest
    public static void testGenerateOrderDocumentsFuture() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        opp.Duration__c = 24;
        opp.WOW_Categorization__c = Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD;
        update opp;
        SBQQ__Quote__c quo = TestDataUtil.createQuote(true,1, opp.AccountId, opp.Id)[0];
        opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        // Create a mock callout class and response
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());

        // Update the record under test
        Test.startTest();
        update opp;
        Test.stopTest();

        // Retrieve created ContentDocumentLink and ContentVersion
        List<ContentDocumentLink> createdCDLs = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :opp.Id];
        List<ContentVersion> createdCVs = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion];

        // Perform assertions
        Assert.areEqual(1, createdCDLs.size(), 'Expected 1 ContentDocumentLink to be created');
        Assert.areEqual(1, createdCVs.size(), 'Expected 1 ContentVersion to be created');
    }

    @IsTest
    public static void testGenerateOrderDocumentsFutureError() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        opp.Duration__c = 24;
        opp.WOW_Categorization__c = Dictionary.OPPORTUNITY_WOW_CATEGORIZATION_NON_STANDARD;
        update opp;
        SBQQ__Quote__c quo = TestDataUtil.createQuote(true,1, opp.AccountId, opp.Id)[0];
        opp.StageName = Dictionary.OPPORTUNITY_STAGENAME_CLOSED_WON;
        // Create a mock callout class and response
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        GenerateCongaDocumentMockTest.RESPONSE_BODY = 'ERROR TEST';
        GenerateCongaDocumentMockTest.RESPONSE_STATUS_CODE = 1337;
        GenerateCongaDocumentMockTest.RESPONSE_STATUS = 'ERROR STATUS';

        // Update the record under test
        Test.startTest();
        update opp;
        Test.stopTest();

        List<ProcessTransaction__c> PTList = [SELECT Id, Process__c, Status_Code__c, Error_Message__c, Record_Id__c FROM ProcessTransaction__c];
        Assert.areEqual(String.valueOf(GenerateCongaDocumentMockTest.RESPONSE_STATUS_CODE), PTList[0].Status_Code__c, 'Status Code should match');
        Assert.areEqual(GenerateCongaDocumentMockTest.RESPONSE_STATUS, PTList[0].Error_Message__c, 'Status - Error should match');
        Assert.areEqual(opp.Id, PTList[0].Record_Id__c, 'Should be the Id we are updating');
    }

    @isTest
    public static void testCreateSubsidyFulfillmentLineItems() {


        List<Account> acc = TestDataUtil.createNewAccount(1);
        System.debug('Mads: ' + acc[0]);
        insert acc[0];

        List<Opportunity> opp = TestDataUtil.createNewOpportunity(2);
        opp[0].AccountId = acc[0].Id;
        opp[0].Duration__c = 24;
        insert opp[0]; 

        opp[1].AccountId = acc[0].Id;
        opp[1].Duration__c = 36;
        insert opp[1]; 

        List<Subsidy__c> subs = TestDataUtil.createSubsidy(true, opp[0].AccountId, opp[0].Id, 'Subsidy_SMB_Customers', '3',1);
        subs[0].Extraordinary_Subsidy__c = 1000;
        subs[0].Final_Subsidy_Amount__c = 100;
        subs[0].Status__c = 'Approved';
        Update subs[0];

        List<Subsidy__c> subs1 = TestDataUtil.createSubsidy(true, opp[1].AccountId, opp[1].Id, 'Subsidy_SMB_Customers', '3',1);
        subs1[0].Extraordinary_Subsidy__c = 10000000;
        subs1[0].Final_Subsidy_Amount__c = 300000;
        subs1[0].Status__c = 'Approved';
        Update subs1[0];

        Test.startTest();
        OpportunityTriggerHelper.CreateSubsidyFullfilmentLineItems(new Map<Id, Opportunity>([SELECT Id FROM Opportunity WHERE Id =: Opp[0].Id]));
        OpportunityTriggerHelper.CreateSubsidyFullfilmentLineItems(new Map<Id, Opportunity>([SELECT Id FROM Opportunity WHERE Id =: Opp[1].Id]));
        Test.stopTest();

        Integer actualcount = [SELECT count() FROM Subsidy_Line_Item__c WHERE Terminaltilskud__r.Opportunity__c = :Opp[0].Id];
        Integer actualcount1 = [SELECT count() FROM Subsidy_Line_Item__c WHERE Terminaltilskud__r.Opportunity__c = :Opp[1].Id];
        System.debug('Mads: ' + actualcount1);
        System.assertEquals(1, actualcount,'Working');
        System.assertEquals(3, actualcount1,'Working');

    }

    @isTest
    public static void testCreatePartnerOpportunitySharings() {
        // Create a Role (mandatory for portal user creation)
        UserRole ur = new UserRole(
            Name = 'Test Partner Role'
        );
        insert ur;

        // Fetch System Administrator profile
        Profile sysAdminProfile = [
            SELECT Id 
            FROM Profile 
            WHERE Name = 'System Administrator'
            LIMIT 1
        ];

        // Create internal admin user with role
        User adminUser = TestDataFactory.createUserRecords(1, sysAdminProfile.Id)[0];
        adminUser.UserRoleId = ur.Id;
        insert adminUser;

        // Create Partner User under System Admin context
        System.runAs(adminUser) {
            // Create an Account to associate with Partner User
            List <Account> accs = TestDataFactory.createNewAccount(2);
            insert accs;
            accs[1].IsPartner = true;
            update accs[1];

            // Create Contact for Partner User
            Contact con = TestDataFactory.createContact(false, accs[0].Id, 'TesterTest' ,'email@email.com1');
            insert con;

            Profile partnerProfile = [
                SELECT Id 
                FROM Profile 
                WHERE Name = 'Partner Portal User'
                LIMIT 1
            ];

            User partnerUser = TestDataFactory.createUserRecords(1, partnerProfile.Id)[0];
            partnerUser.ContactId = con.Id;
            Integer MID_LENGHT = partnerUser.MID__c.length();
            partnerUser.MID__c = partnerUser.MID__c.substring(0, MID_LENGHT-1) + '1'; // To avoid duplicate MID error in case of multiple test runs
            insert partnerUser;
            List<Opportunity> opp = TestDataUtil.createNewOpportunity(1);
            opp[0].AccountId = accs[0].Id;

            Test.startTest();
            
            insert opp[0];
            opp[0].PartnerAccountId = accs[1].Id;
            opp[0].Partner_Responsible__c = partnerUser.Id;
            update opp[0];

            Test.stopTest();

            List<OpportunityShare> oppShares = [SELECT Id, OpportunityId, UserOrGroupId 
                                                FROM OpportunityShare 
                                                WHERE OpportunityId = :opp[0].Id AND UserOrGroupId = :partnerUser.Id];
            Assert.isFalse(oppShares.isEmpty(), 'Expected OpportunityShare record to be created for partner user');
        }        


    }
}