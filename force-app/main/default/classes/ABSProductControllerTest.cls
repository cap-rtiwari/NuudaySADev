/*********************************************************************************************************************
* Author    : Srinath Vallab - Accenture
* Date      : 7th July 2019
* Purpose	: Tests ABSProductController class
*/
@IsTest
public class ABSProductControllerTest {

    @TestSetup
    public static void testSetup() {
        Account acc = TestDataUtil.createAccount(true);
        ABSplan_Product__c abs = new ABSplan_Product__c();
        abs.RecordTypeId = RecordTypeUtil.getRecordTypeIdByObjectAndDeveloperName('ABSplan_Product__c', 'ABSplan_Access');
        abs.Account__c = acc.Id;
        abs.Create_Add_on_for_mobile__c = 12.2;
        abs.Name = 'TestName';
        abs.Free_card_replacement__c = true;
        insert abs;
    }

    @IsTest
    public static void IsDecimalTest(){
        ABSplan_Product__c abs = [SELECT Id, Create_Add_on_for_mobile__c FROM ABSplan_Product__c];
        String fieldNames = 'Create_Add_on_for_mobile__c';
        Test.startTest();
        List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        Test.stopTest();
        Assert.areEqual(fieldNames, result[0]);
    }

    @IsTest
    public static void IsbooleanTest(){
        ABSplan_Product__c abs = [SELECT Id, Free_card_replacement__c FROM ABSplan_Product__c];
        String fieldNames = 'Free_card_replacement__c';
        Test.startTest();
        List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        Test.stopTest();
        Assert.areEqual(fieldNames, result[0], 'Should return same fieldname');
    }

    @IsTest
    public static void IsStringTest(){
        ABSplan_Product__c abs = [SELECT Id, Name FROM ABSplan_Product__c];
        String fieldNames = 'Name';
        Test.startTest();
        List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        Test.stopTest();
        Assert.areEqual(fieldNames, result[0], 'Should return same fieldname');
    }

    @IsTest
    public static void IsMultitudeOfTypesTest(){
        ABSplan_Product__c abs = [SELECT Id, Name,Create_Add_on_for_mobile__c,Free_card_replacement__c FROM ABSplan_Product__c];
        String fieldNames = 'Name,Create_Add_on_for_mobile__c,Free_card_replacement__c';
        Test.startTest();
        List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        Test.stopTest();
        List<String> fieldNamesList = fieldNames.split(',');
        Assert.areEqual(fieldNamesList[0], result[0], 'Should return same fieldname');
        Assert.areEqual(fieldNamesList[1], result[1], 'Should return same fieldname');
        Assert.areEqual(fieldNamesList[2], result[2], 'Should return same fieldname');
    }

    @IsTest
    public static void IsMultitudeOfTypesTestValueInTwo(){
        ABSplan_Product__c abs = [SELECT Id, Name,Create_Add_on_for_mobile__c,Free_card_replacement__c FROM ABSplan_Product__c];
        abs.Create_Add_on_for_mobile__c = null;
        update abs;
        String fieldNames = 'Name,Create_Add_on_for_mobile__c,Free_card_replacement__c';
        Test.startTest();
        List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        Test.stopTest();
        List<String> fieldNamesList = fieldNames.split(',');
        Assert.areEqual(fieldNamesList[0], result[0], 'Should return same fieldname');
        Assert.areEqual(fieldNamesList[2], result[1], 'Should return same fieldname because second field was nulled');
        Assert.areNotEqual(fieldNamesList.size(), result.size(), 'Should not be same size since one field was nulled');
    }

    @IsTest
    public static void IsMultitudeOfTypesTestFailure(){
        ABSplan_Product__c abs = [SELECT Id, Name,Create_Add_on_for_mobile__c,Free_card_replacement__c FROM ABSplan_Product__c];
        String fieldNames = 'Name,ErrorFIELD';
        String error = '';
        Test.startTest();
        try {
            List<String> result = ABSProductController.getFieldValues(fieldNames, abs.Id);
        } catch (Exception ex) {
            error = ex.getMessage();
        }
        Test.stopTest();
        Assert.areEqual('Script-thrown exception', error, 'Should throw exception');
    }
}