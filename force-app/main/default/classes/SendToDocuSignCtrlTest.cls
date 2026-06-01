/**
 * @File Name          : SendToDocuSignCtrlTest.cls
 * @Description        : 
 * @Author             : Srinath Vallab
 * @Group              : 
 * @Last Modified By   : Srinath Vallab
 * @Last Modified On   : 11/25/2019, 4:09:43 PM
 * @Modification Log   : Test  
 * Ver       Date            Author      		    Modification
 * 1.0    11/25/2019   Srinath Vallab     Initial Version
**/
@isTest
private with sharing class SendToDocuSignCtrlTest {

    @TestSetup
    public static void TestSetup() {
        Account acc = TestDataUtil.createAccount(true);
        Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);
        Contact newContact = TestDataUtil.createContact(true, acc.Id);
    }

    private static testmethod void  testgetMessageOnOpp(){
        Contact newContact = [SELECT Id, AccountId FROM Contact LIMIT 1];
        List<Contract> newContract = TestDataUtil.createContract(1);
        newContract[0].CustomerSignedId = newContact.Id;
        newContract[0].Customer_Contact_Person__c = newContact.Id;
        newContract[0].CustomerSignedBy2__c = newContact.Id;// signature 2
        newContract[0].AccountId = newContact.AccountId;
        insert newContract;
        Test.startTest();
        SendToDocuSignCtrl.redirectToDocuSign(String.valueOf(newContract[0].Id));
        Test.stopTest();
    }

    private static testmethod void  testgetMessageOnOppWithContract(){
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Opportunity opp = [SELECT Id, Opportunity_Number__c FROM Opportunity LIMIT 1];
        Contact newContact = [SELECT Id, AccountId FROM Contact LIMIT 1];
        List<Contract> newContract = TestDataUtil.createContract(1, acc.Id);
        newContract[0].CustomerSignedId = newContact.Id;
        newContract[0].Customer_Contact_Person__c = newContact.Id;
        newContract[0].CustomerSignedBy2__c = newContact.Id;
        insert newContract;
        Test.startTest();
        SendToDocuSignCtrl.redirectToDocuSign(String.valueOf(opp.Id));
        Test.stopTest();
    }
    
    private static testmethod void  testSendWithDocusignOnQuoteRecord(){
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
        
		Test.startTest();
        SendToDocuSignCtrl.redirectToDocuSign(String.valueOf(quot.Id));
        Test.stopTest();  
    }
}