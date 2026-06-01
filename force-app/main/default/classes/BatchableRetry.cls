public with sharing class BatchableRetry implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
                SELECT className__c, count__c, serializedJob__c, nextTry__c, firstTry__c
                FROM RetryCalloutFailuresJob__c
                WHERE nextTry__c < :System.now()
                AND status__c = :CalloutFailuresQueueable.Status.FAILED_RETRY.name()
        ]);
    }

    public void execute(Database.BatchableContext context, List<SObject> jobs) {
        JobResult jobResult = null;
        List<RetryCalloutFailuresJob__c> jobsToUpdate = new List<RetryCalloutFailuresJob__c>();
        List<ProcessTransaction__c> processTransactionList = new List<ProcessTransaction__c>();
        for (Sobject job : jobs) {
            RetryCalloutFailuresJob__c storedJob = (RetryCalloutFailuresJob__c) job;
            Type jobType = Type.forName(storedJob.className__c);
            CalloutFailuresQueueable currentJob = (CalloutFailuresQueueable) JSON.deserialize(storedJob.serializedJob__c, jobType);
            jobResult = currentJob.retry();
            storedJob.status__c = jobResult.status.name();
            storedJob.nextTry__c = jobResult.status == CalloutFailuresQueueable.Status.FAILED_RETRY?  currentJob.getNextTry() : null;
            storedJob.lastTry__c = System.now();
            storedJob.serializedJob__c = JSON.serialize(currentJob);
            if(jobResult.processTransaction != null){
                storedJob.count__c = storedJob.count__c + 1;
            }
            storedJob.message__c = jobResult.message;
            storedJob.status__c = jobResult.status.name();
            if(jobResult.processTransaction != null){
                ProcessTransaction__c processTransaction = jobResult.processTransaction;
                processTransaction.RetryCalloutFailuresJob__c = storedJob.id;
                processTransaction.Response_Details__c =  jobResult.message;
                processTransactionList.add(processTransaction);
            }
            jobsToUpdate.add(storedJob);
            
        }
        if(!jobsToUpdate.isEmpty()){
            update jobsToUpdate;
        }
        if(!processTransactionList.isEmpty()){
            insert processTransactionList;
        }    
    }
    
    public void finish(Database.BatchableContext param1) {
       RetryScheduler.schedule();
    }
    
}