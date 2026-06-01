@isTest
public class PriceLogTriggerHelperTest {
    
    @TestSetup
    static void makeData(){
        List<Account> createAccounts = TestDataUtil.createNewAccount(1);
        for(Account acc: createAccounts){
            acc.UltimateMotherKIS__c = '1234';
            acc.Inactive__c =false;
            acc.Order_Entitlement_Token__c = 'Hest';
        }
        Insert createAccounts;
        List<Opportunity> createoppys = TestDataUtil.createNewOpportunity(1);
        for(Opportunity opp :createoppys){
            opp.AccountId = createAccounts[0].Id;
            opp.Old_ACV_value__c = 1234;
            opp.WOW_Categorization__c = 'Non-standard';
        }
        Insert createoppys;
        
        Case cRec = TestDataUtil.createCase(false, 'Bid_Intelligence_Handling',createAccounts[0].Id , createoppys[0].Id );
        cRec.Status = 'Closed';
        cRec.Sign_off_acquired__c = 'Yes';
        cRec.Working_Area__c = 'Pricing';
        cRec.General_Salesforce_Terms_Update__c = 'Yes';
        cRec.Implementation_Required__c = 'No';
        cRec.Cancellation_Contract_Products__c = 'IoT';
        cRec.Cancellation_Term_approval__c ='Yes';
        cRec.Cancellation_days__c = 12;
        cRec.Commitment_Contract_Products__c  = 'IoT';
        cRec.Commitment_days__c = '18';
        cRec.Commitment_term_approval__c = 'Yes';
        cRec.Expected_Contract_Duration_Years__c = 1;
        cRec.Customer_s_Deadline__c = System.today();
        insert cRec;
       
       
    }
    
      private static testmethod void  testPriceLogTriggerHelper(){
          Opportunity Opp = [Select id,ownerId from Opportunity Limit 1];
          Case ca = [Select id from Case Limit 1];
          Id AvgAccessId = Schema.SObjectType.price_log__c.getRecordTypeInfosByDeveloperName().get('Access_Average_Price_Log').getRecordTypeId(); 
          List<Price_Log__c> PriceLogList = TestDataUtil.createPriceLog(true,1,Opp.Id ,AvgAccessId,Opp.OwnerId,ca.Id);
          PriceLogList[0].FAC_Margin_Regulatory_Accountancy__c = 20;
          update PriceLogList;
       
          System.assert(!PriceLogList.isEmpty());
          System.assertEquals(PriceLogList[0].RecordTypeId,AvgAccessId);
                            
      }
    
     private static testmethod void  testPriceLogTriggerHelper2(){
          Opportunity Opp = [Select id,ownerId from Opportunity Limit 1];
          Case ca = [Select id from Case Limit 1];
          Id AvgAccessId = Schema.SObjectType.price_log__c.getRecordTypeInfosByDeveloperName().get('Access_Average_Price_Log').getRecordTypeId(); 
         try{
          List<Price_Log__c> PriceLogList2 = TestDataUtil.createPriceLog(true,2,Opp.Id ,AvgAccessId,Opp.OwnerId,ca.Id);
          
         }catch(exception e){
             System.debug('Please Contact Administrator');
         }
          
      }
    
      private static testmethod void  testPriceLogTriggerHelper3(){
          Opportunity Opp = [Select id,ownerId from Opportunity Limit 1];
          Case ca = [Select id from Case Limit 1];
          Id AvgAccessId = Schema.SObjectType.price_log__c.getRecordTypeInfosByDeveloperName().get('Access_Average_Price_Log').getRecordTypeId(); 
          
          List<Price_Log__c> PriceLogList2 = TestDataUtil.createPriceLog(true,1,Opp.Id ,AvgAccessId,Opp.OwnerId,ca.Id);
          
          Test.startTest();
			
			Price_Log__c deletePL = [SELECT Id, IsDeleted FROM Price_Log__c WHERE Id = :PriceLogList2[0].Id ALL ROWS];
			
          Delete deletePL;
		Test.stopTest();
          
          
          
          
      }


}