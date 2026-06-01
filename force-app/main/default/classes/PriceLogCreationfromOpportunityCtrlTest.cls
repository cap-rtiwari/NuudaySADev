/*********************************************************************************************************************
*   Author  :Uday Kumar Karekallu
*   Date    :17/Oct/2019
*   Purpose :test class for PriceLogCreationfromOpportunityCtrl
**********************************************************************************************************************/
@isTest
Private class PriceLogCreationfromOpportunityCtrlTest {

     static testMethod void validateAccessTest() {
         
          AggregateResult agresult = [SELECT count(Id) FROM PermissionSetAssignment 
                                    WHERE AssigneeId =: Userinfo.getUserId() AND PermissionSet.Name = 'Price_Log_Object_Access'] ;
        If(Integer.valueOf(agresult.get('expr0')) > 0){
             Boolean b = PriceLogCreationfromOpportunityCtrl.validateAccess();
        }
      }
    
    static testMethod void validateAccessTest2() {
        List<PermissionSetAssignment> agresult = new List<PermissionSetAssignment>();
         agresult = [SELECT Id FROM PermissionSetAssignment 
                                    WHERE AssigneeId =: Userinfo.getUserId() AND PermissionSet.Name = 'Price_Log_Object_Access'] ;
        If(agresult != Null){
            Delete agresult;
            Boolean b = PriceLogCreationfromOpportunityCtrl.validateAccess();
        }
         
      }
    
     static testMethod void fetchPriceLogRecordTypesTest() {
     Map<Id, String> fetch= PriceLogCreationfromOpportunityCtrl.fetchPriceLogRecordTypes('Price_Log__c',true);
      }
     static testMethod void getSessionTest() {
              List<Account> createAccount = TestDataUtil.createNewAccount(2);
        Insert createAccount;
   
          List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].AccountId = createAccount[0].Id;
        Insert createoppys;
       
       String s = PriceLogCreationfromOpportunityCtrl.getSession(createoppys[0].Id,'Access');
        
      }
     static testMethod void getSessionTest2() {
               List<Account> createAccount = TestDataUtil.createNewAccount(2);
        Insert createAccount;
   
          List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        createoppys[0].AccountId = createAccount[0].Id;
        Insert createoppys;
       
       String s2 = PriceLogCreationfromOpportunityCtrl.getSession(createoppys[0].Id,'Mobile');  
      }
    
}