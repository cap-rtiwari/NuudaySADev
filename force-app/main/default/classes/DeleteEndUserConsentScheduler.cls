/**********************************************************
Author: Abhilash P G
Date: 15 Sept 2021
Description:This scheduler class will call the batch class 'DeleteEndUserConsentBatch' 
**********************************************************/
global class DeleteEndUserConsentScheduler implements Schedulable 
{
    global void execute(SchedulableContext sc) 
    {
        DeleteEndUserConsentBatch  batch = new DeleteEndUserConsentBatch(); 
        database.executebatch(batch,200);
    }
}