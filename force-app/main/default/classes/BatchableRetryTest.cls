@IsTest
public with sharing class BatchableRetryTest {
    
    static Logger log = new Logger(BatchableRetryTest.class.getName());

    private static void insertSucceededJob(CalloutFailuresQueueable job) {
        insertJob(job, CalloutFailuresQueueable.Status.SUCCEEDED, 1);
    }

    private static void insertJob(CalloutFailuresQueueable job, CalloutFailuresQueueable.Status status, Integer count) {
        List<CalloutFailuresQueueable> jobs = new List<CalloutFailuresQueueable>{
                job
        };
        insertJobs(jobs, status, count);
    }

    private static void insertJobs(List<CalloutFailuresQueueable> jobs, CalloutFailuresQueueable.Status status, Integer count) {
        List<RetryCalloutFailuresJob__c> jobsToInsert = new List<RetryCalloutFailuresJob__c>();
        for (CalloutFailuresQueueable job : jobs) {
            String serializedJob = JSON.serialize(job);
            String className = String.valueOf(job).split(':')[0];
            RetryCalloutFailuresJob__c failedJob = new RetryCalloutFailuresJob__c(
                    count__c = count,
                    className__c = className,
                    serializedJob__c = serializedJob,
                    nextTry__c = job.getFirstExecution(),
                    firstTry__c = job.getFirstExecution(),
                    status__c = status.name()
            );
            jobsToInsert.add(failedJob);
        }

        insert jobsToInsert;
    }

    @IsTest
    static void no_jobs_waiting() {
        CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(true);
        insertSucceededJob(job);
        Test.startTest();
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, 1);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> failedCallouts = [
                SELECT Id, nextTry__c, status__c
                FROM RetryCalloutFailuresJob__c
        ];
        System.assert(failedCallouts.size() == 1);
        System.assert(failedCallouts[0].status__c == CalloutFailuresQueueable.Status.SUCCEEDED.name());
    }


    @IsTest
    static void all_jobs_succeed() {
        Integer numberOfJobs = 200;
        List<CalloutFailuresQueueable> jobs = new List<CalloutFailuresQueueable>();
        for (Integer i = 0; i < numberOfJobs; i++) {
            CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(true);
            jobs.add(job);
        }
        insertJobs(jobs, CalloutFailuresQueueable.Status.FAILED_RETRY, 0);
        Test.startTest();
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, numberOfJobs);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> succeededJobs = [
                SELECT Id, nextTry__c, status__c, firstTry__c
                FROM RetryCalloutFailuresJob__c
        ];
        System.assert(succeededJobs.size() == numberOfJobs);
        for (RetryCalloutFailuresJob__c callout : succeededJobs) {
            System.assert(callout.status__c == CalloutFailuresQueueable.Status.SUCCEEDED.name());
        }
    }

    @IsTest
    static void all_jobs_fail() {
        Integer numberOfJobs = 100;
        List<CalloutFailuresQueueable> jobs = new List<CalloutFailuresQueueable>();
        for (Integer i = 0; i < numberOfJobs; i++) {
            CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(false);
            jobs.add(job);
        }
        insertJobs(jobs, CalloutFailuresQueueable.Status.FAILED_RETRY, 1);
        Test.startTest();
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> failedJobs = [
                SELECT Id, nextTry__c, count__c, status__c, firstTry__c
                FROM RetryCalloutFailuresJob__c
                WHERE status__c = :CalloutFailuresQueueable.Status.FAILED_RETRY.name()
        ];
        System.assertEquals( numberOfJobs, failedJobs.size());
        RetryCalloutFailuresJob__c job = failedJobs[0];
        System.assertEquals(1, job.count__c);
        System.assertEquals(jobs[0].getFirstExecution().addMinutes(10), job.nextTry__c);
    }

    @IsTest
    static void callouts_returning_failed_retry_status() {
        CalloutFailuresQueueable.Status expectedStatus = CalloutFailuresQueueable.Status.FAILED_RETRY;
        Integer batchSize = 10;
        insertCallouts(batchSize, expectedStatus);
        Test.startTest();
        HttpCalloutMock mock = new HTTPMockFactory(501, 'NOK', '{"response":"A CalloutFailuresQueueable error occurred"}', new Map<String, String>());
        Test.setMock(HttpCalloutMock.class, mock);
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, batchSize);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> failedCallOuts = [
                SELECT Id, nextTry__c, count__c
                FROM RetryCalloutFailuresJob__c
                WHERE status__c = :expectedStatus.name()
        ];
        System.assertEquals(batchSize, failedCallOuts.size());
    }

    @IsTest
    static void callouts_returning_action_required() {
        CalloutFailuresQueueable.Status expectedStatus = CalloutFailuresQueueable.Status.FAILED_ACTION_REQUIRED;
        Integer batchSize = 10;
        insertCallouts(batchSize, expectedStatus);
        Test.startTest();
        HttpCalloutMock mock = new HTTPMockFactory(401, 'NOK', '{"response":"Authorization required"}', new Map<String, String>());
        Test.setMock(HttpCalloutMock.class, mock);
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, batchSize);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> failedCallOuts = [
                SELECT Id, nextTry__c, count__c
                FROM RetryCalloutFailuresJob__c
                WHERE status__c = :expectedStatus.name()
        ];
        System.assertEquals(batchSize, failedCallOuts.size());
    }

    @IsTest
    static void callouts_returning_succeeded() {
        CalloutFailuresQueueable.Status expectedStatus = CalloutFailuresQueueable.Status.SUCCEEDED;
        Integer batchSize = 10;
        insertCallouts(batchSize, expectedStatus);
        Test.startTest();
        HttpCalloutMock mock = new HTTPMockFactory(201, 'OK', '{"response":"all done"}', new Map<String, String>());
        Test.setMock(HttpCalloutMock.class, mock);
        BatchableRetry batch = new BatchableRetry();
        Database.executeBatch(batch, batchSize);
        Test.stopTest();
        List<RetryCalloutFailuresJob__c> failedCallOuts = [
                SELECT Id, nextTry__c, count__c
                FROM RetryCalloutFailuresJob__c
                WHERE status__c = :expectedStatus.name()
        ];
        System.assertEquals(batchSize, failedCallOuts.size());
    }

    private static void insertCallouts(Integer count, CalloutFailuresQueueable.Status status) {
        List<CalloutFailuresQueueable> jobs = new List<CalloutFailuresQueueable>();
        for (Integer i = 0; i < count; i++) {
            CalloutFailuresQueueable job = new CalloutFailuresQueueableMockCallout();
            jobs.add(job);
        }
        insertJobs(jobs, CalloutFailuresQueueable.Status.FAILED_RETRY, 1);
    } 
}