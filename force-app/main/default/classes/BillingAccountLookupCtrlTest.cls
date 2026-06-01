/*****************************************************************
*   Author  :Abhilash P G
*   Date    :10/Mar/2020
*   Purpose :Test class for BillingAccountLookupController
*******************************************************************/
@IsTest 
private class BillingAccountLookupCtrlTest {
    
    @IsTest
    static void testBillingAccountLookupCtrlTest(){
        
        List<Account> listAccount = TestDataUtil.createNewAccount(1);
        Insert listAccount;
        listAccount[0].UltimateMotherKIS__c = '9876543';
		update listAccount[0];
     
        List<Billing_Account__c> baList = TestDataUtil.createBillingAccount(5,listAccount[0].Id);
       
        ABSplan_Product__c ABSP = new ABSplan_Product__c(Account__c = listAccount[0].Id,Name = 'ABSPlan Test',Manual_handle_of_NABS_order__c=true,recordTypeId = Schema.SObjectType.ABSPlan_product__c.RecordTypeInfosByName.get('Mobile Nabs').getRecordTypeId());
        insert ABSP;
                
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(2);
        for(Opportunity opp :createoppys){
            opp.AccountId = listAccount[0].Id;
            opp.Old_ACV_value__c = 1234;
        }
        Insert createoppys;
        
        Test.setFixedSearchResults(new List<Id>{baList[0].Id});
        List<Billing_Account__c> baList11 = BillingAccountLookupController.fetchBillingAccounts('BAN001',createoppys[0].Id,'all');
        Billing_Account__c bacc = [Select Id,BAN_id__c from Billing_Account__c where Id  IN :baList11 LIMIT 1];
        system.assertEquals(bacc.BAN_id__c, 'test1','Wrong billing Id');
        
        Test.setFixedSearchResults(new List<Id>{baList[1].Id});
        List<Billing_Account__c> baList1 = BillingAccountLookupController.fetchBillingAccounts('BAN002',createoppys[0].Id,'withinAccount');
        Billing_Account__c bacc1 = [Select Id,BAN_id__c from Billing_Account__c where Id  IN :baList1 LIMIT 1];
        system.assertEquals(bacc1.BAN_id__c, 'test2','Wrong billing Id');
        
        Test.setFixedSearchResults(new List<Id>{baList[2].Id});
        List<Billing_Account__c> baList2 = BillingAccountLookupController.fetchBillingAccounts('BAN003',createoppys[0].Id,'withinAssoAccount');
        Billing_Account__c bacc2 = [Select Id,BAN_id__c from Billing_Account__c where Id  IN :baList2 LIMIT 1];
        system.assertEquals(bacc2.BAN_id__c, 'test3','Wrong billing Id');
                
        Test.setFixedSearchResults(new List<Id>{baList[3].Id});
        List<Billing_Account__c> baList3 = BillingAccountLookupController.fetchBillingAccounts('',createoppys[0].Id,'all');
        List<Billing_Account__c> baccList = [Select Id,BAN_id__c from Billing_Account__c where Id  IN :baList3];
        system.assertEquals(baccList.size(), 5,'all Billing Account not listed');
            
        BillingAccountLookupController.associateBillingAccount(String.valueOf(baList[0].Id), String.valueOf(ABSP.Id));
        ABSplan_Product__c ABSPtest = [Select Id,Billing_Account_lookup__c from ABSplan_Product__c where Id = :ABSP.Id];
        system.assertEquals(ABSPtest.Billing_Account_lookup__c, baList[0].Id ,'Wrong billing Id');
        Test.startTest();
        BillingAccountLookupController.associateBillingAccount(String.valueOf(baList[0].Id), String.valueOf(createoppys[0].Id));
        Opportunity opp = [Select Id,Billing_Account__c from Opportunity where Id = :createoppys[0].Id];
        system.assertEquals(opp.Billing_Account__c, baList[0].Id ,'Wrong billing Id');
        
        BillingAccountLookupController.getBillingAccountToBeRemoved(String.valueOf(createoppys[0].Id)); 
        Opportunity opp1 = [Select Id,Billing_Account__r.BAN_id__c from Opportunity where Id = :createoppys[0].Id];
        system.assertEquals(opp1.Billing_Account__r.BAN_id__c, 'test1' ,'Wrong billing Id');
        
        BillingAccountLookupController.getBillingAccountToBeRemoved(String.valueOf(ABSP.Id));
        ABSplan_Product__c ABSPtest1 = [Select Id,Billing_Account_lookup__r.BAN_id__c from ABSplan_Product__c where Id = :ABSP.Id];
        system.assertEquals(ABSPtest1.Billing_Account_lookup__r.BAN_id__c, 'test1' ,'Wrong billing Id');
        
        Test.stopTest();

    }
}