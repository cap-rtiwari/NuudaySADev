/*
*	Author	: Mads Dupont Heidemann
*	Purpose	: Test for SFT-5598 - Class to create a contract record after the quote is fully signed.
**
*/
@IsTest
public with sharing class CreateContractFromSignedQuoteTest {

    @TestSetup
    static void makeData() {
        List<SBQQ__Quote__c> quotesList = TestDataUtil.createQuote();
        quotesList[0].Parent_Products__c = 'A';
        insert quotesList;

        // Create valid documents (file extension pdf)
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test_Document_completed.pdf';
        cv.PathOnClient = cv.Title + '.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        insert cv;
    }

    @IsTest
    static void createContractTestMethod() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            // Get latest content document, and create link to contract
            ContentDocument validDocIds = [SELECT Id FROM ContentDocument];
            List<SBQQ__Quote__c> quotList = [SELECT Id, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.ContractId FROM SBQQ__Quote__c];
            TestDataUtil.createContentDocumentLink(true, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, quotList[0].Id, validDocIds.Id);
        }
        Test.stopTest();
        List<Contract> conList = [SELECT Id, Status FROM Contract];
        Assert.areEqual(1, conList.size(), 'There is an issue creating contract');
        Assert.areEqual('Active', conList[0].Status, 'Contract is not activated');
    }

    @IsTest
    static void createContractFALSETestMethod() {
        SBQQ__Quote__c quote = [SELECT Id, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.ContractId FROM SBQQ__Quote__c LIMIT 1];
        quote.Parent_Products__c = '[C]';
        update quote;
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            // Get latest content document, and create link to contract
            ContentDocument validDocIds = [SELECT Id FROM ContentDocument];
            List<SBQQ__Quote__c> quotList = [SELECT Id, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.ContractId FROM SBQQ__Quote__c];
            TestDataUtil.createContentDocumentLink(true, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, quotList[0].Id, validDocIds.Id);
        }
        Test.stopTest();
        List<Contract> conList = [SELECT Id, Status FROM Contract];
        Assert.areEqual(0, conList.size(), 'Should be no contract created');
    }

}