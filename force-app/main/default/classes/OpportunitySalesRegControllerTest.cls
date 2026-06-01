/*********************************************************************************************************************
*   Author  :Manas Kumar Behera
    Date     :10/Jun/2022
*   Purpose :Implements the controller for OpportunitySalesRegistration Class

*   Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                         Date                Description
  xiaoxi.a.liu@accenture.com        12/May/2023         Method isRecordTypeMatchingTest() modified to accommondate the request of changes in Opportunity matching record type ids
-----------------------             -------------       ----------------
**********************************************************************************************************************/
@isTest
public with sharing class OpportunitySalesRegControllerTest {
    @TestSetup
    static void makeData() {
        //Create Account Record
        id accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '123456';
        accountList[0].Secret_Account__c = true;
        accountList[0].KIS_Number__c = '9031-07-09-18.49.18.916710';
        insert accountList;

        Id profileId = [Select Id, CreatedDate From Profile Where Name = 'Minimum Access - Salesforce' and CreatedBy.Name = 'Anonymized'].id;
        List<User> userList = TestDataFactory.createUserRecords(1, profileId);
        userList[0].MID__c = 'x99999888000';
        insert userList;

        //Assign the Blue Prism Permissionset to the created User
        List<PermissionSetAssignment> permissionSetList = new List<PermissionSetAssignment>();
        for (User u : userList) { // Add fields as per your requirement...
            PermissionSetAssignment psa = new PermissionSetAssignment (PermissionSetId = '0PS3N000000h01z', AssigneeId = u.Id);
            permissionSetList.add(psa);
        }
        try {
            upsert permissionSetList;
        } catch (exception e) {
            system.debug('exception caught' + e);
        }

        //Create Product List
        list<Product2> proList = new List<Product2> ();
        Product2 pro = new Product2(Product_Number__c = '12079001', Name = 'Prisaftale 17811 - WB Trin4', isActive = true);
        Product2 pro1 = new Product2(Product_Number__c = '12077002', Name = 'Prisaftale 17809 - WB Trin4', isActive = true);
        Product2 pro2 = new Product2(Product_Number__c = '12081003', Name = 'Prisaftale 17813 - WB Trin4', isActive = true);
        proList.add(pro);
        proList.add(pro1);
        proList.add(pro2);
        Insert proList;


        PriceBook2 pb2 = new PriceBook2();
        pb2.Name = 'Standard Price Book';
        pb2.IsActive = true;
        insert pb2;

        PricebookEntry ret = new PricebookEntry();
        ret.pricebook2Id = pb2.id;
        ret.product2id = proList[0].id;
        ret.unitprice = 300;
        ret.isActive = true;
        insert ret;

        PricebookEntry ret1 = new PricebookEntry();
        ret1.pricebook2Id = pb2.id;
        ret1.product2id = proList[1].id;
        ret1.unitprice = 50;
        ret1.isActive = true;
        insert ret1;

        PricebookEntry ret2 = new PricebookEntry();
        ret2.pricebook2Id = pb2.id;
        ret2.product2id = proList[2].id;
        ret2.unitprice = 50;
        ret2.isActive = true;
        insert ret2;

    }

    @isTest
    public static void createAndUpdateOpportunityTest() {

        List<Opportunity> opportunityList = new List<Opportunity>();
        List<Opportunity> updateOpportunityList = new List<Opportunity>();
        List<OpportunityLineItem > opportunityLineItemList = new List<OpportunityLineItem >();
        OpportunitySalesRegistration.OppoProductLine oppLineItem = new OpportunitySalesRegistration.OppoProductLine();
        List <OpportunitySalesRegistration.OppoProductLine> oppLineItemList = New List <OpportunitySalesRegistration.OppoProductLine>();
        oppLineItem.productNumber = '12079001';
        oppLineItem.quantityReporting = '10';
        oppLineItem.salesPrice = '10';
        oppLineItem.recurringCharge = '10';
        oppLineItemList.add(oppLineItem);

        Id priceBookId = [select id from Pricebook2 where name = 'Standard Price Book'].Id;
        Id accId = UtilityController.getAccountIdByKisNumber(String.valueOf('9031-07-09-18.49.18.916710'));

        Test.startTest();
        opportunityList = OpportunitySalesRegController.createOpportunity('TestOpportunity', priceBookId, accId);
        updateOpportunityList = OpportunitySalesRegController.updateOpportunity(opportunityList[0], 'x99999888000');
        opportunityLineItemList = OpportunitySalesRegController.createOpportunityLineItem(oppLineItemList, opportunityList[0], priceBookId);

        Test.stopTest();
        Assert.areEqual('Order Processed', opportunityList[0].StageName);
        Assert.areEqual('Standard', opportunityList[0].WOW_Categorization__c);
        Assert.areEqual('New Business', opportunityList[0].Type);
        Assert.areEqual(Decimal.ValueOf(12), opportunityList[0].Duration__c);
        Assert.areEqual(Date.valueOf(date.today()), opportunityList[0].CloseDate);
        Assert.areEqual(opportunityList[0].Id, opportunityLineItemList[0].OpportunityId);
        Assert.areEqual(Decimal.ValueOf(10), opportunityLineItemList[0].Quantity_Reporting__c);
        Assert.areEqual(Decimal.ValueOf(10), opportunityLineItemList[0].Sales_Price__c);
        Assert.areEqual(Decimal.ValueOf(10), opportunityLineItemList[0].Recurring_Charge__c);
        Assert.areEqual('N', opportunityLineItemList[0].TM_Forecast_Type__c);
        Assert.areEqual(Decimal.ValueOf(1), opportunityLineItemList[0].Quantity);

    }
    @isTest
    public static void createEnterpriseOpportunityTest() {

        Id priceBookId = [select id from Pricebook2 where name = 'Standard Price Book'].Id;
        Id accId = UtilityController.getAccountIdByKisNumber(String.valueOf('9031-07-09-18.49.18.916710'));

        Test.startTest();
        List<Opportunity> opportunityList = OpportunitySalesRegController.createEnterpriseOpportunity('TestOpportunity', priceBookId, accId);
        Test.stopTest();

        Assert.areEqual(accId, opportunityList[0].AccountId);
        Assert.areEqual('TestOpportunity', opportunityList[0].Name);
        Assert.areEqual(priceBookId, opportunityList[0].Pricebook2Id);
        Assert.areEqual('New Business', opportunityList[0].Type);
        Assert.areEqual(Date.valueOf(date.today()), opportunityList[0].CloseDate);
    }

    @isTest
    public static void isRecordTypeMatchingTest() {

        Boolean isRecordTypeMatching;
        Id priceBookId = [select id from Pricebook2 where name = 'Standard Price Book'].Id;
        Id accId = UtilityController.getAccountIdByKisNumber(String.valueOf('9031-07-09-18.49.18.916710'));
        List<Opportunity> opportunityList = OpportunitySalesRegController.createOpportunity('TestOpportunity', priceBookId, accId);
        insert opportunityList;


        Test.startTest();
        isRecordTypeMatching = OpportunitySalesRegController.isOpportunityIdRecordTypeMatch(opportunityList[0].Id, 'Default_Record_Type');
        Test.stopTest();

        //[ACN20230512] START: below line is added to accommondate the request of change in Opportunity matching recordtype ids
        // Assert.areEqual(true, isRecordTypeMatching);
        Assert.isFalse(isRecordTypeMatching);
        //[ACN20230512] END: below line is added to accommondate the request of change in Opportunity matching recordtype ids
    }

}