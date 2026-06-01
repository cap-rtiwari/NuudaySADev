/*************************************************************************************************************
* @author David Wiklund, Capgemini
* @purpose: Collects commonly used methods for callouts to Conga for document generation
* @Created: 28 June 2023
* @Modified:

* @JIRA ref#: SFT-7691

***************************************************************************************************************/

public with sharing class CongaDocumentGenerationHandler {
    public static String SESSION_ID = UserInfo.getSessionId();

    public static HttpResponse httpCalloutforDocumentGeneration(String endpoint, String sessionId) {
        System.debug('Inside httpCalloutforDocumentGeneration');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('GET');
        request.setTimeout(120000);    // conga recommends setting a long timeout for generation
        request.setEndpoint(endpoint);
        request.setHeader('Authorization', 'Bearer ' + sessionId);
        HttpResponse response = http.send(request);
        System.debug(response);
        System.debug(response.getBody());
        return response;
    }

    public static String createCoreEndpoint() {
        System.debug('Inside createCoreEndpoint');
        // Just to get some common clutter away from classes that uses this handler
        String CONGA_ENDPOINT = 'https://composer.congamerge.com/composer8/index.html?';
        String sessionId = CongaDocumentGenerationHandler.SESSION_ID;
        String servUrl = System.Url.getSalesforceBaseUrl().toExternalForm() + '/services/Soap/u/50.0/' + UserInfo.getOrganizationId();
        String coreEndpoint = CONGA_ENDPOINT + 'sessionId=' + sessionId + '&serverUrl=' + EncodingUtil.urlEncode(servUrl, 'UTF-8');
        return coreEndpoint;
    }

    public static void createCDLCVforCongaDocuments(Map<Id, Id> CVId2ObjectId, String title, Boolean createNewVersions) {
        System.debug('Inside createCDLCVforCongaDocuments');
        // Files have complicated relationships.
        // Since we only get ContentversionIds from callout to Conga we need to first get relevant data from those content versions
        Map<Id, ContentVersion> objectId2CVMap = new Map<Id, ContentVersion>();
        for (ContentVersion CV : [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id IN :CVId2ObjectId.keySet()]) {
            objectId2CVMap.put(CVId2ObjectId.get(CV.Id), CV);
        }
        Map<Id, Id> objectId2CDIdMap = new Map<Id, Id>();
        // Then check if there are any existing documents linked to the main record with the same title
        for (ContentDocumentLink CDL : [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId IN :objectId2CVMap.keySet() AND ContentDocument.Title LIKE :title]) {
            objectId2CDIdMap.put(CDL.LinkedEntityId, CDL.ContentDocumentId);
        }
        List<ContentVersion> CVs2Create = new List<ContentVersion>();
        List<ContentDocumentLink> CDLs2Create = new List<ContentDocumentLink>();
        for (Id objectId : objectId2CVMap.keySet()) {
            if (objectId2CDIdMap.containsKey(objectId) && createNewVersions) {
                System.debug('Inside New version create');
                // Setup as new version of existing document
                ContentVersion oldCV = objectId2CVMap.get(objectId);
                ContentVersion CV = new ContentVersion();
                // To be able to create as new version of existing document we use the ContentDocumentId that the CDL is looking at
                // Will be the same as the latest CV uses for that document but needs more SOQL to take from so works with CDL
                CV.ContentDocumentId = objectId2CDIdMap.get(objectId);
                CV.Title = oldCV.Title;
                CV.PathOnClient = oldCV.PathOnClient;
                CV.VersionData = oldCV.VersionData;
                CVs2Create.add(CV);
            }
            else {
                System.debug('Inside new CDL Create');
                // Create CDL if no previous version of this document exists for this record
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.ContentDocumentId = objectId2CVMap.get(objectId).ContentDocumentId;
                cdl.LinkedEntityId = objectId;
                cdl.ShareType = 'V';
                CDLs2Create.add(cdl);
            }
        }
        // Insert links and versions
        if (!CVs2Create.isEmpty()) UtilityController.insertSObjectRecords(CVs2Create, 'Connect conga document to object', false);
        //insert CVs2Create;
        if (!CDLs2Create.isEmpty()) UtilityController.insertSObjectRecords(CDLs2Create, 'Connect conga document to object', false);
        //insert CDLs2Create;
    }

    public static String sendCustomNotification(Id recordId, Set<String> recipients, Id notificationId, String title, String body) {
        System.debug('Inside sendCustomNotification');
        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        notification.setTitle(title);
        notification.setBody(body);
        notification.setNotificationTypeId(notificationId);
        notification.setTargetId(recordId);

        System.debug('Recipients notification: ' + recipients);
        try {
            notification.send(recipients);
            System.debug('Success');
            return 'success: '+title;
        } catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
            return e.getMessage();
        }
    }

    public static String replaceSpecialCharactersForUrl(String inputString) {
        //Better way to do this?
        // Need to clean up the filename of the records so they work in the url
        System.debug('inputString: '+inputString);
        String returnString = EncodingUtil.urlEncode(inputString, 'UTF-8');
        System.debug('returnString: '+returnString);
        return returnString;
    }
}