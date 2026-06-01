/**
*	Author	:David Wiklund
*	Date	:11/Jan/2024
*	Purpose	: TestClass for GDPR_Exemption_Batch and GDPR_Exemption_Scheduler
*			:
*  	Change	:
*/

@IsTest
private class GDPR_Exemption_Test {

    /**
     * Test setup method to create required test data.
     */
    @TestSetup
    static void testSetup() {
        // Create an Account with associated Contact and ContractContactRole records
        Account acc = TestDataUtil.createAccount(true);
        Contact contact = TestDataUtil.createContact(false, acc.Id);
        contact.Email = 'notGDPRContact@test.dk';
        insert contact;
        Contact contact2 = TestDataUtil.createContact(true, acc.Id);
        Contract contract = TestDataUtil.createContract(true, acc.Id);
        ContractContactRole CCR = new ContractContactRole(ContractId = contract.Id, ContactId = contact2.Id, Role = 'GDPR Contact');
        insert CCR;
    }

    /**
     * Test method to validate the addition of GDPR exemption through the batch process.
     */
    @IsTest
    static void testBatch_AddExemption() {
        // Fetch contacts with GDPR_Exemption__c set to FALSE
        List<Contact> contacts = [SELECT Id, GDPR_Exemption__c, Email FROM Contact WHERE GDPR_Exemption__c = FALSE];         
        Assert.areEqual(2, contacts.size(), 'Expecting to recieve 2 contacts');

        // Get GDPR User that will run this
        User gdpr_user = [SELECT Id FROM User WHERE Username LIKE 'gdpr.user@tdc.dk%' LIMIT 1];
        // Start test execution
        Test.startTest();

        // Fetch GDPR metadata records
        List<GDPR_Exemption_Automation__mdt> GDPR_MetadataRecords = GDPR_Exemption_Automation__mdt.getAll().values();

        // Launch batch process as GDPR User
        System.runAs(gdpr_user) {
            Database.executeBatch(new GDPR_Exemption_Batch(GDPR_MetadataRecords, 0));
        }

        // Stop test execution
        Test.stopTest();

        // Verify the results after batch execution
        List<Contact> contactsAfterTest = [SELECT Id, GDPR_Exemption__c, Email FROM Contact];
        for (Contact con : contactsAfterTest) {            
            if (con.Email == 'notGDPRContact@test.dk') {
                Assert.isFalse(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be false');
            }
            else {
                Assert.isTrue(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be true');
            }
        }
    }

    /**
     * Test method to validate the removal of GDPR exemption through the batch process.
     */
    @IsTest
    static void testBatch_RemoveExemptionNotContactRole() {
        // Fetch the Contact with a specific email and set GDPR_Exemption__c to TRUE
        Contact contactNotGDPR = [SELECT Id FROM Contact WHERE Email = 'notGDPRContact@test.dk'];
        contactNotGDPR.GDPR_Exemption__c = true;
        contactNotGDPR.GDPR_Static_Exemption__c = false;
        update contactNotGDPR;

        // Get GDPR User that will run this
        User gdpr_user = [SELECT Id FROM User WHERE Username LIKE 'gdpr.user@tdc.dk%' LIMIT 1];

        // Start test execution
        Test.startTest();

        // Fetch GDPR metadata records
        List<GDPR_Exemption_Automation__mdt> GDPR_MetadataRecords = GDPR_Exemption_Automation__mdt.getAll().values();

        // Launch batch process as GDPR User
        System.runAs(gdpr_user) {
            Database.executeBatch(new GDPR_Exemption_Batch(GDPR_MetadataRecords, 0));
        }

        // Stop test execution
        Test.stopTest();

        // Verify the results after batch execution
        List<Contact> contactsAfterTest = [SELECT Id, GDPR_Exemption__c, Email FROM Contact];
        for (Contact con : contactsAfterTest) {
            if (con.Email == 'notGDPRContact@test.dk') {
                Assert.isTrue(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be true since exemption wasnt set for contact role');
            }
            else {
                Assert.isTrue(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be true');
            }
        }
    }


    /**
     * Test method to validate the removal of GDPR exemption through the batch process.
     */
    @IsTest
    static void testBatch_RemoveExemptionSuccess() {
        // Fetch the Contact with a specific email and set GDPR_Exemption__c to TRUE
        Contact contactNotGDPR = [SELECT Id FROM Contact WHERE Email = 'notGDPRContact@test.dk'];
        contactNotGDPR.GDPR_Exemption__c = true;
        contactNotGDPR.GDPR_Static_Exemption__c = true;
        update contactNotGDPR;

        // Get GDPR User that will run this
        User gdpr_user = [SELECT Id FROM User WHERE Username LIKE 'gdpr.user@tdc.dk%' LIMIT 1];

        // Start test execution
        Test.startTest();

        // Fetch GDPR metadata records
        List<GDPR_Exemption_Automation__mdt> GDPR_MetadataRecords = GDPR_Exemption_Automation__mdt.getAll().values();

        // Launch batch process as GDPR User
        System.runAs(gdpr_user) {
            Database.executeBatch(new GDPR_Exemption_Batch(GDPR_MetadataRecords, 0));
        }

        // Stop test execution
        Test.stopTest();

        // Verify the results after batch execution
        List<Contact> contactsAfterTest = [SELECT Id, GDPR_Exemption__c, GDPR_Static_Exemption__c, Email FROM Contact];
        for (Contact con : contactsAfterTest) {
            if (con.Email == 'notGDPRContact@test.dk') {
                Assert.isFalse(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be false');
                Assert.isFalse(con.GDPR_Static_Exemption__c, 'Expecting GDPR_Static_Exemption__c to be false');
            }
            else {
                Assert.isTrue(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be true');
            }
        }
    }

    /**
     * Test method to validate the execution of GDPR_Exemption_Scheduler.
     */
    @IsTest
    static void testScheduler() {
        // Get GDPR User that will run this
        User gdpr_user = [SELECT Id FROM User WHERE Username LIKE 'gdpr.user@tdc.dk%' LIMIT 1];
        // Instantiate the scheduler class
        GDPR_Exemption_Scheduler scheduler = new GDPR_Exemption_Scheduler();

        // Start test execution
        Test.startTest();

        // Call the execute method as GDPR User
        System.runAs(gdpr_user) {
            scheduler.execute(null);
        }

        // Stop test execution
        Test.stopTest();

        // Perform assertions to verify the expected behavior
        List<Contact> contactsAfterTest = [SELECT Id, GDPR_Exemption__c, Email FROM Contact];
        for (Contact con : contactsAfterTest) {
            if (con.Email == 'notGDPRContact@test.dk') {
                Assert.isFalse(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be false');
            }
            else {
                Assert.isTrue(con.GDPR_Exemption__c, 'Expecting GDPR_Exemption__c to be true');
            }
        }
    }
}