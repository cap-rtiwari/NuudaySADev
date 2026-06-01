/**
* @File Name          : GenerateQuoteDocumentPageCtrlTest.cls
* @Description        : test class to cover GenerateQuoteDocumentPageCtrl
* @Author             : Abhilash P G
* Mads: Fix build
**/
@IsTest 
private class GenerateQuoteDocumentPageCtrlTest {    
    @IsTest
    static void testCongaDocgenerationForQuote(){
        Id pricebookId = Test.getStandardPricebookId();  
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        createAccounts[0].Segment_Level2__c = 'B';
        insert createAccounts;
        
        PriceBook2 pb2=new PriceBook2();
        pb2.Name = 'TDC Erhverv  Priser';
        pb2.IsActive = true;
        insert pb2;
        
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].Duration__c = 24;
        //createoppys[0].Pricebook2Id = pb2.ID;
        insert createoppys;
        
        List<Product2> Products = TestDataUtil.createProduct(2);
        Products[0].name = 'MOBIL BASIS 3GB';
        Products[0].Product_Number__c = '3233614';
        Products[0].isActive = true;
        Products[1].name = 'MOBIL BASIS 3GB Onetime';
        Products[1].Product_Number__c = '3233615';
        Products[1].isActive = true;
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
        
        insert qlList;
        
        APXTConga4__Conga_Template__c congaTemplate = new APXTConga4__Conga_Template__c();
        congaTemplate.APXTConga4__Name__c = 'Quote Document Mobile Only + Data';
        congaTemplate.APXTConga4__Template_Type__c = 'Document';
        congaTemplate.APXTConga4__Label_Template_Use_Detail_Data__c = false;
        insert congaTemplate;
        
        String myDocLanguage = 'Danish';        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());
        
        PageReference pageRef = Page.GenerateQuoteDocumentPage;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(quot.Id));
        ApexPages.StandardController sc = new ApexPages.StandardController(quot);
        GenerateQuoteDocumentPageCtrl quoteDocCtrl = new GenerateQuoteDocumentPageCtrl(sc);
        quoteDocCtrl.getLanguageOptions();
        quoteDocCtrl.selectedLanguage = 'Danish';
        quoteDocCtrl.generateDocumentVFPage();
        quoteDocCtrl.previewDocumentVFPage();
        Test.stopTest();
    }
    
}