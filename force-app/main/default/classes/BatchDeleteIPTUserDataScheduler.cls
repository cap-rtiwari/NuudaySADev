/**********************************************************
Author: Gaurav Kumar
Date: 24 Mar 2021
Description:This scheduler class will call the batch class 'BatchMassDeleteRecord' 
**********************************************************/
global class BatchDeleteIPTUserDataScheduler implements Schedulable {

     global void execute(SchedulableContext sc) 
    {
        //Scope Data records IPT_userdata__c
        String queryStr='Select Id from IPT_userdata__c';
        BatchMassDeleteRecord  batch = new BatchMassDeleteRecord(queryStr); 
        //Call batch with Batch Size 200
        database.executebatch(batch,2000);
    }
}