/**
 * @description       : 
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 16-05-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
@IsTest
public with sharing class ConfirmPriceBookChangeCntrlTest {
    @TestSetup
    static void makeData(){
        // Create account for the opportunity
        RecordType accRecordtype = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND IsActive = true LIMIT 1];
        Account acc = new Account(Name='TestAccount1', RecordTypeId = accRecordtype.Id, Segment_Level2__c = 'KA');
        insert acc; 
        System.debug(acc);
        // Create opportunity
        List<Pricebook2> priceBooks = new List<Pricebook2>();
        Pricebook2 placeholder = new Pricebook2();
        placeholder.Name = 'TDC Product Categories';
        placeholder.IsActive = true;
        priceBooks.add(placeholder);

        Pricebook2 standard = new Pricebook2();
        standard.Name = 'Standard Price Book';
        standard.IsActive = true;
        priceBooks.add(standard);

        Pricebook2 tdcErhverv = new Pricebook2();
        tdcErhverv.Name = 'TDC Erhverv Priser';
        tdcErhverv.IsActive = true;
        priceBooks.add(tdcErhverv);

        // Add Simple Sales Price book to avoid trigger errors
        Pricebook2 simpleSale = new Pricebook2();
        simpleSale.Name = 'Simple Sales Price Book';
        simpleSale.IsActive = true;
        priceBooks.add(simpleSale);
        
        insert(priceBooks);

        Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Product Categories' AND IsActive = true LIMIT 1];
        RecordType oppDefaultRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Default_Record_Type' LIMIT 1];
        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.Name = 'Test opp';
        opp.Duration__c = 12;
        opp.Pricebook2Id = priceBook.Id;
        opp.CloseDate = Date.today().addDays(35);
        opp.stageName = 'New';
        opp.RecordTypeId = oppDefaultRecordType.Id;

        insert opp;
        System.debug(opp);

        // Create opportunity line items
        List<PricebookEntry> entries = [SELECT Id, Name FROM PricebookEntry WHERE Pricebook2Id = :priceBook.Id AND isActive = true LIMIT 3];
        List<OpportunityLineItem> lineItems = new List<OpportunityLineItem>();
        for (PricebookEntry entry : entries) {
            OpportunityLineItem oppItem = new OpportunityLineItem();
            oppItem.Product2Id = entry.Product2Id;
            oppItem.TM_Forecast_Type__c = 'N';
            oppItem.Quantity = 1;
            oppItem.Sales_Price__c = 100;
            oppItem.Recurring_Charge__c = 1000;
            oppItem.Duration__c = 12;
            
            lineItems.add(oppItem);
        }
        insert lineItems;
        System.debug(lineItems);
    }

    @IsTest
    public static void testPriceBookSwitchToStandard() {
        Opportunity opp1 = [SELECT Id, Pricebook_Name__c FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Test.startTest();
        ConfirmPriceBookChangeCntrl.updatePriceBook(opp1.Id, 'Standard Price Book', null); 
        Opportunity opp2 = [SELECT Id, Pricebook_Name__c FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        System.assertNotEquals(opp1.Pricebook_Name__c, opp2.Pricebook_Name__c, 'Error: the price book was not switched correctly');
        List<OpportunityLineItem> oppItems = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :opp2.Id];
        System.assertEquals(0, oppItems.size(), 'Error: Expected to find zero OpportunityLineItems - found: ' + oppItems.size());
        Test.stopTest();
    }

    @IsTest
    public static void testPriceBookSwitchToErhverv() {
        Opportunity opp1 = [SELECT Id, Pricebook_Name__c FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Test.startTest();
        ConfirmPriceBookChangeCntrl.updatePriceBook(opp1.Id, 'TDC Erhverv Priser', null); 
        Opportunity opp2 = [SELECT Id, Pricebook_Name__c FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        System.assertNotEquals(opp1.Pricebook_Name__c, opp2.Pricebook_Name__c, 'Error: the price book was not switched correctly');
        List<OpportunityLineItem> oppItems = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :opp2.Id];
        System.assertEquals(0, oppItems.size(), 'Error: Expected to find zero OpportunityLineItems - found: ' + oppItems.size());
        Test.stopTest();
    }

    @IsTest
    public static void testException() {
        Opportunity opp1 = [SELECT Id, Pricebook_Name__c FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        boolean isException = false;
        Test.startTest();
        try {
            ConfirmPriceBookChangeCntrl.updatePriceBook(opp1.Id, 'No such price book', null); 
        } catch (Exception e) {
            isException = true;
        }
        System.assertEquals(true, isException, 'Error: An exception should be triggered by invalid price book, but was not');
        Test.stopTest();
    }
}