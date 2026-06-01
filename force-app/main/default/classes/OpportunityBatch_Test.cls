/**
 *	Author	:David Wiklund
 *	Date	:11/Jan/2024
 *	Purpose	: Test for OpportunityBatch And OpportunityBatchScheduler
 **/

@IsTest
private class OpportunityBatch_Test {

    @TestSetup
    private static void setupTestData() {
        // create customsetting data
        ConfigRecordTypeIds__c ConfigRecordTypeIds = new ConfigRecordTypeIds__c();      
         String Actimizer = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Actimizer_Record_Type').getRecordTypeId();
        ConfigRecordTypeIds.OPP_ActimizerOpportunity_18__c = Actimizer;
        insert ConfigRecordTypeIds;
        system.debug('ConfigRecordTypeIds:' +ConfigRecordTypeIds);
        // Creating Account
        List<Account> accounts = TestDataUtil.createAccounts(true, 2);
        // Creating Opportunity
        List<Opportunity> opportunities = new List<Opportunity>();
        opportunities.add(TestDataUtil.createOpportunity(false, accounts[0].Id));
        opportunities.add(TestDataUtil.createOpportunity(false, accounts[1].Id));
        opportunities[1].StageName = 'Closed Lost';
        insert opportunities;
        Opportunity o = [Select id, Duration__c, Recordtype.Name, StageName,SBQQ__PrimaryQuote__c from Opportunity where StageName = 'Closed Lost' limit 1];
        System.debug('SBQQ__PrimaryQuote__c: '+o.SBQQ__PrimaryQuote__c);
        
        // Creating Quote
        List<SBQQ__Quote__c> quotesList = TestDataUtil.createQuote(false, 1, accounts[0].Id, opportunities[0].Id);
        quotesList.addAll(TestDataUtil.createQuote(false, 1, accounts[1].Id, opportunities[1].Id));
        insert quotesList;
          Opportunity o1 = [Select id, Duration__c, Recordtype.Name, StageName,SBQQ__PrimaryQuote__c from Opportunity where StageName = 'Closed Lost' limit 1];
        System.debug('second SBQQ__PrimaryQuote__c: '+o1.SBQQ__PrimaryQuote__c);
       

    }

    @IsTest
    static void testOpportunityBatch() {
        Test.startTest();
        // Instantiate and execute the batch job
        OpportunityBatch batch = new OpportunityBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        // Assertions to ensure quotes have been deleted correctly
        List<SBQQ__Quote__c> remainingQuotes = [SELECT Id FROM SBQQ__Quote__c];
        Assert.areEqual(1, remainingQuotes.size(), 'Quotes should be deleted after batch execution. One should remain');
    }

    @IsTest
    static void testOpportunityBatchScheduler() {
        Test.startTest();
        // Instantiate and execute the scheduler
        OpportunityBatchScheduler scheduler = new OpportunityBatchScheduler();
        scheduler.execute(null);
        Test.stopTest();

        // Assertions to ensure quotes have been deleted correctly
        List<SBQQ__Quote__c> remainingQuotes = [SELECT Id FROM SBQQ__Quote__c];
        Assert.areEqual(1, remainingQuotes.size(), 'Quotes should be deleted after batch execution. One should remain');
    }
}