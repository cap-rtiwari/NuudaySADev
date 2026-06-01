/**
 * @description       : 
 * @author            : Vishal Nayak
 * @group             : 
 * @last modified on  : 05-07-2021
 * @last modified by  : 
 * Modifications Log 
 * Ver  Date            Author              Modification
 * 1.0  19-MAR-2021     Vishal Nayak        Initial Version
**/
public class HttpWrapper{
    
    public List<Integer> retryScheduleInMinutes {get; set;}
    public boolean retryScheduleInMinutesDefault{get; set;}
    public String endPoint{get; set;} 
    public String method{get; set;} 
    public String body{get; set;}
    public Map<String, String> requestHeadersMap{get; set;}
    public String process{get; set;}
    public ProcessTransaction__c processTransaction{get; set;}
    public String className {get; set;}
    public String classMethodName {get; set;}
    public String clientCertificateName {get; set;}
    public final Set<Integer> successHttpStatusCodes = new Set<Integer>{200, 201,202, 203, 204};
    public final Set<Integer> clientErrorHttpStatusCodes = new Set<Integer>{400, 401, 403, 404, 409, 500};
    
    public HttpWrapper(){
        retryScheduleInMinutes = new List<Integer>();
        retryScheduleInMinutesDefault = false;
    }

    public HttpWrapper(String endPoint, String method, String body, Map<String, String> requestHeadersMap,
    String process, String className, String classMethodName, List<Integer> retryScheduleInMinutes){
        this.endPoint = endPoint;
        this.method = method;
        this.body = body;
        this.requestHeadersMap = requestHeadersMap;
        this.process = process;
        this.retryScheduleInMinutes = retryScheduleInMinutes;
        this.className = className;
        this.classMethodName = classMethodName;
    }

    public HttpWrapper(String endPoint, String method, Map<String, String> requestHeadersMap,
    String process, String className, String classMethodName){
        this.endPoint = endPoint;
        this.method = method;
        this.requestHeadersMap = requestHeadersMap;
        this.process = process;
        this.className = className;
        this.classMethodName = classMethodName;
    }

    public HttpWrapper(String endPoint, String method, Map<String, String> requestHeadersMap,
    String process, String className, String classMethodName,boolean retryScheduleInMinutesDefault){
        this.endPoint = endPoint;
        this.method = method;
        this.requestHeadersMap = requestHeadersMap;
        this.process = process;
        this.retryScheduleInMinutesDefault = retryScheduleInMinutesDefault;
        this.className = className;
        this.classMethodName = classMethodName;
    }

    public HttpWrapper(String endPoint, String method, String body, Map<String, String> requestHeadersMap,
    String process, String className, String classMethodName, List<Integer> retryScheduleInMinutes, 
    String clientCertificateName){
        this.endPoint = endPoint;
        this.method = method;
        this.requestHeadersMap = requestHeadersMap;
        this.process = process;
        this.className = className;
        this.classMethodName = classMethodName;
        this.retryScheduleInMinutes = retryScheduleInMinutes;
        this.clientCertificateName = clientCertificateName;
    }
    public static HttpWrapper parse(String wrapper) {
        return (HttpWrapper) System.JSON.deserialize(wrapper, HttpWrapper.class);
    }
}