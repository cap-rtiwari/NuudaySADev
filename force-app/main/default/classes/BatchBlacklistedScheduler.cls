/**********************************************************
Author: Accenture
Date: 24 Oct 2017
Description:This scheduler class will call the batch class 'BatchBlacklisted' 
**********************************************************/
global class BatchBlacklistedScheduler implements Schedulable 
{
    global void execute(SchedulableContext sc) 
    {
        BatchBlacklisted  batch = new BatchBlacklisted(); 
        database.executebatch(batch,200);
    }
}