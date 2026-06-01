/***************************************************************************************************************
* Author    : Carsten Stage
* Date      : December 2020
* Purpose   : Testing class AccountTeamMemberCleanup, SFT-4210
* Modification Log : 
------------------------------------------------------------------------------------------------------
* Developer                 Date                Description
-----------------------     -------------       ----------------
* Lars Østergaard			12/Jan/2021			Changed makeData() to use TestDataUtil.getUsers() to make sure it works in all environments, and not using hard coded MID.
------------------------------------------------------------------------------------------------------
**********************************************************************************************************************/

@IsTest
public class AccountTeamMemberCleanupTest {

    @TestSetup
    public static void makeData() {
        //create accounts
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(3, accountRecordTypeId, 'B');
        insert accountList;

        //create users
        //List<User> randomUser = TestDataUtil.getUsers(1, '', 'TDC: Standard User', '');
        List<Profile> profiles = [SELECT Id, Name FROM Profile WHERE Name = 'TDC: Standard User' OR Name = 'System Administrator' ORDER BY Name ASC];
        List<User> users = TestDataFactory.createUserRecordsNamedProfile(false, 0, 1, profiles[1].Id, null);
        users.addAll(TestDataFactory.createUserRecordsNamedProfile(false, 1, 1, profiles[0].Id, null));
        users[1].Username = 'jitterbit@erhverv.dk.test';
        insert users;

        //create ATMs
        AccountTeamMember atm1 = new AccountTeamMember();
        atm1.UserId = users[0].Id;
        atm1.AccountId = accountList[0].Id;
        insert atm1;

        AccountTeamMember atm2 = new AccountTeamMember();
        atm2.UserId = users[0].Id;
        atm2.AccountId = accountList[1].Id;
        insert atm2;

        //also create an ATM with jitterbit as CreatedById so we can verify that this is not deleted
        //has to create with jitterbitUser with how code is created in the apex class
        User jitterbit = [SELECT Id FROM User WHERE UserName LIKE 'jitterbit@erhverv.dk%' limit 1];

        System.runAs(jitterbit) {
            AccountTeamMember atm3 = new AccountTeamMember();
            atm3.UserId = users[0].Id;
            atm3.AccountId = accountList[2].Id;
            insert atm3;
        }
    }

    /*
    *   Method    : testCleanUp
    *   Purpose   : Verify that the users deleted are only the ones created by other users than jitterbit user 
      */
    @IsTest
    public static void testCleanUp() {
        List<User> jitterbitUsers = [SELECT Id FROM User WHERE UserName = 'jitterbit@erhverv.dk.test'];
        jitterbitUsers[0].Username = 'StopConflictingForThisTest@test.dk';
        System.runAs(new User(Id = UserInfo.getUserId())) {
            update jitterbitUsers;
        }

        //Before cleanup
        List<AccountTeamMember> atmsBefore = [SELECT id, Accountid, createdbyid FROM AccountTeamMember];
        Assert.areEqual(3, atmsBefore.size()); //two ATMs created by a user and one by jitterbit
        Test.startTest();
        new AccountTeamMemberCleanup().cleanup();
        Test.stopTest();

        //After cleanup
        List<AccountTeamMember> atmsAfter = [SELECT Id, AccountId, CreatedById FROM AccountTeamMember];
        Assert.areEqual(1, atmsAfter.size());
    }

    /*
     *   Method    : testCorrectJitterbitUser
     *   Purpose   : Verify that there is only one jitterbit user and that a processTransaction is logged if there are more
     */
    @IsTest
    public static void testCorrectJitterbitUser() {

        Test.startTest();
        callFutureAccountCleanUp();
        Test.stopTest();
    }

    @Future
    //public static void callFutureAccountCleanUp(String uniqueUserName, Id profileId, Boolean foundPt) {
    public static void callFutureAccountCleanUp() {

        new AccountTeamMemberCleanup().cleanup();
        List<ProcessTransaction__c> processTransactions = [SELECT Id, Error_Message__c, CreatedDate FROM ProcessTransaction__c WHERE CreatedDate = TODAY];
        Boolean foundPT = false;
        for (ProcessTransaction__c pt : processTransactions) {
            if (pt.Error_Message__c.equals('Not exactly 1 Jitterbit user in AccountTeamMemberCleanup')) {
                foundPT = true;
                break;
            }
        }
        Assert.isTrue(foundPT, 'Should be true since that means pt records where created.');
    }
}