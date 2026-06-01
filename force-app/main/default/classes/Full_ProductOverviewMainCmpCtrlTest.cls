/*
*    @author Srinath Vallab - Accenture
*    @Date    3/9/2019
*    @Purpose Test class for Full_ProductOverviewMainCmpCtrl
*/


@isTest public with sharing class Full_ProductOverviewMainCmpCtrlTest {

    static testMethod void testgetAssociatedAccounts(){
        list<Full_ProductOverviewSectionWrapper> wraplist = Full_ProductOverviewMainCmpCtrl.getSectionData((String)[SELECT id FROM ABSplan_Product__c LIMIT 1].Id);        
        
        system.assert(!wraplist.isEmpty());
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