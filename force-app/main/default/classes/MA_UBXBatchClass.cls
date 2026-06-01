/**
*  Batch Apex class for MA_UBXBatchClass
*/
/**********************************************************************************************************************
* @author Accenture
* @date 02-Feb-2018
* @description - Email integration with Salesforce. 
**********************************************************************************************************************/

global class MA_UBXBatchClass implements Database.Batchable<sObject>, Database.AllowsCallouts,Database.Stateful{
    
    global final String Query;
    global Set<id> Statusids;
    global list<IBM_UBX__UBX_Email_Activity__c> eaStatuslist = new list<IBM_UBX__UBX_Email_Activity__c>();
    //global Set<id> eventids;
    //public static HttpCalloutMock mock = null; 
    global MA_WCA_Integration__mdt wcaRec;
    global List<Attachment> attachList = new List<Attachment>(); // new attachments
    global String access_token;
    global List<ProcessTransaction__c> lstErrors = new List<ProcessTransaction__c>();
    global Map<Id, IBM_UBX__UBX_Email_Activity__c> mapActivities = new Map<Id, IBM_UBX__UBX_Email_Activity__c>();
    
    global String csvFile;
    global String zipFile;
    global Integer numFiles = 0; // count the number of files being sent
    
    global MA_UBXBatchClass(){        
        //this.eventids = eventids;        
        list<MA_WCA_Integration__mdt> wcaList = [SELECT Client_Id__c,Client_Secret__c,
                                                 OAuth_URL__c,Refresh_Token__c,XML_API_URL__c,
                                                 JitterBit_Endpoint__c, Max_Files__c
                                                 FROM MA_WCA_Integration__mdt
                                                 WHERE DeveloperName = 'MA_WCA_Credentials' limit 1];
        
        if(wcaList != null && !wcaList.isEmpty()){
            this.wcaRec = new MA_WCA_Integration__mdt();
            this.wcaRec = wcaList[0];
        }else{
            system.debug('Required custom metadata record is not available.');
        }
        
        Datetime dt = System.now();  
        
        String uniqueNum = String.valueof(dt.getTime()).right(8);
        csvFile = 'EM' + uniqueNum + '_Control.csv';
        zipFile = 'EM' + uniqueNum + '_Control_and_PDFs.zip';
    }
    
    //Start method to get the records where eventCode = emailSend
    global Database.QueryLocator start(Database.BatchableContext BC){   
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(wcaRec.OAuth_URL__c);
        request.setMethod('POST');
        request.setHeader('Content-Type','application/x-www-form-urlencoded');
        
        //Creating the body of the request        
        String bodyStr = 'grant_type=refresh_token&client_id='+wcaRec.Client_Id__c
            +'&client_secret='+wcaRec.Client_Secret__c
            +'&refresh_token='+wcaRec.Refresh_Token__c;
        
        // Set the body as a JSON object
        request.setBody(bodyStr);        
        HttpResponse response = http.send(request);
        System.debug('-----'+response.getBody());
        // Parse the JSON response
        if (response.getStatusCode() != 200) {
            // create a process transaction record
            String sErr = 'Get access token error: ' + '\n\n' + response.getBody();
            ProcessTransaction__c pt = createErrorLog(sErr, String.Valueof(response.getStatusCode()) );  
            Database.insert(new list<ProcessTransaction__c>{pt},false);
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug('-----1st response'+response.getBody());
            
            MA_EmailAuthenticationWrapper wrap = MA_EmailAuthenticationWrapper.parse(response.getBody());
            if(wrap != null) {
                access_token = wrap.access_token;
                system.debug('access_token--->'+access_token);
            }
            else {
                // create a process transaction record
                String sErr = 'Get access token error: Response body is empty.' + '\n\n';
                ProcessTransaction__c pt = createErrorLog(sErr, String.Valueof(response.getStatusCode()) );  
                insert pt;
                return null;
            }
        }
        
        //String  q = 'SELECT Id, IBM_UBX__Contact__c, IBM_UBX__Message_ID__c, IBM_UBX__Mailing_Template_ID__c,IBM_UBX__Email__c,IBM_UBX__Event_Code__c,Name FROM IBM_UBX__UBX_Email_Activity__c WHERE Id IN :eventids';
        String s = 'TDCE';
        s= s+'%';
        
        String  q = 'SELECT Id, Status__C , IBM_UBX__Contact__c, IBM_UBX__Message_ID__c, IBM_UBX__Mailing_Template_ID__c,IBM_UBX__Email__c,IBM_UBX__Event_Code__c,Name, Account_Campaign_Member__c FROM IBM_UBX__UBX_Email_Activity__c WHERE IBM_UBX__Message_Name__c  LIKE :s and Status__c = \'InProgress\' and IBM_UBX__Event_Code__c = \'emailSend\' and Account_Campaign_Member__c = NULL limit 20';
       
        system.debug('QQQQQ--?' +q);
        return Database.getQueryLocator(q);       
    }    
    
    //execute method to process the records from start method
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        if(access_token == null || numFiles > wcaRec.Max_Files__c){
            system.debug('No access token...');   
            return;
        }
        
        Map<Id, Boolean> mapAttch = checkAttachments(scope);
        
        List<IBM_UBX__UBX_Email_Activity__c> lstEA = scope;
        for(IBM_UBX__UBX_Email_Activity__c ea : lstEA) {
            mapActivities.put(ea.Id, ea);
            if(!mapAttch.get(ea.Id)) {
                system.debug('In lstEA loop...');
                
                HttpRequest request = new HttpRequest();
                request.setEndpoint(wcaRec.XML_API_URL__c);
                request.setMethod('POST');
                String authorizationHeader = 'Bearer '+access_token;
                request.setHeader('Authorization', authorizationHeader);            
                request.setHeader('Content-Type','text/xml;charset=utf-8');
                
                // Set the body as a JSON object
                String body='<Envelope> <Body>  <PreviewMailing>  <RecipientEmail>'+ea.get('IBM_UBX__Email__c')+'</RecipientEmail>  <MailingId>'+ea.get('IBM_UBX__Mailing_Template_ID__c')+'</MailingId>  </PreviewMailing></Body></Envelope>';
                request.setBody(body);                
                
                Http http = new Http();
                HttpResponse response = http.send(request);
                
                System.debug('2-----'+response.getBody());
                // Parse the JSON response
                if(response.getStatusCode() != 200) {
                    System.debug('The status code returned was not expected: ' + response.getStatusCode() + ' ' + response.getStatus());
                    String sErr = 'UBX Email Activity Record Id: ' + ea.Id + '\n\n';
                    sErr += response.toString();
                    lstErrors.add(MA_UBXBatchClass.createErrorLog(sErr, String.Valueof(response.getStatusCode()) ));                
                } else {                
                    System.debug('-----2nd response'+response.getBody());
                    String htmlString = response.getBody();
                    if(htmlString != null && htmlString.length() > 0) {
                        String htmlFinalString = htmlString.substringBetween('<HTMLBody><![CDATA[',']]></HTMLBody>');  
                        system.debug('htmlFinalString  -->'+htmlFinalString ); 
                        if(htmlFinalString != null && htmlFinalString.length() > 0) {
                            attachList.add(createAttachment(htmlFinalString,ea.Id));
                            numFiles++;
                        }                        
                    }
                }
            }
        }        
        
        //status field update
        for(IBM_UBX__UBX_Email_Activity__c ea : lstEA) {
            if(ea.Status__c == 'InProgress'){
            
            eaStatuslist.add(ea);
                //ea.Status__c = 'Processed';
            }
        
        }
        //Update lstEA;
        
    }
    
    global void finish(Database.BatchableContext BC){       
        if(!attachList.isEmpty()){
        
            transient Blob zipBlob = createZipFiles(csvFile, mapActivities, attachList);
            //Blob zipBlob = createZipFiles(csvFile, mapActivities, attachList);
            if(!Test.isRunningTest()){
                if(sendZipFile(zipFile, wcaRec,zipBlob)){
                    Database.Insert(attachList, false);
                   /*             
                    Attachment attachment = new Attachment();
                    attachment.Body = zipBlob;
                    attachment.Name = zipFile;
                    attachment.ParentId = '0011x00000EB1JmAAL'; 
                    insert attachment;*/
                }
            }      
        }
        
        for(IBM_UBX__UBX_Email_Activity__c ea :eaStatuslist ) {
           
                ea.Status__c = 'Processed';
            }
        
        Database.Update(eaStatuslist, false);
              
        if(!lstErrors.isEmpty()){
            Database.Insert(lstErrors,false);
        }   
    }
    
    public static Attachment createAttachment(String htmlFinalString,String recordId){  
        Attachment attachment = new Attachment();
        attachment.Body = Blob.valueOf(htmlFinalString);
        attachment.Name = recordId+'.html';
        attachment.ParentId = recordId;
        attachment.ContentType = 'text/html';
        return attachment;
    }
    
    //Method to insert error details in ProcessTransaction__c object
    public static ProcessTransaction__c createErrorLog(String errorMsg, String StatusCode){
        ProcessTransaction__c rec = new ProcessTransaction__c();
        rec.Status_Code__c = StatusCode;
        rec.Process__c = 'Salesforce Marketing Automation';
        rec.Request_Details__c = 'https://api6.ibmmarketingcloud.com/XMLAPI';
        rec.Error_Message__c = errorMsg.length()>32767?errorMsg.subString(0,32767):errorMsg;
        
        return rec;
    }
    
    public static Map<Id, Boolean> checkAttachments(List<IBM_UBX__UBX_Email_Activity__c> lstEmailActivity){
        Map<Id, Boolean> mapAttachments = new Map<Id, Boolean>();
        for(IBM_UBX__UBX_Email_Activity__c activity : lstEmailActivity) mapAttachments.put(activity.Id, false);
        
        for(Attachment a : [Select Id, ParentId FROM Attachment WHERE ParentId IN :lstEmailActivity]){
            mapAttachments.put(a.ParentId, true);
        }
        
        return mapAttachments;   
    }
    
    //Create a new zip file and add cases.csv to it
    public static Blob createZipFiles(String csvFileName, Map<Id, IBM_UBX__UBX_Email_Activity__c> mapActivities, List<Attachment> lstAttachments) {       
        String delimeter = ';'; 
        Datetime dt = System.now();        
        String csvStr ='"Filename"' + delimeter + '"ContentType"' + delimeter + '"CreationDateTime"' 
            + delimeter + '"Dokument type"' + delimeter + '"Dokument variant"'
            + delimeter + '"Dokument navn"' + delimeter + '"Dokument kategori"'
            + delimeter + '"Dokument detaljer"' + delimeter + '"STAT DOCREFNO"'
            + delimeter + '"Kundenummer"' + delimeter + '"Kontonummer"'
            + delimeter + '"Mobil"'+ delimeter + '"Email"' 
            + delimeter + '"Ordrenummer"' + delimeter + '"Lid"' + delimeter + '"Afsendt dato"'
            + delimeter + '"Afsendt"' + delimeter + '"afsender system"' 
            + delimeter + '"seq nummer"\n';
        
        for(Attachment a : lstAttachments) {                
            IBM_UBX__UBX_Email_Activity__c activity = mapActivities.get(a.ParentId);
            String conId = activity.IBM_UBX__Contact__c;
            if(conId == null) continue;
            String messageId = activity.IBM_UBX__Message_ID__c;
            
            csvStr += '"' + a.Name + '"' + delimeter + '"text/html"' + delimeter + '"' + dt.format('YYYY-MM-dd hh:mm:ss')+'"' + delimeter + '"EMAIL"'
                + delimeter + '"' + conid + '"' + delimeter + '"IBM Unica Email Campaign"' + delimeter + '"Direct Mail"' + delimeter + '"' + messageId+'"'
                + delimeter + '""' + delimeter + '""' + delimeter + '""' + delimeter + '""' + delimeter + '""' + delimeter + '""' + delimeter
                + '""' + delimeter + '""' + delimeter + '""' + delimeter + '"Erhverv"' + delimeter + '""\n';           
        }
        
        String totalRecords = '"Total records:"' + delimeter + '"' + lstAttachments.size() + '"';
        
        String finalcsv = csvStr + totalRecords;
        system.debug('finalcsv--->'+finalcsv);
        Blob csvBlob = Blob.valueOf(finalcsv);
        
        Zippex zip = new Zippex();
        zip.addFile(csvFileName, csvBlob, null);
        for(Attachment a : lstAttachments){
            zip.addFile(a.name, a.body, null);
        }
        
        Blob zipBlob = zip.getZipArchive();
        
        system.debug('returning...createZipFiles.');
        return zipBlob;
        
    }
    
    public static Boolean sendZipFile(String zipFileName, MA_WCA_Integration__mdt wcaRec,Blob zipBlob) {
        String endPoint = String.format(wcaRec.JitterBit_Endpoint__c,new String[]{zipFileName});
        system.debug('endPoint ::::'+endPoint );
        
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endPoint);
        request.setMethod('POST');
        request.setHeader('Content-Type','text/csv');
        
        String myBase64String = EncodingUtil.base64Encode(zipBlob);
        request.setbody(myBase64String);
        system.debug('myBase64String ---?'+myBase64String );
        system.debug('body:::'+request.getBody()); 
        
        Http http = new Http();
        HttpResponse response = new  HttpResponse();
        response = http.send(request);
        system.debug('response::::'+response);
        system.debug('response.getStatus::::'+response.getStatus());
        system.debug('response.getbody::::'+response.getBody());
        
        if(response.getStatusCode() == 200 || response.getStatusCode() == 202) return true;
        
        return false;
    }
}