/*
*    @author Srinath Vallab - Accenture
*    @Date    01/11/2019
*    @Purpose Get product agreements for the selected account
*/

public with sharing class Full_ABSPlanListOnAccountCtrl {
    public Full_ABSPlanListOnAccountCtrl() {
        
    }
    
    @AuraEnabled(cacheable=true)
    public static List<ABSPlansWrapper> getAbsPlanListOnToggle(String accountId) {//String accountId and Boolean IsActive on whether we need active Customer agreements
        system.debug('inside..getABSPlanList..accountId.'+accountId);

         // Get the token from the current Account
        string accountToken = [SELECT Order_Entitlement_Token__c from Account where id=:accountId].Order_Entitlement_Token__c;

        Boolean isDocumentAvailable;
        Map<Id,ABSPlansWrapper> absPlanWrapperMap = new Map<Id,ABSPlansWrapper>();        
        for(AccountwithABSProduct__c absJunction :[SELECT Id, ABSplan_Product__r.UserRecordAccess.HasReadAccess,Account__c,ABSplan_Product__c,ABSplan_Product__r.Name,ABSplan_Product__r.Active__c,toLabel(ABSplan_Product__r.RecordType.Name),
                                                   ABSplan_Product__r.Product_list__r.Name,ABSplan_Product__r.Special_notes__c,ABSplan_Product__r.No_of_Associated_Accounts__c,ABSplan_Product__r.Billing_document_attached__c,ABSplan_Product__r.Attached_documents__c, ABSplan_Product__r.Account__r.Order_Entitlement_Token__c
                                                   FROM AccountwithABSProduct__c 
                                                   WHERE Account__c =:accountId AND IsAssociatedInHierarchy__c = TRUE]){ 
                                                      
                                                        isDocumentAvailable = (absJunction.ABSplan_Product__r.Billing_document_attached__c || absJunction.ABSplan_Product__r.Attached_documents__c) ? TRUE : FALSE ;
                                                        system.debug('BillingDocument: '+ absJunction.ABSplan_Product__r.Billing_document_attached__c);
                                                        system.debug('AttachedDocument: '+absJunction.ABSplan_Product__r.Attached_documents__c);
                                                        system.debug('Isdocuments: '+ isDocumentAvailable);
                                                        if(absJunction.ABSplan_Product__r.UserRecordAccess.HasReadAccess){
                                                            absPlanWrapperMap.put(absJunction.ABSplan_Product__c,new ABSPlansWrapper(absJunction.ABSplan_Product__c,
                                                                                                                                        absJunction.Account__c,
                                                                                                                                        accountToken,
                                                                                                                                        absJunction.ABSplan_Product__r.Name,
                                                                                                                                        absJunction.ABSplan_Product__r.Active__c,
                                                                                                                                        absJunction.ABSplan_Product__r.RecordType.Name,
                                                                                                                                        absJunction.ABSplan_Product__r.Product_list__r.Name,
                                                                                                                                        '0',
                                                                                                                                        isDocumentAvailable,                                                                                                                                    
                                                                                                                                        absJunction.ABSplan_Product__r.Special_notes__c
                                                                                                                                        ));
                                                        }
                                                   }
        for(AggregateResult a : [SELECT count(id) total, ABSplan_Product__c absId FROM AccountwithABSProduct__c WHERE ABSplan_Product__c in:absPlanWrapperMap.keySet() AND IsAssociatedInHierarchy__c = TRUE GROUP BY ABSplan_Product__c ]){
            
            if( (Integer)a.get('total') > 1 ){
                absPlanWrapperMap.get((Id)a.get('absId')).AssociationType =String.valueOf(a.get('total')); 
            }
        }
       System.debug('absPlanWrapperMap.values()'+absPlanWrapperMap.values()); 
        return absPlanWrapperMap.values();
    }
    
}