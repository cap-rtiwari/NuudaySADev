/**************************************************************
Author: Abhilash P G
Date: 03 Feb 2022
Description: Scheduler class to schedule the Offboarding process batch daily.
**************************************************************/

public class OffboardingProcessBatchScheduler implements Schedulable{
    public OffboardingProcessBatchScheduler() {

    }
    public void execute(SchedulableContext sc){
        OffboardingProcessBatch offboardingBatch = new OffboardingProcessBatch();
        ScheduledApex_BatchSize__mdt SaBs = ScheduledApex_BatchSize__mdt.getInstance('OffboardingProcessBatch');
        //Id batchId=Database.executeBatch(offboardingBatch,200);
        Id batchId=Database.executeBatch(offboardingBatch,Integer.valueOf(SaBs.Batch_Size__c));
    }
}