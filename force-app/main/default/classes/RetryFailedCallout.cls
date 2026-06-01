/**
 * @description       : Used for Apex Retry framework. Trigger the job to run asynchronously. 
 * @author            : Vishal Nayak
 * @group             : 
 * @last modified on  : 06-07-2021
 * @last modified by  : 
 * Modifications Log 
 * Ver  Date            Author              Modification
 * 1.0  06-JULY-2021    Vishal Nayak        Initial Version
**/
public with sharing class RetryFailedCallout extends CalloutFailuresQueueable{

    private HttpWrapper wrapper;
    public RetryFailedCallout(HttpWrapper wrapper) {
        this.wrapper = wrapper;
        if(wrapper.retryScheduleInMinutes != null && !wrapper.retryScheduleInMinutes.isEmpty()){
            retryScheduleInMinutes = wrapper.retryScheduleInMinutes;
        }
    }
    public virtual override JobResult startJob() {
        Http http = new Http();
        HttpResponse response = http.send(UtilityController.getHttpRequest(wrapper));
        if(wrapper.successHttpStatusCodes.contains(response.getStatusCode())){
               return JobResult.success(response.getBody(),wrapper.processTransaction);
        }else if(wrapper.clientErrorHttpStatusCodes.contains(response.getStatusCode())){
               return JobResult.retry(response.getBody(),wrapper.processTransaction);
        }else{
               return JobResult.actionRequired(response.getBody(),wrapper.processTransaction); 
        }
    }    
}