/*********************************************************************************************
* Author     : Chaitali Mistry
* Date       : 24 June, 2025
* Purpose    : NPSW-17230 - SFT-8530, SFT-8707 Test class for batch class - BatchEmailArchiveToTask.
* Test Class : BatchEmailArchiveToTaskTest.
* Modification Logs : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
******************************************************************************************/
@isTest
private class BatchEmailArchiveToTaskTest {
    @TestSetup
    static void TestSetup() {
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List < Case > cases = TestDataFactory.createCaseRecords(5, caseRecordTypeId);
        list < Account > accts = new list < Account > ();
        accts = TestDataFactory.createAccountRecords(1, Schema.SObjectType.Account.RecordTypeInfosByName.get('Medium Accounts').RecordTypeId, 'KA');
        insert accts;
        Account a = new Account(Name = Label.Dummy_Account_Name, RecordTypeId = Schema.SObjectType.Account.RecordTypeInfosByName.get('Medium Accounts').RecordTypeId, Segment_Level2__c = 'KA');
        insert a;
        list < Contact > Conlist = new list < Contact > ();
        Conlist = TestDataFactory.createContactRecords(accts, Schema.SObjectType.Contact.RecordTypeInfosByName.get('Default Contact Record Type').RecordTypeId, 1);



        list < Entitlement > entitlements = TestDataFactory.createEntitlementRecords(accts,
            'Billing baseline SLA process',
            'Billing',
            'Simple',
            'TDC Business Hours');
        entitlements.addAll(TestDataFactory.createEntitlementRecords(accts,
            'Complaint baseline SLA process',
            'Billing',
            'Simple',
            'TDC Business Hours'));
        entitlements.addAll(TestDataFactory.createEntitlementRecords(accts,
            'Complaint baseline SLA process',
            'Complaint',
            '',
            'TDC Business Hours'));
        entitlements.addAll(TestDataFactory.createEntitlementRecords(new list < Account > {
                a
            },
            'Complaint baseline SLA process',
            'Complaint',
            '',
            'TDC Business Hours'));

        insert entitlements;
        // Step 1: Insert parent Cases


        Id accountId = [SELECT Id, Head_Segment__c FROM Account LIMIT 1].Id;
        for (Case c: cases) {
            c.contactid = Conlist[0].Id;
            c.accountId = accts[0].Id;
        }
        insert cases;

        // Step 2: Create ContentVersion for attachment
        ContentVersion cv = new ContentVersion(
            Title = 'BulkAttachment',
            PathOnClient = 'bulk.txt',
            VersionData = Blob.valueOf('bulk test content')
        );
        insert cv;
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id];
        Id docId = cv.ContentDocumentId;

        // Step 3: Prepare old date
        Integer retentionDays = Integer.valueOf(Label.EmailMessageRetentionDays);
        Date oldDate = Date.today().addDays(-retentionDays - 5);

        String tableHtml = '' +
            '<table border="1" cellpadding="5" cellspacing="0">' +
            '  <tr><th>Name</th><th>Email</th><th>Status</th></tr>' +
            '  <tr><td>John Doe</td><td>john@example.com</td><td>Open</td></tr>' +
            '  <tr><td>Jane Smith</td><td>jane@example.com</td><td>Closed</td></tr>' +
            '</table>';

        // Insert 10 EmailMessages (5 with attachments)
        List < EmailMessage > emailsToInsert = new List < EmailMessage > ();
        Integer caseIndex = 0;
        for (Integer i = 0; i < 10; i++) {
            emailsToInsert.add(new EmailMessage(
                Subject = 'Bulk Email ' + i,
                HtmlBody = '<html><body><p>Here is your data:</p>' + tableHtml + '</body></html>',
                TextBody = 'Row ' + i,
                FromAddress = 'sender' + i + '@example.com',
                ToAddress = 'recipient' + i + '@example.com',
                ParentId = cases[caseIndex].Id,
                CreatedDate = oldDate
            ));

            caseIndex++;
            if (caseIndex >= cases.size()) {
                caseIndex = 0;
            } // Reset after last
        }

        insert emailsToInsert;

        // Add attachments to first 5 emails
        List < ContentDocumentLink > docLinks = new List < ContentDocumentLink > ();
        for (Integer i = 0; i < 5; i++) {
            docLinks.add(new ContentDocumentLink(
                ContentDocumentId = docId,
                LinkedEntityId = emailsToInsert[i].Id,
                ShareType = 'V',
                Visibility = 'AllUsers'
            ));
        }
        insert docLinks;
    }

    @isTest
    static void TestBatch_withBulkEmails() {
        User u = [Select id, LastName from user where id =: UserInfo.getuserId()];

        List < EmailMessage > emailsInserted = [
            SELECT Id
            FROM EmailMessage
        ];
        // Run the batch job
        System.runAs(u) {
            Test.startTest();
            Database.executeBatch(new BatchEmailArchiveToTask(), 100);
            Test.stopTest();
        }

        // Verify Task creation
        List < Task > tasks = [
            SELECT Id, Subject, Related_Case__c
            FROM Task
            WHERE Type = 'Archived Email'
        ];
        System.assertEquals(10, tasks.size(), 'Expected 10 tasks from batch for 10 email messages');

        // Prepare Task and Email IDs
        List < Id > taskIds = new List < Id > ();
        for (Task t: tasks) {
            taskIds.add(t.Id);
        }

        List < Id > emailIds = new List < Id > ();
        for (EmailMessage em: emailsInserted) {
            emailIds.add(em.Id);
        }

        // Verify ContentDocument is linked to Tasks
        List < ContentDocumentLink > taskLinks = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN: taskIds
        ];
        System.assertEquals(5, taskLinks.size(), 'Expected 5 ContentDocumentLinks moved to tasks');

        // Ensure ContentDocumentLinks removed from EmailMessages
        List < ContentDocumentLink > emailLinks = [
            SELECT Id
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN: emailIds
        ];
        System.assertEquals(0, emailLinks.size(), 'Expected all email ContentDocumentLinks to be removed');

        List < EmailMessage > emails = [
            SELECT Id
            FROM EmailMessage
        ];
        System.assertEquals(0, emails.size(), 'All emails should be deleted');
    }
}