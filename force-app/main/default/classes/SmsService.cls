/**
 * @description       : Service class for sending text messages through ITSG->ITSB->StreamServe->TDC Net SMS gateway
 *                      Public methods and properties are @AuraEnabled to enable this functionality to be used from LWC  
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author              Modification
 * 1.0   02-AUG-2021    Lars Østergaard     Initial Version
 * 2.0	 28-JUN-2022	Manas Kumar Behera	Refactoring the class
 * 3.0   26-OCT-2023    David Wiklund       Moved itsg certificate name to label so it can be changed easily
**/

public with sharing class SmsService {

    @future(callout=true)
    public static void sendSms(String mobile, String text ,Id caseId,Boolean retryOnFailure ) {
        SmsWrapper smsWrapper =new SmsWrapper(mobile ,text,retryOnFailure);
        String body = serializeAndFormatToKebabCase(smsWrapper);
        HttpResponse response = itsgCallout(body,retryOnFailure);
        //generate map for all header properties
        Map<String,String> header = new Map<String,String>();
        for(String key : response.getHeaderKeys()){
            header.put(key, response.getHeader(key));
        }
        
        
        SmsResponse smsResponse = new SmsResponse();
        smsResponse.header = header;
        smsResponse.statusCode = response.getStatusCode();
        smsResponse.body = response.getBody();
        smsResponse.errorText = getErrorText(response.getBody());
        smsResponse.responseCode = getResponseCode(response.getBody());
        smsResponse.responseReason = getResponseReason(response.getBody());
        smsResponse.currentState=getCurrentState(response.getBody());


        List<Id> caseIdList = new List<Id>();
        List<case> caseUpdatedIdList = new List<case>();
        
        if(smsResponse.currentState=='completed'){
           List<FeedItem> feedItemList = new List<FeedItem>();	
           FeedItem feedItem = UtilityController.createFeedItem(false, caseId, System.Label.SMS_Case_Prefix_onFeed +' '+mobile +'\n'+text );
           feedItemList.add(feedItem);
           UtilityController.insertSObjectRecords(feedItemList,'Create FeedItem on Case for SMS sending Task',true);
        }
    }

    private static String serializeAndFormatToKebabCase(SmsWrapper sms) {
        return JSON.serialize(sms)
                    .replace('sendingSystem', 'sending-system')
                    .replace('smsSender', 'sms-sender')
                    .replace('smsText', 'sms-text')
                    .replace('letterCode', 'letter-code');
    }
    public class SmsWrapper {

        //final fields not to be modified by clients
        //sms fields
        final private String sendingSystem = 'Salesforce';
        final private String smsSender = 'TDC Erhverv';
        final private String letterCode = 'Salesforce';
        //archive fields
        final private String Dokumentvariant = 'Salesforce';
        final private String Dokumentkategori = 'Salesforce Erhverv';

        //dynamic fields
        //sms fields - only to be set using the getSmsWrapper method
        @AuraEnabled
        public String mobilnr { get; private set; }
        @AuraEnabled
        public String smsText { get; private set; }
        //archive fields
        @AuraEnabled
        public String Mobil { get; private set; } //only to be set using the getSmsWrapper method
        @AuraEnabled
        public String Dokumentnavn { get; set; }
        @AuraEnabled
        public String Lid { get; set; }

        //client decides if euthe http callout framework should retry or not
        @AuraEnabled
        public Boolean retryOnFailure { get; set; }

        private SmsWrapper(String mobile, String text, Boolean retryOnFailure) {
            this.mobilnr = mobile;
            this.smsText = text;
            this.Mobil = mobile;
            this.retryOnFailure = retryOnFailure;
        }
    }
    private static HttpResponse itsgCallout(String body ,Boolean retryOnFailure) {
        String endpoint = UtilityController.getEndpoint('ITSG');
        
        HttpWrapper wrapper = new HttpWrapper();
        wrapper.endPoint = endpoint + 'smsservice';
        wrapper.method = 'POST';
        //wrapper.clientCertificateName = 'itsg';
        wrapper.clientCertificateName = Label.ITSG_Certificate_Name;
        wrapper.body = body;
        wrapper.className = 'SmsService';
        wrapper.classMethodName = 'itsgCallout';
        wrapper.process = 'Send SMS';
        wrapper.retryScheduleInMinutesDefault = retryOnFailure;

        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.debug('HttpResponse ==='+response);
        return response;
    }

    //AuraEnabled methods cannot return an HttpResponse object. This class is used to create a simpler response object
    public class SmsResponse {
        @AuraEnabled
        public Map<String,String> header { get; private set; }
        @AuraEnabled
        public String body { get; private set; }
        @AuraEnabled
        public Integer statusCode { get; private set; }
        @AuraEnabled
        public String errorText { get; private set; }
        @AuraEnabled
        public String responseCode { get; private set; }
        @AuraEnabled
        public String responseReason { get; private set; }
        @AuraEnabled
        public String currentState { get; private set; }
    }
    //used to deserialize the outer object of the StreamServe response
    private class StreamServeResponseOuterBody {
        private StreamServeResponseInnerBody ssOrderStateChangeEvent;
    }

    //used to deserialize the inner object of the StreamServe response
    private class StreamServeResponseInnerBody {
        private String orderType;	//
        private String xmlns;	//http://tdc.dk/streamserve/xml/ssOrder
        private String errortext;	//Invalid/missing phonenumber in SMS
        private String actualCompletionDate;	//
        private String purchaseOrder;	//
        private String purchaseOrderTaskId;	//
        private String currentState;	//aborted
        private String applicationDN;	//System/Dvalin/ApplicationType/ServiceActivation/Application/1-0;1-0-0;SS
        private String errorcode;	//DCT001
        private String responseCode;	
        private String responseReason;	
    }
    private static String getErrorText(String JsonBody) {
        try {
            StreamServeResponseOuterBody deserializedResponse = (StreamServeResponseOuterBody)JSON.deserialize(JsonBody, StreamServeResponseOuterBody.class);
            return deserializedResponse.ssOrderStateChangeEvent.errortext;
        } catch (Exception e) {
            ProcessTransaction__c pt = UtilityController.createProcessTransactionRecord('Send SMS', e.getMessage(), e.getStackTraceString(), null);
            pt.ClassName__c = 'SmsService';
            pt.ClassMethodName__c = 'getErrorText';
            if(Schema.sObjectType.ProcessTransaction__c.isCreateable()) {
                insert pt;
            }
            return 'Not possible to deserialize response body: ' + e.getMessage();
        }
    }
    private static String getResponseCode(String JsonBody) {
        StreamServeResponseOuterBody deserializedResponse = (StreamServeResponseOuterBody)JSON.deserialize(JsonBody, StreamServeResponseOuterBody.class);
            return deserializedResponse.ssOrderStateChangeEvent.responseCode;
    }
    private static String getResponseReason(String JsonBody) {
        StreamServeResponseOuterBody deserializedResponse = (StreamServeResponseOuterBody)JSON.deserialize(JsonBody, StreamServeResponseOuterBody.class);
            return deserializedResponse.ssOrderStateChangeEvent.responseReason;
    }
    private static String getCurrentState(String JsonBody) {
        StreamServeResponseOuterBody deserializedResponse = (StreamServeResponseOuterBody)JSON.deserialize(JsonBody, StreamServeResponseOuterBody.class);
            return deserializedResponse.ssOrderStateChangeEvent.currentState;
    }


}