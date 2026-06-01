public with sharing class CampaignPriceApplicator {
    
    @AuraEnabled(cacheable = true)
    public static List<CampaignWrapper> fetchQuoteGroups(Id recordId) {
        system.debug('quoteid: '+recordId);
        
        List<CampaignWrapper> campaignWrapperList = new List<CampaignWrapper>();
        List<SBQQ__QuoteLineGroup__c> groupValues= new List<SBQQ__QuoteLineGroup__c>();        
        
        List<SBQQ__Quote__c> quoteValues= [select id,Campaign_Price_Agreement__c,CampaignAgreement__c,CampaignName__c, SBQQ__SubscriptionTerm__c, ApplyStandardDiscount__c from SBQQ__Quote__c where Id =:recordId and CampaignName__c!=null];
        
        system.debug('Quote: '+ quoteValues);
        
        if(quoteValues != null && quoteValues.size()>0) {
            // Campaign on quote level
            for(SBQQ__Quote__c camp : quoteValues){
                CampaignWrapper cWrapper = new CampaignWrapper();
                cWrapper.quoteRecord = camp.id;
                cWrapper.groupRecord = null;
                cWrapper.campaignAgreementId = camp.Campaign_Price_Agreement__c;
                cWrapper.campaignName = camp.CampaignName__c;
                cWrapper.groupNumber = null;
                cWrapper.groupName = null;
                cWrapper.campaignAgreementNumber = camp.CampaignAgreement__c;
                cWrapper.subscriptionTerm = camp.SBQQ__SubscriptionTerm__c;
                cWrapper.applyStandardDiscount = camp.ApplyStandardDiscount__c;
                
                campaignWrapperList.add(cWrapper);
            }
            
            
        } else {
            
            // No campaign on quote level
            groupValues= [select Id,SBQQ__Quote__c,Name, SBQQ__Number__c, Campaign_Price_Agreement__c, CampaignName__c,Campaign_Agreement__c,SBQQ__Quote__r.CampaignAgreement__c, Is_Fiber_Bundle_Present__c, SBQQ__Quote__r.SBQQ__SubscriptionTerm__c, SBQQ__Quote__r.ApplyStandardDiscount__c  from SBQQ__QuoteLineGroup__c WHERE Is_Fiber_Bundle_Present__c = false AND CampaignName__c!=null  AND SBQQ__Quote__c =:recordId Limit 1];
            system.debug('Groups: '+ groupValues); 
            
            if(groupValues != null && groupValues.size()>0) {
                
                // Wrapper
                for(SBQQ__QuoteLineGroup__c campGroup : groupValues){
                    CampaignWrapper cWrapper = new CampaignWrapper();
                    cWrapper.quoteRecord = campGroup.SBQQ__Quote__c;
                    cWrapper.groupRecord = campGroup.Id;
                    cWrapper.campaignAgreementId = campGroup.Campaign_Price_Agreement__c;
                    cWrapper.campaignName = campGroup.CampaignName__c;
                    cWrapper.groupNumber = campGroup.SBQQ__Number__c;
                    cWrapper.groupName = campGroup.Name;
                    cWrapper.campaignAgreementNumber = campGroup.SBQQ__Quote__r.CampaignAgreement__c;
                    cWrapper.subscriptionTerm = campGroup.SBQQ__Quote__r.SBQQ__SubscriptionTerm__c;
                    cWrapper.applyStandardDiscount = campGroup.SBQQ__Quote__r.ApplyStandardDiscount__c;
                    
                    campaignWrapperList.add(cWrapper);
                }
            } else {
                // No campaign selected on quote level or quote group level
                CampaignWrapper cWrapper = new CampaignWrapper();
                cWrapper.quoteRecord = null;
                cWrapper.groupRecord = null;
                cWrapper.campaignAgreementId = null;
                cWrapper.campaignName = null;
                cWrapper.groupNumber = null;
                cWrapper.campaignAgreementNumber = null;
                cWrapper.subscriptionTerm = null;
                cWrapper.applyStandardDiscount = null;
                
                campaignWrapperList.add(cWrapper);
                
            }
            
        }
        
        return campaignWrapperList;
    }
    
    // wrapper class with @AuraEnabled and {get;set;} properties 
    public class CampaignWrapper{
        @AuraEnabled
        public Id quoteRecord{get;set;}
        @AuraEnabled
        public Id groupRecord{get;set;}
        @AuraEnabled
        public Id campaignAgreementId{get;set;}
        @AuraEnabled
        public String campaignName{get;set;}
        @AuraEnabled
        public Decimal groupNumber{get;set;}
        @AuraEnabled
        public String groupName{get;set;}
        @AuraEnabled
        public String campaignAgreementNumber{get;set;}
        @AuraEnabled
        public Decimal subscriptionTerm{get;set;}
        @AuraEnabled
        public Boolean applyStandardDiscount{get;set;}
        
    }
    
    
    @AuraEnabled(cacheable = true)
    public static list<SBQQ__Quote__c> fetchQuoteValues(Id recordId) {
        system.debug('quoteid: '+recordId);
        // Get the compare campaign field values from the firt quote group that is not a Fiber Group.
        List<SBQQ__Quote__c> quoteValues= [select id,SBQQ__SubscriptionTerm__c,ApplyStandardDiscount__c,Campaign_Price_Agreement__c,CampaignName__c from SBQQ__Quote__c where Id =:recordId];
        system.debug('quote: '+quoteValues); 
        return quoteValues;
    }
    
    @AuraEnabled
    public static list<Price_Agreement__c> fetchCampaignList(Id recordId ,Integer subscriptionTerm) {
        system.debug('recid: '+recordId);
        system.debug('subscriptionTerm: '+subscriptionTerm);
        // Get the annual subscription price of the quote.
        SBQQ__Quote__c quote = [select Id, Annual_Subscription_One_Mobil_Group__c from SBQQ__Quote__c where Id =:recordId];
        system.debug('quote: '+quote);
        // Query all the Promotion product details within the annual subscription price of the quote.
        List<Price_Agreement_Product__c > ppList = [Select id, Annual_Usage_Tier__c, Product__r.Product_Number__c,          Price_Agreement__c 
                                                    FROM Price_Agreement_Product__c 
                                                    WHERE LowerLimitFormula__c <= :quote.Annual_Subscription_One_Mobil_Group__c  
                                                    AND UpperLimitFormula__c > :quote.Annual_Subscription_One_Mobil_Group__c 
                                                    AND Term__c = :String.valueOf(subscriptionTerm)
                                                    AND Price_Agreement__r.ShortDescription__c='ONE+' 
                                                    AND Price_Agreement__r.Status__c = 'Active'];
        //Get the promotion campaign list from the promotion product list and return the list.
        List<Id> promotionIdList=new List<Id>();
        for(Price_Agreement_Product__c pp:ppList){
            promotionIdList.add(pp.Price_Agreement__c);
        } 
        List<Price_Agreement__c> pList= [select id,Name from Price_Agreement__c where Id IN :promotionIdList];
        return pList;
    }
    
    @AuraEnabled
    public static List<CampaignPriceApplicator.QuotePriceAfterCampaign> fetchValues(Id recordId ,Integer subscriptionTerm ,Id campaignId , Boolean standardDiscount, Integer groupNumber){
        
        system.debug('§§LOG: ' + recordId + ':' + subscriptionTerm + ':' + campaignId + ':' + standardDiscount + ':' + groupNumber);
        List<CampaignPriceApplicator.QuotePriceAfterCampaign> finalList = new List<CampaignPriceApplicator.QuotePriceAfterCampaign>();
        Map<String, Object> subsidyParams = new Map<String, Object>();
        Decimal totalAcvValue = 0;
        if (campaignId != null){                
            Map<String,Decimal> subProdNumberQuantityMap=new Map<String,Decimal>();
            Map<String,Decimal> oneTimeProdNumberQuantityMap=new Map<String,Decimal>();
            Map<String,Decimal> campaignProdPriceMap= new Map<String,Decimal>();
            Decimal monthlySubscriptionPrice = 0;
            Decimal totalOneTimeProdPrice = 0;
            
            list<SBQQ__QuoteLine__c> quoteLineList = new list <SBQQ__QuoteLine__c>();
            // Get the quote and quote line details from the quote record.
            SBQQ__Quote__c quote = [select Id, Annual_Subscription_One_Mobil_Group__c from SBQQ__Quote__c where Id =:recordId];
            
            if(groupNumber!= null){
                quoteLineList = [Select id,SBQQ__ListPrice__c,Product_Number__c, External_Product_Name__c,SBQQ__EffectiveSubscriptionTerm__c,Unit_Monthly_Price__c
                                 ,SBQQ__Quantity__c,CalculationUserLicens__c,UnitProfitibilityPrice__c,SBQQ__EffectiveQuantity__c,SBQQ__SubscriptionPricing__c,SBQQ__DiscountSchedule__c,SBQQ__SpecialPrice__c
                                 FROM SBQQ__QuoteLine__c where SBQQ__Quote__c = :recordId AND SBQQ__Group__r.SBQQ__Number__c = :groupNumber];
            } else {
                quoteLineList = [Select id,SBQQ__ListPrice__c,Product_Number__c, External_Product_Name__c,SBQQ__EffectiveSubscriptionTerm__c,Unit_Monthly_Price__c
                                 ,SBQQ__Quantity__c,CalculationUserLicens__c,UnitProfitibilityPrice__c,SBQQ__EffectiveQuantity__c,SBQQ__SubscriptionPricing__c,SBQQ__DiscountSchedule__c,SBQQ__SpecialPrice__c
                                 FROM SBQQ__QuoteLine__c where SBQQ__Quote__c = :recordId];
            }
            // Store the products that are on subscription basis and one time products to 2 seperate lists.
            // SBQQ__SubscriptionPricing__c with 'Fixed price' is considered a subscription pricing product.
            for (SBQQ__QuoteLine__c quoteLine: quoteLineList){
                
                if(quoteLine.SBQQ__SubscriptionPricing__c == 'Fixed Price'){
                    subProdNumberQuantityMap.put(quoteLine.Product_Number__c,quoteLine.SBQQ__EffectiveQuantity__c);
                }
                else{
                    oneTimeProdNumberQuantityMap.put(quoteLine.Product_Number__c,quoteLine.SBQQ__EffectiveQuantity__c);
                }    
            }
            
            // Get all the product records associated with the Campaign selected in the quote comparator.
            List<Price_Agreement_Product__c> campaignProductList = [Select id, Annual_Usage_Tier__c, ProductNumber__c, Price_Agreement__r.Name,ExternalProductName__c,Price__c,Price_Agreement_Number__c 
                                                                    FROM Price_Agreement_Product__c 
                                                                    WHERE LowerLimitFormula__c <= :quote.Annual_Subscription_One_Mobil_Group__c  
                                                                    AND UpperLimitFormula__c > :quote.Annual_Subscription_One_Mobil_Group__c 
                                                                    AND Term__c = :String.valueOf(subscriptionTerm) 
                                                                    AND Price_Agreement__c= :campaignId];
            // Get the standard discount associated with the annualsubscription value of the quote and the quote term.
            List<Standard_Discount_Agreement__c> sdaList = [Select Id,DiscountTierReference__c,Discount__c,PriceAgreement__c
                                                            FROM Standard_Discount_Agreement__c
                                                            WHERE AnnualUsageUpperLimit__c > :Decimal.valueOf(Integer.ValueOf(quote.Annual_Subscription_One_Mobil_Group__c))
                                                            AND AnnualUsageLowerLimit__c < :Decimal.valueOf(Integer.ValueOf(quote.Annual_Subscription_One_Mobil_Group__c))
                                                            AND Term__c = :subscriptionTerm];
            
            Decimal stdDiscount = sdaList[0].Discount__c;
            System.debug('Discount'+stdDiscount);
            // Create a map of product number and the campaign price assciated to it.
            for(Price_Agreement_Product__c prodList: campaignProductList){
                campaignProdPriceMap.put(prodList.ProductNumber__c,prodList.Price__c);
            }
            
            for (SBQQ__QuoteLine__c listitem : quoteLineList ){
                String prNo = listitem.Product_Number__c;
                if(listitem.UnitProfitibilityPrice__c == null){
                    listitem.UnitProfitibilityPrice__c = 0;
                }
                // As a first step, check if the quote line has a product included in the campaign, if so calculate
                // the total annual subscription price for both Subscription product and one time product.
                if(campaignProdPriceMap.containsKey(prNo)){
                    system.debug('inside campaign discount'+prNo);
                    listitem.SBQQ__SpecialPrice__c = campaignProdPriceMap.get(prNo);
                    if(subProdNumberQuantityMap.containsKey(prNo)){
                        system.debug('price of Product: '+ campaignProdPriceMap.get(prNo));
                        monthlySubscriptionPrice = monthlySubscriptionPrice + campaignProdPriceMap.get(prNo)*subProdNumberQuantityMap.get(prNo);
                    }
                    else if(oneTimeProdNumberQuantityMap.containsKey(prNo)){   
                        totalOneTimeProdPrice = totalOneTimeProdPrice + campaignProdPriceMap.get(prNo)*oneTimeProdNumberQuantityMap.get(prNo);
                    }                       
                }
                // If not the part of the campaign, check if the Quote line is applicable for standard discount.
                else if(standardDiscount && listitem.SBQQ__DiscountSchedule__c != null) {
                    system.debug('inside standard discount'+prNo);
                    listitem.SBQQ__SpecialPrice__c =listitem.SBQQ__ListPrice__c * (1-(stdDiscount/100));
                    if(subProdNumberQuantityMap.containsKey(prNo)){ 
                        system.debug('price of Product: '+ listitem.SBQQ__SpecialPrice__c);
                        monthlySubscriptionPrice = monthlySubscriptionPrice +( listitem.SBQQ__ListPrice__c-((stdDiscount/100) * listitem.SBQQ__ListPrice__c))* subProdNumberQuantityMap.get(prNo);
                    }
                    else if(oneTimeProdNumberQuantityMap.containsKey(prNo)){   
                        totalOneTimeProdPrice = totalOneTimeProdPrice + ((stdDiscount/100) * listitem.SBQQ__ListPrice__c) *oneTimeProdNumberQuantityMap.get(prNo);
                    } 
                } 
                // if not for both campaign and standard discount, calculate the total price for the standard list price.
                else{
                    system.debug('inside no discount'+prNo);
                    listitem.SBQQ__SpecialPrice__c = listitem.SBQQ__ListPrice__c;
                    if(subProdNumberQuantityMap.containsKey(prNo)){ 
                        system.debug('price of Product: '+ listitem.SBQQ__SpecialPrice__c);
                        monthlySubscriptionPrice = monthlySubscriptionPrice +  listitem.SBQQ__ListPrice__c * subProdNumberQuantityMap.get(prNo);
                    }
                    else if(oneTimeProdNumberQuantityMap.containsKey(prNo)){   
                        totalOneTimeProdPrice = totalOneTimeProdPrice + listitem.SBQQ__ListPrice__c *oneTimeProdNumberQuantityMap.get(prNo);
                    }                     
                }
            }
            //Code to call subsidy Flow with parameters while compare
            totalAcvValue = monthlySubscriptionPrice*12+totalOneTimeProdPrice;
            subsidyParams.put('quoteId', quote.Id);
            subsidyParams.put('isExecutedByCompareTool', True);
            subsidyParams.put('QuoteLineListForComparator', quoteLineList);
            subsidyParams.put('InputSubscriptionTermComparator', subscriptionTerm);
            subsidyParams.put('InputCalculatedACV', totalAcvValue);
            
            
            Flow.Interview.Quote_Subsidy_Calcultae calcFlow = new Flow.Interview.Quote_Subsidy_Calcultae(subsidyParams); 
            calcFlow.start();
            
            // Obtain the results
            Double maximumSubsidyWithApproval = (Double) calcFlow.getVariableValue('maximumSubsidyWithApproval');
            System.debug('maximumSubsidyWithApproval ' + maximumSubsidyWithApproval);
            Double maximumSubsidyWithoutApproval = (Double) calcFlow.getVariableValue('maximumSubsidyWithoutApproval');
            System.debug('maximumSubsidyWithoutApproval ' + maximumSubsidyWithoutApproval);
            
            
            // Now populate the wrapper to pass the information of total subscription price and other details to the 
            // Quote comparator tool.
            CampaignPriceApplicator.QuotePriceAfterCampaign qpaf=new CampaignPriceApplicator.QuotePriceAfterCampaign();
            qpaf.TotalSubscriptionPrice = totalOneTimeProdPrice+monthlySubscriptionPrice * subscriptionTerm;
            qpaf.MonthlySubscriptionPrice = monthlySubscriptionPrice;
            qpaf.OneTimePrice = totalOneTimeProdPrice;
            qpaf.AnnualSubscriptionPrice=totalOneTimeProdPrice+(12*MonthlySubscriptionPrice) ;
            qpaf.SubsidyAmountWithApproval = maximumSubsidyWithApproval;
            qpaf.SubsidyAmountWithoutApproval=maximumSubsidyWithoutApproval ;
            finalList.add(qpaf);
        }
        return finalList;
    }
    public Class QuotePriceAfterCampaign{
        @AuraEnabled
        public Decimal TotalSubscriptionPrice;
        @AuraEnabled
        public Decimal OneTimePrice;
        @AuraEnabled
        public Decimal MonthlySubscriptionPrice;
        @AuraEnabled
        public Decimal AnnualSubscriptionPrice;
        @AuraEnabled
        public Decimal SubsidyAmountWithApproval;
        @AuraEnabled
        public Decimal SubsidyAmountWithoutApproval;
    }
    
}