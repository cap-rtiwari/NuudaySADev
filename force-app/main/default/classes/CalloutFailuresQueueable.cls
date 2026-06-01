public abstract class CalloutFailuresQueueable implements Queueable, Database.AllowsCallouts {

    public enum Status {
        MAX_RETRIES, FAILED_RETRY, SUCCEEDED, FAILED_ACTION_REQUIRED
    }
   
    protected List<Integer> retryScheduleInMinutes = getDefaultRetrySchedulesInMinutes();  // DEFAULT RETRY SCHEDULE
    // Used when developer wants the default retry intervals instead of specifying during api call.

    public List<Integer> getDefaultRetrySchedulesInMinutes(){
        String schedule = (String) [SELECT retryScheduleInMinutes__c FROM Default_Retry_Schedules__mdt where DeveloperName = 'Schedule' limit 1].retryScheduleInMinutes__c;
        List<Integer> retryScheduleInMinutes = new List<Integer>();
        List<String> scheduleStrList = schedule.split(',');
        for(String str : scheduleStrList) {
            if(str !=  null){
                retryScheduleInMinutes.add(Integer.valueOf(str.trim()));
            }
        }
        return retryScheduleInMinutes;
    }

    protected Datetime firstExecution;
    protected Integer retryCount = 0;
    private Datetime nextRetry;

    public void execute(QueueableContext context) {
        firstExecution = System.now();
        JobResult result = startJob();
        RetryScheduler.schedule();
        insertJob(result);
    }

    public JobResult retry() {
        retryCount++;
        if(retryCount < retryScheduleInMinutes.size()){
            nextRetry = isLastTry()
                    ? null
                    : firstExecution.addMinutes(retryScheduleInMinutes.get(retryCount));
        }        
        return isLastTry()
        ? JobResult.maximumRetries(startJob().message)
        : startJob(); 
    }

    protected abstract JobResult startJob();

    private void insertJob(JobResult result) {
        RetryCalloutFailuresJob__c retryableJob = new RetryCalloutFailuresJob__c(
                serializedJob__c = JSON.serialize(this),
                className__c = String.valueOf(this).split(':')[0],
                firstTry__c = System.now(),
                lastTry__c = System.now(),
                count__c = 1,
                nextTry__c = result.status == CalloutFailuresQueueable.Status.FAILED_RETRY
                        ? System.now().addMinutes(retryScheduleInMinutes.get(0))
                        : null,
                message__c = result.message,
                Schedules__c = JSON.serialize(retryScheduleInMinutes),
                status__c = result.status.name()
        ); 
        insert retryableJob;
        if(result.processTransaction != null){
            ProcessTransaction__c processTransaction = result.processTransaction;
            processTransaction.RetryCalloutFailuresJob__c = retryableJob.id;
            processTransaction.Response_Details__c =  result.message;
            insert processTransaction;
        } 
    }
    public Datetime getFirstExecution() {
        return firstExecution;
    }
    public Datetime getNextTry() {
        return nextRetry;
    }

    public Boolean isLastTry() {
        if(retryCount > retryScheduleInMinutes.size() ){
            return true;
        }else{
            return false;
        }
    }
}