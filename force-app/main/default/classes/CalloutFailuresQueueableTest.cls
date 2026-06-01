/****************************************************************************************
* @author: Vishal Nayak
* @date: 23-07-2021
*
*@Jira Number: SFT-5127
*
*@test class: CalloutFailuresQueueableTest
*@purpose: Testing contents of CalloutFailuresQueueable
*/


@IsTest
public class CalloutFailuresQueueableTest {
    
    @IsTest
    static void job_fails_and_is_CalloutFailuresQueueable() {
        CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(false);
        job.execute(null);
        RetryCalloutFailuresJob__c failedJob = [
                SELECT Id, firstTry__c, className__c, serializedJob__c, count__c, nextTry__c, message__c, status__c, lastTry__c
                FROM RetryCalloutFailuresJob__c
                LIMIT 1
        ];
        System.assert(failedJob != null);
        System.assert(failedJob.firstTry__c > System.now().addMinutes(-1));
        System.assert(failedJob.className__c == CalloutFailuresQueueableMock.class.getName());
        System.assert(failedJob.serializedJob__c.contains('jobName'));
        System.assert(failedJob.count__c == 1);
        System.assert(failedJob.nextTry__c > System.now().addMinutes(4));
        System.assert(failedJob.message__c == 'Mock Job Failed');
        System.assert(failedJob.status__c == CalloutFailuresQueueable.Status.FAILED_RETRY.name());
        System.assert(failedJob.lastTry__c <= System.now());
    }
    

    @IsTest
    static void job_fails_and_action_is_required() {
        CalloutFailuresQueueable.Status expectedStatus = CalloutFailuresQueueable.Status.FAILED_ACTION_REQUIRED;
        CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(expectedStatus);
        job.execute(null);
        RetryCalloutFailuresJob__c failedJob = [
                SELECT Id, firstTry__c, className__c, serializedJob__c, count__c, nextTry__c, message__c, status__c, lastTry__c
                FROM RetryCalloutFailuresJob__c
                LIMIT 1
        ];
        System.assert(failedJob != null);
        System.assert(failedJob.nextTry__c == null);
        System.assert(failedJob.status__c == expectedStatus.name());
    }

    @IsTest
    static void maximum_retries_exceeded() {
        CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(false);
        JobResult result;
        while (!job.isLastTry()){
            result =  job.retry();
        }
        System.assert(result.status == CalloutFailuresQueueable.Status.MAX_RETRIES);
        System.assert(job.isLastTry() == true);
    }

    @IsTest
    static void next_retry() {
        CalloutFailuresQueueableMock job = CalloutFailuresQueueableMock.newInstance(false);
        System.assert(job.getNextTry() == null);
        job.retry();
        System.assert(job.getNextTry() == job.getFirstExecution().addMinutes(10));
        job.retry();
        System.assert(job.getNextTry() == job.getFirstExecution().addMinutes(30));
    }
}