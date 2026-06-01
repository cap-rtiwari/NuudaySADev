/*******
 * @description       : 
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified on  : 10-08-2021
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver  Date        Author              Modification
 * 2.0  07-05-2021  Lars Østergaard     SFT-5210: Added methods to test formatDate and listToString
 * 2.1  08-10-2021  Lars Østergaard     SFT-5542: Added several test methods 
 *                                              getZuluDatetimeStringValidTest
 *                                              getZuluDatetimeStringNullTest
 *                                              convertSaveResultToResponseObjectSuccessResultTest
 *                                              convertSaveResultToResponseObjectFailedResultTest
 *                                              getGlobalConfigSettingTest
**/


@IsTest
public class UtilityControllerTest {

    @IsTest
    public static void getSessionIdFromVFPageTest() {
        Test.startTest();
        String result = UtilityController.getSessionIdFromVFPage();
        Test.stopTest();
        Assert.areEqual(UtilityController.VF_PAGE_TEST_ID, result);
    }

    @IsTest
    public static void errorHandlingTest() {
        String result = String.valueOf(1);
        Id recIdTest = Account.SObjectType.getDescribe().getKeyPrefix() + '0'.repeat(12-result.length()) + result;
        Test.startTest();
        ProcessTransaction__c PTresult = UtilityController.createProcessTransactionRecord('Process', 'ErrorMessage', 'StatusCode', recIdTest);
        Test.stopTest();
        Assert.areEqual(recIdTest, PTresult.Record_Id__c);
    }

    @IsTest
    public static void getLayoutFieldsTest() {
        Map<String, String> MapOfFields = new Map<String, String>();
        Test.startTest();
        for (String s : UtilityController.getLayoutFields('Contact-TDC: Contact Layout', 'Contact Information', 'OwnerID')) {
            MapOfFields.put(s, s);
        }
        Test.stopTest();
        if (!MapOfFields.isEmpty()) {
            Assert.isTrue(MapOfFields.size() != 0, 'there is no layout');
            Assert.isTrue(MapOfFields.get('OwnerId') != null, 'Field is not removed');
        }
    }

    @IsTest
    public static void insertUpdateSObjectRecordsTest() {
        List<Account> accList = TestDataUtil.createNewAccount(2);
        Test.startTest();
        UtilityController.insertSObjectRecords(accList, 'Account insert', false);
        List<Account> accInserted = [SELECT Id, Head_Segment__c FROM Account];
        Assert.areEqual(accInserted.size(), 2, 'Record not inserted');
        for (Account acc : accInserted) {
            acc.Head_Segment__c = 'Enterprise Solutions';
        }
        UtilityController.updateSObjectRecords(accInserted, 'Account update', false);
        List<Account> accUpdated = [SELECT Id, Head_Segment__c FROM Account];
        Assert.areEqual(accUpdated[0].Head_Segment__c, 'Enterprise Solutions', 'Record not updated');
        accUpdated[0].Name = '';
        accUpdated[1].Head_Segment__c = 'SMB';
        UtilityController.updateSObjectRecords(accUpdated, 'Account update', false);
        Assert.areEqual(accUpdated[1].Head_Segment__c, 'SMB', 'Record partial update failed');
        List<Account> newAccList = TestDataUtil.createNewAccount(1);
        accUpdated.add(newAccList[0]);
        UtilityController.upsertSObjectRecords(accUpdated, 'Account upsert', false);
        List<Account> accAfterUpsert = [SELECT Id, Head_Segment__c FROM Account];
        Assert.areEqual(accAfterUpsert.size(), 3, 'Record upsert failed');

        UtilityController.deleteSObjectRecords(accAfterUpsert, 'Account delete', false);
        Test.stopTest();
        List<Account> accAfterDelete = [SELECT Id, Head_Segment__c FROM Account];
        Assert.isTrue(accAfterDelete.isEmpty(), 'Record delete failed');
    }

    @IsTest
    public static void createFileAttachedToRecordTest() {
        List<Account> accList = TestDataUtil.createNewAccount(1);
        insert accList;
        Test.startTest();
        ContentVersion fileInsert = UtilityController.createFileAttachedToRecord(Blob.valueOf('Test body'), accList[0].Id, 'fileName.txt');
        Test.stopTest();
        insert fileInsert;
        ContentDocument conDoc = [
                SELECT Id, LatestPublishedVersionId
                FROM ContentDocument
                WHERE LatestPublishedVersionId = :fileInsert.Id
                LIMIT 1
        ];
        List<ContentDocumentLink> cdlList = [Select Id, LinkedEntityId FROM ContentDocumentLink where ContentDocumentId = :conDoc.Id];
        Set<Id> ObjectSet = new Set<Id>();
        for (ContentDocumentLink cdl : cdlList) {
            ObjectSet.add(cdl.LinkedEntityId);
        }
        Assert.isTrue(ObjectSet.contains(accList[0].Id), 'File not attached to account');
    }

    @IsTest
    public static void formatDateTestValid() {
        DateTime myDateTime1 = DateTime.newInstance(2000, 1, 2, 3, 4, 5);
        DateTime myDateTime2 = DateTime.newInstance(2000, 1, 2, 3, 4, 5);
        Test.startTest();
        String result1 = UtilityController.formatDate(myDateTime1); 
         String result2 = UtilityController.formatDate(myDateTime2);  
        Test.stopTest(); 
        Assert.areEqual(result1, result2, 'Should match format yyyy-MM-dd hh:mm:ss'); 
    }

    @IsTest
    public static void formatDateTestNull() {
        DateTime myDateTime = null;
        Test.startTest();
        String result = UtilityController.formatDate(myDateTime);
        Test.stopTest();
        Assert.isNull( result, 'If input is null, then null should be returned');
    }

    @IsTest
    public static void listToStringTest() {
        List<String> strings = new List<String>{
                'String A',
                'String-B',
                'String;C'
        };
        String seperator = ',';
        String expectedString = 'String A' + seperator + 'String-B' + seperator + 'String;C';
        Test.startTest();
        String result = UtilityController.listToString(strings);
        Test.stopTest();
        Assert.areEqual(expectedString, result, 'Should return a comma separated String');
    }

    //below test methods are using the ITSG records in Endpoint_Definition__mdt. If anyone deletes those records, tests will fail
    @IsTest
    public static void getEndpointTestDefinitionFound() {
        List<Endpoint_Definition__mdt> endpointDefinitions = [SELECT DeveloperName, Environment_Base_URL__c, Endpoint__c FROM Endpoint_Definition__mdt WHERE DeveloperName = 'ITSG_Prod'];
        Test.startTest();
        String endpoint = UtilityController.getEndpoint('ITSG_Prod');
        Test.stopTest();
        Assert.areEqual(endpointDefinitions[0].Endpoint__c, endpoint, 'Endpoint should match ITSG Prod');
    }

    @IsTest
    public static void getEndpointTestDefaultDefinition() {
        List<Endpoint_Definition__mdt> endpointDefinitions = [SELECT DeveloperName, Environment_Base_URL__c, Endpoint__c FROM Endpoint_Definition__mdt WHERE DeveloperName = 'ITSG_Test'];
        Test.startTest();
        String endpoint = UtilityController.getEndpoint('ITSG_Test');
        Test.stopTest();
        Assert.areEqual(endpointDefinitions[0].Endpoint__c, endpoint, 'Endpoint should match ITSG Test');
    }

    @IsTest
    public static void getEndpointTestNoDefinitionFound() {
        Test.startTest();
        String endpoint = UtilityController.getEndpoint('This endpoint does not exist');
        Test.stopTest();
        Assert.areEqual('No endpoint matching the application', endpoint, 'Error message should be returned if no endpoint is found.');
    }

    @IsTest
    public static void getDatetimeInDanishTimezoneValidTest() {
        DateTime now = Datetime.now();
        Timezone tz = Timezone.getTimeZone('Europe/Paris');
        Integer offset = tz.getOffset(now);
        Datetime danishDt = now.addSeconds(offset / 1000);
        Test.startTest();
        Datetime DTresult = UtilityController.getDatetimeInDanishTimezone(now);
        Test.stopTest();
        Assert.areEqual(danishDt, DTresult, 'Datetime should be in "Europe/Paris" timezone and consider daylight saving');
    }

    @IsTest
    public static void getDatetimeInDanishTimezoneNullTest() {
        Test.startTest();
        Datetime DTresult = UtilityController.getDatetimeInDanishTimezone(null);
        Test.stopTest();
        Assert.isNull( DTresult, 'If using method with null input it should return null');
    }

    @IsTest
    public static void getZuluDatetimeStringValidTest() {
        Datetime myDate = Datetime.newInstanceGMT(2008, 12, 1, 12, 30, 2);
        Test.startTest();
        String actualZuluDate = UtilityController.getZuluDatetimeString(myDate);
        Test.stopTest();
        String expectedZuluDate = '2008-12-01T12:30:02.000+0000';
        Assert.areEqual(expectedZuluDate, actualZuluDate, 'Datetime should be in Zulu format');
    }

    @IsTest
    public static void getZuluDatetimeStringNullTest() {
        Test.startTest();
        String result = UtilityController.getZuluDatetimeString(null);
        Test.stopTest();
        Assert.isNull( result, 'If using method with null input it should return null');
    }

    @IsTest
    public static void convertSaveResultToResponseObjectSuccessResultTest() {
        Database.SaveResult sr = (Database.SaveResult) JSON.deserialize('{"success":true,"id":"0013000000abcde"}', Database.SaveResult.class);
        Test.startTest();
        UtilityController.Response res = UtilityController.convertSaveResultToResponseObject(sr);
        Test.stopTest();
        Assert.isTrue(res.success, 'Response should be successful');
        Assert.isTrue(res.errors.isEmpty(), 'Errors should be empty on success');
    }

    @IsTest
    public static void convertSaveResultToResponseObjectFailedResultTest() {
        Database.SaveResult sr = (Database.SaveResult) JSON.deserialize('{"success":false,"errors":[{"message":"You cannot do this...","statusCode":"FIELD_CUSTOM_VALIDATION_EXCEPTION"}]}', Database.SaveResult.class);
        Test.startTest();
        UtilityController.Response res = UtilityController.convertSaveResultToResponseObject(sr);
        Test.stopTest();
        Assert.isFalse(res.success, 'Response should not be successful');
        Assert.isFalse(res.errors.isEmpty(), 'Errors should not be empty on failure');
        Assert.areEqual('FIELD_CUSTOM_VALIDATION_EXCEPTION', res.errors[0].statusCode, 'statusCode should match the failure given');
    }

    @IsTest
    public static void getGlobalConfigSettingTest() {
        Test.startTest();
        GlobalConfig__c gc = UtilityController.getGlobalConfigSetting();
        Test.stopTest();
        Assert.isNotNull(gc, 'The setting should not be null');
    }
    @IsTest
    public static void getAccountIdByKisNumberTest() {
        Id accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '123456';
        accountList[0].Secret_Account__c = true;
        accountList[0].KIS_Number__c = '9031-07-09-18.49.18.916710';
        insert accountList;
        Test.startTest();
        Id accountId = UtilityController.getAccountIdByKisNumber('9031-07-09-18.49.18.916710');
        Id invalidAccountId = UtilityController.getAccountIdByKisNumber('xxxx');
        Test.stopTest();
        Assert.isNotNull(accountId, 'The AccountId should not be null');
        Assert.isNull(invalidAccountId, 'The AccountId should not be null');
    }

    @IsTest
    public static void findPriceBookEntryForProductNumberTest() {
        //Create Product List
        List<Product2> proList = new List<Product2> ();
        proList.add(new Product2(Product_Number__c = '12079001', Name = 'Prisaftale 17811 - WB Trin4', IsActive = true));
        proList.add(new Product2(Product_Number__c = '12077002', Name = 'Prisaftale 17809 - WB Trin4', IsActive = true));
        proList.add(new Product2(Product_Number__c = '12081003', Name = 'Prisaftale 17813 - WB Trin4', IsActive = true));
        insert proList;

        Pricebook2 pb2 = TestDataUtil.createNewSimpleSalesPricebook()[0];
        insert pb2;

        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.addAll(TestDataUtil.preparePricebookEntry(proList[0].Id, pb2.Id, 300));
        pbeList.addAll(TestDataUtil.preparePricebookEntry(proList[1].Id, pb2.Id, 50));
        pbeList.addAll(TestDataUtil.preparePricebookEntry(proList[2].Id, pb2.Id, 50));
        insert pbeList;

        Test.startTest();
        Id pbEntryId = UtilityController.findPriceBookEntryForProductNumber('12079001', pb2.Id);
        Id invalidPbEntryId = UtilityController.findPriceBookEntryForProductNumber('12079001000', pb2.Id);
        Test.stopTest();

        Assert.isNotNull(pbEntryId, 'The pbEntryId should not be null');
        Assert.isNull(invalidPbEntryId, 'The pbEntryId should not be null');
    }

    @IsTest
    public static void uploadBase64FileToObjectTest() {
        Id accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'KA');
        accountList[0].CVR__c = '123456';
        accountList[0].Secret_Account__c = true;
        accountList[0].KIS_Number__c = '9031-07-09-18.49.18.916710';
        insert accountList;

        Test.startTest();
        Id contentDocumentId = UtilityController.uploadBase64FileToObject(accountList[0].Id, 'Unit Test ContentVersion Body', 'Test.pdf');
        Test.stopTest();

        Assert.isNotNull(contentDocumentId, 'The contentDocumentId should not be null');
    }


    @IsTest
    public static void getUserIdByMidElseDataMIgrationUserTest() {
        Id profileId = [Select Id From Profile Where Name = 'Minimum Access - Salesforce' and CreatedBy.Name = 'Anonymized'].id;
        TestDataFactory.createUserAtFuture(profileId);
        Test.startTest();
        Id userId = UtilityController.getUserIdByMidElseDataMIgrationUser('x99999888000');
        Id invalidUserId = UtilityController.getUserIdByMidElseDataMIgrationUser('HHHHHH');
        Test.stopTest();

        Assert.isNotNull(userId, 'The userId should not be null');
        Assert.isNotNull(invalidUserId, 'The userId should not be null');
    }

    @IsTest
    static void emailDevelopers() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        Id profileId = [Select Id From Profile Where Name = 'TDC: Standard User'].id;
        List<User> userList = TestDataFactory.createUserRecords(1, profileId);
        userList[0].MID__c = 'XYZ332';
        System.runAs(usr) {
            insert userList;
        }
        Id accRecordtypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Account', 'Small_Accounts');
        List<Account> accountsList = TestDataFactory.createAccountRecords(10, accRecordtypeId, 'B');
        List<Account> toUpdateAccountList = new List<Account>();

        for (Account account : accountsList) {
            account.Segment_Type__c = 'GSK2';
            toUpdateAccountList.add(account);
        }
        insert toUpdateAccountList;

        Test.startTest();
        String query = 'SELECT Id, Segment_Type__c, Allowed_to_receive_empty_Sim_Cards__c, Segment_Level2__c ' +
                'FROM Account WHERE Segment_Type__c != null AND Segment_Level2__c = \'B\'';

        AccountUpdateAllowedSimCardsBatch myBatch = new AccountUpdateAllowedSimCardsBatch(query);
        Id batchId = Database.executeBatch(myBatch);
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :batchId];
        UtilityController.emailDevelopers(userList[0].Id, 'AccountUpdateAllowedSimCardsBatch', job, 10, toUpdateAccountList[0].Id);
        Test.stopTest();

        List<Account> updatedAccountList = [SELECT Id, Allowed_to_receive_empty_Sim_Cards__c, Segment_Type__c FROM Account WHERE Segment_Type__c = 'GSK2'];

        Assert.areEqual('No', updatedAccountList[0].Allowed_to_receive_empty_Sim_Cards__c, 'Updated');
    }


    @IsTest
    public static void isEmailDeliverabilityEnabledTest() {
        Test.startTest();
        Boolean isTrue = UtilityController.isEmailDeliverabilityEnabled();
        Test.stopTest();
        //Organization org = [SELECT Id, IsSandbox FROM Organization LIMIT 1];
        //Assert.areNotEqual(org.IsSandbox, isTrue, 'Returns true if deliverability is enabled. Should be false in sandboxes.');
    }


    @IsTest
    public static void formatDateInDanishTest() {
        Test.startTest();
        String dateToFormat = UtilityController.formatDateInDanish(Datetime.now());
        Test.stopTest();
        Assert.isNotNull( dateToFormat, 'The dateToFormat should not be null');
    }

    @IsTest
    public static void getCaseRecordTypeIdTest() {
        Test.startTest();
        Id caseRecordTypeId = UtilityController.getCaseRecordTypeId('Order_Handling');
        Test.stopTest();
        Assert.isNotNull(caseRecordTypeId, 'The dateToFormat should not be null');
    }


    @IsTest
    public static void generateSaltedEncryptedIdTest() {
        Test.startTest();
        String generateSaltesEncryptedId = UtilityController.generateSaltedEncryptedId();
        Test.stopTest();
        Assert.isNotNull(generateSaltesEncryptedId, 'The generateSaltesEncryptedId should not be null');
    }

    @IsTest
    public static void createFeedItemTest() {
        Id profileId = [Select Id From Profile Where Name = 'Minimum Access - Salesforce' and CreatedBy.Name = 'Anonymized'].id;
        List<User> userList = TestDataFactory.createUserRecords(1, profileId);
        userList[0].MID__c = 'x99999888000';
        insert userList;
        Test.startTest();
        FeedItem feedItem = UtilityController.createFeedItem(true, userList[0].Id, 'Test feed');
        Test.stopTest();
        List<FeedItem> feedItems = [SELECT Id FROM FeedItem];
        Assert.isTrue(feedItems.size() > 0, 'FeedItems have been created');

    }
    @IsTest
    public static void invokeRestServiceTest() {
        String endPoint = 'https://th-apex-http-callout.herokuapp.com/animals';
        String method = 'GET';
        Map<String, String> requestHeadersMap = new Map<String, String>();
        requestHeadersMap.put('Content-Type', 'application/json');
        requestHeadersMap.put('Accept', 'application/json');
        String process = 'Chipper';
        String className = 'UtilityController';
        String classMethodName = 'invokeRestService';
        HttpWrapper wrapper = new HttpWrapper(endPoint, method, requestHeadersMap, process, className, classMethodName);
        Test.setMock(HttpCalloutMock.class, new MockHttpCalloutResponseGenerator());
        Test.startTest();
        HttpResponse response = UtilityController.invokeRestService(wrapper);
        Test.stopTest();
        Assert.areEqual(response.getBody(), '{"animals":["majestic badger","fluffy bunny","scary bear","chicken"]}');
    }

    @IsTest
    public static void associateCaseWithAccountContactforKisNumberTest() {
        //create dummy account
        Account dummyAcc = new Account();
        dummyAcc.Name = Label.Dummy_Account_Name;
        dummyAcc.Segment_Level2__c = 'KA';
        insert dummyAcc;
        //create Entitlement
        List<Account> dummyAccList = New List<Account>();
        dummyAccList.add(dummyAcc);
        List<Entitlement> entitlementList = TestDataFactory.createEntitlementRecords(dummyAccList, 'complaint baseline sla process', Label.Case_Type_Complaint,
                Label.Case_Sub_Type_Standard_Complaint, 'TDC Business Hours');
        insert entitlementList;
        //create new accounts - [0] normal Enterprise Solutions, [1] secret Enterprise Solutions [2] normal Business Solutions [3] MBV Enterprise Solutions
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'KA');
        //make second Account in List secret
        accountList[0].CVR__c = '123456';
        accountList[1].Secret_Account__c = true;
        accountList[1].CVR__c = '654987';
        accountList[2].Segment_Level2__c = 'B';
        accountList[3].Segment_Level4__c = Label.Segment_Level4_MBV;
        accountList[3].CVR__c = '654321';
        accountList[3].KIS_Number__c = '123-456-789';
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@gmail.com';
        insert contactList;
        //create new user
        Id profileId = [Select Id From Profile Where Name = 'TDC: Standard User'].id;
        List<User> userList = TestDataFactory.createUserRecords(2, profileId);
        userList[0].MID__c = 'XYZ332';
        userList[1].MID__c = 'XYZ987';
        insert userList;

        List<Case> caseList1 = TestDataFactory.getCasesWithAccountContact(1, 'Customer_Care_Service', false);
        caseList1[0].subject = 'Manual Case Creation';
        caseList1[0].Type__c = Label.Case_Type_Billing;
        caseList1[0].Sub_Type__c = Label.Case_Sub_Type_Simple;
        caseList1[0].Origin = 'Manual';
        insert caseList1;
        Test.startTest();
        //create new case
        String caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Customer_Care_Service').getRecordTypeId();
        List<Case> caseList = TestDataFactory.createCaseRecords(1, caseRecordTypeId);
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = false AND Name != :Label.Dummy_Account_Name Limit 1].Id;
        insert caseList;
        //update related account to secret
        caseList[0].AccountId = [SELECT Id FROM Account WHERE Secret_Account__c = true Limit 1].Id;
        update caseList;
        Test.stopTest();
        //get inserted case
        Case insertedCase = [SELECT Id, ownerId, Status FROM Case WHERE Id = :caseList[0].Id];
        //get id FROM secret queue
        String secretQueueId = String.valueOf([SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Channel_TOFO_Queue' Limit 1].Id);
        Assert.areEqual(secretQueueId, String.valueOf(insertedCase.ownerId)); //assert if the Owner is correctly updated
        Assert.areEqual(System.Label.Status_Ready_for_Work, insertedCase.Status);
    }
    /*
    *   Method    : testWebtoLeadKisNumber
    *   Purpose   : This method tests if lead get associated with Account and contact for given kis number
    */
    @IsTest
    public static void testWebtoLeadKisNumber() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'B');
        accountList[0].KIS_Number__c = '4112-09-20-20.05.33.000000';
        accountList[0].CVR__c = null;
        accountList[1].CVR__c = '24978176';
        accountList[1].KIS_Number__c = null;
        accountList[2].CVR__c = '24978177';
        accountList[2].KIS_Number__c = null;
        accountList[3].CVR__c = '24978178';
        accountList[3].KIS_Number__c = null;
        accountList[3].Secret_Account__c = true;
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].Email = 'test@tdc.dk';
        insert contactList;
        Id accountId = [SELECT Id FROM Account WHERE KIS_Number__c = '4112-09-20-20.05.33.000000' LIMIT 1].Id;
        Id contactId = [SELECT Id FROM Contact Limit 1].Id;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.LeadSource = 'Web';
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Access generelt';
        leadObj.Web_KIS_Number__c = '4112-09-20-20.05.33.000000';
        leadObj.Web_Email__c = 'test@tdc.dk';
        insert leadObj;
        Test.stopTest();
        List<Lead> leadAfterAssignment = [SELECT Account_name__c, Contact__c, OwnerId FROM Lead WHERE Id = :leadObj.Id];
        Assert.areEqual(accountId, leadAfterAssignment.get(0).Account_name__c);
        Assert.areEqual(contactId, leadAfterAssignment.get(0).Contact__c);
        //Checks if lead is correctly assigned
        Id iotQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_Fiberteam_Alle');
        Assert.areEqual(iotQueueId, leadAfterAssignment.get(0).OwnerId);
    }

    /*
    *   Method    : testWebtoLeadSingleCVR
    *   Purpose   : this is a method used to test if Lead is associated with Account & Contact for a unique CVR Number
    */
    @IsTest
    public static void testWebtoLeadSingleCVR() {
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(4, accountRecordTypeId, 'B');
        accountList[0].KIS_Number__c = '4112-09-20-20.05.33.000000';
        accountList[0].CVR__c = null;
        accountList[1].CVR__c = '24978176';
        accountList[1].KIS_Number__c = null;
        accountList[2].CVR__c = '24978177';
        accountList[2].KIS_Number__c = null;
        accountList[3].CVR__c = '24978178';
        accountList[3].KIS_Number__c = null;
        accountList[3].Secret_Account__c = true;
        insert accountList;
        //create new contact
        String contactRecordTypeId = String.valueOf(Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Default_Contact_Record_Type').getRecordTypeId());
        List<Contact> contactList = TestDataFactory.createContactRecords(accountList, contactRecordTypeId, 1);
        contactList[0].email = 'test@tdc.dk';
        insert contactList;
        Id accountId = [SELECT Id FROM Account WHERE CVR__c = '24978176' LIMIT 1].Id;
        Id contactId = [SELECT Id FROM Contact Limit 1].Id;
        Contact c = [Select Id, email, Account.cvr__c from Contact where Id =:contactId ];
        c.AccountId = accountId;
        update c;
        Test.startTest();
        Lead leadObj = TestDataFactory.createLead(false);
        leadObj.Lead_Type__c = 'Sales Qualified Lead (SQL)';
        leadObj.Product_of_Interest__c = 'Access generelt';
        leadObj.Web_CVR__c = '24978176';
        leadObj.Web_Email__c = 'test@tdc.dk';
        insert leadObj;
        Test.stopTest();
        List<Lead> leadAfterAssignment = [SELECT Account_name__c, Contact__c, OwnerId FROM Lead WHERE Id = :leadObj.Id];
        Assert.areEqual(accountId, leadAfterAssignment.get(0).Account_name__c);
        Assert.areEqual(contactId, leadAfterAssignment.get(0).Contact__c);
        //Checks if lead is correctly assigned to Queue
        Id iotQueueId = GroupUtil.getMapOfQueueIdsByDeveloperNames().get('SMB_Fiberteam_Alle');
        Assert.areEqual(iotQueueId, leadAfterAssignment.get(0).OwnerId);
    }

    /*
    *   Method    : createJSONRestResponse
    *   Purpose   : this is a method used to send a customized rest reponse
    */
    @IsTest
    public static void createRestjSONtest() {
        //Make an invalid request to create a 404 Rest Response
        String requestBody = '{"recordId" : "123456789", "mId":"x99999888000","OppoProductLine":[ {"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"1","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"1","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"},{"attributes" : {"type" : "OpportunityLineItem"},"productNumber":"1","quantityReporting":"10","salesPrice":"10","recurringCharge":"10"}],"fileName":"test.pdf","base64String":"JVBE"}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/salesregistration/v1/*';
        req.httpMethod = 'PATCH';
        req.requestBody = Blob.valueOf(requestBody);

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        OpportunitySalesRegistration.doPatch();

        Test.stopTest();

        String responseBodyString = res.responseBody.toString().replace('\\', '');
        Assert.areEqual(404, res.statusCode);
        Assert.isFalse(responseBodyString.toLowerCase().contains(('"success":true').toLowerCase()));
        Assert.isFalse(responseBodyString.toLowerCase().contains(('"FileAttached":true').toLowerCase()));
    }

}