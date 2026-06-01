/**
 * @description       : Implements search and upsert functionality using a wrapper that combines PriceBookEntries and OpportunityLineItems into a single object
 *                      for presentation and manipulation by the user. 
 * @author            : rasmus.josefsen@accenture.com
 * @group             : Controller
 * @last modified on  : 24-04-2023
 * @last modified by  : rasmus.josefsen@accenture.com
**/
public with sharing class OpportunityProductSelectorCntrl {
    /**
    * @description Retrieves available price book entries and existing opportunity line items as a wrapper object, based on price book ID and optional searchKey.
    * @author rasmus.josefsen@accenture.com | 24-04-2023 
    * @param priceBookId 
    * @param oppId 
    * @param duration - duration passed from created opportunity for pre-setting the duration. 
    * @param searchKey 
    * @return List<oppProduct> 
    **/
    @AuraEnabled
    public static List<oppProduct> getProductEntries(String priceBookId, String oppId, Integer duration, String searchKey) {

        if(priceBookId == null || priceBookId == '') { return null;} // Return null on invalid parameters

        Set<Id> excludeIdSet = new Set<Id>(); // Set of Product2Ids to exclude from search of PriceBookEntries
        List<OpportunityLineItem> oppLineItems = new List<OpportunityLineItem>();
        List<PricebookEntry> products = new List<PricebookEntry>();
        String escapedSearchKey;
        if(searchKey != null) {
            escapedSearchKey = String.escapeSingleQuotes(searchKey);
        }
        
        System.debug(searchKey + ' => ' + escapedSearchKey);
        //String escapedSearchKey = searchKey;
        if(String.isBlank(escapedSearchKey) || escapedSearchKey == null) {
            // Query opportunity line items
            oppLineItems = [SELECT Id, Name, Product2Id, Product2.Name, Quantity, TM_Forecast_Type__c, Sales_Price__c, Recurring_Charge__c, Duration__c, Vendor1__c
                            FROM OpportunityLineItem
                            WHERE OpportunityId = :oppId
                            WITH SECURITY_ENFORCED
                            ORDER BY Product2.Name ASC];

            for (Integer i=0; i<oppLineItems.size(); i++) {
                excludeIdSet.add(oppLineItems[i].Product2Id);
            }

            // Query all pricebook Entries
            products = [SELECT Id, Product2Id, Name, Product2.ProductCode, Pricebook2Id
                        FROM PricebookEntry
                        WHERE Pricebook2.Id = :priceBookId
                        AND Product2Id NOT IN :excludeIdSet
                        AND IsActive = true
                        WITH SECURITY_ENFORCED
                        ORDER BY Name ASC
                        LIMIT 50];
        } else {
            // Query opportunity line items
            oppLineItems = [SELECT Id, Name, Product2Id, Product2.Name, Quantity, TM_Forecast_Type__c, Sales_Price__c, Recurring_Charge__c, Duration__c, Vendor1__c
                            FROM OpportunityLineItem
                            WHERE OpportunityId = :oppId
                            AND Product2.Name LIKE : '%' + escapedSearchKey + '%'
                            WITH SECURITY_ENFORCED
                            ORDER BY Product2.Name ASC LIMIT 50];

            for (Integer i=0; i<oppLineItems.size(); i++) {
                excludeIdSet.add(oppLineItems[i].Product2Id);
            }

            // Query all pricebook Entries
            products = [SELECT Id, Product2Id, Name, Product2.ProductCode, Pricebook2Id
                        FROM PricebookEntry
                        WHERE Pricebook2.Id = :priceBookId
                        AND Product2Id NOT IN :excludeIdSet
                        AND IsActive = true
                        AND Product2.Name LIKE : '%' + escapedSearchKey + '%'
                        WITH SECURITY_ENFORCED
                        ORDER BY Name ASC
                        LIMIT 50];

        }

        //Update the duration on the existing opportunity line items if the duration is changed on the opportunity
        Boolean durationIsChanged = false;
        List<OpportunityLineItem> updateLineItems = new List<OpportunityLineItem>();
        for(OpportunityLineItem line : oppLineItems){
            if(line.Duration__c != duration){
                durationIsChanged = true;
                line.Duration__c = duration;
                updateLineItems.add(line);
            }
        }

        //update as user updateLineItems;

        List<oppProduct> oppsProducts = new List<oppProduct>();

        // Add OpportunityLineItems with existing values
        for (OpportunityLineItem lineItem : oppLineItems) {
            oppProduct opItem = new oppProduct();
            opItem.isSelected = true;
            opItem.lineItemId = lineItem.Id;
            opItem.product2Id = lineItem.Product2Id;
            opItem.productName = lineItem.Product2.Name;
            opItem.forecastType = lineItem.TM_Forecast_Type__c;
            opItem.quantity = lineItem.Quantity;
            opItem.oneTimeCharge = lineItem.Sales_Price__c;
            opItem.recurringCharge = lineItem.Recurring_Charge__c;
            opItem.duration = lineItem.Duration__c;
            opItem.vendor = lineItem.Vendor1__c;

            oppsProducts.add(opItem);
        }

        // Add all price book entries with default values
        for (PricebookEntry peItem : products) {
            oppProduct opItem = new oppProduct();
            opItem.isSelected = false;
            opItem.lineItemId = null;
            opItem.product2Id = peItem.Product2Id;
            opItem.productName = peItem.Name;
            opItem.forecastType = 'N';  
            opItem.quantity = 0; // opItem.quantity = null;
            opItem.oneTimeCharge = null;
            opItem.recurringCharge = null;
            opItem.duration = duration;
            opItem.vendor = null;

            oppsProducts.add(opItem);
        }

        return oppsProducts;
    }

    /**
    * @description Upserts opportunityLineItems based on supplied values in the wrapper. The wrapper should consist of all selected products from the LWC datatable. 
    * @author rasmus.josefsen@accenture.com | 24-04-2023 
    * @param opportunityId 
    * @param products List of Map of all products with names matching those in the wrapper class oppProduct
    * @param priceBookId 
    * @return List<OpportunityLineItem> 
    **/
    @AuraEnabled
    public static List<OpportunityLineItem> createOpportunityLineItems(String opportunityId, List<Map<String, Object>> products, String priceBookId) {

        List<OpportunityLineItem> opportunityLineItems = new List<OpportunityLineItem>();

        for (Map<String, Object> product : products) {
            OpportunityLineItem opportunityLineItem = new OpportunityLineItem();
            opportunityLineItem.OpportunityId = opportunityId;
            if(product.get('lineItemId') != null) {
                opportunityLineItem.Id = (Id) product.get('lineItemId');
            } else {
                opportunityLineItem.Product2Id = (String) product.get('product2Id');
                opportunityLineItem.TM_Forecast_Type__c = (String) product.get('forecastType');
            }
            // QUANTITY MUST BE NON-ZERO
            opportunityLineItem.Quantity = product.get('quantity') == null ? 0 : Decimal.valueOf(String.valueOf(product.get('quantity') + '.00'));
            opportunityLineItem.Quantity_Reporting__c =  product.get('quantity') == null ? 0 : Decimal.valueOf(String.valueOf(product.get('quantity') + '.00'));

            opportunityLineItem.Sales_Price__c = product.get('oneTimeCharge') == null ? 0 : Decimal.valueOf(String.valueOf(product.get('oneTimeCharge')));
            opportunityLineItem.Recurring_Charge__c =  product.get('recurringCharge') == null ? 0 :Decimal.valueOf(String.valueOf(product.get('recurringCharge')));
            opportunityLineItem.Duration__c = product.get('duration') == null ? 0 :Decimal.valueOf(String.valueOf(product.get('duration')));
            opportunityLineItem.Vendor1__c = (String) product.get('vendor');
            opportunityLineItem.TM_Forecast_Type__c = (String) product.get('forecastType');  //forecastType
            opportunityLineItems.add(opportunityLineItem);
        }

        upsert opportunityLineItems;

        return opportunityLineItems;
    }

    /**
    * @description Get all picklist values for supplied Object and Field
    * @author rasmus.josefsen@accenture.com | 24-04-2023 
    * @param objectName 
    * @param fieldApiName 
    * @return Map<String, String> 
    **/
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getPicklistEntries(String objectName, String fieldApiName){
        try {
            Map<String, String> pickValMap = new Map<String, String>();
            Schema.SObjectType objSobjectType = Schema.getGlobalDescribe().get(objectName);
            Schema.DescribeSObjectResult objDescribeSobject = objSobjectType.getDescribe() ;
            Map<String,Schema.SObjectField> fields = objDescribeSobject.fields.getMap() ;
            Schema.DescribeFieldResult fieldResult = fields.get(fieldApiName).getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            for( Schema.PicklistEntry pickListVal : ple){
                pickValMap.put(pickListVal.getLabel(), pickListVal.getValue());
            }

            return pickValMap;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class oppProduct {
        @AuraEnabled public Boolean isSelected;
        @AuraEnabled public Id lineItemId;
        @AuraEnabled public Id product2Id;
        @AuraEnabled public String productName;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public String forecastType;
        @AuraEnabled public Decimal oneTimeCharge;
        @AuraEnabled public Decimal recurringCharge;
        @AuraEnabled public Decimal duration;
        @AuraEnabled public String vendor;
    }
}