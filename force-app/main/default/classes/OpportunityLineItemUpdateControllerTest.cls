/**
* @Author             : Uday Kumar Karekallu / Mads Dupont Heidemann
* @Last Modified By   : 
* @Last Modified On   : 27/03/2020
* @Modification Log   : 
**/
@isTest
Private class OpportunityLineItemUpdateControllerTest {

    @TestSetup
    static void makeData() {
        Id pricebookId = Test.getStandardPricebookId();
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        for (Account acc : createAccounts) {
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c = false;
            acc.Order_Entitlement_Token__c = 'Hest';
        }
        Insert createAccounts;
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        for (Opportunity opp : createoppys) {
            opp.AccountId = createAccounts[0].Id;
            opp.Old_ACV_value__c = 1;
            opp.Duration__c = 36;
            opp.WOW_Categorization__c = 'Non-standard';
            opp.Pricebook2Id = pricebookId;
            opp.SBQQ__PrimaryQuote__c = null;
        }
        Insert createoppys;
        test.startTest();
        List<Contract> createContracts = TestDataUtil.createActiveContract(createAccounts[0].Id, createoppys[0].Opportunity_Number__c, 'IoT');

        createoppys[0].ContractId = createContracts[0].Id;

        update createoppys;
        test.stopTest();
        List<Product2> Products = TestDataUtil.createProduct(3);
        Products[0].name = String.valueOf(System.today());
        Products[0].Product_Number__c = String.valueOf(System.now());
        Insert Products;

        List<PricebookEntry> PBEntry = [SELECT Id, UnitPrice, IsActive, Pricebook2Id FROM PricebookEntry];

        PBEntry[0].IsActive = true;
        update PBEntry;

        //SBQQ__Quote__c quote = new SBQQ__Quote__c(SBQQ__Account__c= createAccounts[0].Id, SBQQ__Opportunity2__c = createoppys[0].Id, SBQQ__SubscriptionTerm__c = 36, ApplyStandardDiscount__c = true, Contract_Startdate__c=Date.today());
        //insert quote;

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.opportunityid = createoppys[0].id;
        oli.unitPrice = 20000;
        oli.quantity = 2;
        oli.Recurring_Charge__c = 100;
        oli.Sales_Price__c = 1000;
        oli.PricebookEntryId = PBEntry[0].id;
        oli.Product2Id = Products[0].id;
        insert oli;

        OpportunityLineItem oli2 = new OpportunityLineItem();
        oli2.opportunityid = createoppys[0].id;
        oli2.unitPrice = 20000;
        oli2.quantity = 2;
        oli2.Recurring_Charge__c = 200;
        oli2.Sales_Price__c = 1000;
        oli2.Duration__c = 12;
        oli2.PricebookEntryId = PBEntry[0].id;
        oli2.Product2Id = Products[0].id;
        insert oli2;

        String BCMCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('BCM_Implementation_Handling').getRecordTypeId();

        Case bcmCase = new Case(
                AccountId = createAccounts[0].Id,
                Subject = 'OPSI - Non-standard opsigelsesvarsel',
                Opportunity__c = createoppys[0].id,
                RecordTypeId = BCMCaseRecordTypeId,
                Cancellation_Term_approval__c = null,
                General_Salesforce_Terms_Update__c = null
                //BusinessHoursId = 'Sample Business Hours Id'
        );
        insert bcmCase;


    }

    static testMethod void ValidateDurationAndTCVTest() {

        List<Opportunity> Oppys = [Select Id, Duration__c, StageName, Total_Contract_Value_TCV__c, WOW_Categorization__c, Amount, SBQQ__PrimaryQuote__c, RecordTypeId, Is_Not_Closed_opportunity__c, No_Of_OPLIs__c, Total_TCV__c,AccountId,Bid_Governance_Sign_off__c from Opportunity];
        List<OpportunityLineItem> Oplis = [Select Id, unitPrice, quantity, Product_TCV__c, Recurring_Charge__c, Sales_Price__c, Duration__c, PricebookEntryId, Product2Id from OpportunityLineItem];

        System.debug('Validate Duration Opp: ' + Oppys);
        System.debug('Validate Duration Oplis: ' + Oplis);

        Opportunity oldOpp = new Opportunity(Id = Oppys[0].Id, Duration__c = 12);

        Map<Id, Opportunity> oldOpportunityMap = new Map<Id, Opportunity>();
        oldOpportunityMap.put(oldOpp.Id, oldOpp);

        Map<Id, Opportunity> newOpportunityMap = new Map<Id, Opportunity>();
        newOpportunityMap.put(Oppys[0].Id, Oppys[0]);

        // Call the method
        Test.startTest();
        OpportunityLineItemUpdateController.validateDurationAndTCV(newOpportunityMap, oldOpportunityMap);
        Test.stopTest();

        // Verify the results
        Opportunity updatedOpp = [SELECT Duration__c, Total_Contract_Value_TCV__c, SBQQ__PrimaryQuote__c FROM Opportunity WHERE Id = :Oppys[0].Id LIMIT 1];
        Assert.areEqual(36, updatedOpp.Duration__c, 'Duration should be updated to 36');
        Assert.areEqual(oplis[0].Duration__c, updatedOpp.Duration__c, 'Duration should be updated to Opportunity Line Item duration');
        Assert.areEqual(oplis[0].Product_TCV__c, 2200.00, 'Total Contract Value TCV should be updated based on Opportunity Line Items');
    }

    static testMethod void ValidateDurationAndTCVTestwQuote() {

        List<Opportunity> Oppys = [Select Id, Duration__c, StageName, Total_Contract_Value_TCV__c, WOW_Categorization__c, Amount, SBQQ__PrimaryQuote__c, RecordTypeId, Is_Not_Closed_opportunity__c, No_Of_OPLIs__c, Total_TCV__c, AccountId,Bid_Governance_Sign_off__c from Opportunity];
        List<OpportunityLineItem> Oplis = [Select Id, unitPrice, quantity, Product_TCV__c, Recurring_Charge__c, Sales_Price__c, Duration__c, PricebookEntryId, Product2Id from OpportunityLineItem];
        //User u = [SELECT Id FROM User WHERE Name = 'GDPR User'];
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
        List<Id> permissionSetId = new List<Id>{
                [SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id
        };
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);
        System.runAs(testUsersList[0]) {
            SBQQ__Quote__c quote = TestDataUtil.createQuote(true, 1, Oppys[0].AccountId, Oppys[0].Id)[0];
            Oppys[0].SBQQ__PrimaryQuote__c = quote.Id;
            update Oppys;
        }
        Opportunity oldOpp = new Opportunity(Id = Oppys[0].Id, Duration__c = 12);
        Map<Id, Opportunity> oldOpportunityMap = new Map<Id, Opportunity>();
        oldOpportunityMap.put(oldOpp.Id, oldOpp);
        Map<Id, Opportunity> newOpportunityMap = new Map<Id, Opportunity>();
        newOpportunityMap.put(Oppys[0].Id, Oppys[0]);

        // Call the method
        Test.startTest();
        OpportunityLineItemUpdateController.validateDurationAndTCV(newOpportunityMap, oldOpportunityMap);
        Test.stopTest();

        // Verify the results
        Opportunity updatedOpp = [SELECT Duration__c, Total_Contract_Value_TCV__c, SBQQ__PrimaryQuote__c FROM Opportunity WHERE Id = :Oppys[0].Id LIMIT 1];
        Assert.areEqual(36, updatedOpp.Duration__c, 'Duration should be updated to 36');
        Assert.areEqual(oplis[0].Duration__c, updatedOpp.Duration__c, 'Duration should be updated to Opportunity Line Item duration');
        Assert.areEqual(oplis[0].Product_TCV__c, 2200.00, 'Total Contract Value TCV should be updated based on Opportunity Line Items');
    }

    static testMethod void createBCMCaseTest() {

        List<Opportunity> Oppys = [Select Id, Non_standard_Economy_and_Pricing_case__c, Duration__c, StageName, Total_Contract_Value_TCV__c, WOW_Categorization__c, Amount, SBQQ__PrimaryQuote__c, RecordTypeId, Is_Not_Closed_opportunity__c, No_Of_OPLIs__c, Total_TCV__c from Opportunity];
        Opportunity oldOpp = new Opportunity(Id = Oppys[0].Id, StageName = 'Draft');

        Map<Id, Opportunity> oldOpportunityMap = new Map<Id, Opportunity>();
        oldOpportunityMap.put(oldOpp.Id, oldOpp);

        Map<Id, Opportunity> newOpportunityMap = new Map<Id, Opportunity>();
        newOpportunityMap.put(Oppys[0].Id, Oppys[0]);

        Test.startTest();
        OpportunityLineItemUpdateController.createBCMCase(newOpportunityMap, oldOpportunityMap);
        Test.stopTest();

        List<Case> createdCases = [SELECT Id, Subject, Status FROM Case WHERE Opportunity__c = :Oppys[0].Id LIMIT 1];
        Assert.areEqual(1, createdCases.size(), 'One BCM Case should have been created');
        Assert.areEqual('OPSI - Non-standard opsigelsesvarsel', createdCases[0].Subject);
        Assert.areEqual('New', createdCases[0].Status, 'Case status');

    }

    static testMethod void createBCMCaseTest2() {

        List<Opportunity> Oppys = [Select Id, ContractId, Opportunity_Number__c, Non_standard_Economy_and_Pricing_case__c, Duration__c, StageName, Total_Contract_Value_TCV__c, WOW_Categorization__c, Amount, SBQQ__PrimaryQuote__c, RecordTypeId, Is_Not_Closed_opportunity__c, No_Of_OPLIs__c, Total_TCV__c from Opportunity];
        Case c = [SELECT Id FROM Case LIMIT 1];
        Oppys[0].Non_standard_Economy_and_Pricing_case__c = c.Id;
        Oppys[0].StageName = 'Closed Won';
        Opportunity oldOpp = new Opportunity(Id = Oppys[0].Id, StageName = 'Draft');

        Map<Id, Opportunity> oldOpportunityMap = new Map<Id, Opportunity>();
        oldOpportunityMap.put(oldOpp.Id, oldOpp);

        Map<Id, Opportunity> newOpportunityMap = new Map<Id, Opportunity>();
        newOpportunityMap.put(Oppys[0].Id, Oppys[0]);

        Test.startTest();
        OpportunityLineItemUpdateController.createBCMCase(newOpportunityMap, oldOpportunityMap);
        Test.stopTest();

        List<Case> createdCases = [SELECT Id, Subject, Status FROM Case WHERE Opportunity__c = :Oppys[0].Id LIMIT 1];
        Assert.areEqual(1, createdCases.size(), 'One BCM Case should have been created');
        Assert.areEqual('OPSI - Non-standard opsigelsesvarsel', createdCases[0].Subject);
        Assert.areEqual('New', createdCases[0].Status, 'Case status');

    }


    static testMethod void updateDurationfromOpportunityTest() {

        //get a user
        //List<User> randomUser = TestDataUtil.getUsers(1, '', 'TDC: Standard User', '');
        //User myUser= randomUser[0];
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'TDC: Sales User'].Id;
        List<User> myUser = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);
        system.runas(myUser[0]) {
            Test.startTest();

            Account testAccount = new Account(Name = 'Account Test',Segment_Level2__c = 'KA', Status__c = 'AKTIV');
            Insert testAccount;

            Opportunity opp1 = new Opportunity(Name='Opportunity 1', StageName='Draft', CloseDate=Date.today(), AccountId=testAccount.Id, Amount=1000, Duration__c=36);
            Insert opp1;

            Contract contract1 = new contract(AccountId=testAccount.Id, SBQQ__Opportunity__c=opp1.Id, Main_Contract__c='Yes', SubType__c='Standard Proposal', Name='Contract 1', Status='Draft', StartDate=Date.today(), ContractTerm=36, Extension_Option__c='24');
            Insert contract1;
            
            opp1.ContractId = contract1.Id;
            Update opp1;

            Contract updatedCon = [SELECT Id, ContractTerm FROM Contract WHERE Id =: contract1.Id];
            Assert.areEqual(36, updatedCon.ContractTerm);

            Test.stopTest();

        }
    }

    static testMethod void updateDurationfromOpportunityTest1() {

        List<Opportunity> Oppys = [Select Id, ContractId, Non_standard_Economy_and_Pricing_case__c, Duration__c, StageName, Total_Contract_Value_TCV__c, WOW_Categorization__c, Amount, SBQQ__PrimaryQuote__c, RecordTypeId, Is_Not_Closed_opportunity__c, No_Of_OPLIs__c, Total_TCV__c from Opportunity];

        Opportunity oldOpp = new Opportunity(
                Id = Oppys[0].Id,
                Duration__c = 12,
                SBQQ__PrimaryQuote__c = null
        );

        Map<Id, Opportunity> oldOpportunityMap = new Map<Id, Opportunity>();
        oldOpportunityMap.put(oldOpp.Id, oldOpp);

        Map<Id, Opportunity> newOpportunityMap = new Map<Id, Opportunity>();
        newOpportunityMap.put(Oppys[0].Id, Oppys[0]);

        Test.startTest();
        OpportunityLineItemUpdateController.updateDurationfromOpportunity(newOpportunityMap, oldOpportunityMap);
        Test.stopTest();

        // Verify the results
        OpportunityLineItem updatedOpli = [SELECT Duration__c, Is_New_Line_Profit__c FROM OpportunityLineItem LIMIT 1];
        Contract updatedContract = [SELECT ContractTerm, Is_Update_from_Opportunity__c, Total_Contract_Value__c FROM Contract LIMIT 1];
        Assert.areEqual(36, updatedOpli.Duration__c, 'Duration should be updated to 36');
        Assert.isTrue(updatedOpli.Is_New_Line_Profit__c, 'Is_New_Line_Profit__c should be updated to true');
        Assert.areEqual(36, updatedContract.ContractTerm, 'ContractTerm should be updated to 36');
        Assert.isTrue(updatedContract.Is_Update_from_Opportunity__c, 'Is_Update_from_Opportunity__c should be updated to true');
        Assert.areEqual(4000, updatedContract.Total_Contract_Value__c, 'Total_Contract_Value__c should be updated to 4000');
    }

    //Code coverage for Opportunity trigger
    static testMethod void updateDurationfromOpportunityTest2() {

        List<Opportunity> Oppys = [Select Id, Duration__c, StageName, WOW_Categorization__c, Amount, Total_Contract_Value_TCV__c, Sum_Of_Gross_Cost_Year1__c from Opportunity];
        system.debug('Oppys' + Oppys);

        try {
            Test.startTest();
            Oppys[0].Duration__c = 36;
            update Oppys;

            System.assert(Oppys[0].StageName != 'Closed Won');
            Oppys[0].StageName = 'Closed Won';
            Update Oppys;
            Test.stopTest();
        } catch (Exception e) {
            System.debug('Contact admin');
        }

    }

    //Code coverage for Opportunity trigger: Non CPQ
    static testMethod void updateDurationfromOpportunityTest3() {

        List<Opportunity> Oppys = [Select Id, Total_Contract_Value_TCV__c, Duration__c, Is_Not_Closed_opportunity__c, SBQQ__PrimaryQuote__c, TCV__c FROM Opportunity];
        system.debug('Oppys-test3' + Oppys);

        try {
            Test.startTest();
            Oppys[0].Duration__c = 36;
            update Oppys;

            System.assert(Oppys[0].StageName != 'Closed Won');
            Oppys[0].StageName = 'Closed Won';
            Update Oppys;
            Test.stopTest();
            Assert.isTrue(Oppys[0].Is_Not_Closed_opportunity__c);
            Assert.areEqual(4000, Oppys[0].Total_Contract_Value_TCV__c);
        } catch (Exception e) {
            System.debug('Contact admin');
        }

    }

    static testMethod void updateTCVfromOpportunityProductTest() {

        List<Contract> Contracts = [Select Id, ContractTerm, Is_Update_from_Opportunity__c, Total_Contract_Value__c from Contract];
        List<OpportunityLineItem> Oplis = [Select Id, unitPrice, quantity, Recurring_Charge__c, Sales_Price__c, Duration__c, PricebookEntryId, Product2Id, Is_Not_Closed_opportunity__c from OpportunityLineItem];

        Map<Id, OpportunityLineItem> opLineMap = new Map<Id, OpportunityLineItem>();
        opLineMap.put(Oplis[0].Id, Oplis[0]);

        Test.startTest();
        OpportunityLineItemUpdateController.updateTCVfromOpportunityProduct(opLineMap);
        

        Assert.isTrue(Contracts[0].Is_Update_from_Opportunity__c);
        Assert.areEqual(4000, Contracts[0].Total_Contract_Value__c);
         List<Opportunity> Oppys = [Select Id, Total_Contract_Value_TCV__c, Duration__c, Is_Not_Closed_opportunity__c, SBQQ__PrimaryQuote__c, TCV__c,Bid_Governance_Sign_off__c FROM Opportunity];
        Oppys[0].Duration__c = 18;
        Oppys[0].Bid_Governance_Sign_off__c = true;
        update  Oppys[0];
        
        OpportunityLineItemUpdateController.updateTCVfromOpportunityProduct(opLineMap);
        Test.stopTest();
    }

    static testMethod void udpateDurationTest() {

        List<OpportunityLineItem> OPLIs = [Select Id, Duration__c, TotalPrice, Weighted_Line_Total__c, Line_Profit__c from OpportunityLineItem LIMIT 1];
        OPLIs[0].Duration__c = 24;
        try {
            Test.startTest();
            Update OPLIs;
            Test.stopTest();
        } catch (Exception e) {
            System.debug('Contact admin');
        }
        
       

    }

    //Code coverage for Opportunity trigger handler class
    static testMethod void OpportunityStatusCheckOnOPLIDelete() {

        Test.startTest();
        List<Opportunity> Oppys = [Select Id, Duration__c, StageName, WOW_Categorization__c, Amount, Total_Contract_Value_TCV__c, Sum_Of_Gross_Cost_Year1__c from Opportunity];
        System.assert(Oppys[0].StageName != 'Closed Won');
        Oppys[0].StageName = 'Closed Won';

        try {
            Update Oppys;
        } catch (Exception e) {
            System.debug('Contact admin');
        }


        List<OpportunityLineItem> OPLIs = [Select Id, Duration__c, TotalPrice, Weighted_Line_Total__c, Line_Profit__c from OpportunityLineItem LIMIT 1];
        try {
            delete OPLIs;
        } catch (Exception ex) {

        }
        List<OpportunityLineItem> OPLIList = [Select Id, Duration__c, TotalPrice, Weighted_Line_Total__c, Line_Profit__c from OpportunityLineItem];
        Test.stopTest();
        Assert.areEqual(2, OPLIList.size());
    }
}