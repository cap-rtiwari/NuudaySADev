@IsTest
public with sharing class UpdateQuoteSegmentChangeBatchTest {

    @TestSetup
    static void makeData(){
        List<Account> accList=TestDataUtil.createNewAccount(1);
        accList[0].OwnerId=UserInfo.getUserId();
        Insert accList;
        List<Contact> conList=new List<Contact>();
        for(Integer i=0;i<20;i++){
            Contact con = new Contact();
            con.FirstName = 'John'+i;
            con.LastName = 'Johnsen'+i;
            con.Email = 'test@tdc.dk'+i;
            con.Phone = '12345678';
            con.MobilePhone = '12345678';
            con.AccountId = accList[0].id;
            conList.add(con);
        }
        insert conList;
        List<Opportunity> oppList=new List<Opportunity>();
        for(Integer i=0;i<20;i++){
            Opportunity opp=TestDataUtil.createOpportunity(false,accList[0].id,Dictionary.OPPORTUNITY_RECORDTYPE_DEVNAME_SALES_OPPTY);
            oppList.add(opp);
        }
        Insert oppList;
        List<SBQQ__Quote__c> quoteList=new List<SBQQ__Quote__c>();
        for(Integer i=0;i<20;i++){
            SBQQ__Quote__c quo=new SBQQ__Quote__c();
            quo.SBQQ__Account__c=accList[0].id;
            quo.SBQQ__Opportunity2__c=oppList[0].id;
            quo.SBQQ__SubscriptionTerm__c=36;
            quo.Contract_Startdate__c=System.today()+1;
            quoteList.add(quo);
        }
        if(!quoteList.isEmpty()){
            Insert quoteList;
        }





    }
    @IsTest
    static void updateQuoteBatchMethod(){
        
        List<User> userList =TestDataUtil.createUsers(1);
        insert userList;
        User u=[Select id from user where id=:UserInfo.getUserId()];
        List<Account> acc=[Select id,Segment_Level2__c,OwnerId from Account];
        Test.startTest();
        System.runAs(u){
          acc[0].Segment_Level2__c='B';
          acc[0].OwnerId=userList[0].id;
          update acc;
          UpdateChildOnAccountUpdateBatch updateChildBatch=new UpdateChildOnAccountUpdateBatch();
          Id batchId=Database.executeBatch(updateChildBatch,1000);
            
        }
        Test.stopTest();
        List<SBQQ__Quote__c> updatedQuotes=[Select id from SBQQ__Quote__c where Quoted_Before_Resegmentation__c = true];
        System.assertEquals(20,updatedQuotes.size(),'there is an error updating all quotes associated with Account while segmentation change.');
        List<Opportunity> updatedOpportunities=[Select id from Opportunity where Account_Segment_Level_2__c='B'];
        System.assertEquals(20,updatedOpportunities.size(),'there is an error updating all Opportunities associated with Account while segmentation change.');
        List<Contact> updatedContacts=[Select id from Contact where OwnerId=:userList[0].id];
        System.assertEquals(20,updatedContacts.size(),'there is an error updating all Contacts associated with Account while Owner change.');
    }
}