public with sharing class UpdateChildOnAccountUpdateBatch implements Database.Batchable<SObject>{

    public List<SObject> start(Database.BatchableContext bc){
        SObject[] scope=new SObject[0];
        scope.addAll([select id,Quoted_Before_Resegmentation__c from SBQQ__Quote__c where SBQQ__Account__r.Segment_Level_2_Change_Time__c>YESTERDAY]);//quotes whose Account segment got updated Yesterday
        scope.addAll([select id,Account_Segment_Level_2__c,Account.Segment_Level2__c from Opportunity where Account.Segment_Level_2_Change_Time__c>=YESTERDAY]);//Opportunities whose Account segment got updated Yesterday
        scope.addAll([select id,OwnerId,Account.OwnerId from contact where Account.Owner_Updated_Time__c>=YESTERDAY]);//Contacts whose Account Owner got updated Yesterday
        return scope;
    }

    public void execute(Database.BatchableContext bc,List<SObject> scope){
        List<Opportunity> optyList=new List<Opportunity>();
        List<SBQQ__Quote__c> quoteList=new List<SBQQ__Quote__c>();
        List<Contact> contactList=new List<Contact>();
        for(SObject obj:scope){
            switch on obj {
                when  Opportunity opp{
                    opp.Account_Segment_Level_2__c=opp.Account.Segment_Level2__c;//assign account segment level 2 to Opportunity segment level 2
                    optyList.add(opp);
                }
                when SBQQ__Quote__c q {
                    q.Quoted_Before_Resegmentation__c=true;//set Quoted_Before_Resegmentation__c to true to identify the quotes created before resegmentation.
                    quoteList.add(q);
                }
                when Contact con{
                    if(con.OwnerId!=con.Account.OwnerId){
                        con.OwnerId=con.Account.OwnerId;//assign account Owner to contact Owner
                        contactList.add(con);
                    }

                }
            }
        }
        if(!quoteList.isEmpty()){
            update quoteList;
        }
        if(!optyList.isEmpty()){
            update optyList;
        }
        if(!contactList.isEmpty()){
            update contactList;
        }
    }

    public void finish(Database.BatchableContext bc){
        
    }
}