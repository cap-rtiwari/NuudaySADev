/*********************************************************************************************************************
* Author            : Abhilash P G
* Date              : 03 Sept 2021 
* Purpose           : Test class for End User Consent trigger handler.
**********************************************************************************************************************/
@IsTest
public class EndUserConsentTriggerHandlerTest {
    
    @IsTest
    static void testEndUserConsentInsert(){
        String accountRecordTypeId = String.valueOf(Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Large_Accounts').getRecordTypeId());
        List<Account> accountList = TestDataFactory.createAccountRecords(1, accountRecordTypeId, 'B');
        accountList[0].KIS_Number__c= '9401-07-23-18.48.21.916986';
        insert accountList;
        End_User_Consent__c euc = new End_User_Consent__c();
        euc.Account_KIS_Number__c = '9401-07-23-18.48.21.916986';
        euc.End_User_Unique_Key__c = '9401-07-23-18.48.21.916986AbbyDougabdo@acb.com';
        euc.First_Name__c = 'Abby';
        euc.Last_name__c = 'Doug';
        euc.Email__c = 'abdo@acb.com';
        euc.Opt_In__c = true;
        upsert euc End_User_Unique_Key__c;
        
        End_User_Consent__c eucInserted = [Select Id,Email__c from End_User_Consent__c LIMIT 1];
        
        system.assertEquals(eucInserted.Email__c, 'abdo@acb.com','End user consent not added!');
    }
    
}