/*************************************************************************************************************
* @author David Wiklund, Capgemini
* @purpose: Testclass to cover CongaDocumentGenerationHandler
* @Created: 28 June 2023
* @Modified:
* @JIRA ref#: SFT-7691
***************************************************************************************************************/

@IsTest
private class CongaDocumentGenerationHandlerTest {

    @IsTest
    static void testReplaceSpecialCharactersForUrl() {
        // Test scenario for replaceSpecialCharactersForUrl method

        // Test input string with special characters
        String inputString = '%Test: "String"# (with spaces)+/';
        String resultEncode = EncodingUtil.urlEncode(inputString, 'UTF-8');
        System.debug('Result: ' + resultEncode);
        // Additional test cases
        // Test input string without any special characters
        String inputString2 = 'TestString';
        String resultEncode2 = EncodingUtil.urlEncode(inputString2, 'UTF-8');

        // Test input string with multiple occurrences of the same special character
        String inputString3 = '%/+:#-';
        String resultEncode3 = EncodingUtil.urlEncode(inputString3, 'UTF-8');
        System.debug('Result3: ' + resultEncode3);
        // Call the method being tested
        Test.startTest();
        String actualOutput = CongaDocumentGenerationHandler.replaceSpecialCharactersForUrl(inputString);
        String actualOutput2 = CongaDocumentGenerationHandler.replaceSpecialCharactersForUrl(inputString2);
        String actualOutput3 = CongaDocumentGenerationHandler.replaceSpecialCharactersForUrl(inputString3);
        Test.stopTest();

        // Verify the expected output
        Assert.areEqual(resultEncode, actualOutput, 'Strings should match');
        Assert.areEqual(resultEncode2, actualOutput2, 'Strings should match');
        Assert.areEqual(resultEncode3, actualOutput3, 'Strings should match');

    }

    @IsTest
    public static void testSendCustomNotification() {
        Opportunity opp = TestDataUtil.createOpportunity(true);
        // Create test recipients
        //List<User> testUsersList= TestDataUtil.getUsers(2,null,Dictionary.PROFILE_NAME_TDC_SALES_USER, null);

        Id profileId = [SELECT Id FROM Profile WHERE Name = :Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 2, profileId, null);

        Set<String> testRecipients = new Set<String>{
                testUsersList[0].Id,
                testUsersList[1].Id
        };

        // Create test custom notification type
        CustomNotificationType notificationType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Order_Document_Created'];

        // Call the method under test
        Test.startTest();
        String result = CongaDocumentGenerationHandler.sendCustomNotification(
                opp.Id,
                testRecipients,
                notificationType.Id,
                'Test Notification',
                'This is a test notification.'
        );
        Test.stopTest();

        // Perform assertions
        Assert.areEqual('success: Test Notification', result, 'success: [Title] - should be message');
    }

    @IsTest
    public static void testCreateCDLCVforCongaDocumentsNewVersion() {
        // Create test data
        Opportunity opp = TestDataUtil.createOpportunity(true);

        // Create test ContentVersion
        ContentVersion testContentVersion = new ContentVersion(
                Title = 'ContractExtensionDocument',
                PathOnClient = 'Test Document.pdf',
                VersionData = Blob.valueOf('Test Content Version Data'),
                ContentDocumentId = null // This will be populated later
        );
        insert testContentVersion;
        // Mimicking existing document on the record
        ContentVersion contentVersion_1 = new ContentVersion(
                Title = 'ContractExtensionDocument',
                PathOnClient = 'Test.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion_1;
        contentVersion_1 = [SELECT Id, ContentDocumentId, Title, PathOnClient, VersionData FROM ContentVersion WHERE Id = :contentVersion_1.Id];
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = contentVersion_1.ContentDocumentId;
        cdl.LinkedEntityId = opp.Id;
        cdl.ShareType = 'V';
        insert cdl;
        testContentVersion = [SELECT Id, ContentDocumentId, Title, PathOnClient, VersionData FROM ContentVersion WHERE Id = :testContentVersion.Id];
        // Map CVId2ObjectId
        Map<Id, Id> testCVId2ObjectId = new Map<Id, Id>();
        testCVId2ObjectId.put(testContentVersion.Id, opp.Id);

        // Call the method under test
        Test.startTest();
        CongaDocumentGenerationHandler.createCDLCVforCongaDocuments(testCVId2ObjectId, 'ContractExtensionDocument', true);
        Test.stopTest();

        // Retrieve created ContentDocumentLink and ContentVersion
        List<ContentDocumentLink> createdCDLs = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :opp.Id];
        List<ContentVersion> createdCVs = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :testContentVersion.Id];

        // Perform assertions
        Assert.areEqual(1, createdCDLs.size(), 'Expected 1 ContentDocumentLink to be created');
        Assert.areEqual(1, createdCVs.size(), 'Expected 1 ContentVersion to be created');
        ContentDocumentLink createdCDL = createdCDLs[0];
        ContentVersion createdCV = createdCVs[0];
        Assert.areEqual(contentVersion_1.ContentDocumentId, createdCDL.ContentDocumentId, 'ContentDocumentId should match');
        Assert.areEqual(opp.Id, createdCDL.LinkedEntityId, 'LinkedEntityId should match');
        Assert.areEqual(testContentVersion.Title, createdCV.Title, 'Title should match');
        Assert.areEqual(testContentVersion.PathOnClient, createdCV.PathOnClient, 'PathOnClient should match');
    }

    @IsTest
    public static void testCreateCDLCVforCongaDocumentsNewFile() {
        // Create test data
        Opportunity opp = TestDataUtil.createOpportunity(true);

        // Create test ContentVersion
        ContentVersion testContentVersion = new ContentVersion(
                Title = 'ContractExtensionDocumentNewFile',
                PathOnClient = 'Test Document.pdf',
                VersionData = Blob.valueOf('Test Content Version Data'),
                ContentDocumentId = null // This will be populated later
        );
        insert testContentVersion;
        testContentVersion = [SELECT Id, ContentDocumentId, Title, PathOnClient, VersionData FROM ContentVersion WHERE Id = :testContentVersion.Id];
        // Map CVId2ObjectId
        Map<Id, Id> testCVId2ObjectId = new Map<Id, Id>();
        testCVId2ObjectId.put(testContentVersion.Id, opp.Id);

        // Call the method under test
        Test.startTest();
        CongaDocumentGenerationHandler.createCDLCVforCongaDocuments(testCVId2ObjectId, 'ContractExtensionDocument', false);
        Test.stopTest();

        // Retrieve created ContentDocumentLink and ContentVersion
        List<ContentDocumentLink> createdCDLs = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :opp.Id];
        List<ContentVersion> createdCVs = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion];

        // Perform assertions
        Assert.areEqual(1, createdCDLs.size(), 'Expected 1 ContentDocumentLink to be created');
        Assert.areEqual(1, createdCVs.size(), 'Expected 1 ContentVersion to be created');
        ContentDocumentLink createdCDL = createdCDLs[0];
        ContentVersion createdCV = createdCVs[0];
        Assert.areEqual(testContentVersion.ContentDocumentId, createdCDL.ContentDocumentId, 'ContentDocumentId should match');
        Assert.areEqual(opp.Id, createdCDL.LinkedEntityId, 'LinkedEntityId should match');
        Assert.areEqual(testContentVersion.Title, createdCV.Title, 'Title should match');
        Assert.areEqual(testContentVersion.PathOnClient, createdCV.PathOnClient, 'PathOnClient should match');
    }

    @IsTest
    public static void testCreateCoreEndpoint() {
        // Call the method under test
        Test.startTest();
        String result = CongaDocumentGenerationHandler.createCoreEndpoint();
        Test.stopTest();

        // Perform assertions
        String expectedBaseUrl = System.Url.getSalesforceBaseUrl().toExternalForm();
        String expectedOrganizationId = UserInfo.getOrganizationId();
        String expectedServUrl = expectedBaseUrl + '/services/Soap/u/50.0/' + expectedOrganizationId;
        String expectedCoreEndpoint = 'https://composer.congamerge.com/composer8/index.html?sessionId=' + CongaDocumentGenerationHandler.SESSION_ID + '&serverUrl=' + EncodingUtil.urlEncode(expectedServUrl, 'UTF-8');

        Assert.areEqual(expectedCoreEndpoint, result, 'Core endpoint should match');
    }

    @IsTest
    public static void testHttpCalloutforDocumentGeneration() {
        // Create test data
        String testEndpoint = 'https://example.com';
        String testSessionId = CongaDocumentGenerationHandler.SESSION_ID;

        // Create a mock response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('Mock response body');

        // Create a mock callout class and response
        Test.setMock(HttpCalloutMock.class, new GenerateCongaDocumentMockTest());

        // Call the method under test
        Test.startTest();
        HttpResponse result = CongaDocumentGenerationHandler.httpCalloutforDocumentGeneration(testEndpoint, testSessionId);
        Test.stopTest();
        ContentVersion CVCreated = [SELECT Id FROM ContentVersion LIMIT 1];
        // Perform assertions
        System.assertEquals(200, result.getStatusCode(), 'Expected status code should match');
        System.assertEquals(CVCreated.Id, result.getBody(), 'Expected response body should match');
    }
}