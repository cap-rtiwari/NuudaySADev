/**********************************************************
Author: Mads Dupont Heidemann
Date: 14. March 2024 - updated.
Description:This scheduler class will call the batch class 'BatchMassDeleteRecord' 
**********************************************************/

global class BatchDeleteDealToolDataScheduler implements Schedulable {

    global void execute(SchedulableContext sc) 
    {
        //Scope Data records DealToolData__c
        String queryStr='Select Id from DealToolData__c';
        BatchMassDeleteRecord  batch = new BatchMassDeleteRecord(queryStr); 
        //Call batch with Batch Size 200
        database.executebatch(batch,2000);   
    }
}