/**
 * @description       : 
 * @author            : RSJEE
 * @group             : 
 * @last modified on  : 03-16-2023
 * @last modified by  : RSJEE
**/
public with sharing class GuidedSalesFlowCntrl {
    @AuraEnabled(cacheable=true)
    public static Pricebook2 getDefaultPriceBook(String defaultPriceBook){
        try {
            return [SELECT Id FROM Pricebook2 WHERE Name = :defaultPriceBook AND isActive = true];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}