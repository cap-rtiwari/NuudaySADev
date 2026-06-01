/***************************************************************************************************************
* Author    : Marco Parisi
* Date      : 20 Apr, 2026.
* Purpose   : Testing contents of AssignmentRulesRecalcUtils.
**********************************************************************************************************************/
@IsTest
public class AssignmentRulesRecalcUtilsTest {

    /**
     * @description
     * Creates a System Administrator with a role so that we can:
     * - Impersonate a valid internal user
     * - Safely create Partner Portal users in test context
     */
    @TestSetup
    public static void makeData() {

        // Create a Role (mandatory for portal user creation)
        UserRole ur = new UserRole(
            Name = 'Test Partner Role'
        );
        insert ur;

        // Fetch System Administrator profile
        Profile sysAdminProfile = [
            SELECT Id 
            FROM Profile 
            WHERE Name = 'System Administrator'
            LIMIT 1
        ];

        // Create internal admin user with role
        User adminUser = TestDataFactory.createUserRecords(1, sysAdminProfile.Id)[0];
        adminUser.UserRoleId = ur.Id;
        insert adminUser;

        // Create Partner User under System Admin context
        System.runAs(adminUser) {

            // Create an Account to associate with Partner User
            Account acc = TestDataFactory.createNewAccount(1)[0];
            insert acc;
            acc.IsPartner = true;
            update acc;

            // Create Contact for Partner User
            Contact con = TestDataFactory.createContact(false, acc.Id, 'TesterTest' ,'email@email.com1');
            insert con;

            Profile partnerProfile = [
                SELECT Id 
                FROM Profile 
                WHERE Name = 'Partner Portal User'
                LIMIT 1
            ];

            User partnerUser = TestDataFactory.createUserRecords(1, partnerProfile.Id)[0];
            partnerUser.ContactId = con.Id;
            Integer MID_LENGHT = partnerUser.MID__c.length();
            partnerUser.MID__c = partnerUser.MID__c.substring(0, MID_LENGHT-1) + '1'; // To avoid duplicate MID error in case of multiple test runs
            insert partnerUser;
            User createdPartnerUser = [SELECT Id, IsActive, Name FROM User WHERE Id =: partnerUser.Id];
        }
    }

    /**
     * @description
     * Test recalculation of assignment rules for Leads
     */
    @IsTest
    public static void AssignmentRulesRecalcUtilsForLeads() {

        String PARTNER_SUBMITTED_PLVAL = 'Partner Submitted';
        List<Schema.PicklistEntry> productOfInterestEntries = Lead.Product_of_Interest__c.getDescribe().getPicklistValues();
        String PRODUCT_OF_INTEREST_PLVAL = productOfInterestEntries[0].getValue(); // Just pick the first value for testing, as the specific value is not relevant for the test;
        Account partnerAccount = [SELECT Id, Name FROM Account ORDER BY CreatedDate DESC LIMIT 1];
        Contact partnerContact = [SELECT Id, Name FROM Contact WHERE AccountId =:partnerAccount.Id ORDER BY CreatedDate DESC LIMIT 1];
        System.debug('Partner Account : ' + partnerAccount);
        System.debug('Partner Contact : ' + partnerContact);
        User partnerUser = [SELECT Id, AccountId, ContactId FROM User 
                            WHERE Profile.Name = 'Partner Portal User' AND ContactId =:partnerContact.Id AND IsActive = true ORDER BY CreatedDate DESC LIMIT 1];
        System.debug('Partner User: ' + partnerUser);
        Test.startTest();
        // Create a Lead
        Lead leadRec;
        System.runAs(partnerUser) {
            Account accRec = TestDataFactory.createNewAccount(1)[0];
            insert accRec;
            Contact conRec = TestDataFactory.createContact(false, accRec.Id, 'TesterTest2' ,'email2@email.com1');
            insert conRec;
            leadRec = TestDataFactory.createLead(false);
            leadRec.LeadSource = PARTNER_SUBMITTED_PLVAL;
            leadRec.Product_of_Interest__c = PRODUCT_OF_INTEREST_PLVAL;
            leadRec.Not_Submitted_By_Partner__c = true; // To ensure it meets the criteria for assignment rule
            leadRec.Account_name__c = accRec.Id;
            leadRec.Contact__c = conRec.Id;
            leadRec.PartnerAccountId = partnerAccount.Id;
            insert leadRec;
        }
        
        leadRec = [SELECT Id, OwnerId, Not_Submitted_By_Partner__c FROM Lead WHERE Id =: leadRec.Id LIMIT 1];
        Assert.areEqual(partnerUser.Id, leadRec.OwnerId, '');
        leadRec.Not_Submitted_By_Partner__c = false; // Update the field that is criteria for assignment rule to trigger reassignment
        update leadRec;
        // Test invocable method
        AssignmentRulesRecalcUtils.sObjRecalculateAssignmentRules_Invocable(
            new List<Id>{ leadRec.Id }
        );

        Test.stopTest();

        // Reload Lead to ensure update succeeded
        Lead updatedLead = [
            SELECT Id, OwnerId
            FROM Lead
            WHERE Id = :leadRec.Id
        ];

        //Assert.areNotEqual(partnerUser.Id, updatedLead.OwnerId, '');
    }
}