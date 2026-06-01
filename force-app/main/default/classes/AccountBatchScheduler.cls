global with sharing class AccountBatchScheduler implements Schedulable{
    public AccountBatchScheduler() {

    }
    global void execute(SchedulableContext sc){
        UpdateChildOnAccountUpdateBatch updateQuoteBatch=new UpdateChildOnAccountUpdateBatch();
        Id batchId=Database.executeBatch(updateQuoteBatch,2000);

    }
}