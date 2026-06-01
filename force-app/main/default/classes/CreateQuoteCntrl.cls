/**
 * @description       : This class supports price book switching before quoting
 * @author            : RSJEE
 * @group             : 
 * @last modified on  : 03-10-2023
 * @last modified by  : RSJEE
**/
public with sharing class CreateQuoteCntrl {
    @AuraEnabled
    public static void updatePriceBook(Id oppId, String pricebookName, String pricebookId) {
        try {
            if (pricebookId == null && pricebookName == null) {throw new AuraHandledException('No pricebook parameter specified');}

            Opportunity opp = [SELECT Id, Pricebook2Id FROM Opportunity WHERE Id = :oppId LIMIT 1][0];
            List<OpportunityLineItem> lineItems = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :oppId];

            delete lineItems;
            if (pricebookId != null) {
                opp.Pricebook2Id = pricebookId;    
            } else {
                Pricebook2 priceBook = [SELECT Id FROM Pricebook2 WHERE Name = :pricebookName AND isActive = true LIMIT 1][0];
            opp.Pricebook2Id = priceBook.Id;
            }

            update opp;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}