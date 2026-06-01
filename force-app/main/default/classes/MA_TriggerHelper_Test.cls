/**********************************************************************************************************************
* @author David
* @date 24/10/23
* @description - This test class is written for MA_TriggerHelper
**********************************************************************************************************************/

@IsTest
private class MA_TriggerHelper_Test {
    @TestSetup
    public static void TestSetup() {
        Account acct = TestDataUtil.createAccount(true);
        Contact ct = TestDataUtil.createContact(true, acct.Id);

        Account_Campaign_Member__c ACM = TestDataUtil.createAccountCampaignMember(true, acct.Id);

    }
    @IsTest
    public static void MA_TriggerHelperTest_NoAttachments() {
        Contact ct = [SELECT Id FROM Contact LIMIT 1];
        Account_Campaign_Member__c ACM = [SELECT Id FROM Account_Campaign_Member__c LIMIT 1];
        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = new List<IBM_UBX__UBX_Email_Activity__c>();

        IBM_UBX__UBX_Email_Activity__c emailAct = new IBM_UBX__UBX_Email_Activity__c(
                IBM_UBX__Email__c = 'yusufkarakaya@hotmail.com',
                IBM_UBX__Mailing_Template_ID__c = '2798925',
                IBM_UBX__Event_Code__c = 'emailSend',
                IBM_UBX__Message_Name__c = 'TDCE - test template',
                Account_Campaign_Member__c = ACM.Id,
                IBM_UBX__Contact__c = ct.Id);
        lstActivities.add(emailAct);
        Assert.isTrue([SELECT Id FROM Attachment].isEmpty());
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MA_EmailIntegrationResponseGenerator());
        insert lstActivities;//it will invoke the batch
        MA_TriggerHelper.EmailActivityAfterUpdate(lstActivities);
        Test.stopTest();
        Assert.isTrue([SELECT Id FROM Attachment].isEmpty());
    }
    @IsTest
    public static void MA_TriggerHelperTest_AttachmentNoACM() {
        Contact ct = [SELECT Id FROM Contact LIMIT 1];

        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = new List<IBM_UBX__UBX_Email_Activity__c>();
        IBM_UBX__UBX_Email_Activity__c emailAct = new IBM_UBX__UBX_Email_Activity__c(
                IBM_UBX__Email__c = 'yusufkarakaya@hotmail.com',
                IBM_UBX__Mailing_Template_ID__c = '2798925',
                IBM_UBX__Event_Code__c = 'emailSend',
                IBM_UBX__Message_Name__c = 'TDCE - test template',
                Account_Campaign_Member__c = null,
                IBM_UBX__Contact__c = ct.Id);
        lstActivities.add(emailAct);

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MA_EmailIntegrationResponseGenerator());
        insert lstActivities;//it will invoke the batch
        Attachment attachment = new Attachment();
        attachment.ParentId = lstActivities[0].Id;
        attachment.Name = 'Test Attachment for Parent';
        attachment.Body = Blob.valueOf('Test Data');
        insert(attachment);
        MA_TriggerHelper.EmailActivityAfterUpdate(lstActivities);
        Test.stopTest();
        Assert.isFalse([SELECT Id FROM Attachment].isEmpty());
    }
    @IsTest
    public static void MA_TriggerHelperTest_AttachmentWithACM() {
        Contact ct = [SELECT Id FROM Contact LIMIT 1];
        Account_Campaign_Member__c ACM = [SELECT Id FROM Account_Campaign_Member__c LIMIT 1];

        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = new List<IBM_UBX__UBX_Email_Activity__c>();
        IBM_UBX__UBX_Email_Activity__c emailAct = new IBM_UBX__UBX_Email_Activity__c(
                IBM_UBX__Email__c = 'yusufkarakaya@hotmail.com',
                IBM_UBX__Mailing_Template_ID__c = '2798925',
                IBM_UBX__Event_Code__c = 'emailSend',
                IBM_UBX__Message_Name__c = 'TDCE - test template',
                Account_Campaign_Member__c = ACM.Id,
                IBM_UBX__Contact__c = ct.Id);
        lstActivities.add(emailAct);

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MA_EmailIntegrationResponseGenerator());
        insert lstActivities;//it will invoke the batch
        Attachment attachment = new Attachment();
        attachment.ParentId = lstActivities[0].Id;
        attachment.Name = 'Test Attachment for Parent';
        attachment.Body = Blob.valueOf('Test Data');
        insert(attachment);
        MA_TriggerHelper.EmailActivityAfterUpdate(lstActivities);
        Test.stopTest();

        Assert.isTrue([SELECT Id FROM Attachment].isEmpty());
    }
}