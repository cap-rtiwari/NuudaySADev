public with sharing class CalloutFailuresQueueableMockCallout extends CalloutFailuresQueueable {
    private Logger log = new Logger(CalloutFailuresQueueableMockCallout.class.getName());

    public CalloutFailuresQueueableMockCallout() {
        firstExecution = Datetime.newInstance(2019, 1, 1, 8, 0, 0);
        retryScheduleInMinutes = new List<Integer>{
                5, 10, 30
        };
    }

    public override JobResult startJob() {
        log.d('Started MockCallout');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:YOUR_SERVICE_ENDPOINT');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', 'application/json');
        request.setBody('{"Content": "Your Content"}');
        HttpResponse response = http.send(request);
        Integer httpResponseCode = response.getStatusCode();
        ProcessTransaction__c proccessTransaction = new ProcessTransaction__c();
        proccessTransaction.Error_Message__c = String.valueOf(response.getStatusCode());
        proccessTransaction.IsSuccessTransaction__c = false;
        proccessTransaction.Request_Details__c = request.getBody();
        proccessTransaction.Response_Details__c = response.getBody();
        proccessTransaction.Status_Code__c = String.valueOf(response.getStatusCode());
        switch on httpResponseCode{
            when 200,201{
                return JobResult.success(response.getBody(), proccessTransaction);
            }
            when 401{
                return JobResult.actionRequired(response.getBody(),proccessTransaction);
            }
            when else {
                return JobResult.retry(response.getBody(),proccessTransaction);
            }
        }
    }
}