/***
 * @description       : 
 * @author            : rasmus.josefsen@accenture.com
 * @group             : 
 * @last modified on  : 16-05-2023
 * @last modified by  : rasmus.josefsen@accenture.com
***/
@IsTest
public with sharing class OpportunityProductSelectorCntrlTest {
    @TestSetup
    static void makeData(){
        // Create account for the opportunity
        RecordType accRecordtype = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND IsActive = true LIMIT 1];
        Account acc = new Account(Name='TestAccount1', RecordTypeId = accRecordtype.Id, Segment_Level2__c = 'KA');
        insert acc; 

        // Create Pricebook
        Pricebook2 placeholder = new Pricebook2();
        placeholder.Name = 'TDC Product Categories';
        placeholder.IsActive = true;
        
        insert(placeholder);

        // Create Products
        List<String> defaultProductNames = new List<String>{
            'MV',
            'MBB',
            'xDSL',
            'Coax',
            'FTTx',
            'BTO',
            'PSTN',
            'HW/SW - CPE',
            'IoT',
            'International kredsløb',
            'Faste kredsløb',
            'Lejet router',
            'VoIP - BBT',
            'VoIP - SIP Trunks',
            'VoIP - IP Scale',
            'HW/SW-NetDesign-Collaboration',
            'HW/SW-NetDesign-Network',
            'HW/SW-NetDesign-Security',
            'Consultants-NetDesign-Collaboration',
            'Consultants-NetDesign-Network',
            'Consultants-NetDesign-Security',
            'MS Service Contracts-NetDesign-Collaboration',
            'MS Service Contracts-NetDesign-Network',
            'MS Service Contracts-NetDesign-Security',
            'Xaas Service Contracts-NetDesign-Collaboration',
            'Xaas Service Contracts-NetDesign-Network',
            'Xaas Service Contracts-NetDesign-Security',
            'Licenses Service Contracts-NetDesign-Collaboration',
            'Licenses Service Contracts-NetDesign-Network',
            'Licenses Service Contracts-NetDesign-Security',
            'Service Contracts-NetDesign-Collaboration',
            'Service Contracts-NetDesign-Network',
            'Service Contracts-NetDesign-Security'
        };

        List<Product2> products = new List<Product2>();
        for (Integer i=0; i<defaultProductNames.size(); i++) {
            Product2 product = new Product2();
            product.Name = defaultProductNames[i];
            product.Product_Number__c = String.valueOf(i+1);
            product.IsActive = true;
            products.add(product);
        }
        insert products;

        // Create PricebookEntries
        List<PricebookEntry> PricebookEntries = new List<PricebookEntry>();
        for (Integer i=0; i<products.size(); i++) {
            PricebookEntry entry = new PricebookEntry();
            entry.Pricebook2Id = placeholder.Id;
            entry.Product2Id = products[i].Id;
            entry.UnitPrice = 100;
            entry.IsActive = true;
            PricebookEntries.add(entry);
        }
        insert PricebookEntries;

        // Create opportunity, change record type to Enterprise_Sales
        RecordType oppDefaultRecordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Enterprise_Sales' LIMIT 1];
        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.Name = 'Test opp';
        opp.Duration__c = 12;
        opp.Pricebook2Id = placeholder.Id;
        opp.CloseDate = Date.today().addDays(35);
        opp.stageName = 'New';
        opp.RecordTypeId = oppDefaultRecordType.Id;

        insert opp;

        // Create a small set of opportunity line items
        List<PricebookEntry> entries = [SELECT Id, Name, Product2.Id FROM PricebookEntry WHERE Pricebook2Id = :placeholder.Id AND isActive = true LIMIT 3];

        List<OpportunityLineItem> lineItems = new List<OpportunityLineItem>();
        for (PricebookEntry entry : entries) {
            OpportunityLineItem oppItem = new OpportunityLineItem();
            oppItem.Product2Id = entry.Product2.Id;
            oppItem.OpportunityId = opp.Id;
            oppItem.TM_Forecast_Type__c = 'N';
            oppItem.Quantity = 1;
            oppItem.Sales_Price__c = 100;
            oppItem.Recurring_Charge__c = 1000;
            oppItem.Duration__c = 12;
            System.debug(oppItem);
            lineItems.add(oppItem);
        }
        
        insert lineItems;
    }

    // Tests for method OpportunityProductSelectorCntrl.getProductEntries
    @IsTest
    public static void testReturnNullOnNoPriceBook() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Test.startTest();
        List<OpportunityProductSelectorCntrl.oppProduct> oppProducts = OpportunityProductSelectorCntrl.getProductEntries(null, opp.Id, 12, null);
        System.assertEquals(oppProducts, null, 'Error: Expected null when no pricebookId was passed - found: ' + oppProducts);
        Test.stopTest();
    }

    @IsTest
    public static void testGetEntriesNoSearchKey() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Product Categories' AND IsActive = true LIMIT 1];
        Test.startTest();
        List<OpportunityProductSelectorCntrl.oppProduct> oppProducts = OpportunityProductSelectorCntrl.getProductEntries(priceBook.Id, opp.Id, 12, null);
        Integer LineItemCount = 0;
        for (OpportunityProductSelectorCntrl.oppProduct oppProd : oppProducts) {
            if (oppProd.lineItemId != null) {
                LineItemCount += 1;
            }
        }
        System.assertEquals(oppProducts.size(), 33, 'Error: Expected 33 entries with no searchKey - found: ' + oppProducts.size());
        System.assertEquals(LineItemCount, 3, 'Error: Expected 3 OpportunityLineItems - found: ' + LineItemCount);
        Test.stopTest();
    }

    @IsTest
    public static void testGetEntriesWithSearchKey() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Product Categories' AND IsActive = true LIMIT 1];
        Test.startTest();
        List<OpportunityProductSelectorCntrl.oppProduct> oppProducts = OpportunityProductSelectorCntrl.getProductEntries(priceBook.Id, opp.Id, 12, 'voip');
        System.assertEquals(oppProducts.size(), 3, 'Error: Expected 3 entries for searchKey voip - found: ' + oppProducts.size());
        Test.stopTest();
    }

    @IsTest
    public static void testGetEntriesDurationChanged() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Product Categories' AND IsActive = true LIMIT 1];
        Test.startTest();
        List<OpportunityProductSelectorCntrl.oppProduct> oppProducts = OpportunityProductSelectorCntrl.getProductEntries(priceBook.Id, opp.Id, 7, null);
        Integer durationCount = 0;
        for (OpportunityProductSelectorCntrl.oppProduct oppProd : oppProducts) {
            if (oppProd.duration == 7) {
                durationCount += 1;
            }
        }
        System.assertEquals(oppProducts.size(), 33, 'Error: Expected 39 entries with no searchKey - found: ' + oppProducts.size());
        System.assertEquals(durationCount, 33, 'Error: Expected 3 OpportunityLineItems - found: ' + durationCount);
        Test.stopTest();
    }

    // Tests for method OpportunityProductSelectorCntrl.createOpportunityLineItems
    @IsTest
    public static void testCreateLineItems() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test opp' LIMIT 1];
        Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = 'TDC Product Categories' AND IsActive = true LIMIT 1];
        List<PricebookEntry> entries = [SELECT Id, Name, Product2.Id FROM PricebookEntry WHERE Pricebook2Id = :priceBook.Id AND isActive = true LIMIT 2];
        List<Map<String, Object>> insertProducts = new List<Map<String, Object>>();

        Map<String, Object> product1 = new Map<String, Object>{
            'product2Id' => entries[0].Product2.Id,
            'productName' => entries[0].Name,
            'quantity' =>  1,
            'forecastType' =>  'N',
            'oneTimeCharge' => 1000,
            'recurringCharge' => 100,
            'duration' => 12,
            'vendor' => null
        };
        insertProducts.add(product1);

        Map<String, Object> product2 = new Map<String, Object>{
            'product2Id' => entries[1].Product2.Id,
            'productName' => entries[1].Name,
            'quantity' => 1,
            'forecastType' => 'N',
            'oneTimeCharge' => 1000,
            'recurringCharge' => 100,
            'duration' => 12,
            'vendor' => null
        };
        insertProducts.add(product2);

        Test.startTest();
        List<OpportunityLineItem> insertedProducts = OpportunityProductSelectorCntrl.createOpportunityLineItems(opp.Id, insertProducts, priceBook.Id);
        System.assertEquals(insertedProducts.size(), 2, 'Error: Expected 2 opportunityLineItems - found: ' + insertedProducts.size());
        Test.stopTest();
    }

    // Tests for method OpportunityProductSelectorCntrl.getPicklistEntries
    @IsTest
    public static void testGetPicklistEntries() {
        Test.startTest();
        Map<String, String> pickEntries = OpportunityProductSelectorCntrl.getPicklistEntries('OpportunityLineItem', 'Vendor1__c');
        System.assert(!pickEntries.isEmpty(), 'Error: Expected to find picklist values - Found none');
        Test.stopTest();
    }

    @IsTest
    public static void testGetPicklistEntriesException() {
        boolean isException = false;
        Test.startTest();
        try {
            OpportunityProductSelectorCntrl.getPicklistEntries('OpportunityLineItem', 'NoSuchFieldExists'); 
        } catch (Exception e) {
            isException = true;
        }
        System.assertEquals(true, isException, 'Error: An exception should be triggered by invalid picklist field query, but was not');
        Test.stopTest();
    }

}