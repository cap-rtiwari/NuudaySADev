/*****************************************************************
*   Author  :Abhilash P G
*   Date    :13/09/2021
*   Purpose :Batch class to delete the End user consent records under account when the last contract under the account
*            is expired, auto expired or terminated.
******************************************************************/
global class DeleteEndUserConsentBatch implements Database.Batchable<sObject>{
    //Create query
   global Database.QueryLocator start(Database.BatchableContext BC){
       // Get the list of contracts that were either Expired,Auto expired or Terminated by the End user consent delete checkbox.
        String query = 'Select Id,AccountId, Status,End_User_Consent_Deletion__c from Contract where End_User_Consent_Deletion__c = true';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Contract> scope){
        
        List<Id> accIds = new List<Id>();
        Set<Id> activeAccIdSet = new Set<Id>();
        List<Id> contractIds = new List<Id>();
        List<Id> accIdsToCheck = new List<Id>();
        
        for(Contract c :scope){
           accIds.add(c.AccountId); 
        }
        // Check if there is any other active contract on the same account .
        List<Contract> activeContracts = [Select Id,AccountId from Contract where AccountId IN :accIds AND Status = 'Active'];
        for(Contract c :activeContracts){
            activeAccIdSet.add(c.AccountId);
        }
        // If the contract obtained in the start methos is the last contract on the account, then delete all the end user consent records
        // on that Account. And update the checkbox on the contract record as well.
        for(Contract c :scope){
            if(!activeAccIdSet.contains(c.Id)){
                accIdsToCheck.add(c.AccountId);
            }
            c.End_User_Consent_Deletion__c = false;
        }
        update scope;
        
        List<End_User_Consent__c> eucList = [Select Id from End_User_Consent__c where Account__c IN :accIdsToCheck];
        delete eucList;
        
    }

    global void finish(Database.BatchableContext BC){
        
    }
    
}