/*****************************************************************
*   Author  :Accenture-Shravan Kumar Rachapalli
*   Date    :24/Jan/2019
*   Purpose :Test class for ContractTriggerHandler
*   Last Modified :Uday Kumar 03-Sep-2020
*   Modified: 22/06/2023 David Wiklund - Capgemini -- SFT-7688, SFT-7670
******************************************************************/
@IsTest
private class ContractTriggerHandlerTest {

    @IsTest
    static void testOnActivationCheckRelatedFilesForValidity_ContractActivationWithValidFiles_ExpectNoError() {
        // Prepare test data
        // Creating Sales User, which will be used on the contract's Company Signed ID field

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_TDC_SALES_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);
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
                insert contract;

                // Create Minimum spend commitment record.
                Minimum_Spend_Commitment__c msc = new Minimum_Spend_Commitment__c();
                msc.Contract__c = contract.Id;
                msc.Product_Group__c = 'Home Office Connections';
                msc.MSC_Year1__c = 100;
                msc.MSC_Year2__c = 200;
                msc.MSC_Year3__c = 300;
                insert msc;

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

                // Execute
                Test.startTest();
                Boolean isSuccess = true;
                String errorMessage = null;

                // We try updating the contract's Status to Active, with valid files attached

                contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                update contract;

                Test.stopTest();

                // We assert, that we can successfully insert contracts with valid files attached.
                System.assert(isSuccess);
                System.assertEquals(null, errorMessage);
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
    }

    @IsTest
    static void testOnActivationCheckRelatedFilesForValidity_ContractActivationWithInvalidFiles_ExpectError() {
        // Prepare test data
        // Creating Sales User, which will be used on the contract's Company Signed ID field

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_TDC_SALES_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);

        //   User salesUser = TestDataUtil.createUser(true, Dictionary.PROFILE_NAME_TDC_SALES_USER, null, null);
        try {
            System.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);
                Contact con = TestDataUtil.createContact(true, acc.Id);

                // Create contract
                Contract contract = TestDataUtil.createContract(false, acc.Id);
                contract.CompanySignedId = testUsersList[0].Id;
                contract.CustomerSignedId = con.Id;
                insert contract;

                // Create invalid documents (file extension jpeg)
                List<ContentVersion> validContentVersions = TestDataUtil.createContentVersions(true, 5, 'JPEG');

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

                // Execute
                Test.startTest();
                Boolean isSuccess = true;
                String errorMessage = null;

                // We try updating the contract's Status to Active, with valid files attached
                try {
                    contract.Status = Dictionary.CONTRACT_STATUS_ACTIVE;
                    update contract;
                } catch (Exception e) {
                    isSuccess = false;
                    errorMessage = e.getMessage();
                }
                Test.stopTest();

                // We assert, that we can successfully insert contracts with valid files attached.
                System.assert(!isSuccess);
                System.assert(errorMessage.contains(Label.ContractActivationError));
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
    }

    @IsTest
    static void testAfterDelete() {
        // Prepare test data
        Account acc = TestDataUtil.createAccount(true);
        Contract cont = TestDataUtil.createContract(true, acc.Id);

        // Execute
        Test.startTest();
        delete cont;
        Test.stopTest();

        // Assert
        System.assertEquals(0, [SELECT Id FROM Contract WHERE Id = :cont.Id].size());
    }

    @IsTest
    static void testAfterDeleteAndAfterUnDelete() {
        // Prepare test data
        Account acc = TestDataUtil.createAccount(true);
        Contract cont = TestDataUtil.createContract(true, acc.Id);

        // Execute
        Test.startTest();
        delete cont;
        undelete cont;
        Test.stopTest();

        // Assert
        System.assertEquals(1, [SELECT Id FROM Contract WHERE Id = :cont.Id].size());
    }

    @IsTest
    static void testBCMCaseCreationCancellationTermAutoTask() {

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);
        try {
            system.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);
                Contact con = TestDataUtil.createContact(true, acc.Id);

                Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);

                Opportunity opp1 = [Select Id, Opportunity_Number__c From Opportunity Where Id = :opp.Id LIMIT 1];

                // get the all Case recordtype 
                Map<String, Id> caseRecordtypeMap = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Case');

                Id BCMRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);
                Id BidIntelRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BID_INTELLIGENCE_HANDLING);

                // Create contract
                List<Contract> createActiveContracts = TestDataUtil.createActiveContract(acc.Id, opp1.Opportunity_Number__c, 'Home Office Connections');
                createActiveContracts[0].Main_Contract__c = 'No';
                createActiveContracts[0].Status = 'Expired';
                update createActiveContracts[0];

                List<Case> caseList = [
                        Select Id, Opportunity__r.Opportunity_Number__c
                        From Case
                        Where Opportunity__c = :opp1.Id
                ];
                if (!caseList.isEmpty()) {
                    system.assertEquals(caseList.size(), 1, 'BCM Case not created');
                }
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
    }

  
    @IsTest
    static void testBCMCaseCreationOffboardingForMainContract() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);

        try {
            system.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);
                acc.Segment_Level2__c = 'KA';
                update acc;
                Contact con = TestDataUtil.createContact(true, acc.Id);

                Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);

                Opportunity opp1 = [Select Id, Opportunity_Number__c From Opportunity Where Id = :opp.Id LIMIT 1];

                // get the all Case recordtype 
                Map<String, Id> caseRecordtypeMap = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Case');

                Id BCMRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);


                // Create contract rec
                List<Contract> createActiveContracts = TestDataUtil.createActiveContract(acc.Id, opp1.Opportunity_Number__c, 'Home Office Connections');
                createActiveContracts[0].Main_Contract__c = 'Yes';
                createActiveContracts[0].Status = 'Expired';
                createActiveContracts[0].Offboarding_letter_Suppressed__c = true ;
                createActiveContracts[0].Extension_Value__c = '12' ;
                update createActiveContracts[0];

                List<Case> caseList = [
                        Select Id, Opportunity__r.Opportunity_Number__c, Account.OwnerId
                        From Case
                        Where Opportunity__c = :opp1.Id AND RecordTypeId = :BCMRecordtype
                ];
                if (!caseList.isEmpty()) {
                    List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :caseList[0].Account.OwnerId];
                    system.assertEquals(caseList.size(), 1, 'BCM Case not created');
                    system.assertEquals(chatterpost.size(), 1, 'Chatter post not created');
                }
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
 
    }
    
    @IsTest
    static void testBCMCaseCreationOffboardingForSubContract() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);

        try {
            system.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);
                acc.Segment_Level2__c = 'KA';
                update acc;
                Contact con = TestDataUtil.createContact(true, acc.Id);

                Opportunity opp = TestDataUtil.createOpportunity(true, acc.Id);

                Opportunity opp1 = [Select Id, Opportunity_Number__c From Opportunity Where Id = :opp.Id LIMIT 1];

                // get the all Case recordtype
                Map<String, Id> caseRecordtypeMap = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Case');

                Id BCMRecordtype = caseRecordtypeMap.get(Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);


                // Create contract rec
                List<Contract> createActiveContracts = TestDataUtil.createActiveContract(acc.Id, opp1.Opportunity_Number__c, 'Home Office Connections');
                createActiveContracts[0].Main_Contract__c = 'No';
                createActiveContracts[0].Status = 'Expired';
                createActiveContracts[0].Offboarding_letter_Suppressed__c = true ;
                createActiveContracts[0].Extension_Value__c = '12' ;
                update createActiveContracts[0];

                List<Case> caseList = [
                        Select Id, Opportunity__r.Opportunity_Number__c, Account.OwnerId
                        From Case
                        Where Opportunity__c = :opp1.Id AND RecordTypeId = :BCMRecordtype
                ];
                if (!caseList.isEmpty()) {
                    List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :caseList[0].Account.OwnerId];
                    system.assertEquals(caseList.size(), 1, 'BCM Case not created');
                    system.assertEquals(chatterpost.size(), 1, 'Chatter post not created');
                }
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }

    }

    @IsTest
    static void testIndexRegulationProcess() {

        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_TDC_SALES_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_SALES_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);

        Account acc = TestDataUtil.createAccount(true);
        Contact con = TestDataUtil.createContact(true, acc.Id);

        Opportunity opp = TestDataUtil.createOpportunity(false, acc.Id, 'Default_Record_Type');
        opp.WOW_Categorization__c = 'Non-standard';
        insert opp;
        RecordType caseRecType = [
                Select Id
                from Recordtype
                where sObjectType = 'Case'
                And DeveloperName = :Dictionary.CASE_RECORDTYPE_BID_INTELLIGENCE_HANDLING
        ];
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecType.Id);
        caseList[0].Working_Area__c = 'Pricing';
        caseList[0].AccountId = acc.Id;
        caseList[0].Opportunity__c = opp.Id;
        caseList[0].Customer_s_Deadline__c = Date.today().adddays(2);
        caseList[0].Request_for_Termination_Binding_Terms__c = 'Freehold index adjustment on traffic and subscription';
        insert caseList[0];

        caseList[0].Status = 'Closed';
        caseList[0].Sign_off_acquired__c = 'Yes';
        caseList[0].Implementation_Required__c = 'Yes';
        update caseList[0];

        Opportunity oppOnCont = [Select Id, Opportunity_Number__c from Opportunity where Id = :opp.Id LIMIT 1];

        // Create contract
        Contract contract = TestDataUtil.createContract(false, acc.Id);
        contract.CompanySignedId = testUsersList[0].Id;
        contract.CustomerSignedId = con.Id;
        contract.SourceOpportunity__c = oppOnCont.Opportunity_Number__c;
        contract.Price_agreement__c = '12345';
        contract.Total_Contract_Value__c = 10000;
        contract.ContractTerm = 12;
        insert contract;

        contract.Price_agreement__c = '123456,33321';
        update contract;

        Contract contInserted = [Select Id, Exempted_from_Index_adjustments__c from Contract where Id = :contract.Id];

        system.assertEquals(contInserted.Exempted_from_Index_adjustments__c, 'Freehold index adjustment on traffic and subscription', 'Index regulation value not copied!');

    }

    @IsTest
    static void testOffboardingChatterPostWhenRenegotiationOpportunityMissing() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);


        try {
            system.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);

                // Create contract rec
                Contract createContract = TestDataUtil.createContract(false, acc.Id);
                createContract.MSC_Excluded__c = true;
                insert createContract;

                Test.startTest();
                createContract.Offboarding_letter_Suppressed__c = true;
                createContract.Reason_for_Suppressing_letter__c = 'Agreement under renegotiation';
                update createContract;
                Test.stopTest();

                List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :testUsersList[0].ManagerId];
                system.assertEquals(chatterpost.size(), 0, 'Chatter post should not be created');
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
    }

    @IsTest
    static void testOffboardingChatterPostWhenRenegotiationOpportunityPresent() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 2, profileId, permissionSetId);
        testUsersList[0].ManagerId = testUsersList[1].Id;
        update testUsersList[0];

        system.runAs(testUsersList[0]) {
            // Create Account and Contact
            Account acc = TestDataUtil.createAccount(true);

            // Create contract rec
            Contract createContract = TestDataUtil.createContract(false, acc.Id);
            createContract.MSC_Excluded__c = true;
            insert createContract;

            Opportunity opp = TestDataUtil.createOpportunity(false, acc.Id);
            opp.Type = 'Renegotiation';
            opp.Contract_Number__c = [
                    Select ContractNumber
                    From Contract
                    Where Id = :createContract.Id
                    Limit 1
            ].ContractNumber.replaceFirst('0*', '');
            insert opp;

            Test.startTest();
            createContract.Offboarding_letter_Suppressed__c = true;
            createContract.Reason_for_Suppressing_letter__c = 'Agreement under renegotiation';
            createContract.Opportunity_Contract_number__c = '';
            update createContract;
            Test.stopTest();

            List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :testUsersList[0].ManagerId];
            system.assertEquals(chatterpost.size(), 1, 'Chatter post should be created');
        }
    }

    @IsTest
    static void testOffboardingChatterPostWhenReplacementContractMissing() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);


        try {
            system.runAs(testUsersList[0]) {
                // Create Account and Contact
                Account acc = TestDataUtil.createAccount(true);

                // Create contract rec
                Contract createContract = TestDataUtil.createContract(false, acc.Id);
                createContract.MSC_Excluded__c = true;
                insert createContract;

                Test.startTest();
                createContract.Offboarding_letter_Suppressed__c = true;
                createContract.Reason_for_Suppressing_letter__c = 'Replaced by another agreement';
                update createContract;
                Test.stopTest();

                List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :testUsersList[0].ManagerId];
                system.assertEquals(chatterpost.size(), 0, 'Chatter post should not be created');
            }
        } catch (Exception e) {
            System.debug('Error' + e.getMessage());
        }
    }

    @IsTest
    static void testOffboardingChatterPostWhenReplacementContractPresent() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 2, profileId, permissionSetId);
        testUsersList[0].ManagerId = testUsersList[1].Id;
        update testUsersList[0];


        system.runAs(testUsersList[0]) {
            // Create Account and Contact
            Account acc = TestDataUtil.createAccount(true);

            // Create contract rec
            Contract createContract = TestDataUtil.createContract(false, acc.Id);
            createContract.MSC_Excluded__c = true;
            insert createContract;

            // Create replacement contract rec
            Contract replacementContract = TestDataUtil.createContract(false, acc.Id);
            replacementContract.MSC_Excluded__c = true;
            insert replacementContract;

            Opportunity opp = TestDataUtil.createOpportunity(false, acc.Id);
            opp.Type = 'Renegotiation';
            opp.Contract_Number__c = [
                    Select ContractNumber
                    From Contract
                    Where Id = :createContract.Id
                    Limit 1
            ].ContractNumber.replaceFirst('0*', '');
            opp.ContractId = replacementContract.Id;
            insert opp;

            Test.startTest();
            createContract.Offboarding_letter_Suppressed__c = true;
            createContract.Reason_for_Suppressing_letter__c = 'Replaced by another agreement';
            createContract.Opportunity_Contract_number__c = '';
            update createContract;
            Test.stopTest();

            List<FeedItem> chatterpost = [SELECT Body, Id FROM FeedItem where ParentId = :testUsersList[0].ManagerId];
            system.assertEquals(chatterpost.size(), 1, 'Chatter post should be created');
        }
    }

    @IsTest
    static void testframeworkAgreementContract() {
        //List<User> testUsersList = TestDataUtil.getUsers(1, null, Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR, 'Circumvent_Validation_Rules');
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_SYSTEM_ADMINISTRATOR].Id;
        List<Id> permissionSetId = new List<Id>{[SELECT Id FROM PermissionSet WHERE Name = 'Circumvent_Validation_Rules'].Id};
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, permissionSetId);


        system.runAs(testUsersList[0]) {
            // Create Account and Contact
            Account acc = TestDataUtil.createAccount(true);

            List<Recordtype> frameworkAgreementRecType = [Select id from Recordtype where sobjecttype = 'Contract' and DeveloperName = 'Framework_Agreement' limit 1];

            // Create framework agreement contract rec
            Contract createContract = TestDataUtil.createContract(false, acc.Id);
            createContract.RecordtypeId = frameworkAgreementRecType[0].Id;
            createContract.MSC_Excluded__c = true;
            createContract.Product_Groups__c = 'Home Office Connections';
            insert createContract;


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
                ContentDocumentLink cdl = TestDataUtil.createContentDocumentLink(false, Dictionary.CONTENT_DOCUMENT_LINK_SHARETYPE_VIEW, createContract.Id, validContentDocumentId);
                contentDocumentLinks.add(cdl);
            }
            insert contentDocumentLinks;

            createContract.status = 'Active';
            update createContract;

            // Create contract rec
            Contract createOpContract = TestDataUtil.createContract(false, acc.Id);
            createOpContract.Framework_Agreement__c = createContract.Id ;
            insert createOpContract;

            Contract contractUpdated = [Select Id, Product_Groups__c, MSC_Excluded__c from Contract where Id = :createOpContract.Id];

            system.assertEquals(createContract.Product_Groups__c, contractUpdated.Product_Groups__c, 'Terms not copied');
            system.assertEquals(createContract.MSC_Excluded__c, contractUpdated.MSC_Excluded__c, 'Terms not copied');

            createOpContract.Framework_Agreement__c = null ;
            update createOpContract;

            Contract frameworkRemoved = [Select Id, MSC_Excluded__c from Contract where Id = :createOpContract.Id];

            system.assertEquals(frameworkRemoved.MSC_Excluded__c, false, 'Terms not removed!');

        }
    }

    @IsTest
    static void testEvergreenContractForNoBindingQuote() {

        List<Account> accList = TestDataUtil.createNewAccount(1);
        Insert accList;
        List<Opportunity> oppList = TestDataUtil.createNewOpportunity(1);
        Insert oppList;
        List<String> noBindingCampaignsList = Label.QuoteCampaignNoBinding.split(',');
        Contact con = TestDataUtil.createContact(True, accList[0].id);
        List<SBQQ__Quote__c> quoteList = new List<SBQQ__Quote__c>();
        SBQQ__Quote__c quo = new SBQQ__Quote__c();
        quo.SBQQ__Primary__c = true;
        quo.SBQQ__Account__c = accList[0].id;
        quo.SBQQ__Opportunity2__c = oppList[0].id;
        quo.SBQQ__SubscriptionTerm__c = 12;
        quo.Contract_Startdate__c = System.today() + 1;
        quo.SBQQ__SalesRep__c = UserInfo.getUserId();
        quo.Customer_Signer__c = con.Id;
        quoteList.add(quo);
        if (!quoteList.isEmpty()) {
            Insert quoteList;
        }
        Price_Agreement__c pr = new Price_Agreement__c();
        pr.Name = noBindingCampaignsList[noBindingCampaignsList.size()-1];
        pr.Status__c = 'Active';
        pr.ShortDescription__c = 'ONE+';
        pr.Price_Agreement_Type__c = 'M';
        pr.Manual_upload__c = true;
        insert pr;

        quoteList[0].Campaign_Price_Agreement__c = pr.Id;
        update quoteList[0];

        List<Recordtype> operatorContractRecType = [Select id from Recordtype where sobjecttype = 'Contract' and DeveloperName = 'Operator_Contract_Type' limit 1];

        // Create framework agreement contract rec
        Contract createContract = TestDataUtil.createContract(false, accList[0].Id);
        createContract.RecordtypeId = operatorContractRecType[0].Id;
        createContract.MSC_Excluded__c = true;
        createContract.Product_Groups__c = 'Home Office Connections';
        createContract.SBQQ__Opportunity__c = oppList[0].Id;
        createContract.StartDate = Date.today();
        insert createContract;

        List<Contract> conList = [Select Id, Evergreen__c, Enddate, No_Binding__c from Contract where Id = :createContract.Id limit 1];
        system.assertEquals(conList[0].Evergreen__c, true, 'Contract not changed to Evergreen!');

    }

      @IsTest
    static void testEvergreenContractForNoBindingQuoteGroup() {
    
        List<Account> accList = TestDataUtil.createNewAccount(1);
        Insert accList;
        List<Opportunity> oppList = TestDataUtil.createNewOpportunity(1);
        Insert oppList;
        List<String> noBindingCampaignsList = Label.QuoteCampaignNoBinding.split(',');
        Contact con = TestDataUtil.createContact(True, accList[0].id);
        
        List<SBQQ__Quote__c> quoteList = new List<SBQQ__Quote__c>();
        SBQQ__Quote__c quo = new SBQQ__Quote__c();

        quo.SBQQ__Primary__c = true;
        quo.SBQQ__Account__c = accList[0].id;
        quo.SBQQ__Opportunity2__c = oppList[0].id;
        quo.SBQQ__SubscriptionTerm__c = 12;
        quo.Contract_Startdate__c = System.today() + 1;
        quo.SBQQ__SalesRep__c = UserInfo.getUserId();
        quo.Customer_Signer__c = con.Id;

        quoteList.add(quo);
        
        if (!quoteList.isEmpty()) {
                Insert quoteList;
        }

        System.debug('Quote: ' + quo.Id);
        //Group
        SBQQ__QuoteLineGroup__c newGroup = new SBQQ__QuoteLineGroup__c();
        newGroup.SBQQ__Quote__c = quo.Id;
        newGroup.Name = 'NoBinding Group';
        insert newGroup;
       

        Price_Agreement__c pr = new Price_Agreement__c();
        pr.Name = noBindingCampaignsList[noBindingCampaignsList.size()-1];
        pr.Status__c = 'Active';
        pr.ShortDescription__c = 'ONE+';
        pr.Price_Agreement_Type__c = 'M';
        pr.Manual_upload__c = true;
        insert pr;
        
        newGroup.Campaign_Price_Agreement__c = pr.Id;
        
        update newGroup;
        update quoteList[0];

        System.debug('Group: ' + newGroup.CampaignName__c);

        List<Recordtype> operatorContractRecType = [Select id from Recordtype where sobjecttype = 'Contract' and DeveloperName = 'Operator_Contract_Type' limit 1];

        // Create framework agreement contract rec
        Contract createContract = TestDataUtil.createContract(false, accList[0].Id);
        createContract.RecordtypeId = operatorContractRecType[0].Id;
        createContract.MSC_Excluded__c = true;
        createContract.Product_Groups__c = 'Home Office Connections';
        createContract.SBQQ__Opportunity__c = oppList[0].Id;
        createContract.StartDate = Date.today();
        insert createContract;

        List<Contract> conList = [Select Id, Evergreen__c, Enddate, No_Binding__c from Contract where Id = :createContract.Id limit 1];
        system.assertEquals(conList[0].No_Binding__c, true, 'NoBidning has been set on group level');

    }


    //SFT-7688
    @IsTest
    static void testBeforeInsertUpdatePriceAgreementValidationSuccess() {
        // Prepare test data
        Account acc = TestDataUtil.createAccount(true);
        Contract cont = TestDataUtil.createContract(false, acc.Id);
        cont.Price_agreement__c = '12345,123321';
        // Execute
        Test.startTest();
        insert cont;
        Assert.areEqual('12345,123321', [SELECT Id, Price_agreement__c FROM Contract WHERE Id = :cont.Id].Price_agreement__c);
        cont.Price_agreement__c = '654938,123,12343';
        update cont;
        Test.stopTest();
        // Assert
        Assert.areEqual('654938,123,12343', [SELECT Id, Price_agreement__c FROM Contract WHERE Id = :cont.Id].Price_agreement__c);
    }
    @IsTest
    static void testBeforeInsertPriceAgreementValidationSuccessNoAgreement() {
        // Prepare test data
        Account acc = TestDataUtil.createAccount(true);
        Contract cont = TestDataUtil.createContract(false, acc.Id);
        cont.Price_agreement__c = null;
        // Execute
        Test.startTest();
        insert cont;
        Test.stopTest();
        // Assert
        Assert.areEqual(1, [SELECT Id FROM Contract WHERE Id = :cont.Id].size());
    }
    @IsTest
    static void testBeforeInsertUpdatePriceAgreementValidationFail() {
        // Prepare test data
        String ErrorMessageBI = '';
        String ErrorMessageBU = '';
        Account acc = TestDataUtil.createAccount(true);
        Contract cont = TestDataUtil.createContract(false, acc.Id);
        cont.Price_agreement__c = '12345,12';
        // Execute
        Test.startTest();
        try {
            insert cont;
        } catch (DmlException ex) {
            ErrorMessageBI = ex.getDmlMessage(0);
        }
        cont.Price_agreement__c = null;
        insert cont;
        cont.Price_agreement__c = '12345678912,123456';
        try {
            update cont;
        } catch (DmlException ex) {
            ErrorMessageBU = ex.getDmlMessage(0);
        }
        Test.stopTest();
        // Assert
        Assert.areEqual(ErrorMessageBU, ErrorMessageBI); // Same method that sets error messages so should be same in both
        Assert.areEqual(Label.InvalidPriceAgreementValue, ErrorMessageBI); // Correct Error Message
    }
}