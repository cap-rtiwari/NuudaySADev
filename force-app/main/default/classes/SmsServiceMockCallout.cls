/**
 * @description       : Mocks http callouts to the ITSG SmsService
 *                      Used by SmsServiceTest class for testing the SmsService class
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author              Modification
 * 1.0   02-AUG-2021    Lars Østergaard     Initial Version
**/

@isTest
public with sharing class SmsServiceMockCallout implements HttpCalloutMock {
    private String successBody = '{"ssOrderStateChangeEvent":{"orderType":"","xmlns":"http://tdc.dk/streamserve/xml/ssOrder","errortext":"","actualCompletionDate":"","purchaseOrder":"","purchaseOrderTaskId":"","currentState":"completed","applicationDN":"System/Dvalin/ApplicationType/ServiceActivation/Application/1-0;1-0-0;SS","errorcode":""}}';
    private String failureBody = '{"ssOrderStateChangeEvent":{"orderType":"","xmlns":"http://tdc.dk/streamserve/xml/ssOrder","errortext":"Invalid/missing phonenumber in SMS","actualCompletionDate":"","purchaseOrder":"","purchaseOrderTaskId":"","currentState":"aborted","applicationDN":"System/Dvalin/ApplicationType/ServiceActivation/Application/1-0;1-0-0;SS","errorcode":"DCT001"}}';
    private Map<String,String> headers = new Map<String,String>{
        'Max-Forwards' => '20',
        'X-ORACLE-DMS-ECID' => '98b6d802-fbdf-4ffd-b624-d310183c95ef-00194e3c',
        'X-CorrelationID' => 'Id-95f30761484a73df2d505c55 0',
        'Connection' => 'close',
        'X-ORACLE-DMS-RID' => '0',
        'Date' => 'Mon, 02 Aug 2021 13:31:01 GMT',
        'Content-Type' => 'text/xml; charset=utf-8',
        'Via' => '1.0 tsrvlapp0088 ()'
    };

    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse response = new HttpResponse();
        for(String Key : headers.keySet()) {
            response.setHeader(key, headers.get(Key));
        }
        
        SmsService.SmsWrapper smsWrapper = (SmsService.SmsWrapper)JSON.deserialize(req.getBody().replace('sms-text', 'smsText'), SmsService.SmsWrapper.class);
        if(smsWrapper.smsText == 'SuccessTest') {
            response.setBody(successBody);
            response.setStatusCode(200);
        }
        else if(smsWrapper.smsText == 'Failure500Test') {
            response.setStatusCode(500);
        }
        return response;
    }
}