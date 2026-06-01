/*****************************************************************
*   Author  :Accenture-Robbert Dekker
*   Date    :22/Feb/2019
*   Purpose :Batch class for updating active contracts to expired when the end date 
*	is less than today and to set the expiry notice 180 days before. Batch is called from UpdateExpiredContracts class. 
*	The schedule can be mutted through the custom setting GlobalConfig.
******************************************************************/
global class ContractsBatch implements Database.Batchable<sObject>{
    //Create query
    //Calculate the day that EndDate is compared against for expiration notice with custom label value.
    Date ExpirationNoticeDay = Date.valueOf(System.today()+Integer.valueOf(System.Label.Contract_Expiration_Notice_Days)); //Holds the date in the future to use for Expiration Notice
    String DateString = ExpirationNoticeDay.format();
    //Find Contracts to process
    //List<Contract> Scope = [select id,EndDate, Status, Expiration_Notice__c  from Contract where EndDate <= :ExpirationNoticeDay AND Status = 'Active' LIMIT 5000];
    String Scope = 'select id,EndDate, Status, Expiration_Notice__c, Expire_after_Contract_End_Date__c from Contract where EndDate <= :ExpirationNoticeDay AND Status = \'Active\'';
    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator(Scope);
    }
    
    global void execute(Database.BatchableContext BC, List<Contract> scope){
        
        
        Integer RecordsProcessed = 0;
        List<Contract> contracts = new List<Contract>();
        List <ProcessTransaction__c> ProcessTransactions = new List<ProcessTransaction__c>();
        System.debug('Scope:::::'+Scope);
        
        //Loop through each contract in scope
        for (Contract contract : Scope) {
            // Contract expired Notice true, Expire after Contract End Date false
            if(contract.EndDate < Date.valueOf(System.today()) && contract.Expiration_Notice__c == true &&
                    !contract.Expire_after_Contract_End_Date__c){
                contract.Status = 'Auto Expired';
            }
            // Contract expired Notice true, Expire after Contract End Date true
            else if(contract.EndDate < Date.valueOf(System.today()) && contract.Expiration_Notice__c == true &&
                    contract.Expire_after_Contract_End_Date__c) {
                contract.status = 'Expired';
            }
            // Contract expired Notice false, Expire after Contract End Date false
            else if(contract.EndDate < Date.valueOf(System.today()) && contract.Expiration_Notice__c == false &&
                    !contract.Expire_after_Contract_End_Date__c){
                contract.Status = 'Auto Expired';
                contract.Expiration_Notice__c = true;
            }
            // Contract expired Notice false, Expire after Contract End Date true
            else if(contract.EndDate < Date.valueOf(System.today()) && contract.Expiration_Notice__c == false &&
                    contract.Expire_after_Contract_End_Date__c){
                contract.Status = 'Expired';
                contract.Expiration_Notice__c = true;
            }
            // Contract not expired Notice false
            else if (contract.EndDate >= Date.valueOf(System.today()) && contract.Expiration_Notice__c == false){
                contract.Expiration_Notice__c = true;
            }
            // add contract to list to be updated
            contracts.add(contract);
            // increment the instance counter
            RecordsProcessed++;
        }//End of loop
        
        //DML to update the contracts
        //update contracts;
        List<Database.SaveResult> updateResults = Database.update(contracts, false);
        for(Integer i=0;i<updateResults.size();i++){
            if (updateResults.get(i).isSuccess())
            {
                // Operation was successful, so get the ID of the record that was processed
                System.debug('Successfully update contract. Contract ID: '+ updateResults.get(i).getId());
            }
            else if (!updateResults.get(i).isSuccess())
            {
                // DML operation failed so create a Process Transaction record
                ProcessTransaction__c pt = new ProcessTransaction__c();
                pt.Error_Message__c = updateResults.get(i).getErrors().get(0).getMessage();
                pt.Process__c = 'Update Expired Contracts';
                pt.Record_Id__c = contracts.get(i).Id;
                ProcessTransactions.add(pt);
                system.debug('Failed ID'+contracts.get(i).Id);
                system.debug('Error Message::::'+ updateResults.get(i).getErrors().get(0).getMessage());
            }
        }
        insert ProcessTransactions;
        System.debug('RecordsProcessed:::::'+RecordsProcessed);
        
    }

    global void finish(Database.BatchableContext BC){
        
    }
    
}