/**********************************************************
Author: Mads Dupont Heidemann
Date: 01 Apr 2022
Description:This scheduler class will call the batch class 'BatchMassDeleteRecord' 
**********************************************************/

global class BatchDeleteLandlineDataScheduler implements Schedulable {

    global void execute(SchedulableContext sc) 
    {
        //Scope Data records Landline_data__c
        String queryStr='Select Id from Landline_data__c';
        BatchMassDeleteRecord  batch = new BatchMassDeleteRecord(queryStr); 
        //Call batch with Batch Size 200
        database.executebatch(batch,2000);
    }

}