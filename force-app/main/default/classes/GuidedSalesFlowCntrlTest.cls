@IsTest
public with sharing class GuidedSalesFlowCntrlTest {
    @TestSetup
    static void makeData(){
        // Create account for the opportunity
        RecordType accRecordtype = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND IsActive = true LIMIT 1];
        Account acc = new Account(Name='TestAccount1', RecordTypeId = accRecordtype.Id, Segment_Level2__c = 'KA');
        insert acc; 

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
        
        insert(priceBooks);
    }

    @IsTest
    public static void testGetDefaultPriceBook() {
        Test.startTest();
        Pricebook2 defaultPriceBook = GuidedSalesFlowCntrl.getDefaultPriceBook('TDC Product Categories'); 
        System.assert(defaultPriceBook != null, 'Error: Did not find an active price book with the specified name');
        Test.stopTest();
    }

    @IsTest
    public static void testException() {
        boolean isException = false;
        Test.startTest();
        try {
            GuidedSalesFlowCntrl.getDefaultPriceBook('No such price book'); 
        } catch (Exception e) {
            isException = true;
        }
        System.assertEquals(true, isException, 'Error: An exception should be triggered by invalid price book, but was not');
        Test.stopTest();
    }

}