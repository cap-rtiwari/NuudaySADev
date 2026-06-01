public with sharing class AccountUpdateAllowedSimCardsBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    public Integer recordsProcessed = 0;
    public String failedIds = '';
    public String query = '';
    
    public List<AccountAllowedSimCard__mdt> accountAllowedSimCardList = [SELECT DeveloperName, Yes_50_Cards__c, Yes_Under_50_Cards__c, No__c, Id from AccountAllowedSimCard__mdt];
    
    public AccountUpdateAllowedSimCardsBatch(String queryOne){
        query = queryOne;
    }
    
    public AccountUpdateAllowedSimCardsBatch(){
        query = 'SELECT Id, Segment_Type__c, Allowed_to_receive_empty_Sim_Cards__c, Segment_Level2__c ' +
            'FROM Account WHERE Segment_Type__c != null AND Segment_Level2__c = \'B\'';
        
    }
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        List<String> simCardsNoList = new List<String>();
        List<String> simCardYesFiftyCardsList = new List<String>();
        List<String> simCardYesUnderFiftyCardsList = new List<String>(); 
        
        if(!accountAllowedSimCardList.isEmpty()) {
            for (AccountAllowedSimCard__mdt record: accountAllowedSimCardList) {
                if(record.No__c != null) {
                    simCardsNoList = record.No__c.split(',');
                }
                if(record.Yes_50_Cards__c != null){
                    simCardYesFiftyCardsList = record.Yes_50_Cards__c.split(',');
                }
                if(record.Yes_Under_50_Cards__c != null){
                    simCardYesUnderFiftyCardsList = record.Yes_Under_50_Cards__c.split(',');
                }
            }
        }    
        
        
        List<Account> accountToUpdateList = new List<Account>();
        if(!accountList.isEmpty()) {
            for(Account account : accountList){
                
                if(!simCardsNoList.isEmpty()){
                    if(simCardsNoList.contains(account.Segment_Type__c)){
                        account.Allowed_to_receive_empty_Sim_Cards__c = 'No';
                        recordsProcessed += 1;
                    }
                }
                if(!simCardYesFiftyCardsList.isEmpty()){
                    if(simCardYesFiftyCardsList.contains(account.Segment_Type__c)){
                        account.Allowed_to_receive_empty_Sim_Cards__c = 'Yes 50+ Cards';
                        recordsProcessed += 1;
                    }
                }
                if(!simCardYesUnderFiftyCardsList.isEmpty()){
                    if(simCardYesUnderFiftyCardsList.contains(account.Segment_Type__c)){
                        account.Allowed_to_receive_empty_Sim_Cards__c = 'Yes Under 50 Cards';
                        recordsProcessed += 1;
                    }
                }
                accountToUpdateList.add(account);
            }
            
            
            Database.SaveResult[] updateResults = UtilityController.updateSObjectRecords(accountToUpdateList, 'AccountUpdateAllowedSimCardsBatch', false);
            for (Integer i = 0; i < accountToUpdateList.size(); i++) {
                Database.SaveResult result = updateResults[i];
                Account account = accountToUpdateList[i];
                if (!result.isSuccess()) {
                    failedIds += account.Id + ';';
                    
                } 
            }
        }
        
        
    }
    
    public void finish(Database.BatchableContext bc){
        Id userId = UserInfo.getUserId();
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :bc.getJobId()];
        UtilityController.emailDevelopers(userId, 'AccountUpdateAllowedSimCardsBatch', job, recordsProcessed, failedIds);
        
    }
}