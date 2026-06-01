@IsTest
public class ProductTriggerHandlerTest{
    
    @IsTest
	static void testCreatePricebookEntries_InsertMultipleProducts_ExpectPricebookEntryForEach(){
		// Prepare Test Data
     	List<Product2> products = TestDataUtil.createProducts(false, 10);
        
        // Execute
        Test.startTest();
     	insert products;
        Test.stopTest();
        
        // Assert
     	List<PricebookEntry> pricebookEntries = [SELECT Id, UnitPrice, IsActive, Pricebook2Id FROM PricebookEntry];
        Id stdPriceBookId = Test.getStandardPricebookId();
      	System.assertEquals(products.size(), pricebookEntries.size());
        System.assertEquals(0.0, pricebookEntries.get(0).UnitPrice);
        System.assertEquals(stdPriceBookId, pricebookEntries.get(0).Pricebook2Id);
	}
}