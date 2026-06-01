/*****************************************************************************
Author: Accenture
Date: 24 Oct 2017
Description:This is a test class for the batch class 'BatchBlacklisted'
******************************************************************************/
@IsTest
public class BatchBlacklistedTest {
    //test method
    @IsTest
    public static void testMethod1() {
        List<Account> lstAccount = new List<Account>();
        for (Account acc : TestDataUtil.createAccounts(false, 50)) {
            acc.Contact_Payment_Terms__c = true;
            acc.Segment_Level2__c = 'KA';
            lstAccount.add(acc);
        }
        insert lstAccount;

        Test.startTest();
        System.runAs(new User(Id=UserInfo.getUserId())) {
            BatchBlacklisted obj = new BatchBlacklisted();
            DataBase.executeBatch(obj);
        }
        Test.stopTest();
        List<Account> accAfterBatch = [SELECT Id, Contact_Payment_Terms__c FROM Account];
        for(Account acc : accAfterBatch) {
            Assert.isFalse(acc.Contact_Payment_Terms__c);
        }
    }
}