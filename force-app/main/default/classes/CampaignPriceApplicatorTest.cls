/*****************************************************************
*   Author  :Abhilash P G
*   Date    :06/Oct/2021
*   Purpose :Test class for CampaignPriceApplicator.
********************************************************************/
@IsTest 
private class CampaignPriceApplicatorTest {
	
    @IsTest
    static void testGetCampaignDetails(){
		Id pricebookId = Test.getStandardPricebookId();  
        system.debug('pb: '+pricebookId);
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        createAccounts[0].Segment_Level2__c = 'B';
        insert createAccounts;
        
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].Duration__c = 24;
        insert createoppys;
        
        List<Product2> Products = TestDataUtil.createProduct(2);
        Products[0].name = 'MOBIL BASIS 3GB';
        Products[0].Product_Number__c = '3233614';
        Products[0].isActive = true;
         Products[1].name = 'MOBIL BASIS 3GB Onetime';
        Products[1].Product_Number__c = '3233615';
        Products[1].isActive = true;
        insert Products;
        
        Price_Agreement__c promo = new Price_Agreement__c();
        promo.Name = 'Nye BTL priser';
        promo.Status__c = 'Active';
        promo.ShortDescription__c = 'ONE+';
        promo.Price_Agreement_Type__c= 'M';
        promo.Manual_upload__c	=true;
        insert promo;
        
        Price_Agreement_Product__c pp = new Price_Agreement_Product__c();
        pp.Price_Agreement__c = promo.Id;
        pp.Product__c = Products[0].Id;
        pp.Term__c = String.valueOf(24);
        pp.Price_Agreement_Number__c = '18053';
        pp.Price__c = 103.2;
        insert pp;
        
        Standard_Discount_Agreement__c sda = new Standard_Discount_Agreement__c();
        sda.AnnualUsageLowerLimit__c = 0;
        sda.AnnualUsageUpperLimit__c = 40000;
        sda.Term__c = 24;
        sda.Discount__c = 25;
        insert sda;
        
        PriceBook2 pb2=new PriceBook2();
        pb2.Name = 'test';
        pb2.IsActive = true;
        insert pb2;
         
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
        //quot.SBQQ__Primary__c = true;
        quot.SBQQ__PriceBook__c = pb2.Id;
        quot.SBQQ__SubscriptionTerm__c = 24;
        quot.SBQQ__OrderByQuoteLineGroup__c = true;
        insert quot;
        
        SBQQ__QuoteLineGroup__c quotGrp = [Select Id,SBQQ__Number__c from SBQQ__QuoteLineGroup__c where SBQQ__Quote__c =:quot.Id limit 1];
        quotGrp.Campaign_Price_Agreement__c = promo.Id ;
        update quotGrp;
        system.debug('quotGrp: '+quotGrp);
        
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c qline = new SBQQ__QuoteLine__c();
        qline.SBQQ__Quote__c = quot.Id;
        qline.SBQQ__Product__c = Products[0].Id;
        qline.SBQQ__ListPrice__c = 300;
        qline.SBQQ__Group__c = quotGrp.Id;
        qline.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        qline.SBQQ__Quantity__c = 1;
        qlList.add(qline);
        
        SBQQ__QuoteLine__c qline1 = new SBQQ__QuoteLine__c();
        qline1.SBQQ__Quote__c = quot.Id;
        qline1.SBQQ__Product__c = Products[1].Id;
        qline1.SBQQ__Group__c = quotGrp.Id;
        qline1.SBQQ__ListPrice__c = 50;
        qline1.SBQQ__Quantity__c = 1;
        qlList.add(qline1);
        insert qlList;
        
        List<Price_Agreement__c> pList = CampaignPriceApplicator.fetchCampaignList(quot.Id ,Integer.valueOf(quot.SBQQ__SubscriptionTerm__c));
        
        system.assertEquals(pList.size(), 1 ,'Campaign count is wrong!');
        
        List<CampaignPriceApplicator.QuotePriceAfterCampaign> wrapList = CampaignPriceApplicator.fetchValues(quot.Id, 24, promo.Id, true,Integer.valueOf(quotGrp.SBQQ__Number__c));
        system.debug(wrapList);
        system.assertEquals(wrapList[0].MonthlySubscriptionPrice, 350 ,'monthly price is wrong!');	
        
        List<CampaignPriceApplicator.CampaignWrapper> campWrapper =  CampaignPriceApplicator.fetchQuoteGroups(quot.Id);
        system.assertEquals(campWrapper[0].campaignName, 'Nye BTL priser' ,'Campaign name is wrong!');	
        
        quot.Campaign_Price_Agreement__c = promo.Id;
        update quot;
        List<CampaignPriceApplicator.CampaignWrapper> campWrapper1 =  CampaignPriceApplicator.fetchQuoteGroups(quot.Id);
    }
}