public class JobResult{
    
    public CalloutFailuresQueueable.Status status {get; set;}
    public String message {get; set;}
    public ProcessTransaction__c processTransaction;
    
    public JobResult(CalloutFailuresQueueable.Status status, String message, ProcessTransaction__c processTransaction){
        this.status = status;
        this.message = message;
        this.processTransaction = processTransaction;
    }
    public JobResult(CalloutFailuresQueueable.Status status, String message){
        this.status = status;
        this.message = message;
        this.processTransaction = processTransaction;
    }
    public static JobResult retry(String message, ProcessTransaction__c processTransaction){
        return new JobResult(CalloutFailuresQueueable.Status.FAILED_RETRY, message.abbreviate(255), processTransaction); 
    }

    public static JobResult success(String message, ProcessTransaction__c processTransaction){
        return new JobResult(CalloutFailuresQueueable.Status.SUCCEEDED, message.abbreviate(255), processTransaction);
    }

    public static JobResult maximumRetries(String message){
        return new JobResult(CalloutFailuresQueueable.Status.MAX_RETRIES, message.abbreviate(255));
    }

    public static JobResult actionRequired(String message, ProcessTransaction__c processTransaction){
        return new JobResult(CalloutFailuresQueueable.Status.FAILED_ACTION_REQUIRED, message.abbreviate(255), processTransaction);
    }
}