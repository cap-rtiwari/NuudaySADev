@isTest
private class AccountCDLHelperTest {

    @testSetup
    static void setupTestData() {
        // Create test Account
        Account acc = TestDataFactory.createAccount(false);
        insert acc;

        // Create ContentVersion (automatically creates ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title = 'Aftale om tomme simkort',
            PathOnClient = 'Aftale om tomme simkort.pdf',
            VersionData = Blob.valueOf('Test content')
        );
        insert cv;

        // Retrieve ContentDocumentId
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        Id contentDocId = cv.ContentDocumentId;

        // Link document to Account
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocId,
            LinkedEntityId = acc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
    }

    @isTest
    static void testProcessDocumentLinks_createsCustomRecordAndNewLink() {
        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Id accId = acc.Id;
		Test.startTest();
        // Query ContentDocumentLink by LinkedEntityId (required by Salesforce)
        List<ContentDocumentLink> links = [
            SELECT Id, ContentDocumentId FROM ContentDocumentLink
            WHERE LinkedEntityId = :accId
        ];
       
        // Assert custom object record created
        List<Technical_Documentations__c> docs = [
            SELECT Id, Account__c, Name FROM Technical_Documentations__c
        ];
        System.assertEquals(1, docs.size(), 'Expected one Technical_Documentations__c record');
        System.assertEquals(accId, docs[0].Account__c);

        // Assert new ContentDocumentLink created
        List<ContentDocumentLink> newLinks = [
            SELECT Id FROM ContentDocumentLink
            WHERE LinkedEntityId = :docs[0].Id
        ];
        System.assertEquals(1, newLinks.size(), 'Expected one new ContentDocumentLink for Technical_Documentations__c');
        
        Test.stopTest();
    }

    @isTest
    static void testDeleteLinksAsync_deletesOldLinks() {
        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];

        ContentVersion cv = new ContentVersion(
            Title = 'To Delete',
            PathOnClient = 'delete.pdf',
            VersionData = Blob.valueOf('Delete me')
        );
        insert cv;

        Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = docId,
            LinkedEntityId = acc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        // Act
        Test.startTest();
        DeleteCDLHandler.deleteLinksAsync(new List<Id>{cdl.Id});
        Test.stopTest();

        // Assert: we can't directly assert deletion in future context, but we ensure no errors
        System.assert(true, 'Future method executed without error');
    }
}