/**
 * @description       : Controller method to support updating the price book on opportunities after user acceptance
 * @author            : rasmus.josefsen@accenture.com
 * @group             : Controller
 * @last modified on  : 24-04-2023
 * 
 * @last modified by  : rasmus.josefsen@accenture.com
**/
public with sharing class ConfirmPriceBookChangeCntrl {
    /**
    * @description Deletes all opportunity line items before changing the price book
    * @author rasmus.josefsen@accenture.com | 24-04-2023 
    * @param oppId 
    * @param priceBookName 
    * @param priceBookId 
    **/
    @AuraEnabled
    public static void updatePriceBook(Id oppId, String priceBookName, String priceBookId) {
        try {
            if (priceBookId == null && priceBookName == null) {throw new AuraHandledException('No pricebook parameter specified');}
            
            Opportunity opp = [SELECT Id, Pricebook2Id FROM Opportunity WHERE Id = :oppId LIMIT 1][0];
            List<OpportunityLineItem> lineItems = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :oppId WITH SECURITY_ENFORCED];

            if (Schema.sObjectType.OpportunityLineItem.isDeletable()) {
                delete lineItems;
            } else {
                throw new AuraHandledException('No access to delete OpportunityLineItems');
            }
            
            if (priceBookId != null) {
                opp.Pricebook2Id = priceBookId;    
            } else {
                Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = :priceBookName AND isActive = true LIMIT 1][0];
                opp.Pricebook2Id = priceBook.Id;
            }

            if (Schema.sObjectType.Opportunity.fields.Pricebook2Id.isUpdateable()) {
                update opp;
            } else {
                throw new AuraHandledException('No access to update Price book ID on Opportunity');
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}