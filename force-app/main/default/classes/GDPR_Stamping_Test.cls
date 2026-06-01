/*
*   Author  :Accenture-Srinath Vallab
*   Date    :9/Mar/2018
*   Purpose :Test class to test the various possible scenarios of the GDPR implementation.
*/
@isTest
public class GDPR_Stamping_Test {


    @isTest static void testStamping1() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }

        Test.startTest();
        Out_Of_Office__c out = new Out_Of_Office__c(End_Date__c = system.today(), Start_Date__c = system.today().addDays(-1), OOO_Message__c = 'test message');
        insert out;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                out.Id
        });
        gStamping.execute(null);
        Test.stopTest();
        Out_Of_Office__c insertedOOO = [SELECT id, GDPR_Deletion_Date__c FROM Out_Of_Office__c WHERE Id = :out.Id];
        Assert.areEqual(System.today().addDays((Integer) gdprStamping_map.get('Out_Of_Office__c'.toLowerCase()).Retention_period_for_object__c), insertedOOO.GDPR_Deletion_Date__c);
    }

    @isTest static void testStamping2() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);

        Contact con = new Contact(lastName = 'Test Cont123', Phone = '90909090', MobilePhone = '9090909', email = 'test@gmail.com', inactive__c = false, accountId = acc.Id);
        insert con;
        GDPR_UnStamping gUnStamping = new GDPR_UnStamping(new List<Id>{
                acc.Id
        });
        gUnStamping.execute(null);
        Test.stopTest();
        Account insertedAccount = [SELECT id, GDPR_Deletion_Date__c FROM Account WHERE Id = :acc.Id];
        //Since contact inserted is not having deletion date, account's deletion date should be null
        Assert.isNull(insertedAccount.GDPR_Deletion_Date__c);
    }

    @IsTest
    static void testStamping3_ActiveAccountWithContactDeactivatedWithRelatedTasks() {
        // Prepare test data
        // Insert account
        Account acc = TestDataUtil.createAccount(false);
        acc.IsMasterDeleted__c = true;
        insert acc;

        // Insert contact and update it to be inactive
        Contact con = TestDataUtil.createContact(true, acc.Id);
        con.Inactive__c = true;
        update con;

        // Insert task
        Task t = TestDataUtil.createTask(true, null, con.Id);

        // Execute
        Test.startTest();
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                con.Id
        });
        gStamping.execute(null);
        Test.stopTest();

        // Assert
        // First we query the metadata records and place them in a map
        List<GDPR_Stamping__mdt> gdprStampingList = [SELECT Id, Object_Name__c, Retention_period_for_object__c FROM GDPR_Stamping__mdt];

        Map<String, GDPR_Stamping__mdt> gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c), gRec);
        }

        // We calculate the expected deletion date for the contact, since it is marked as inactive and should be deleted
        Decimal retentionPeriodInDaysTasks = gdprStamping_map.get('Task').Retention_period_for_object__c;
        Decimal retentionPeriodInDaysContacts = gdprStamping_map.get('Contact').Retention_period_for_object__c;
        Date expectedDeletionDateTask = System.today().addDays((Integer) retentionPeriodInDaysTasks);
        Date expectedDeletionDateContact = System.today().addDays((Integer) retentionPeriodInDaysContacts);

        // Then we query the actual values
        Task insertedTask = [SELECT Id, GDPR_Deletion_Date__c FROM Task WHERE Id = :t.Id];
        contact insertedContact = [SELECT Id, GDPR_Deletion_Date__c FROM Contact WHERE Id = :con.Id];

        // We expect that the task's deletion date is the same as the contacts
        system.assertEquals(expectedDeletionDateTask, insertedTask.GDPR_Deletion_Date__c);
        system.assertEquals(expectedDeletionDateContact, insertedContact.GDPR_Deletion_Date__c);
    }

    @IsTest
    static void testUnStamping1() {
        // Prepare test data
        // Insert account
        Account acc = TestDataUtil.createAccount(false);
        acc.IsMasterDeleted__c = true;
        insert acc;

        // Insert task
        Task t = TestDataUtil.createTask(true, acc.Id, null);

        // Execute
        Test.startTest();
        // First we stamp the account (so we know it has a deletion date, and the task has too)
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);

        // Then we mark is as not deleted
        acc.isMasterDeleted__c = false;
        update acc;

        // Then we stamp it again
        GDPR_UnStamping gStamping2 = new GDPR_UnStamping(new List<Id>{
                acc.Id
        });
        gStamping2.execute(null);
        Test.stopTest();

        // Assert
        // Since task has what id and what's gdpr deletion date is null, task's deletion date should be null
        Task insertedTask = [SELECT Id, GDPR_Deletion_Date__c FROM Task WHERE Id = :t.Id];
        System.assertEquals(null, insertedTask.GDPR_Deletion_Date__c);
    }

    @IsTest
    static void testUnStamping2() {

        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
                WHERE Object_name__c like 'Account'
        ];
        GDPR_Stamping__mdt gdprStampingRec = gdprStampingList[0];

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;
        Task t = new Task(whatId = acc.Id, Type = 'Call', Subject = 'Call', gdpr_deletion_date__c = system.today());
        insert t;
        GDPR_Util.removeDeletionDate_OnChildRecords(gdprStampingRec, new list<sObject>{
                acc
        });
        Test.stopTest();
    }

    @IsTest
    static void testGDPR_Batch_for_Deletion() {


        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, GDPR_Deletion_Date__c = System.today().addDays(-100), Segment_Level2__c = 'KA');
        insert acc;
        Test.startTest();
        update acc;

        List<GDPR_Batch_Config__mdt> gdprconfigList = [SELECT DeveloperName, Id, Minimum_Retention_Period_after_Modify__c FROM GDPR_Batch_Config__mdt LIMIT 1];

        //Scheduling GDPR_Schedule which deletes the records
        system.debug('acc::::::' + acc);
        Database.executeBatch(new GDPR_Batch(new list<String>{
                'account'
        }, 0));
        Test.stopTest();
        list<Account> accsInserted = [SELECT Id from Account where id = :acc.Id];
        system.debug('accsInserted:::' + accsInserted);
        //Since last modified date is today, account be deleted.
        try {
            if (gdprconfigList[0].Minimum_Retention_Period_after_Modify__c > 0) {
                system.assertEquals(true, !accsInserted.isEmpty());
            }
            else {
                system.assertEquals(true, accsInserted.isEmpty());
            }
        } catch (Exception e) {
            System.Debug('Contact admin');
        }
    }
    @isTest static void testGDPR_Batch_for_Deletion_WithGDPR_ConfigRecord() {

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        Opportunity opp = new Opportunity(name = 'Test 123', Duration__c = 12, closedate = system.today().addDays(-50), accountId = acc.Id, stageName = 'Lead', createddate = system.today().addDays(-50), lastModifiedDate = system.today().addDays(-50));
        insert opp;
        //Updating deletion dates to today so that GDPR_Schedule picks it
        opp.GDPR_Deletion_Date__c = System.today().addDays(-100);
        update opp;
        //Scheduling GDPR_Schedule which deletes the records
        system.debug('op::::::' + opp);
        GDPR_Batch bat = new GDPR_Batch(new list<String>{
                'opportunity'
        }, 0);
        //Database.executeBatch(bat);
        bat.execute(null, new list<Opportunity>{
                opp
        });
        Test.stopTest();
        list<Opportunity> oppsInserted = [SELECT Id from Opportunity where id = :opp.Id];
        system.assertEquals(oppsInserted == null || oppsInserted.isEmpty(), true);
    }
    @isTest static void testGDPR_Batch_for_Deletion_of_Files() {

        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Delete_Related_Files__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
                WHERE Object_name__c like 'Contract'
        ];
        GDPR_Stamping__mdt gdprStampingRec = gdprStampingList[0];

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        Contract Con = new Contract();
        Con.Name = 'TDCContracttest';
        Con.Main_Contract__c = 'Yes';
        Con.Status = 'Draft';
        Con.AccountId = acc.Id;
        Con.SubType__c = 'MCD';
        Con.StartDate = System.today();
        Con.ContractTerm = 12;
        Con.Extension_Option__c = '36';
        Con.Total_Contract_Value__c = 200000;
        Con.GDPR_Deletion_Date__c = System.today().addDays(-100);
        Con.GDPR_Exemption__c = false ;
        Con.LastModifiedDate = System.today().addDays(-100);
        Con.CreatedDate = System.today().addDays(-101);

        insert Con;

        ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

        //create ContentDocumentLink  record
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = Con.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
        //Scheduling GDPR_Schedule which deletes the records
        List<String> objectList = new list<String>();
        objectList.add('Contract');
        Database.executeBatch(new GDPR_Batch(objectList, 0));
        Test.stopTest();

    }
    @isTest static void testGDPR_Static_Schedular() {

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        //Scheduling GDPR_Schedule which deletes the records
        GDPR_Audit_Log__c glog = new GDPR_Audit_Log__c();
        glog.Record_Id__c = (String) acc.Id;
        glog.Object_Name__c = 'Account';
        glog.CreatedDate = system.today().addDays(-6000);

        Database.insert(new list<GDPR_Audit_Log__c>{
                glog
        }, false);
        system.debug('glog:::' + glog);
        Datetime dt = Datetime.now() + (0.00004);
        String sc = dt.format('s m H d M \'?\' yyyy');
        Id schedId = System.Schedule('GDPR_Static_schedular' + sc, sc, new GDPR_Static_schedular());

        //Database.executeBatch(new GDPR_Static_Batch(new list<String>{'GDPR_Audit_Log__c'},0));
        Test.stopTest();

    }
    @isTest static void testGDPR_Static_Batch() {

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        //Scheduling GDPR_Schedule which deletes the records
        GDPR_Audit_Log__c glog = new GDPR_Audit_Log__c();
        glog.Record_Id__c = (String) acc.Id;
        glog.Object_Name__c = 'Account';
        glog.CreatedDate = System.today().addDays(-1000);
        system.debug('glog:::' + glog);
        Database.insert(new list<GDPR_Audit_Log__c>{
                glog
        }, false);
        GDPR_Static_Batch bat = new GDPR_Static_Batch(new list<String>{
                'GDPR_Audit_Log__c'
        }, 0);
        Database.executeBatch(bat);

        bat.execute(null, new list<GDPR_Audit_Log__c>{
                glog
        });
        Test.stopTest();
        list<GDPR_Audit_Log__c> auditRecsInserted = [SELECT Id from GDPR_Audit_Log__c where id = :glog.Id];
        system.assertEquals(auditRecsInserted == null || auditRecsInserted.isEmpty(), true);
    }
    //Verifying negative scenario by passing order which doesn't have GDPR Stamping record.
    @isTest static void testGDPR_Static_Batch_NegativeTesting() {
        Test.startTest();
        GDPR_Static_Batch bat = new GDPR_Static_Batch(new list<String>{
                'Order'
        }, 0);
        ID batchprocessid = Database.executeBatch(bat);
        Test.stopTest();
        list<ProcessTransaction__c> plist = [SELECT Id FROM ProcessTransaction__c];
        system.assertEquals(1, plist.size());
    }
    @isTest static void testGDPR_Schedule() {

        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User usr = new User(LastName = 'Test User _GDPR_Stamping_Test',
                FirstName = 'JASON',
                Alias = 'jliv',
                Email = 'GDPR_Stamping_Test@example.com',
                Username = 'GDPR_Stamping_Test@example.com',
                ProfileId = profileId.id,
                TimeZoneSidKey = 'GMT',
                LanguageLocaleKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LocaleSidKey = 'en_US',
                Mid__c = 'test100'
        );
        insert usr;

        Test.startTest();
        //Updating anonymization date to older date so that GDPR_Schedule picks it
        usr.GDPR_Anonymization_Date__c = System.today().addDays(-100);
        update usr;

        system.debug('user::::' + usr);
        Database.executeBatch(new GDPR_Batch(new list<String>{
                'user'
        }, 0));
        //Scheduling GDPR_Schedule which deletes the records
        Datetime dt = Datetime.now() + (0.00004);
        String sc = dt.format('s m H d M \'?\' yyyy');
        Id schedId = System.Schedule('GDPR_Schedule' + sc, sc, new GDPR_Schedule());
        Test.stopTest();

    }
    @isTest static void testGDPR_Batch_for_Anonymize() {
        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User usr = new User(LastName = 'Test User _GDPR_Stamping_Test',
                FirstName = 'JASON',
                Alias = 'jliv',
                Email = 'GDPR_Stamping_Test@example.com',
                Username = 'GDPR_Stamping_Test@example.com',
                ProfileId = profileId.id,
                TimeZoneSidKey = 'GMT',
                LanguageLocaleKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LocaleSidKey = 'en_US',
                Mid__c = 'test101'
        );
        insert usr;
        Test.startTest();
        //Updating anonymization date to older date so that GDPR_Schedule picks it
        usr.GDPR_Anonymization_Date__c = System.today().addDays(-100);
        update usr;
        system.debug('user::::' + usr);
        Database.executeBatch(new GDPR_Batch(new list<String>{
                'user'
        }, 0));
        Test.stopTest();
        list<User> ulist = [SELECT Id, lastname FROM User where Id = :usr.Id];
        system.assertEquals(true, ulist[0].lastname != usr.lastname);
    }

    @isTest static void testAnonymization() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);
        Test.startTest();
        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User usr = new User(LastName = 'Test User _GDPR_Stamping_Test',
                FirstName = 'JASON',
                Alias = 'jliv',
                Email = 'GDPR_Stamping_Test@example.com',
                Username = 'GDPR_Stamping_Test@example.com',
                ProfileId = profileId.id,
                TimeZoneSidKey = 'GMT',
                LanguageLocaleKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LocaleSidKey = 'en_US',
                Mid__c = 'test102'
        );
        insert usr;
        usr.IsActive = false;
        update usr;

        Database.executeBatch(new GDPR_Batch(new list<String>{
                'user'
        }, 0));
        Test.stopTest();
        User insertedUser = [SELECT id, GDPR_Anonymization_Date__c, GDPR_Anonymized__c FROM User WHERE Id = :usr.Id];
        system.debug('GDPR_Anonymization_Date__c: ' + insertedUser);
        Date expectedDate = System.today().addDays((Integer) gdprStamping_map.get('user').Retention_Before_Anonymization__c);
        system.debug('expectedDate***' + expectedDate);
        system.debug('insertedUser.GDPR_Anonymization_Date__c::' + insertedUser.GDPR_Anonymization_Date__c);

        Assert.areEqual(insertedUser.GDPR_Anonymization_Date__c, expectedDate);
    }

    @isTest static void testAnonymization2() {
        Test.startTest();
        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        User usr = new User(LastName = 'Test User _GDPR_Stamping_Test',
                FirstName = 'JASON',
                Alias = 'jliv',
                Email = 'GDPR_Stamping_Test@example.com',
                Username = 'GDPR_Stamping_Test@example.com',
                ProfileId = profileId.id,
                TimeZoneSidKey = 'GMT',
                LanguageLocaleKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LocaleSidKey = 'en_US',
                Mid__c = 'test103'
        );
        insert usr;
        usr.IsActive = false;
        update usr;
        usr.IsActive = true;
        update usr;

        Test.stopTest();
        User insertedUser = [SELECT id, GDPR_Anonymization_Date__c FROM User WHERE Id = :usr.Id];
        //Since the user is active again, the deletion date should be null.
        system.assertEquals(insertedUser.GDPR_Anonymization_Date__c, null);
    }
    @isTest static void test_GDPRAuditLogInsertion_Retention() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);

        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;

        Opportunity opp = new Opportunity(name = 'Test 123', Duration__c = 12, closedate = system.today().addDays(-50), accountId = acc.Id, stageName = 'Lead');
        insert opp;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                opp.Id
        });
        gStamping.execute(null);
        Test.startTest();
        system.debug('opp:::::before batch::' + opp);
        Database.executeBatch(new GDPR_Batch(new list<String>{
                'opportunity'
        }, 0));
        Test.stopTest();

        //Account insertedAccount= [SELECT id,GDPR_Deletion_Date__c FROM Account WHERE Id = :acc.Id];
        //system.debug('***insertedAccount.GDPR_Deletion_Date__c:::'+insertedAccount.GDPR_Deletion_Date__c);
        //system.debug('***'+System.today().addDays((Integer)gdprStamping_map.get('account').Retention_period_for_object__c));
        //system.assertEquals(insertedAccount.GDPR_Deletion_Date__c, System.today().addDays((Integer)gdprStamping_map.get('account').Retention_period_for_object__c));


    }

    @isTest static void test_manualOpportunityDelete() {
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;
        Opportunity opp = new Opportunity(name = 'Test 123', Duration__c = 12, closedate = system.today().addDays(-50), accountId = acc.Id, stageName = 'Lead');
        insert opp;
        delete [select id from entitlement where accountid = :acc.id];
        Test.startTest();
        delete opp;
        undelete opp;
        delete acc;
        undelete acc;
        Test.stopTest();
    }
    @isTest static void test_caseTrigger() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;

        Contact con = new Contact(lastName = 'Test Cont123', Phone = '90909090', MobilePhone = '9090909', email = 'test@gmail.com', inactive__c = false, accountId = acc.Id);
        insert con;
        Case c = new Case(AccountId = acc.Id, ContactId = con.Id, Order_Handling_Pool2__c = 'Billing Fastnet', Administartive_Task__c = true, Subject = 'Test Subject', Description = 'Test Description');
        insert c;
        delete c;
        delete con;

        //Accoutn stamping
        GDPR_Stamping gStamping1 = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping1.execute(null);

        //Contact unstamping
        GDPR_UnStamping gStamping2 = new GDPR_UnStamping(new List<Id>{
                con.Id
        });
        gStamping2.execute(null);

        //Case stamping
        GDPR_Stamping gStamping3 = new GDPR_Stamping(new List<Id>{
                c.Id
        });
        gStamping3.execute(null);

        //Account unstamping
        GDPR_UnStamping gStamping4 = new GDPR_UnStamping(new List<Id>{
                acc.Id
        });
        gStamping4.execute(null);

        //Accoutn stamping
        GDPR_Stamping gStamping5 = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping5.execute(null);

        Test.stopTest();
        Account insertedAccount = [SELECT id, GDPR_Deletion_Date__c FROM Account WHERE Id = :acc.Id];
        system.debug('***insertedAccount.GDPR_Deletion_Date__c:::' + insertedAccount.GDPR_Deletion_Date__c);
        system.debug('***' + System.today().addDays((Integer) gdprStamping_map.get('account').Retention_period_for_object__c));
        system.assertEquals(insertedAccount.GDPR_Deletion_Date__c, System.today().addDays((Integer) gdprStamping_map.get('account').Retention_period_for_object__c));
    }

    @isTest
    static void test_GDPR_Buffer_Scheduler() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);
        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;
        Datetime dt = Datetime.now() + (0.00004);
        String sc = dt.format('s m H d M \'?\' yyyy');
        Id schedId = System.Schedule('test_GDPR_Buffer_Scheduler' + sc, sc, new GDPR_Buffer_Scheduler());
        //GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{acc.Id});
        //gStamping.execute(null);
        Test.stopTest();

        /*Account insertedAccount= [SELECT id,GDPR_Deletion_Date__c FROM Account WHERE Id = :acc.Id];
        system.debug('***insertedAccount.GDPR_Deletion_Date__c:::'+insertedAccount.GDPR_Deletion_Date__c);
        system.debug('***'+System.today().addDays((Integer)gdprStamping_map.get('account').Retention_period_for_object__c));
        system.assertEquals(insertedAccount.GDPR_Deletion_Date__c, System.today().addDays((Integer)gdprStamping_map.get('account').Retention_period_for_object__c));
        */

    }
    @isTest
    static void test_GDPR_Buffer_Scheduler2() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);
        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;

        //Datetime dt = Datetime.now()+ (0.00004);
        //String sc = dt.format('s m H d M \'?\' yyyy');
        //Id schedId = System.Schedule('test_GDPR_Buffer_Scheduler'+ sc,sc,new GDPR_Buffer_Scheduler());

        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);
        Test.stopTest();
        Account insertedAccount = [SELECT id, GDPR_Deletion_Date__c FROM Account WHERE Id = :acc.Id];
        system.debug('***insertedAccount.GDPR_Deletion_Date__c:::' + insertedAccount.GDPR_Deletion_Date__c);
        system.debug('***' + System.today().addDays((Integer) gdprStamping_map.get('account').Retention_period_for_object__c));
        system.assertEquals(insertedAccount.GDPR_Deletion_Date__c, System.today().addDays((Integer) gdprStamping_map.get('account').Retention_period_for_object__c));
    }

    @isTest
    static void test_GDPR_Buffer_SchedulerforActivities() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);
        Test.startTest();

        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = true, Segment_Level2__c = 'KA');
        insert acc;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);
        //Contact con = new Contact(lastName='Test Cont123',Phone='90909090',MobilePhone='9090909',email='test@gmail.com',inactive__c=false,accountId=acc.Id);
        //insert con;
        Task t = new Task(whatId = acc.Id, Type = 'Call', Subject = 'Call');
        insert t;

        /*Datetime dt = Datetime.now()+ (0.00004);
        String sc = dt.format('s m H d M \'?\' yyyy');
        Id schedId = System.Schedule('test_GDPR_Buffer_Scheduler'+ sc,sc,new GDPR_Buffer_Scheduler());*/

        GDPR_Stamping_Activities.populateStampingDates_Activities(new list<Id>{
                t.Id
        });

        /*
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{acc.Id});
        gStamping.execute(null);*/

        Test.stopTest();
        Task insertedTask = [SELECT id, GDPR_Deletion_Date__c FROM Task WHERE Id = :t.Id];
        Date expectedDeletionDate = System.today().addDays((Integer) gdprStamping_map.get('account').Retention_period_for_object__c);
        system.debug('expectedDeletionDate***' + expectedDeletionDate);
        system.debug('insertedTask.GDPR_Deletion_Date__c::' + insertedTask.GDPR_Deletion_Date__c);
        //Since contact inserted is not having deletion date, account's deletion date should be null
        system.assertEquals(insertedTask.GDPR_Deletion_Date__c, expectedDeletionDate);
    }
    @isTest
    static void test_GDPR_Buffer_SchedulerforActivities2() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);
        Test.startTest();

        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);
        Contact con = new Contact(lastName = 'Test Cont123', Phone = '90909090', MobilePhone = '9090909', email = 'test@gmail.com', inactive__c = true, accountId = acc.id);
        insert con;
        GDPR_Stamping gStamping2 = new GDPR_Stamping(new List<Id>{
                con.Id
        });
        gStamping2.execute(null);

        Task t = new Task(whoId = con.Id, Type = 'Call', Subject = 'Call');
        insert t;
        Task t2 = new Task(Type = 'Call2', Subject = 'Call2');
        insert t2;
        GDPR_Stamping_Activities.populateStampingDates_Activities(new list<Id>{
                t.Id, t2.Id
        });

        Test.stopTest();
        Task insertedTask = [SELECT id, GDPR_Deletion_Date__c FROM Task WHERE Id = :t.Id];
        Date expectedDeletionDate = System.today().addDays((Integer) gdprStamping_map.get('contact').Retention_period_for_object__c);
        system.debug('expectedDeletionDate***' + expectedDeletionDate);
        system.debug('insertedTask.GDPR_Deletion_Date__c::' + insertedTask.GDPR_Deletion_Date__c);
        //Since contact inserted is not having deletion date, account's deletion date should be null
        system.assertEquals(insertedTask.GDPR_Deletion_Date__c, expectedDeletionDate);
    }

    @isTest
    static void testCalculateNumberOfRecordsToProcess() {
        Integer soqlLimitValue;

        // 1. Different combinations of null configs and/or fields. The very default 200 is returned all the time.
        // 1.1.
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(null, null);
        System.assertEquals(200, soqlLimitValue);
        // 1.2.
        GDPR_Stamping__mdt stampingConfig = new GDPR_Stamping__mdt();
        GDPR_Batch_Config__mdt gdprBatchConfig = new GDPR_Batch_Config__mdt();
        //1.3.
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, null);
        System.assertEquals(200, soqlLimitValue);
        //1.4.
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(null, stampingConfig);
        System.assertEquals(200, soqlLimitValue);
        //1.5.
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(200, soqlLimitValue);

        // 2. Global config is not set
        // 2.1. Stamping value is less then the very default value 200, stamping value wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 100;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(100, soqlLimitValue);
        // 2.1. Stamping value is greater then the very default value 200 and the very default wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 300;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(200, soqlLimitValue);

        // 3. Global config is value is 100 (less than default 200)
        gdprBatchConfig.No_of_Buffer_Table_records_to_Process__c = 100;
        // 3.1. Stamping value is null, global value is used
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, null);
        System.assertEquals(100, soqlLimitValue);
        // 3.2. Stamping value is greater than global, global value wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 200;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(100, soqlLimitValue);
        // 3.3. Stamping value is less than global, stamping value wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 50;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(50, soqlLimitValue);

        // 4. Global config is value is 300 (greater than default 200)
        gdprBatchConfig.No_of_Buffer_Table_records_to_Process__c = 300;
        // 4.1. Stamping value is null, global value is used
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, null);
        System.assertEquals(300, soqlLimitValue);
        // 4.2. Stamping value is greater than global, global value wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 400;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(300, soqlLimitValue);
        // 4.3. Stamping value is less than global, stamping value wins
        stampingConfig.No_of_Buffer_Table_records_to_Process__c = 250;
        soqlLimitValue = GDPR_Util.calculateNumberOfRecordsToProcess(gdprBatchConfig, stampingConfig);
        System.assertEquals(250, soqlLimitValue);
    }

    @isTest
    static void test_GDPR_StampContactWithContract() {
        map<String, GDPR_Stamping__mdt> gdprStamping_map;
        list<GDPR_Stamping__mdt> gdprStampingList = [
                SELECT Id, Stamping_Condition__c, Populate_Deletion_Date__c, Populate_Anonymization_Date__c, Base_Stamping_Date_Field_Deletion__c, Base_Stamping_Date_Field_Anonymize__c, Child_Objects_To_Consider_Anonymize__c, Child_Objects_To_Consider_Deletion__c, Child_Objects_Override_Deletion__c, Child_Objects_Override_Anonymize__c, Object_Name__c, Related_Child_records_to_stamp_Deletion__c, Related_Child_records_to_stamp_Anonymize__c, Retention_period_for_object__c, Retention_Before_Anonymization__c
                FROM GDPR_Stamping__mdt
        ];
        gdprStamping_map = new map<String, GDPR_Stamping__mdt>();
        for (GDPR_Stamping__mdt gRec : gdprStampingList) {
            gdprStamping_map.put(String.valueOf(gRec.Object_Name__c).toLowerCase(), gRec);
        }
        system.debug('gdprStamping_map:::' + gdprStamping_map);

        Test.startTest();
        Account acc = new Account(Name = 'Test Account', isMasterDeleted__c = false, Segment_Level2__c = 'KA');
        insert acc;
        GDPR_Stamping gStamping = new GDPR_Stamping(new List<Id>{
                acc.Id
        });
        gStamping.execute(null);
        Contact con = new Contact(lastName = 'Test Cont123', Phone = '90909090', MobilePhone = '9090909', email = 'test@gmail.com', inactive__c = true, accountId = acc.id);
        insert con;

        Contract contract = new Contract();
        contract.Name = 'TDCContracttest';
        contract.Main_Contract__c = 'Yes';
        contract.Status = 'Draft';
        contract.AccountId = acc.Id;
        contract.CustomerSignedId = con.Id;
        contract.SubType__c = 'MCD';
        contract.StartDate = System.today();
        contract.ContractTerm = 12;
        contract.Extension_Option__c = '36';
        contract.Total_Contract_Value__c = 200000;
        contract.GDPR_Deletion_Date__c = System.today().addDays(-100);
        contract.GDPR_Exemption__c = false ;
        contract.LastModifiedDate = System.today().addDays(-100);
        contract.CreatedDate = System.today().addDays(-101);
        insert contract;

        GDPR_Stamping gStamping2 = new GDPR_Stamping(new List<Id>{
                contract.Id
        });
        gStamping2.execute(null);


        ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

        //create ContentDocumentLink  record
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = Con.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;

        //Scheduling GDPR_Schedule which deletes the records
        GDPR_Stamping gStamping3 = new GDPR_Stamping(new List<Id>{
                con.Id
        });
        gStamping3.execute(null);
        Test.stopTest();


        Contact contactDeletionDate = [SELECT Id, GDPR_Deletion_Date__c FROM Contact WHERE Id = :con.Id];
        Date expectedDeletionDate = [SELECT Id, GDPR_Deletion_Date__c FROM Contract WHERE Id = :contract.Id].GDPR_Deletion_Date__c;
        System.assertEquals(contactDeletionDate.GDPR_Deletion_Date__c, expectedDeletionDate);
    }

    @isTest(SeeAllData=false)
    static void test_GDPR_Stamping_Retryable_Failure() {
        list<GDPR_Buffer_Table__c> bufferList;
        try {
            Out_Of_Office__c out = new Out_Of_Office__c(End_Date__c = system.today(), Start_Date__c = system.today().addDays(-1), OOO_Message__c = 'test message');
            insert out;

            bufferList = [
                    SELECT Id, Record_Id_18_digits__c, Object_Name__c, Status__c
                    FROM GDPR_Buffer_Table__c
                    WHERE (Status__c = 'Ready' OR Status__c = 'Retry')
            ];
            if (bufferList != null && !bufferList.isEmpty()) {
                for (GDPR_Buffer_Table__c buffRecord : bufferList) {
                    buffRecord.Status__c = 'Processing';
                }
                update bufferList;
            }
            Test.startTest();
            System.enqueueJob(new GDPR_Stamping(new List<Id>{
                    out.Id
            }, true));
            Test.stopTest();
        } catch (Exception e) {
            System.debug(e);
            bufferList = [
                    SELECT Status__c, Calculation_Attempts__c
                    FROM GDPR_Buffer_Table__c
                    WHERE (Status__c = 'Retry')
            ];
            System.assertEquals(1, bufferList.size());
            System.assertEquals(2, bufferList[0].Calculation_Attempts__c);
        }
    }

    @isTest
    static void test_GDPR_UnStamping_Finalizer() {
        try {
            Test.startTest();
            System.enqueueJob(new GDPR_UnStamping(new List<Id>(), true));
            Test.stopTest();
        } catch (Exception e) {
            System.debug(e);
        }
    }

    @IsTest
    static void testCreateBodyStringPBreakFalse() {
        // Test User
        User testUser = [SELECT Id FROM User WHERE Name = 'GDPR User'];
        // No need to insert contact.. just testing output from method
        Contact testContact = new Contact(
                FirstName = 'John',
                LastName = 'Doe',
                Role__c = 'Manager',
                Phone = '123-456-7890',
                MobilePhone = '987-654-3210',
                Email = 'john.doe@example.com'
        );
        Test.startTest();
        String result = '';
        System.runAs(testUser) {
            result = GDPR_BatchHelper.createBodyString(testContact.Name,testContact.Role__c, testContact.Phone, testContact.MobilePhone, testContact.Email , false);
        }
        Test.stopTest();
        System.debug('result: ' + result);
        // Name Null since record hasn't been inserted
        String expected = 'Navn: null\n' +
                'Rolle: Manager\n' +
                'Telefonnummer: 123-456-7890\n' +
                'Mobilnummer: 987-654-3210\n' +
                'E-mail: john.doe@example.com';
        Assert.areEqual(expected, result);
    }

    @IsTest
    static void testCreateBodyStringPBreakTrue() {
        // Test User
        User testUser = [SELECT Id FROM User WHERE Name = 'GDPR User'];
        // No need to insert contact.. just testing output from method
        Contact testContact = new Contact(
                FirstName = 'John',
                LastName = 'Doe',
                Role__c = 'Developer',
                Phone = '111-222-3333',
                Email = 'jane.smith@example.com'
        );
        Test.startTest();
        String result = '';
        System.runAs(testUser) {
            result = GDPR_BatchHelper.createBodyString(testContact.Name,testContact.Role__c, testContact.Phone, testContact.MobilePhone, testContact.Email, true);
        }
        Test.stopTest();
        // Name Null since record hasn't been inserted
        String expected = '<p>Navn: null</p><p>Rolle: Developer</p><p>Telefonnummer: 111-222-3333</p><p>E-mail: jane.smith@example.com</p>';
        Assert.areEqual(expected, result);
    }

    @IsTest
    static void testContactBackupAndLookupReroutingNullInCase() {
        // Test User
        User testUser = [SELECT Id FROM User WHERE Name = 'GDPR User'];
        // Create test data
        Case testCase = TestDataUtil.createCase(true, Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);
        update (new Account(Id=testCase.AccountId, Primary_Contact_For_The_Account__c=testCase.ContactId));
        Contact testContact = [SELECT Id, Name, Role__c, Phone, MobilePhone, Email FROM Contact WHERE Id =: testCase.ContactId];

        // Set up the test context
        List<SObject> scope = new List<SObject>{
                testContact
        };
        Test.startTest();
        System.runAs(testUser) {
            GDPR_BatchHelper.contactBackupAndLookupReroutingOnRelatedContractsAndCases(scope);
        }
        Test.stopTest();
        Case resultCase = [SELECT Id, ContactId FROM Case WHERE Id =: testCase.Id];
        Assert.isNull(resultCase.ContactId, 'Expecting ContactId to be null.');
        List<FeedItem> resultPosts = [SELECT Id, Body FROM FeedItem WHERE ParentId =: testCase.Id];
        Assert.areEqual(1, resultPosts.size());
    }

    @IsTest
    static void testContactBackupAndLookupReroutingContactAndContract() {
        // Test User
        User testUser = [SELECT Id FROM User WHERE Name = 'GDPR User'];
        // Create test data
        Case testCase = TestDataUtil.createCase(true, Dictionary.CASE_RECORDTYPE_BCM_IMPLEMENTATION_HANDLING);
        Contract testContract = TestDataUtil.createContract(true, testCase.AccountId);
        Contact testContact = [SELECT Id, Name, Role__c, Phone, MobilePhone, Email FROM Contact WHERE Id =: testCase.ContactId];
        testContact.Email = 'testemail@testemail.dk';
        update testContact;
        Contact primaryContact = TestDataUtil.createContact(true, testCase.AccountId);
        update (new Account(Id=testCase.AccountId, Primary_Contact_For_The_Account__c=primaryContact.Id));

        // Set up the test context
        List<SObject> scope = new List<SObject>{
                testContact
        };
        Test.startTest();
        System.runAs(testUser) {
            GDPR_BatchHelper.contactBackupAndLookupReroutingOnRelatedContractsAndCases(scope);
        }
        Test.stopTest();
        Case resultCase = [SELECT Id, ContactId FROM Case WHERE Id =: testCase.Id];
        Assert.areEqual(primaryContact.Id, resultCase.ContactId, 'Expecting ContactId to be switched to primary Contact on Account');
        List<FeedItem> resultPosts = [SELECT Id, Body FROM FeedItem WHERE ParentId =: testCase.Id];
        Assert.areEqual(1, resultPosts.size(), 'Expecting one post');
        Contract resultContract = [SELECT Id, CustomerSignedId FROM Contract WHERE Id =: testContract.Id];
        Assert.areEqual(primaryContact.Id, resultContract.CustomerSignedId, 'Expecting CustomerSignedById to be Primary Contact On Account.');
        List<ContentDocumentLink> contDocLink = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId =: testContract.Id];
        Assert.areEqual(1, contDocLink.size(), 'Expecting one link to contract');
    }
}