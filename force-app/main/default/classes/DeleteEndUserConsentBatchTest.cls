@IsTest
private class DeleteEndUserConsentBatchTest {
    @testSetup
    static void setupContract() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name = :Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{
                [SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id
        };
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);
        Id operatorRecTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Contract', 'Operator_Contract_Type');
        Account acc = new Account();
        try {
            System.runAs(testUsersList[0]) {
                system.debug(testUsersList[0]);
                // Create Account and Contact
                acc = TestDataUtil.createAccount(true);
                acc.Segment_Level2__c = 'KA';
                update acc;
                Contact con = TestDataUtil.createContact(true, acc.Id);

                // Create contract
                Contract contract = TestDataUtil.createContract(false, acc.Id);
                contract.CompanySignedId = testUsersList[0].Id;
                contract.CustomerSignedId = con.Id;
                contract.RecordtypeId = operatorRecTypeId;
                contract.MSC_Excluded__c = true;
                contract.StartDate = DateTime.now().date().addMonths(-2);
                contract.ContractTerm = 1;
                insert contract;

                // Create valid documents (file extension pdf)
                List<ContentVersion> validContentVersions = TestDataUtil.createContentVersions(true, 5, 'pdf');

                // Get latest content document, and create link to contract
                Map<Id, ContentDocument> validDocIds = new Map<Id, ContentDocument>([
                        SELECT Id
                        FROM ContentDocument
                        WHERE LatestPublishedVersionId IN :validContentVersions
                ]);
                Set<ID> validContentDocumentIds = validDocIds.keyset();
                List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
                for (Id validContentDocumentId : validContentDocumentIds) {
                    ContentDocumentLink cdl = TestDataUtil.createContentDocumentLink(false, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, contract.Id, validContentDocumentId);
                    contentDocumentLinks.add(cdl);
                }
                insert contentDocumentLinks;
            }
        } catch (Exception ex) {
            System.debug(ex);
        }

        System.runAs(new User(Id=UserInfo.getUserId())) {
            End_User_Consent__c euc = new End_User_Consent__c();
            euc.Account__c = acc.Id;
            euc.First_Name__c = 'Abby';
            euc.Last_name__c = 'Doug';
            euc.Email__c = 'abdo@acb.com';
            euc.Opt_In__c = true;
            insert euc ;
        }

    }

    @IsTest
    static void checkEnduserConsentDeletionTest() {
        List<User> testUsersList = [SELECT Id FROM User WHERE Profile.Name = :Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR AND Username LIKE 'standarduser@tdc.dk.erhverv%'];

        try {
            Contract contract = [SELECT Id FROM Contract LIMIT 1];
            System.runAs(testUsersList[0]) {
                // Execute
                Test.startTest();

                // We try updating the contract's Status to Active, with valid files attached
                contract.Status = 'Terminated';
                update contract;

                Contract cont = [Select Id, End_User_Consent_Deletion__c from Contract where ID = :contract.Id];

                System.assertEquals(cont.End_User_Consent_Deletion__c, true, 'Field not updated!');

                DeleteEndUserConsentBatch batch = new DeleteEndUserConsentBatch();
                Database.executeBatch(batch);

                Test.stopTest();

                Contract cont1 = [Select Id, End_User_Consent_Deletion__c from Contract where ID = :contract.Id];
                Assert.isFalse(cont1.End_User_Consent_Deletion__c, 'Field not updated!');
            }
        } catch (Exception ex) {
            System.debug(ex);
        }
    }


    @IsTest
    static void checkEnduserConsentDeletionScheduler() {
        Test.startTest();
        String CRON_EXP = '0 0 0 1 1 ? 2035';
        String jobId = System.schedule('testDeleteEndUserConsentScheduler', CRON_EXP, new DeleteEndUserConsentScheduler());
        CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
        Test.stopTest();
        Assert.areEqual(CRON_EXP, ct.CronExpression, 'should be the same');
    }

}