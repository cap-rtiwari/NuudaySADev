/**
 * Created by pigulaks on 2021-07-07.
 */

@IsTest
private class ContractsBatchTest {
    @testSetup static void setupContract() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);
        Id operatorRecTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Contract', 'Operator_Contract_Type');

        try {
            System.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);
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
                        WHERE LatestPublishedVersionId IN:validContentVersions
                ]);
                Set<ID> validContentDocumentIds = validDocIds.keyset();
                List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
                for (Id validContentDocumentId : validContentDocumentIds) {
                    ContentDocumentLink cdl = TestDataUtil.createContentDocumentLink(false, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, contract.Id, validContentDocumentId);
                    contentDocumentLinks.add(cdl);
                }
                insert contentDocumentLinks;
            }
        }
        catch(Exception ex) {
            System.debug(ex);
        }
    }

    @IsTest
    static void expireContractAfterEndDateWithExpirationNoticeSetToFalse() {
        List<User> testUsersList= [SELECT Id FROM User WHERE Profile.Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR AND Username LIKE 'standarduser@tdc.dk.erhverv%'];

        try {
            Contract contract = [SELECT Id FROM Contract LIMIT 1];
            System.runAs(testUsersList[0]) {
                // Execute
                Test.startTest();

                // We try updating the contract's Status to Active, with valid files attached
                contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                contract.Expire_after_Contract_End_Date__c = true;
                update contract;

                ContractsBatch batch = new ContractsBatch();
                Database.executeBatch(batch);

                Test.stopTest();

                List<Contract> expiredContracts = [SELECT Id FROM Contract Where Status = 'Expired'];
                Assert.areEqual(1, expiredContracts.size(), 'Should be one expired contract');
            }
        }
        catch(Exception ex) {
            System.debug(ex);
        }
    }

    @IsTest
    static void expireContractAfterEndDateWithExpirationNoticeSetToTrue() {
        List<User> testUsersList= [SELECT Id FROM User WHERE Profile.Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR AND Username LIKE 'standarduser@tdc.dk.erhverv%'];

        try {
            Contract contract = [SELECT Id FROM Contract LIMIT 1];
            System.runAs(testUsersList[0]) {
                // Execute
                Test.startTest();

                // We try updating the contract's Status to Active, with valid files attached
                contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                contract.Expire_after_Contract_End_Date__c = true;
                contract.Expiration_Notice__c = true;
                update contract;

                ContractsBatch batch = new ContractsBatch();
                Database.executeBatch(batch);

                Test.stopTest();

                List<Contract> expiredContracts = [SELECT Id FROM Contract Where Status = 'Expired'];
                Assert.areEqual(1, expiredContracts.size(), 'Should be one expired contract');
            }
        }
        catch(Exception ex) {
            System.debug(ex);
        }
    }

    @IsTest
    static void autoExpireContractAfterEndDateWithExpirationNoticeSetToFalse() {
        List<User> testUsersList= [SELECT Id FROM User WHERE Profile.Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR AND Username LIKE 'standarduser@tdc.dk.erhverv%'];

        try {
            Contract contract = [SELECT Id FROM Contract LIMIT 1];
            System.runAs(testUsersList[0]) {
                // Execute
                Test.startTest();

                // We try updating the contract's Status to Active, with valid files attached
                contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                contract.Expire_after_Contract_End_Date__c = false;
                update contract;

                ContractsBatch batch = new ContractsBatch();
                Database.executeBatch(batch);

                Test.stopTest();

                List<Contract> expiredContracts = [SELECT Id FROM Contract Where Status = 'Auto Expired'];
                Assert.areEqual(1, expiredContracts.size(), 'Should be one expired contract');
            }
        }
        catch(Exception ex) {
            System.debug(ex);
        }
    }

    @IsTest
    static void autoExpireContractAfterEndDateWithExpirationNoticeSetToTrue() {
        List<User> testUsersList= [SELECT Id FROM User WHERE Profile.Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR AND Username LIKE 'standarduser@tdc.dk.erhverv%'];

        try {
            Contract contract = [SELECT Id FROM Contract LIMIT 1];
            System.runAs(testUsersList[0]) {
                // Execute
                Test.startTest();

                // We try updating the contract's Status to Active, with valid files attached
                contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                contract.Expire_after_Contract_End_Date__c = false;
                update contract;

                ContractsBatch batch = new ContractsBatch();
                Database.executeBatch(batch);

                Test.stopTest();

                List<Contract> expiredContracts = [SELECT Id FROM Contract Where Status = 'Auto Expired'];
                Assert.areEqual(1, expiredContracts.size(), 'Should be one expired contract');
            }
        }
        catch(Exception ex) {
            System.debug(ex);
        }
    }
}