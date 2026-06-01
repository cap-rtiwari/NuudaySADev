/*****************************************************************
*   Author  :David Wiklund
*   Date    :26/09/2023
*   Purpose :Testmethod for GDPR_CreateBuggerTableRecords
*
********************************************************************/

@IsTest
private class GDPR_CreateBufferTableRecordsTest {
    public static Integer NUM_RECORDS = 5;

    @TestSetup
    static void testSetup() {
        List<Account> accounts = TestDataUtil.createAccounts(false, NUM_RECORDS);
        for(Account acc : accounts) {
            acc.IsMasterDeleted__c = true;
        }
        insert accounts;
    }

    @isTest
    static void testNoRecordsToCreateFor() {
        // Get test data
        List<Account> accs = [SELECT Id FROM Account];
        Assert.areEqual(NUM_RECORDS, accs.size(), 'Should have '+NUM_RECORDS+' records created');
        List<GDPR_Buffer_Table__c> BTs = [SELECT Id FROM GDPR_Buffer_Table__c];
        Assert.areEqual(NUM_RECORDS, BTs.size(), 'Should have '+NUM_RECORDS+' records created');
        Test.startTest();
        // Call the invocable method
        List<String> objectApiNames = new List<String>{'Account'};
        List<GDPR_CreateBufferTableRecords.outputList> result = GDPR_CreateBufferTableRecords.getBufferTableUpdateCreateList(objectApiNames);
        Test.stopTest();

        // Verify the result
        Assert.isNull(result, 'No records should be returned because all are already in the GDPR_Buffer_Table__c');
    }

    @isTest
    static void testNoCustomMetadataRecordMatch() {
        // Get test data

        Test.startTest();
        // Call the invocable method
        List<String> objectApiNames = new List<String>{'RecordDoesNotExist'};
        List<GDPR_CreateBufferTableRecords.outputList> result = GDPR_CreateBufferTableRecords.getBufferTableUpdateCreateList(objectApiNames);
        Test.stopTest();

        // Verify the result
        Assert.isNull(result, 'No records should be returned because no metadata matches that objectName');
    }

    @isTest
    static void testOneRecordReturnedFor() {
        // Get test data
        List<Account> accs = [SELECT Id FROM Account];
        Assert.areEqual(NUM_RECORDS, accs.size(), 'Should have '+NUM_RECORDS+' records created');
        List<GDPR_Buffer_Table__c> BTs = [SELECT Id, Record_Id_18_digits__c FROM GDPR_Buffer_Table__c];
        Assert.areEqual(NUM_RECORDS, BTs.size(), 'Should have '+NUM_RECORDS+' records created');
        Id idToGetBufferTableFor = BTs[0].Record_Id_18_digits__c;
        delete BTs[0];

        Test.startTest();
        // Call the invocable method
        List<String> objectApiNames = new List<String>{'Account'};
        List<GDPR_CreateBufferTableRecords.outputList> result = GDPR_CreateBufferTableRecords.getBufferTableUpdateCreateList(objectApiNames);
        Test.stopTest();

        // Verify the result
        Assert.isNotNull(result, 'Should have records returned');
        List<GDPR_Buffer_Table__c> resultBufferTables = result[0].bufferTableRecords;
        Assert.areEqual(1, resultBufferTables.size());
        Assert.areEqual(idToGetBufferTableFor, resultBufferTables[0].Record_Id__c, 'Should have created buffer table record same as the deleted buffer table record');
    }

    @isTest
    static void testAllRecordReturnedFor() {
        // Get test data
        List<Account> accs = [SELECT Id FROM Account];
        Assert.areEqual(NUM_RECORDS, accs.size(), 'Should have '+NUM_RECORDS+' records created');
        List<GDPR_Buffer_Table__c> BTs = [SELECT Id, Record_Id_18_digits__c FROM GDPR_Buffer_Table__c];
        Assert.areEqual(NUM_RECORDS, BTs.size(), 'Should have '+NUM_RECORDS+' records created');
        delete BTs;

        Test.startTest();
        // Call the invocable method
        List<String> objectApiNames = new List<String>{'Account'};
        List<GDPR_CreateBufferTableRecords.outputList> result = GDPR_CreateBufferTableRecords.getBufferTableUpdateCreateList(objectApiNames);
        Test.stopTest();

        // Verify the result
        Assert.isNotNull(result, 'Should have records returned');
        List<GDPR_Buffer_Table__c> resultBufferTables = result[0].bufferTableRecords;
        Assert.areEqual(NUM_RECORDS, resultBufferTables.size());
    }
}