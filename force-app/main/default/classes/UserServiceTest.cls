/**
 * @description       : Testing methods in UserService
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified by  : Vishal Nayak
 * Modifications Log 
 * Ver  Date        Author              Modification
 * 1.0  09-06-2021  Lars Østergaard     Initial Version - migrated UserUtilTest methods into this class as well as creating new methods
 * 1.1  05-07-2021  Lars Østergaard     SFT-5210: Added methods getRunningUserMIDTest, getRunningUserFederationIdTest
 * 1.2  08-10-2021  Lars Østergaard     SFT-5542: Added method getUserInfoTest
 * 1.2  18-05-2022  Vishal Nayak        SFT-6424: Added method isRunningUserDataLoadUserTest &  isRunningUserApiUserORDataLoadUserORGDPRUserTest & 
 *                                      Updated getApiUserNamesTest() & isRunningUserApiUserTest
**/

@isTest
public with sharing class UserServiceTest {
    public static String BLUE_PRISM_USERNAME = System.Label.Blue_Prism_Integration_Username + '.test';
    public static String DATA_LOAD_USERNAME = System.Label.Data_Load_Username + '.test';

    @TestSetup
    public static void testSetup() {
        List<Profile> profileList = [SELECT Id FROM Profile WHERE Name = 'Minimum Access - Salesforce' OR Name =: Dictionary.PROFILE_NAME_TDC_STANDARD_USER ORDER BY Name ASC];
        List<Id> permissionSetId = new List<Id>{
                [SELECT Id FROM PermissionSet WHERE Name = 'Blue_Prism_Integration_Permission_Set'].Id
        };
        List<User> users = TestDataFactory.createUserRecordsNamedProfile(false, 0, 2, profileList[0].Id, permissionSetId);
        users[0].Username = BLUE_PRISM_USERNAME;
        users[1].Username = DATA_LOAD_USERNAME;

        Id roleId = [SELECT Id FROM UserRole WHERE DeveloperName = :Dictionary.USERROLE_DEVELOPERNAME_CC_MANAGER_QUALITY_TEAM].Id;
        users.addAll(TestDataFactory.createUserRecordsNamedProfile(false, 3, 1, profileList[1].Id, null));
        users[2].UserRoleId = roleId;
        insert users;

    }

    // Test Number of API User Names
    @isTest
    public static void getApiUserNamesTest() {
        Assert.areEqual(5, UserService.getApiUserNames().size(), 'Expecting 5 API Usernames from Custom Labels');
    }

    // Test Number of DataLoad User Names
    @isTest
    public static void getDataLoadUserNamesTest() {
        Assert.areEqual(2, UserService.getDataLoadUserNames().size(), 'Expecting 2 API Usernames from Custom Labels');
    }

    // Test if Running User is API user
    @isTest
    public static void isRunningUserApiUserTest() {
        List<User> bluePrismIntegrationUser = [SELECT Id FROM User WHERE UserName = :BLUE_PRISM_USERNAME];
        Assert.areEqual(1, bluePrismIntegrationUser.size(), 'There should be 1 Blue Prism Integration User');
        System.runAs(bluePrismIntegrationUser[0]) {
            Assert.areEqual(true, UserService.isRunningUserApiUser(), 'Expect true when the running user is Blue Prism Integration User');
        }
        Assert.areEqual(false, UserService.isRunningUserApiUser(), 'Expect false when the running user is not an API integration user');
    }

    // Test if Running User is DataLoad user
    @isTest
    public static void isRunningUserDataLoadUserTest() {
        List<User> dataLoadUser = [SELECT Id FROM User WHERE Username =: DATA_LOAD_USERNAME];
        Assert.areEqual(1, dataLoadUser.size(), 'There should be 1 Data Load User');
        System.runAs(dataLoadUser[0]) {
            Assert.areEqual(true, UserService.isRunningUserDataLoadUser(), 'Expect true when the running user is Data Load User');
        }
        Assert.areEqual(false, UserService.isRunningUserDataLoadUser(), 'Expect false when the running user is not an Data Load User');
    }

    @isTest
    public static void testGetMapOfProfileIdsByName_ContainsSalesUser() {
        // We check that a non-empty map is returned, and contains the sales user
        Map<String, Id> mapOfProfileIdByName = new Map<String, Id>();

        Test.startTest();
        mapOfProfileIdByName = UserService.getMapOfProfileIdsByName();
        Test.stopTest();

        Assert.isTrue(!mapOfProfileIdByName.keySet().isEmpty(), 'Map should not be empty');
        Assert.isTrue(mapOfProfileIdByName.keySet().contains(Dictionary.PROFILE_NAME_TDC_SALES_USER), 'Should be profile SalesUser');
    }

    @isTest
    public static void testGetMapOfProfileNamesById_ContainsSalesUser() {
        // We check that a non-empty map is returned, and contains the sales user
        Map<Id, String> mapOfProfileNameById = new Map<Id, String>();

        Test.startTest();
        mapOfProfileNameById = UserService.getMapOfProfileNamesById();
        Test.stopTest();

        Assert.isTrue(!mapOfProfileNameById.values().isEmpty(), 'Map should not be empty');
        Assert.isTrue(mapOfProfileNameById.values().contains(Dictionary.PROFILE_NAME_TDC_SALES_USER), 'Should be profile SalesUser');
    }

    @isTest
    public static void testGetMapOfUserRoleIdsByDeveloperName_ContainsBsSalesRep() {
        // We check that a non-empty map is returned, and contains the sales user role
        Map<String, Id> mapOfUserRoleIdsByDeveloperName = new Map<String, Id>();

        Test.startTest();
        mapOfUserRoleIdsByDeveloperName = UserService.getMapOfUserRoleIdsByDeveloperName();
        Test.stopTest();

        Assert.isTrue(!mapOfUserRoleIdsByDeveloperName.keySet().isEmpty(), 'Map should not be empty');
        Assert.isTrue(mapOfUserRoleIdsByDeveloperName.keySet().contains(Dictionary.USERROLE_DEVELOPERNAME_BS_SALESREP_ZEALAND), 'Should be Salesrep role');
    }

    @isTest
    public static void getRunningUserMIDTest() {
        List<User> randomUser = [SELECT Id, MID__c FROM User WHERE Username LIKE 'standarduser@tdc.dk.erhverv%'];

        String actualMID;

        system.runAs(randomUser[0]) {
            actualMID = UserService.getRunningUserMID();
        }

        Assert.areEqual(randomUser[0].MID__c, actualMID, 'MID should be the same.');
    }

    @isTest
    public static void getRunningUserFederationIdTest() {
        List<User> randomUser = [SELECT Id, FederationIdentifier FROM User WHERE Username LIKE 'standarduser@tdc.dk.erhverv%'];
        String actualFedId;

        system.runAs(randomUser[0]) {
            actualFedId = UserService.getRunningUserFederationId();
        }

        Assert.areEqual(randomUser[0].FederationIdentifier, actualFedId, 'FederationId should be the same.');
    }

    @isTest
    public static void getUserIdByMidTest() {
        List<User> randomUser = [SELECT Id, FederationIdentifier, MID__c FROM User WHERE Username LIKE 'standarduser@tdc.dk.erhverv%'];

        String actualUserId;
        System.runAs(randomUser[0]) {
            actualUserId = UserService.getUserIdByMid(randomUser[0].MID__c);
        }
        Assert.areEqual(randomUser[0].Id, actualUserId, 'User ID should be the same.');
    }

    @isTest
    public static void getUserIdByMidExceptionTest() {
        try {
            UserService.getUserIdByMid('23232323(/');
        } catch (Exception e) {
            Assert.isTrue(e.getMessage().contains('List has no rows for assignment to SObject'));
        }
    }
}