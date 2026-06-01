@isTest
public class AccountUpdateAllowedSimCardsBatchTest { 
    @isTest
    static void updateAccountTest_positiveOutcome(){ 
       
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List<Account> accountsList = TestDataFactory.createAccountRecords(10, accRecordtypeId, 'B');
        List<Account> toUpdateAccountList = new List<Account>();
        
        for(Account account : accountsList){
            account.Segment_Type__c = 'GSK2';
            toUpdateAccountList.add(account);
        }
        insert toUpdateAccountList;
        
        Test.startTest();
        AccountUpdateAllowedSimCardsBatch batch = new AccountUpdateAllowedSimCardsBatch();
        Id batchId = Database.executeBatch(batch);
        Test.stopTest();
    	
    	List<Account> updatedAccountList = [SELECT Id, Allowed_to_receive_empty_Sim_Cards__c, Segment_Type__c FROM Account WHERE Segment_Type__c = 'GSK2'];
    	
    	System.assertEquals('No', updatedAccountList[0].Allowed_to_receive_empty_Sim_Cards__c, 'Updated');
        System.assertEquals(10 , updatedAccountList.size(), 'Updated');
	}
    
    @isTest
    static void updateAccountTest_positiveOutcome_differentGroup(){ 
       
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List<Account> accountsList = TestDataFactory.createAccountRecords(10, accRecordtypeId, 'B');
        List<Account> toUpdateAccountList = new List<Account>();
        
        for(Account account : accountsList){
            account.Segment_Type__c = 'GPM1';
            toUpdateAccountList.add(account);
        }
        insert toUpdateAccountList;
        
        Test.startTest();
        AccountUpdateAllowedSimCardsBatch batch = new AccountUpdateAllowedSimCardsBatch();
        Id batchId = Database.executeBatch(batch);
        Test.stopTest();
    	
    	List<Account> updatedAccountList = [SELECT Id, Allowed_to_receive_empty_Sim_Cards__c, Segment_Type__c FROM Account WHERE Segment_Type__c = 'GPM1'];
    	
    	System.assertEquals('Yes Under 50 Cards', updatedAccountList[0].Allowed_to_receive_empty_Sim_Cards__c, 'Updated');
        System.assertEquals(10 , updatedAccountList.size(), 'Updated');
	}
    
    
    @isTest
    static void updateAccountTest_shouldNotUpdate(){ 
         
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List<Account> accountsList = TestDataFactory.createAccountRecords(10, accRecordtypeId, 'B');
        List<Account> toUpdateAccountList = new List<Account>();
        
        for(Account account : accountsList){
            account.Segment_Type__c = 'SEL';
            toUpdateAccountList.add(account);
        }
        insert toUpdateAccountList;
        
        Test.startTest();
        AccountUpdateAllowedSimCardsBatch ua = new AccountUpdateAllowedSimCardsBatch();
        Id batchId = Database.executeBatch(ua);
        Test.stopTest();
    
    	List<Account> updatedAccountList = [SELECT Id, Allowed_to_receive_empty_Sim_Cards__c, Segment_Type__c FROM Account WHERE Segment_Type__c = 'SEL'];
    
    	System.assertEquals(true, String.isBlank(updatedAccountList[0].Allowed_to_receive_empty_Sim_Cards__c), 'Not Updated');
        System.assertEquals(10 , updatedAccountList.size(), 'Updated');
	 }
    
    @isTest
    static void updateAccountTest_runBatchWithDiffrentConstructor(){ 
         
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List<Account> accountsList = TestDataFactory.createAccountRecords(10, accRecordtypeId, 'B');
        List<Account> toUpdateAccountList = new List<Account>();
        
        for(Account account : accountsList){
            account.Segment_Type__c = 'GSK2';
            toUpdateAccountList.add(account);
        }
        insert toUpdateAccountList;
        
        Test.startTest();
        String query = 'SELECT Id, Segment_Type__c, Allowed_to_receive_empty_Sim_Cards__c, Segment_Level2__c ' +
            			'FROM Account WHERE Segment_Type__c != null AND Segment_Level2__c = \'B\'';
       
		AccountUpdateAllowedSimCardsBatch myBatch = new AccountUpdateAllowedSimCardsBatch(query);
		Id batchId = Database.executeBatch(myBatch);
        Test.stopTest();
    
    	List<Account> updatedAccountList = [SELECT Id, Allowed_to_receive_empty_Sim_Cards__c, Segment_Type__c FROM Account WHERE Segment_Type__c = 'GSK2'];
    
    	System.assertEquals('No', updatedAccountList[0].Allowed_to_receive_empty_Sim_Cards__c, 'Updated');
        
	 }
}