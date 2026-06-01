/*****************************************************************
*   Author  :Abhilash P G
*   Date    :21/Apr/2021
*   Purpose :Test class for MinimumSpendCommitmentTriggerHandler.
********************************************************************/
@IsTest 
private class MinimumSpendCommitmentTriggerHandlerTest {
    
    @IsTest
    static void testMSCCreationLogic(){
		// Create Account and Contact for test
        Account acc = TestDataUtil.createAccount(true);
        acc.Segment_Level2__c = 'KA';
        update acc;
        Contact con = TestDataUtil.createContact(true, acc.Id);
        
        Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);
        
        Opportunity opp1 = [Select Id,Opportunity_Number__c From Opportunity Where Id =:opp.Id LIMIT 1];
               
        // Create contract rec
        List<Contract> createActiveContracts = TestDataUtil.createActiveContract(acc.Id,opp1.Opportunity_Number__c,'Home Office Connections');
        createActiveContracts[0].MSC_Excluded__c = true;
        update createActiveContracts[0];
        
        List<Minimum_Spend_Commitment__c> mscList = [Select Id from Minimum_Spend_Commitment__c LIMIT 1];
        mscList[0].MSC_Year1__c = 230;
        update mscList[0];
        
        Minimum_Spend_Commitment__c msc = new Minimum_Spend_Commitment__c();
        msc.Contract__c = createActiveContracts[0].Id;
        msc.Product_Group__c = 'Home Office Connections';
        msc.MSC_Year1__c = 100;
        msc.MSC_Year2__c = 200;
        msc.MSC_Year3__c = 300;
        insert msc;
        
		List<Contract> updatedContracts = [Select Id,MSC_Excluded__c from Contract where Id = :createActiveContracts[0].Id];   
        
        system.assertEquals(updatedContracts[0].MSC_Excluded__c, false, 'MSC excluded not unchecked!');
    } 
}