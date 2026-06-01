@IsTest
public class CDLNotificationHandlerTest {
    static Id quoteId;
    static Id contentDocumentId;


    @TestSetup
    public static void createData() {

        Profile p = [SELECT Id FROM Profile WHERE Name = 'TDC: Sales User'
            Limit 1
        ];
        List < User > myUser = TestDataFactory.createUserRecords(1, p.Id);
        Insert myUser;
        // Create Account by Testfactory
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');

        List < Account > createAccount = TestDataFactory.createAccountRecords(2, accRecordtypeId, 'B');
        insert createAccount;

        // Create Opportunity by Testfactory
        List < Opportunity > createoppys = TestDataFactory.createOpportunityRecords(2, createAccount[0].Id);
        insert createoppys;
        SBQQ__Quote__c quote = new SBQQ__Quote__c(
            SBQQ__Opportunity2__c = createoppys[0].Id,
            MSProductQuote__c = true
        );
        insert quote;

        SBQQ__Quote__c quote2 = new SBQQ__Quote__c(
            SBQQ__Opportunity2__c = createoppys[1].Id,
            MSProductQuote__c = false
        );
        insert quote2;


    }
    @IsTest
    static void testHandleMSProductsDocs() {
        Id q = [Select Id from SBQQ__Quote__c where MSProductQuote__c = true].Id;

        // Query existing CustomNotificationType (no insert!)
        CustomNotificationType type = [
            SELECT Id
            FROM CustomNotificationType
            WHERE DeveloperName = 'Standard_Desktop_And_Mobile_Custom_Notification'
            LIMIT 1
        ];

        // 4. Mock Label values (simulate via Custom Settings or hardcode in test)
        String title = System.Label.MsNotificationTitle;
        String body = System.Label.MsNotificationBody;
        String users = System.Label.MsNotificationUsers;

        // 5. Call the method
        Test.startTest();
        // Use reflection or make method public for testing
        CDLNotificationHandler.handleMSProductsDocs(new List < Id > {
            q
        });
        Test.stopTest();

    }

    @IsTest
    static void testHandle5GDocs() {
        Id qu = [Select Id from SBQQ__Quote__c where MSProductQuote__c = false].Id;
        User u = [Select Id from User where isActive = true limit 1];
        ContentVersion cv = new ContentVersion();
        String X5GAdvanceDoc = Label.X5GAdvanceServicesName;
        System.runAs(u) {
            cv.Title = X5GAdvanceDoc;
            cv.VersionData = Blob.valueOf('dummy pdf bytes');
            cv.PathOnClient = 'quote.pdf';
            insert cv;

            cv = [
                SELECT Id, ContentDocumentId, Title
                FROM ContentVersion
                WHERE Id =: cv.Id
            ];
        }


        CDLNotificationHandlerTest.quoteId = qu;
        CDLNotificationHandlerTest.contentDocumentId = cv.ContentDocumentId;

        // Make sure email template and OWEA exist
        getOrCreateEmailTemplateFor5G();
        getOrCreateOWEA();


        // Query existing CustomNotificationType (no insert!)
        Test.startTest();
        // Build input map: QuoteId -> ContentDocumentId
        Map < Id, Id > quoteDocMap = new Map < Id, Id > {
            CDLNotificationHandlerTest.quoteId => CDLNotificationHandlerTest.contentDocumentId
        };

        // Execute
        CDLNotificationHandler.handle5GAdvanceDocs(quoteDocMap);
        Test.stopTest();


    }

    // Utility: get or create a classic Email Template that can be used with Contact (TargetObjectId) + WhatId (Quote)
    private static Id getOrCreateEmailTemplateFor5G() {
        String devName = Label.X5gAdvanceEmailTemplate;
        EmailTemplate existing = [SELECT Id FROM EmailTemplate WHERE DeveloperName =: devName LIMIT 1];
        return existing.Id;

    }

    // Utility: ensure an Org-Wide Email Address exists for the Address in the label
    private static Id getOrCreateOWEA() {
        String owa = Label.Erhverv_Default_Email_Sender_Address;
        // Create a new OWEA (allowed in tests)
        OrgWideEmailAddress owea = [
            SELECT Id, Address
            FROM OrgWideEmailAddress
            WHERE Address =: owa
            LIMIT 1
        ];
        return owea.Id;
    }


}