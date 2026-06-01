/**
 * @File Name          : RedirectToDocuSignNewTabTest.cls
 * @Author             : Abhilash P G
 * @Description        : Test class for RedirectToDocuSignNewTabCtrl 
 * *
 * *
**/
@isTest
private with sharing class RedirectToDocuSignNewTabTest {
    
    @isTest
    private static void testsendWithDocuSignForContract(){
        Contact newContact = TestDataUtil.createContact(true);
        list<Contract> newContract = TestDataUtil.createContract(1);
        newContract[0].CustomerSignedId = newContact.Id;
        newContract[0].Customer_Contact_Person__c = newContact.Id;
        newContract[0].CustomerSignedBy2__c = newContact.Id;// signature 2
        newContract[0].accountId = newContact.accountId;
        insert newContract;
        Test.startTest();
        PageReference pageRef = Page.RedirectToDocuSignNewTabPage;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('id',newContract[0].id);

        RedirectToDocuSignNewTabCtrl redrtDocusign = new RedirectToDocuSignNewTabCtrl();
        Test.stopTest();

        //System.assertEquals('Contract',redrtDocusign.sourceObjectName,'We got the right Contract Id');

    }
    
    @isTest
    private static void  testSendWithDocusignOnQuoteRecord(){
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
        insert createoppys;
        
        List<Product2> products = TestDataUtil.createProduct(2);
        products[0].name = 'MOBIL BASIS 3GB';
        products[0].Product_Number__c = '3233614';
        products[0].isActive = true;
        products[1].name = 'MOBIL BASIS 3GB Onetime';
        products[1].Product_Number__c = '3233615';
        products[1].isActive = true;
        insert products;
        
        PricebookEntry ret = new PricebookEntry();
        ret.pricebook2Id = pb2.id;
        ret.product2id = products[0].id;
        ret.unitprice = 300;
        ret.isActive = true;
        insert ret;
        
        PricebookEntry ret1 = new PricebookEntry();
        ret1.pricebook2Id = pb2.id;
        ret1.product2id = products[1].id;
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
        quot.Parent_Products__c = '[A]';
        insert quot;

        List<dfsle__EnvelopeConfiguration__c> envelopeConfigList = [Select Id,dfsle__SourceObject__c,Name from dfsle__EnvelopeConfiguration__c WHERE Name=:'Meraki access'];
        System.debug('Opportunity Id: ' +  createoppys[0].id);

        PageReference pageRefOpp = Page.RedirectToDocuSignNewTabPage;
		Test.setCurrentPage(pageRefOpp);
		ApexPages.currentPage().getParameters().put('id',createoppys[0].id);

        RedirectToDocuSignNewTabCtrl redrtDocusign = new RedirectToDocuSignNewTabCtrl();
        
		Test.startTest();
        PageReference pageRef = Page.RedirectToDocuSignNewTabPage;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('id',quot.id);

        RedirectToDocuSignNewTabCtrl redrtDocusign1 = new RedirectToDocuSignNewTabCtrl();
        
        redrtDocusign.redirect();
        redrtDocusign.previewDocument();
        
        Test.stopTest();

        System.assertEquals('SBQQ__Quote__c',redrtDocusign1.sourceObjectName,'We got the right Contract Id');

    }

    @isTest
    private static void  testsendWithDocuSignForOpportunity(){
        
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        createAccounts[0].Segment_Level2__c = 'B';
        insert createAccounts;
        
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].Duration__c = 24;
        insert createoppys;

        dfsle__EnvelopeConfiguration__c envConf = new dfsle__EnvelopeConfiguration__c();
        envConf.dfsle__SourceObject__c = 'Opportunity';
        envConf.Name = 'Meraki access';
        insert envConf;

        Test.startTest();
        PageReference pageRef = Page.RedirectToDocuSignNewTabPage;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('id',createoppys[0].id);
        ApexPages.currentPage().getparameters().put('button', 'Access');
        ApexPages.currentPage().getparameters().put('vendor','Meraki');

        RedirectToDocuSignNewTabCtrl redrtDocusign = new RedirectToDocuSignNewTabCtrl();
        Test.stopTest();

        Assert.areEqual(envConf.Id, redrtDocusign.envelopeTemplateId,'Got the right Docusign template');

    }
    
    @isTest
private static void testSendWithDocuSignForAccountEsim() {
  
    // Create test Account
        Account acc = TestDataFactory.createAccount(false);
        insert acc;

    // Create a dummy Envelope Configuration for both docTypes
    dfsle__EnvelopeConfiguration__c envStandard = new dfsle__EnvelopeConfiguration__c(
        dfsle__SourceObject__c = 'Account',
        Name = 'Standard Simkort'
    );
    insert envStandard;

    dfsle__EnvelopeConfiguration__c envSKI = new dfsle__EnvelopeConfiguration__c(
        dfsle__SourceObject__c = 'Account',
        Name = 'SKI Simkort'
    );
    insert envSKI;
    
    dfsle__EnvelopeConfiguration__c envStandardENG = new dfsle__EnvelopeConfiguration__c(
        dfsle__SourceObject__c = 'Account',
        Name = 'Standard Simkort ENG'
    );
    insert envStandardENG;
    
    dfsle__EnvelopeConfiguration__c envSKIENG = new dfsle__EnvelopeConfiguration__c(
        dfsle__SourceObject__c = 'Account',
        Name = 'SKI Simkort ENG'
    );
    insert envSKIENG;

    // Set current page and parameters
    PageReference pageRef = Page.RedirectToDocuSignNewTabPage;
    Test.setCurrentPage(pageRef);
    ApexPages.currentPage().getParameters().put('id', acc.Id);
    ApexPages.currentPage().getParameters().put('button', 'Esim');
    ApexPages.currentPage().getParameters().put('docType', 'Standard');

    Test.startTest();
    RedirectToDocuSignNewTabCtrl ctrl = new RedirectToDocuSignNewTabCtrl();
    PageReference redirectPage = ctrl.redirect();

    System.assertNotEquals(null, redirectPage, 'Redirect page should not be null');
    System.assert(redirectPage.getUrl().contains(envStandard.Id), 'Should use Standard Simkort template');

    // Repeat for SKI docType
    ApexPages.currentPage().getParameters().put('docType', 'SKI');
    RedirectToDocuSignNewTabCtrl ctrlSKI = new RedirectToDocuSignNewTabCtrl();
    PageReference redirectPageSKI = ctrlSKI.redirect();
    

    System.assert(redirectPageSKI.getUrl().contains(envSKI.Id), 'Should use SKI Simkort template');
    
    ApexPages.currentPage().getParameters().put('docType', 'SKI ENG');
    RedirectToDocuSignNewTabCtrl ctrlSKIENG = new RedirectToDocuSignNewTabCtrl();
    PageReference redirectPageSKIENG = ctrlSKIENG.redirect();
    
    System.assert(redirectPageSKIENG.getUrl().contains(envSKIENG.Id), 'Should use SKI ENG Simkort template');
    
    ApexPages.currentPage().getParameters().put('docType', 'Standard ENG');
    RedirectToDocuSignNewTabCtrl ctrlStandardENG = new RedirectToDocuSignNewTabCtrl();
    PageReference redirectPageSTDENG = ctrlStandardENG.redirect();
    
    System.assert(redirectPageSTDENG.getUrl().contains(envStandardENG.Id), 'Should use SKI ENG Simkort template');
    
    Test.stopTest();
}

    
}