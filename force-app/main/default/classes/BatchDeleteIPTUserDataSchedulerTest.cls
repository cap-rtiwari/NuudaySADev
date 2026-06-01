/**********************************************************
Author: Gaurav Kumar
Date: 25 Mar 2021
Description:This is a batch class which is the test class for BatchDeleteIPTUserDataScheduler Apex class and provides coverage
**********************************************************/
@isTest
private class BatchDeleteIPTUserDataSchedulerTest {
 //test method to schedule batch
    static testMethod void myscheduleTestForBatchDeleteRecord() {
                 Test.startTest();
                        //Create  IPT_userdata__c records
                        List<IPT_userdata__c>iptDataList = TestDataFactory.createIPTUserData(200);
                        insert iptDataList;
                        Integer currentYear = Date.today().year();
                        String CRON_EXP  = '0 0 0 1 1 ? '+ (currentYear +1) ;  
                        //Create  Job and run scheduler 
                        String jobId = System.schedule('testBatchDeleteIPTUserDataSchedulerApex', CRON_EXP, new BatchDeleteIPTUserDataScheduler() );
                        CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                        Assert.areEqual(CRON_EXP, ct.CronExpression); 
                        Assert.areEqual(0, ct.TimesTriggered);
                       
                Test.stopTest();
    }
}