/**
 * @description       : Test Class for Http Wrapper class
 * @author            : Vishal Nayak
 * @group             : 
 * @last modified on  : 05-07-2021
 * @last modified by  : 
 * Modifications Log 
 * Ver  Date            Author              Modification
 * 1.0  19-MAR-2021     Vishal Nayak        Initial Version
**/

@isTest
public class HttpWrapperTest {
    
    @isTest
    public static void postiveSceanrioforGetRequestTest() {
        String endPoint = 'https://th-apex-http-callout.herokuapp.com/animals';
        String method = 'GET';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        String process = 'Chipper';
        String className = 'UtilityController';
        String classMethodName = 'invokeRestService';
        HttpWrapper wrapper = new HttpWrapper(endPoint, method, requestHeadersMap, process, className, classMethodName);
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.assertEquals(response.getBody(), '{"animals":["majestic badger","fluffy bunny","scary bear","chicken"]}');
    }

    @isTest
    public static void negativeSceanrioforGetRequestTest() {
        String endPoint = 'https://th-apex-http-callout.herokuapp.com/animals123';
        String method = 'GET';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        String process = 'Chipper';
        String className = 'UtilityController';
        String classMethodName = 'invokeRestService';
        HttpWrapper wrapper = new HttpWrapper(endPoint, method, requestHeadersMap, process, className, classMethodName, true);
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.assertEquals(response.getBody(), '<!DOCTYPE html><html><head><title></title><link rel="stylesheet" href="/stylesheets/style.css"></head><body><h1>Not Found</h1><h2></h2><pre></pre></body></html>');
    }
    
    @isTest
    public static void postiveSceanrioforPostRequestTest() {
        String endPoint = 'https://th-apex-http-callout.herokuapp.com/animals';
        String body = '{"name":"mighty moose"}';
        String method = 'POST';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        List<Integer> retryScheduleInMinutes = new List<Integer>{1, 5, 10, 15, 20};
        String process = 'Chipper';
        String className = 'UtilityController';
        String classMethodName = 'invokeRestService';
        HttpWrapper wrapper = new HttpWrapper(endPoint, method, body, requestHeadersMap, process, className, classMethodName, retryScheduleInMinutes);
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.assertEquals(response.getBody(), '{"animals":["majestic badger","fluffy bunny","scary bear","chicken","mighty moose"]}');
    }

    @isTest
    public static void negativeSceanrioforPostRequestTest() {
        HttpWrapper wrapper = new HttpWrapper();
        wrapper.endPoint = 'https://th-apex-http-callout.herokuapp.com/animals123';
        wrapper.body = '{"name":"mighty moose"}';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        wrapper.requestHeadersMap = requestHeadersMap;
        wrapper.retryScheduleInMinutes = new List<Integer>{1, 5, 10, 15, 20};
        wrapper.process = 'Chipper';
        wrapper.method = 'POST';
        wrapper.className = 'ChipperControllerClass';
        wrapper.classMethodName = 'getHttpCall';
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.assertEquals(response.getBody(), '<!DOCTYPE html><html><head><title></title><link rel="stylesheet" href="/stylesheets/style.css"></head><body><h1>Not Found</h1><h2></h2><pre></pre></body></html>');
    } 
   
    @isTest
    public static void postiveSceanrioforPostRequestWithCertificatesTest() {
        String endPoint = 'https://th-apex-http-callout.herokuapp.com/animals';
        String body = '{"name":"mighty moose"}';
        String method = 'POST';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        List<Integer> retryScheduleInMinutes = new List<Integer>{1, 5, 10, 15, 20};
        String process = 'Chipper';
        String className = 'UtilityController';
        String classMethodName = 'invokeRestService';
        //String clientCertificateName = 'itsg';
        String clientCertificateName = Label.ITSG_Certificate_Name;
        HttpWrapper wrapper = new HttpWrapper(endPoint, method, body, requestHeadersMap, process, className, classMethodName, retryScheduleInMinutes,clientCertificateName);
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        System.assertEquals(response.getBody(), '{"animals":["majestic badger","fluffy bunny","scary bear","chicken","mighty moose"]}');
    }
    @isTest
    public static void postiveSceanrioforParseTest() {
        String clientCertificateName = Label.ITSG_Certificate_Name;
        String json= '{"retryScheduleInMinutesDefault":false,"retryScheduleInMinutes":[5],"requestHeadersMap":null,"processTransaction":null,"process":"Chipper","method":"getChipper","endPoint":"https:localhost","clientCertificateName":"'+clientCertificateName+'","className":"chipperservice","classMethodName":"getchipper","body":"test"}';
        HttpWrapper obj = HttpWrapper.parse(json);
        System.assert(obj != null);
    }
}