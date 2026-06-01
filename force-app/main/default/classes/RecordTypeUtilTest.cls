@IsTest
public class RecordTypeUtilTest {
    
    @IsTest
    public static void testGetMapOfRecordTypeIdByDeveloperName_AccountObject_Expect3RecordTypes(){
        // For the account object, we expect there are a total of 4 record types (3 added, 1 master):
        // Small businesses, medium businesses and large businesses
        Map<String, Id> mapOfRecordTypeIdsByDeveloperName = null;
        Test.startTest();
        mapOfRecordTypeIdsByDeveloperName = RecordTypeUtil.getMapOfRecordTypeIdByDeveloperName('Account');
        Test.stopTest();
        
        Assert.areEqual(4, mapOfRecordTypeIdsByDeveloperName.keySet().size(), 'Size of map should be 4');
        Assert.isTrue(mapOfRecordTypeIdsByDeveloperName.keySet().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_SMALL), 'Should contain dictionary value');
        Assert.isTrue(mapOfRecordTypeIdsByDeveloperName.keySet().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_MEDIUM), 'Should contain dictionary value');
        Assert.isTrue(mapOfRecordTypeIdsByDeveloperName.keySet().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_LARGE), 'Should contain dictionary value');
    }
    
    @IsTest
    public static void testGetMapOfRecordTypeDeveloperNameById_AccountObject_Expect3RecordTypes(){
        // For the account object, we expect there are a total of 4 record types (3 added, 1 master):
        // Small businesses, medium businesses and large businesses        
        Map<Id, String> mapOfRecordTypeDeveloperNamesById = null;
        Test.startTest();
        mapOfRecordTypeDeveloperNamesById = RecordTypeUtil.getMapOfRecordTypeDeveloperNamesById('Account');
        Test.stopTest();
        
        Assert.areEqual(4, mapOfRecordTypeDeveloperNamesById.keySet().size(), 'Size of map should be 4');
        Assert.isTrue(mapOfRecordTypeDeveloperNamesById.values().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_SMALL), 'Should contain dictionary value');
        Assert.isTrue(mapOfRecordTypeDeveloperNamesById.values().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_MEDIUM), 'Should contain dictionary value');
        Assert.isTrue(mapOfRecordTypeDeveloperNamesById.values().contains(Dictionary.ACCOUNT_RECORDTYPE_DEVNAME_LARGE), 'Should contain dictionary value');
    }
    
    @IsTest
    public static void testGetMapOfAvailableRecordTypeIdsByLabel(){
        // As this method in RecordTypeUtil is usually used by users with profile TDC: Standard User
        // the test is runAs such a user.
        // Also, since the method is called from a lightning controller, to create cases, it is relevant
        // that the functionality tests the case record types available
        // NOTE: This number may change, when case record types are added / deactivated, which is why this test will fail.
        Map<Id, String> recordtypemap;

        //List<User> testUsersList= TestDataUtil.getUsers(1,null,Dictionary.PROFILE_NAME_TDC_STANDARD_USER, null);
        Id profileId = [SELECT Id FROM Profile WHERE Name =: Dictionary.PROFILE_NAME_TDC_STANDARD_USER].Id;
        List<User> testUsersList = TestDataFactory.createUserRecordsNamedProfile(true, 0, 1, profileId, null);
  
        // Execute
        Test.startTest();
        System.runAs(testUsersList[0]){
            recordtypemap = RecordTypeUtil.getMapOfAvailableRecordTypeIdsByLabel('Case');
        }
        Test.stopTest();
        
        // Assert that currently, a user with the TDC: Standard User profile (and no permission sets)
        Assert.areNotEqual(0, recordtypemap.keySet().size(), 'Should not be 0');
    }
    
    @IsTest
    public static void testGetRecordTypeIdByObjectAndDeveloperName_Case_OrderRequest(){
        // This method is used in the lightning component on account campaign member's quick action
        // that creates an order request administrative case.
        Id orderRequestId;
        
        // Execute
        Test.startTest();
        orderRequestId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('Case', Dictionary.CASE_RECORDTYPE_DEVNAME_ORDER_REQUEST);
        Test.stopTest();
        
        // Assert
        Assert.isNotNull(orderRequestId, 'Id should not be null');
    }
}