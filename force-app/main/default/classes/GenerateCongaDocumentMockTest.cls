/*
*	Author	:Abhilash P G
*	Date	:15/Nov/2021
*	Purpose	:SFT-5598 - Mock response generator for HTTP callout in class GenerateCongaDocumentCtrl
*/
@isTest
global class GenerateCongaDocumentMockTest implements HttpCalloutMock {

    global static String RESPONSE_BODY = 'default';
    global static String RESPONSE_STATUS = 'default';
    global static Integer RESPONSE_STATUS_CODE = 200;

    global HTTPResponse respond(HTTPRequest request) {
        ContentVersion contentVersion_1 = new ContentVersion(
            Title = 'ContractExtensionDocument',
            PathOnClient = 'Test.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion_1;
                
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        if(RESPONSE_BODY == 'default') {
            response.setBody(contentVersion_1.Id);
        } else {
            response.setBody(RESPONSE_BODY);
        }
        response.setStatusCode(RESPONSE_STATUS_CODE);
        if(RESPONSE_STATUS != 'default') {
            response.setStatus(RESPONSE_STATUS);
        }
        return response; 
    }
}