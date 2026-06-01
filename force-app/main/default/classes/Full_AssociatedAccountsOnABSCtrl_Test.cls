@isTest
public with sharing class Full_AssociatedAccountsOnABSCtrl_Test {

    static testMethod void testgetAssociatedAccounts(){
        list<AssociatedAccountsOnABSPlanWrapper> wraplist = Full_AssociatedAccountsOnABSCtrl.getAssociatedAccounts((String)[SELECT id FROM ABSplan_Product__c LIMIT 1].Id);        
        system.assertEquals(2, wraplist.size());
    }
    @TestSetup
    static void makeData(){
        List<Account> createAccount = TestDataUtil.createNewAccount(2);
        Insert createAccount;
        
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = createAccount[0].Id);
        Insert ABSP;

        AccountwithABSProduct__c absjuntion = new AccountwithABSProduct__c(Account__c = createAccount[1].Id,ABSplan_Product__c = ABSP.id);
        insert absjuntion;
    }
}