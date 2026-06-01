/*****************************************************************
*   Author  :Abhilash P G
*   Date    :31/Jan/2022
*   Purpose :Test class for OffboardingProcessBatch. 
********************************************************************/
@IsTest
private class OffboardingProcessBatchTest {

    @IsTest  
    static void testOffboardingProcess() {

        //Create Account and Contact for test
        Account acc = TestDataUtil.createAccount(true);
        acc.Segment_Level2__c = 'KA';
        update acc;

        Id pricebookId = Test.getStandardPricebookId();
        
        ConfigRecordTypeIds__c ConfigRecordTypeIds = new ConfigRecordTypeIds__c();      
        String Sales_Opp = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Default_Record_Type').getRecordTypeId();
        ConfigRecordTypeIds.OPP_SalesOpportunity_18__c = Sales_Opp;
        insert ConfigRecordTypeIds;

        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        for (Opportunity opp : createoppys) {
            opp.AccountId = acc.Id;
            opp.Old_ACV_value__c = 1;
            opp.Duration__c = 36;
            opp.WOW_Categorization__c = 'Standard';
            opp.Pricebook2Id = pricebookId;
        }
        insert createoppys;

        Id contractRecType = Schema.SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('Operator_Contract_Type').getRecordTypeId();

        List<Contract> createContracts = TestDataUtil.createActiveContract(acc.Id, createoppys[0].Opportunity_Number__c, 'IoT');
        createContracts[0].StartDate = Date.today();
        createContracts[0].ContractTerm = 1;
        createContracts[0].Offboarding_chatter_message_posted__c = false;
        createContracts[0].recordtypeId = contractRecType;
        update createContracts[0];

        Test.startTest();
        createoppys[0].ContractId = createContracts[0].Id;


        update createoppys;

        List<Product2> Products = TestDataUtil.createProduct(3);
        Products[0].name = 'MOBIL BASIS 3GB';
        Products[0].Product_Number__c = '28120982';
        Insert Products;

        List<PricebookEntry> PBEntry = [SELECT Id, UnitPrice, IsActive, Pricebook2Id FROM PricebookEntry];
		
        PBEntry[0].IsActive = true;
        update PBEntry;
		
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.opportunityid = createoppys[0].id;
        oli.unitPrice = 20000;
        oli.quantity = 2;
        oli.Recurring_Charge__c = 100;
        oli.Sales_Price__c = 1000;
        oli.PricebookEntryId = PBEntry[0].id;
        oli.Product2Id = Products[0].id;
        insert oli;
        
        Id bctexecute = Database.executeBatch(new OffboardingProcessBatch(), 1);
        Test.stopTest();

        List<feedItem> fiList = [Select Id from feeditem where ParentId = :UserInfo.getUserId()];

        system.assertEquals(fiList.size(), 2, 'Chatter message not sent!');

        List<Contract> cList = [Select id, Offboarding_letter_send_to_Customer__c, Offboarding_chatter_message_posted__c from Contract where Id = :createContracts[0].Id];
        system.assertEquals(cList[0].Offboarding_letter_send_to_Customer__c, true, 'Contract field not updated!');

        List<ContentDocumentLink> cdlList = [Select id, ContentDocument.Title from ContentDocumentLink where LinkedEntityId = :cList[0].Id order by ContentDocument.CreatedDate limit 1];
        system.assertEquals(true, cdlList[0].ContentDocument.Title.indexOf('Offboarding') == -1, 'Offboarding letter not attached!');
    }

    @IsTest
    static void testOffboardingProcessScheduler() {

        Test.startTest();

        String CRON_EXP = '0 0 0 1 1 ? 2035';
        //Create  Job and run scheduler 
        String jobId = System.schedule('OffboardingProcessScheduler', CRON_EXP, new OffboardingProcessBatchScheduler());
        CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];

        Test.stopTest();
    }

}