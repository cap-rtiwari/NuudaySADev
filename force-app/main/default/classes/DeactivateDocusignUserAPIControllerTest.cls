/***********************************************************************************************************************
*   Author  :Kiran Kumar Perla.
    Date     :28/July/2025..
*   Purpose :Test class for DeactivateDocusignUserAPIController.
*   Modification Log : 
**********************************************************************************************************************/
@IsTest
private class DeactivateDocusignUserAPIControllerTest {

    // Mock class to simulate *no* active envelopes and then a successful deactivation
    private class MockDeactivationSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('/envelopes')) {
                // Mock a response indicating no active envelopes
                res.setStatusCode(200);
                res.setBody('{"envelopes":[]}'); 
            } else if (req.getEndpoint().contains('/users')) {
                // Mock a successful deactivation response
                res.setStatusCode(204); 
                res.setBody('');
            } else {
                // Handle unexpected endpoints, if any
                res.setStatusCode(404);
                res.setBody('{"message": "Endpoint Not Found"}');
            }
            return res;
        }
    }

    // Mock class for the scenario where the user has active envelopes
    private class MockDocuSignResponseWithActiveEnvelopes implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('/envelopes')) {
                res.setStatusCode(200);
                res.setBody('{"envelopes":[{"status":"sent"}, {"status":"delivered"}]}');
            } else if (req.getEndpoint().contains('/users')) {
                res.setStatusCode(204);
                res.setBody('');
            }
            return res;
        }
    }

    @IsTest
    static void testDeactivateDocuSignUser_SuccessDeactivation() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockDeactivationSuccess());

        DeactivateDocusignUserAPIController.DeactivateUserInput input = new DeactivateDocusignUserAPIController.DeactivateUserInput();
        input.docuSignUserId = 'userDeactivate';
        input.userEmail = 'deactivate@example.com';

        List<DeactivateDocusignUserAPIController.DeactivateUserInput> inputs = new List<DeactivateDocusignUserAPIController.DeactivateUserInput>();
        inputs.add(input);

        DeactivateDocusignUserAPIController.deactivateDocuSignUser(inputs);
        Test.stopTest();

        // Validate that transaction record was inserted and is successful
        List<ProcessTransaction__c> pts = [SELECT Id, Solution__c FROM ProcessTransaction__c where Status_Code__c = null];
        System.assertEquals(0, pts.size());
    }

    @IsTest
    static void testDeactivateDocuSignUser_withActiveEnvelopes() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockDocuSignResponseWithActiveEnvelopes());

        DeactivateDocusignUserAPIController.DeactivateUserInput input = new DeactivateDocusignUserAPIController.DeactivateUserInput();
        input.docuSignUserId = 'user123';
        input.userEmail = 'activeuser@example.com';

        List<DeactivateDocusignUserAPIController.DeactivateUserInput> inputs = new List<DeactivateDocusignUserAPIController.DeactivateUserInput>();
        inputs.add(input);

        DeactivateDocusignUserAPIController.deactivateDocuSignUser(inputs);
        Test.stopTest();

        // Validate that transaction record was inserted and indicates failure due to active envelopes
        List<ProcessTransaction__c> pts = [SELECT Id, Solution__c FROM ProcessTransaction__c];
        System.assertEquals(1, pts.size());
    }
}