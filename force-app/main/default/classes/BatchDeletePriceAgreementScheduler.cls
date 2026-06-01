/**********************************************************
Author: Mads Dupont Heidemann
Date: 30 Jan 2023
SFT-7229
Description:This scheduler class will call the batch class 'BatchMassDeleteRecord' 
**********************************************************/

global class BatchDeletePriceAgreementScheduler implements Schedulable {

    global void execute(SchedulableContext sc) 
    {
        //Scope Data records for Price_Agreement__c
        String queryStr='SELECT Id, Deactivated_Date__c FROM Price_Agreement__c WHERE Deactivated_Date__c<LAST_N_DAYS:30 AND ToBeDeleted__c = TRUE';
        BatchMassDeleteRecord  batch = new BatchMassDeleteRecord(queryStr); 
        //Call batch with Batch Size 200
        database.executebatch(batch,200);
    }

}