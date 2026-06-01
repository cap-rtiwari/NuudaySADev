/**
 *	Author	:David Wiklund
 *	Date	:11/Jan/2024
 *	Purpose	: Scheduler that executes Opportunity Batch
 *            Tested by OpportunityBatch_Test
 **/

public with sharing class OpportunityBatchScheduler implements Schedulable {
    public void execute(SchedulableContext schedulableContext) {
        System.debug(LoggingLevel.INFO, 'Scheduled Job - OpportunityBatchScheduler');
        OpportunityBatch oppBatch = new OpportunityBatch();
        Id batchId = Database.executeBatch(oppBatch);
    }
}