@istest
/**********************************************************************************************************************
 * @author Pradnya Sabnis
 * @date 22-Sept-2015
 * @description - This test class is written for Tilbudmodul(TM)
 * <B>Sprint:</B>Wave 1</BR>
 * <B>History</B><BR/>
 * <TABLE border="1" cellpadding="4">
 * <TR><TD>VERSION</TD><TD>AUTHOR</TD><TD>DATE</TD><TD>RELEASE/REQUIREMENT</TD></TR>
 * <TR><TD>1.0</TD><TD>Pradnya Sabnis</TD><TD>22-Sept-2015</TD><TD></TD></TR>
 * </TABLE>
 **********************************************************************************************************************/
public class TilbudmodulAPITest {
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : 
    * @return : 
    * @description : This test method tests the working of updateOpportunity() Method in Tilbudmodul(TM)
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
    @testSetup 
	static void prepareSetupData() {
        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User usr = new User(LastName = 'Test User',
                            FirstName='TilbudmodulAPITest',
                            Alias = 'jliv',
                            Email = 'TilbudmodulAPITest@example.com',
                            Username = 'TilbudmodulAPITest@example.com',
                            ProfileId = profileId.id,
                            TimeZoneSidKey = 'GMT',
                            LanguageLocaleKey = 'en_US',
                            EmailEncodingKey = 'UTF-8',
                            LocaleSidKey = 'en_US',
                            Mid__c='test101'
                           );
        insert usr;
        list<PermissionSet> circumventValidationRec = [SELECT Id,Label FROM PermissionSet WHERE Label = 'Circumvent Validation rules'];
        if(circumventValidationRec!=null && !circumventValidationRec.isEmpty()){
            PermissionSetAssignment permAssign = new PermissionSetAssignment();
            permAssign.AssigneeId = usr.Id;
            permAssign.PermissionSetId = circumventValidationRec[0].Id;
            insert permAssign;
            system.debug('----'+permAssign);
        }
    }
    
	@IsTest
	public static void updateOpportunityPositiveTest() {
        user userRec = [select id from user where username='TilbudmodulAPITest@example.com'];
        system.runAs(userRec){
        system.debug('****'+[SELECT AssigneeId,Id,PermissionSetId FROM PermissionSetAssignment where assigneeId =:UserInfo.getUserId()]);
		list < Account > lAccounts = TestDataUtil.createNewAccount(1);
		insert lAccounts;

		list < Opportunity > lOpportunity = TestDataUtil.createNewOpportunity(1);
		lOpportunity[0].accountid = lAccounts[0].Id;
		insert lOpportunity;
		Test.startTest();
		Opportunity fetchedOpportunity = [Select Id, opportunity_number__c from Opportunity where id = : lopportunity[0].id];

		//Create TMQuote test data
		TilbudmodulAPI.TMQuote tmquote = createNewTMQuote(fetchedOpportunity.opportunity_number__c);
		tmquote.productList = createNewTMProduct(1);

		List<OpportunityLineItem> myOppProducts = TilbudmodulAPI.prepareNewOpportunityLineItem(tmquote.productList, fetchedOpportunity.Id);
		System.debug('myOppProducts: '  + myOppProducts);

		//Create matching products in SF
		List < Product2 > lProducts = prepareProduct(tmquote.productList);
		insert lProducts;

		//Call updateOpportunity for valid TM test data  
		TilbudmodulAPI.updateOpportunity(tmquote);

		//fetch opportunitylineitems related to opportunity   
		List < Opportunity > opportunity = [select Type, TotalOpportunityQuantity, TM_Quote_ID__c, StageName, SKI_Number__c, Probability, Name,
		KIS_Number__c, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, Amount,
		AccountId, Opportunity_Number__c, (Select Id, PricebookEntryId, Product2Id, ProductCode, Name, Quantity, Discount,
		TotalPrice, UnitPrice, ListPrice, ServiceDate, Description, Recurring_Charge__c, TM_Forecast_Type__c
		From OpportunityLineItems) from Opportunity
		where Opportunity_Number__c = : tmquote.opportunityNumber and Opportunity_Number__c != NULL];
		
		//Create tmquote for exisitng opportunity with for different products
		tmquote = createNewTMQuote(fetchedOpportunity.opportunity_number__c);
		tmquote.productList = createNewTMProduct(3);
		
		//Create matching products in SF
		lProducts = prepareProduct(tmquote.productList);
		insert lProducts;
		TilbudmodulAPI.updateOpportunity(tmquote);

		opportunity = [select Type, TotalOpportunityQuantity, TM_Quote_ID__c, StageName, SKI_Number__c, Probability, Name,
		KIS_Number__c, HasOpportunityLineItem, ForecastCategoryName, ForecastCategory, Amount,
		AccountId, Opportunity_Number__c, (Select Id, PricebookEntryId, Product2Id, ProductCode, Name, Quantity, Discount,
		TotalPrice, UnitPrice, ListPrice, ServiceDate, Description, Recurring_Charge__c, TM_Forecast_Type__c
		From OpportunityLineItems) from Opportunity];
		//List<OpportunityLineItem> myOppProducts = TilbudmodulAPITest.prepareNewOpportunityLineItem(myTMProducts, lOpportunity[0].Id);

		//system.assertequals(opportunity[0].OpportunityLineItems.size(), 3);
		
		Test.stopTest();
        }
	}

	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis.
    * @date 22-Sept-2015
    * @param : 
    * @return : 
    * @description : This test method verify the error handling of updateOpportunity() Method 
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	@IsTest
	public static void updateOpportunityNegativeTest() {
        user userRec = [select id from user where username='TilbudmodulAPITest@example.com'];
        system.runAs(userRec){
		list < Account > lAccounts = TestDataUtil.createNewAccount(1);
		insert lAccounts;

		list < Opportunity > lOpportunity = TestDataUtil.createNewOpportunity(1);
		lOpportunity[0].accountid = lAccounts[0].Id;
		insert lOpportunity;
		
		Test.startTest();
		//Verify test when opportunity number is invalid.
		TilbudmodulAPI.TMQuote tmquote = createNewTMQuote('testxyz');
		tmquote.productList = createNewTMProduct(1);
		List < Product2 > lProducts = prepareProduct(tmquote.productList);
		insert lProducts;
		TilbudmodulAPI.APIResponse response = TilbudmodulAPI.updateOpportunity(tmquote);
		//system.assertEquals(response.errorCode, StatusCodeConstants.OPP_RECORD_NOT_FOUND);
		Assert.areEqual(response.errorCode, StatusCodeConstants.OPP_RECORD_NOT_FOUND, 'Opportunity number is not valid');
		
		//Verify test when opportunity number is null.
		tmquote = createNewTMQuote('');
		response = TilbudmodulAPI.updateOpportunity(tmquote);
		Assert.isTrue(response.isSuccess == false, 'Opportunity number is not null');
		
		//Verify test when opportunity number is null.)
		Assert.areEqual(response.errorCode, StatusCodeConstants.NO_OPP_NUMBER_IN_REQUEST, 'Opportunity number is not null.');
		
		//Verify test when quoteid is blank
		Opportunity fetchedOpportunity = [Select opportunity_number__c from Opportunity where id = : lopportunity[0].id];
		tmquote.opportunityNumber = fetchedOpportunity.opportunity_number__c;
		tmquote.quoteid = '';
		response = TilbudmodulAPI.updateOpportunity(tmquote);
		Assert.areEqual(response.errorCode, StatusCodeConstants.NO_TMQUOTEID_IN_REQUEST, 'quoteid is not blank.');
		
		//Verify test when product list is null
		tmquote.quoteid = 'QUO123';
		tmquote.productlist =  createNewTMProduct(4);
		response = TilbudmodulAPI.updateOpportunity(tmquote);
		Assert.areEqual(response.errorCode, StatusCodeConstants.INVALID_TMPRODUCT_LIST, 'product list is not null.');
		
		Test.stopTest();
        }
	}
	
	//Moved below methods to remove dependency from TestDataUtil
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : String opportunitynumber=unique opportunitynumber from query
    * @return : TilbudmodulAPI.TMQuote
    * @description : This method ceates Quote test data for TilbudmodulTest(TM)
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static TilbudmodulAPI.TMQuote createNewTMQuote(String opportunitynumber){
	  	TilbudmodulAPI.TMQuote tmquote = new TilbudmodulAPI.TMQuote();
	 	tmquote.quoteid = '234';
	 	tmquote.opportunityNumber = opportunitynumber;
	 	return tmquote;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : integer countproduct= Number of account records to be created
    * @return : list<TilbudmodulAPI.TMProduct>
    * @description : This method creates TMProducts test Data for TilbudmodulTest
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static list<TilbudmodulAPI.TMProduct> createNewTMProduct(integer countproduct){
		list<TilbudmodulAPI.TMProduct> lTmProduct = new list <TilbudmodulAPI.TMProduct>();
		for(integer n=0; n<countproduct; n++){
            TilbudmodulAPI.TMProduct tmproduct=new TilbudmodulAPI.TMProduct();
            tmproduct.productNumber = TestDataUtil.generateRandomString(4);
            tmproduct.quantity = 200;
            tmproduct.unitPrice = 2000; 
            tmproduct.recurringCharge =300;
            tmproduct.tmForecastType = 'abc';
            tmproduct.productAccount = '2345';
            tmproduct.productAccountDescription ='ok';
            tmproduct.description ='success';
            lTmProduct.add(tmproduct);
        }
	    return lTmProduct;
	}
	
	/***********************************************************************************************************************
    * @author :  Pradnya Sabnis
    * @date 22-Sept-2015
    * @param : List<TilbudmodulAPI.TMProduct> lTmproducts = list of TMProducts 
    * @return : list<Product2>
    * @description : This method creates Product test Data for TilbudmodulTest
    * <B>Sprint:</B>Wave 1</BR>  
    * <B>High Level Process:</B>  <BR/>
    * <B>Requirement :</B><BR/>
    **********************************************************************************************************************/
	public static list<Product2> prepareProduct(List<TilbudmodulAPI.TMProduct> lTmproducts){
   		list<Product2> lProduct = new list <Product2>(); 
	    for(TilbudmodulAPI.TMProduct currTmproduct : lTmproducts){
	        Product2 product2=new  Product2();
	        product2.Name = currTmproduct.productNumber + currTmproduct.productAccount;
		 	product2.Product_Number__c = currTmproduct.productnumber;
	        product2.ProductCode = currTmproduct.productNumber;
	        product2.IsActive=true;
		 	lProduct.add(product2);
		}
		return lProduct;
	}
	

	@IsTest
	public static void updateOpportunityPositiveTestWithExistingProducts() {
		user userRec = [select id from user where username='TilbudmodulAPITest@example.com'];
		system.runAs(userRec){
		list < Account > lAccounts = TestDataUtil.createNewAccount(1);
		insert lAccounts;

		list < Opportunity > lOpportunity = TestDataUtil.createNewOpportunity(1);
		lOpportunity[0].accountid = lAccounts[0].Id;
		insert lOpportunity;

		Test.startTest();
		Opportunity fetchedOpportunity = [Select Id, opportunity_number__c from Opportunity where id = : lopportunity[0].id];

		//Create TMQuote test data
		TilbudmodulAPI.TMQuote tmquote = createNewTMQuote(fetchedOpportunity.opportunity_number__c);
		tmquote.productList = createNewTMProduct(5);
		
		//Create Existing products
		List<Product2> lProducts = prepareProduct(tmquote.productList);
		
		System.debug('products: ' + lProducts);
		insert lProducts;
		
		Boolean myProductIsValid = TilbudmodulAPI.isValidTMProductList(tmquote.productList);
		System.debug('myProductIsValid: ' + myProductIsValid);
		
		List<OpportunityLineItem> myOppProducts = TilbudmodulAPI.prepareNewOpportunityLineItem(tmquote.productList, fetchedOpportunity.Id);
		System.debug('myOppProducts: '  + myOppProducts);
		
		Assert.areEqual(5, myOppProducts.size(),'No products has been created');

		tmquote.productList = createNewTMProduct(1);
		//Create Existing products
		List<Product2> lProducts2 = prepareProduct(tmquote.productList);
		System.debug('products: ' + lProducts2);
		insert lProducts2;

		String msg = TilbudmodulAPI.createNewOppLineItem(tmquote.productList, fetchedOpportunity.Id);
		System.debug('Message: ' + msg);
		Assert.areEqual('', msg,'Create Error message has been displayed');

	Test.stopTest();

	}

	}

	@isTest
	static void testDeleteExistingOppLineItemHappyPath() {
		user userRec = [select id from user where username='TilbudmodulAPITest@example.com'];
		system.runAs(userRec){
		ID standardPB = TilbudmodulAPI.getStandardPriceBookId();
		// Create an active product
		Product2 prod = new Product2(Name = 'Hest Product', IsActive = true, Product_Number__c='123hest123');
		insert prod;

		List<PricebookEntry> myList = [SELECT Id, UnitPrice, Product2Id FROM PricebookEntry WHERE Pricebook2Id = :standardPB];
		System.debug('PricebookEntry' + myList);

		// Create an Opportunity
		list <Opportunity> lOpportunity = TestDataUtil.createNewOpportunity(1);
		insert lOpportunity;

		// Retrieve the inserted OpportunityLineItem into a list for deletion
		List<OpportunityLineItem> oliList = [SELECT Id FROM OpportunityLineItem WHERE Id = :lOpportunity[0].Id];

		Test.startTest();
		// Call the method under test
		String errorMsg = TilbudmodulAPI.deleteExistingOppLineItem(oliList);
		Test.stopTest();

		System.assertEquals('', errorMsg, 'No error should be returned for a successful deletion.');

	}
	}
}