/*
*	Author	:Abhilash P G
*	Date	:15/Nov/2021
*	Purpose	:SFT-5598 - Test class for GenerateCongaDocumentCtrl
*   Mads - Fix build.
*
*   -
*/
@IsTest
private class GenerateCongaDocumentCtrlTest {
    @TestSetup
    public static void testSetup() {
        Id pricebookId = Test.getStandardPricebookId();
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        createAccounts[0].Segment_Level2__c = 'B';
        insert createAccounts;

        PriceBook2 pb2 = new PriceBook2();
        pb2.Name = 'TDC Erhverv  Priser';
        pb2.IsActive = true;
        insert pb2;

        PriceBook2 pb3 = new PriceBook2();
        pb3.Name = 'TDC Manuel Prisliste';
        pb3.IsActive = true;
        insert pb3;

        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].Duration__c = 24;
        //createoppys[0].Pricebook2Id = pb2.ID;
        insert createoppys;

        List<Product2> Products = TestDataUtil.createProduct(3);
        Products[0].name = 'Teams on Broadworks';
        Products[0].Product_Number__c = 'CPQ_SOL_041';
        Products[0].isActive = true;
        Products[1].name = 'Teams Grundopsætning';
        Products[1].Product_Number__c = '4402172';
        Products[1].isActive = true;
        Products[2].name = 'Microsoft Teams';
        Products[2].Product_Number__c = 'CP_16662_01';
        Products[2].isActive = true;
        insert Products;

       
        PricebookEntry ret = new PricebookEntry();
        ret.pricebook2Id = pb2.id;
        ret.product2id = Products[0].id;
        ret.unitprice = 300;
        ret.isActive = true;
        insert ret;

        PricebookEntry ret1 = new PricebookEntry();
        ret1.pricebook2Id = pb2.id;
        ret1.product2id = Products[1].id;
        ret1.unitprice = 50;
        ret1.isActive = true;
        insert ret1;

        SBQQ__Quote__c quot = new SBQQ__Quote__c();
        quot.SBQQ__Account__c = createAccounts[0].Id;
        quot.SBQQ__Opportunity2__c = createoppys[0].Id;
        quot.SBQQ__StartDate__c = Date.today();
        quot.Contract_Startdate__c = Date.today().addDays(10);
        quot.ApplyStandardDiscount__c = true;
        quot.SBQQ__Primary__c = true;
        quot.SBQQ__PriceBook__c = pb2.Id;
        quot.SBQQ__PricebookId__c = pb2.Id;
        quot.SBQQ__SubscriptionTerm__c = 24;
        insert quot;

        SBQQ__Quote__c  quot1= new SBQQ__Quote__c();
        quot1.SBQQ__Account__c = createAccounts[0].Id;
        quot1.SBQQ__Opportunity2__c = createoppys[0].Id;
        quot1.SBQQ__StartDate__c = Date.today();
        quot1.Contract_Startdate__c = Date.today().addDays(10);
        quot1.MSProductQuote__c = true;
        quot1.SBQQ__Primary__c = true;
        quot1.SBQQ__PriceBook__c = pb3.Id;
        quot1.SBQQ__PricebookId__c = pb3.Id;
        quot1.SBQQ__SubscriptionTerm__c = 12;
        insert quot1;
    

        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c qline = new SBQQ__QuoteLine__c();
        qline.SBQQ__Quote__c = quot.Id;
        qline.SBQQ__Product__c = Products[0].Id;
        qline.SBQQ__ListPrice__c = 300;
        qline.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        qline.SBQQ__Quantity__c = 1;
        qlList.add(qline);


        SBQQ__QuoteLine__c qline1 = new SBQQ__QuoteLine__c();
        qline1.SBQQ__Quote__c = quot.Id;
        qline1.SBQQ__Product__c = Products[1].Id;
        qline1.SBQQ__ListPrice__c = 50;
        qline1.SBQQ__Quantity__c = 1;
        qlList.add(qline1);

        SBQQ__QuoteLine__c qline2 = new SBQQ__QuoteLine__c();
        qline2.SBQQ__Quote__c = quot1.Id;
        qline2.SBQQ__Product__c = Products[0].Id;
        qline2.SBQQ__ListPrice__c = 300;
        qline2.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        qline2.SBQQ__Quantity__c = 1;
        qlList.add(qline2);


        SBQQ__QuoteLine__c qline3 = new SBQQ__QuoteLine__c();
        qline3.SBQQ__Quote__c = quot1.Id;
        qline3.SBQQ__Product__c = Products[1].Id;
        qline3.SBQQ__ListPrice__c = 50;
        qline3.SBQQ__Quantity__c = 1;
        qlList.add(qline3);

        insert qlList;

        APXTConga4__Conga_Template__c congaTemplate = new APXTConga4__Conga_Template__c();
        congaTemplate.APXTConga4__Name__c = 'Teams on Broadworks';
        congaTemplate.APXTConga4__Template_Type__c = 'Document';
        congaTemplate.APXTConga4__Label_Template_Use_Detail_Data__c = false;
        insert congaTemplate;
        
        APXTConga4__Conga_Template__c congaTemplateAddendum = new APXTConga4__Conga_Template__c();
        congaTemplateAddendum.APXTConga4__Name__c = 'Addendum';
        congaTemplateAddendum.APXTConga4__Template_Type__c = 'Document';
        congaTemplateAddendum.APXTConga4__Label_Template_Use_Detail_Data__c = false;
        insert congaTemplateAddendum;
        
        APXTConga4__Conga_Merge_Query__c congaQuery = new APXTConga4__Conga_Merge_Query__c();
        congaQuery.APXTConga4__Name__c = 'Addendum products';
        insert congaQuery;

      
        
        
    }

    @IsTest
    static void testCongaDocgeneration() {
        // Create Account and Contact
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Create contract rec
        Contract createContract = TestDataUtil.createContract(false, acc.Id);
        createContract.MSC_Excluded__c = true;
        insert createContract;

        APXTConga4__Conga_Template__c congaTemplate = [SELECT Id FROM APXTConga4__Conga_Template__c LIMIT 1];
        congaTemplate.APXTConga4__Name__c = 'Contract Extension Template_EN';
        update congaTemplate;

        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'TDCErhvervRabataftale';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;

        // Set language
        String myDocLanguage = 'English';
        String myStandard = 'Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(createContract.Id, myDocLanguage, myStandard, myAdditional,msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaDocgenerationDanish() {
        // Create Account and Contact
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Create contract rec
        Contract createContract = TestDataUtil.createContract(false, acc.Id);
        createContract.MSC_Excluded__c = true;
        insert createContract;

        APXTConga4__Conga_Template__c congaTemplate = [SELECT Id FROM APXTConga4__Conga_Template__c LIMIT 1];
        congaTemplate.APXTConga4__Name__c = 'Contract Extension Template_DK';
        update congaTemplate;

        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'TDCErhvervRabataftale';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;

        // Set language
        String myDocLanguage = 'Danish';
        String myStandard = 'Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(createContract.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaDocgenerationForQuote() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];

        String myDocLanguage = 'Danish';
        String myStandard = 'Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional,msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaAddtionalDocgenerationForQuoteDanish() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'Danish';
        String myStandard = 'Standard';
        Boolean myAdditional = true;
        Boolean msDocument = false; 

        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'Addendum products';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }
    @IsTest
    static void testCongaAddtionalDocgenerationForQuoteEnglish() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'English';
        String myStandard = 'Standard';
        Boolean myAdditional = true;
        Boolean msDocument = false; 

        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'Addendum products';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional,msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaDocgenerationForQuoteEnglish() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'English';
        String myStandard = 'Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaDocgenerationForQuoteNonStandard() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];

        String myDocLanguage = 'Danish';
        String myStandard = 'Non-Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaAddtionalDocgenerationForQuoteDanishNonStandard() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'Danish';
        String myStandard = 'Non-Standard';
        Boolean myAdditional = true;
        Boolean msDocument = false; 

        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'Addendum products';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional,msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }
    @IsTest
    static void testCongaAddtionalDocgenerationForQuoteEnglishNonStandard() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'English';
        String myStandard = 'Non-Standard';
        Boolean myAdditional = true;
        Boolean msDocument = false;       
       
        APXTConga4__Conga_Merge_Query__c conQuery = new APXTConga4__Conga_Merge_Query__c();
        conQuery.APXTConga4__Name__c = 'Addendum products';
        conQuery.APXTConga4__Query__c = 'Test Query';
        insert conQuery;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

    @IsTest
    static void testCongaDocgenerationForQuoteEnglishNonStandard() {
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'English';
        String myStandard = 'Non-Standard';
        Boolean myAdditional = false;
        Boolean msDocument = false;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }
    
    @IsTest
    static void testCongaDocgenerationForAddendumEnglish(){
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'English';
        String myStandard = 'Addendum';
        String addTemplate = System.label.CongaAddendumEN;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        GenerateCongaDocumentCtrl.addGenerateDocumentFuture(quot.Id, myDocLanguage, myStandard);
        Test.stopTest();
        List<ContentVersion> myContentVersion = [select id, title, ContentDocumentId from ContentVersion];
        System.debug('Name: ' + myContentVersion); 
        Assert.areEqual('ContractExtensionDocument', myContentVersion[0].title);
    }
    
    @IsTest
    static void testCongaDocgenerationForAddendumDanish(){
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= false LIMIT 1];
        String myDocLanguage = 'Danish';
        String myStandard = 'Addendum';
        String addTemplate = System.label.CongaAddendumDK;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        GenerateCongaDocumentCtrl.addGenerateDocumentFuture(quot.Id, myDocLanguage, myStandard);
        Test.stopTest();
        List<ContentVersion> myContentVersion = [select id, title, ContentDocumentId from ContentVersion];
        System.debug('Name: ' + myContentVersion); 
        Assert.areEqual('ContractExtensionDocument', myContentVersion[0].title);
    }

        @IsTest
    static void testCongaDocgenerationForMsProduct(){
        SBQQ__Quote__c quot = [SELECT Id FROM SBQQ__Quote__c where MSProductQuote__c= true limit 1];
        String myDocLanguage = '';
        String myStandard = '';
        Boolean myAdditional = false;
        Boolean msDocument = true;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        String generateDoc = GenerateCongaDocumentCtrl.generateCongaDocument(quot.Id, myDocLanguage, myStandard, myAdditional, msDocument);
        Test.stopTest();
        Assert.areEqual('Success', generateDoc);
    }

}