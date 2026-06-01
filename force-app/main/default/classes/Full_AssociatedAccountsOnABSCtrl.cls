/*
*    @author Srinath Vallab - Accenture
*    @Date    25/7/2019
*    @Purpose Controller for LWC- Full_AssociatedAccountsOnABS. 
*/
public with sharing class Full_AssociatedAccountsOnABSCtrl {
    //Method to fetch list of AssociatedAccountsOnABSPlanWrapper. This list will be used to display as a table on product overview page.
    @AuraEnabled(cacheable=true)
    public static list<AssociatedAccountsOnABSPlanWrapper> getAssociatedAccounts(String absPlanProductId) {
        system.debug('insidee..getAssociatedAccounts.... ');
        system.debug('absPlanProductId::::'+absPlanProductId);
        Id currentAccountId;
        //Fetching the account__c of ABS plan which is Primary account
        list<ABSplan_Product__c> currentABSPlan= [SELECT Id, Account__c 
                                    FROM ABSplan_Product__c
                                    WHERE Id=:absPlanProductId];
        if(currentABSPlan==null || currentABSPlan.size() == 0){
            throw new AuraException('Invalid ABSPlan product Id or User is not having access.');
        }else{
            currentAccountId = currentABSPlan[0].Account__c;
        }
        //Fetching the junction records of ABS plan and account which are Related accounts
        list<AccountwithABSProduct__c> Account_ABSJunctionRecs =[SELECT Id,Account__c
                                                                FROM AccountwithABSProduct__c 
                                                                WHERE ABSplan_Product__c =:absPlanProductId];
        
        system.debug('Account_ABSJunctionRecs::::'+Account_ABSJunctionRecs);
        Set<Id> accountIdSet = new Set<Id>();
        for(AccountwithABSProduct__c absJunRec: Account_ABSJunctionRecs){
            accountIdSet.add(absJunRec.account__c);
        }
        //Fetching accounts 
        list<Account> accounts =   [SELECT Id, Name
                                    FROM Account
                                    WHERE Id IN :accountIdSet
                                    ORDER BY Name];
        list<AssociatedAccountsOnABSPlanWrapper> wraplist = new list<AssociatedAccountsOnABSPlanWrapper>();
        for(Account acc:accounts){
            if(acc.Id == currentAccountId){
                if(wraplist.size()==0){
                    wraplist.add(new AssociatedAccountsOnABSPlanWrapper(acc.Id,acc.Name,label.Full_Primary_Association));
                }else{
                    wraplist.add(0,new AssociatedAccountsOnABSPlanWrapper(acc.Id,acc.Name,label.Full_Primary_Association));
                }
                
            }else{
                wraplist.add(new AssociatedAccountsOnABSPlanWrapper(acc.Id,acc.Name,label.Full_Associated_Association));
            }
        }
        return wraplist;
    }

}