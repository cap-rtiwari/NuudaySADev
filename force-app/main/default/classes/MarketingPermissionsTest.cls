/*****************************************************************************
Author: Vishal Nayak
Date: 12 Sept 2018
Description:This is a test class for the class 'Marketing Permissions'
******************************************************************************/
 
@isTest 
public class MarketingPermissionsTest
{
    //test method
    static testMethod void testMethodUpdate() 
    {
        List<Account> accountList = TestDataUtil.createNewAccount(1); 
        Account account = accountList[0];
        insert account;
        String inputParam = account.id + ',' + 'True' + ',' + 'True';
        List<String> concatenatedIdList = new List<String>();
        concatenatedIdList.add(inputParam);
        Test.startTest();
        MarketingPermissionController.updateAccount(concatenatedIdList );
        Test.stopTest();
    }
}