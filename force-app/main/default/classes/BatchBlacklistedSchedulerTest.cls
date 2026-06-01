/*****************************************************************************
Author: Accenture
Date: 24 Oct 2017
Description:This is a test class for the batch class 'BatchBlacklisted'
******************************************************************************/ 
@isTest
private class BatchBlacklistedSchedulerTest {
 //test method to schedule batch
    static testMethod void myscheduleTest() {
           Test.startTest();
                   Integer currentYear = Date.today().year();
                    String CRON_EXP = '0 0 0 1 1 ? '+ (currentYear +1) ;  
                    String DateTimeStringForAssertion = (currentYear +1) +'-01-01 00:00:00';
                    String jobId = System.schedule('testScheduledbatchblacklistedApex', CRON_EXP, new BatchBlacklistedScheduler() );
                    CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                    Assert.areEqual(CRON_EXP, ct.CronExpression); 
                    Assert.areEqual(0, ct.TimesTriggered);
                    Assert.areEqual(DateTimeStringForAssertion, String.valueOf(ct.NextFireTime));
            Test.stopTest();
    }
}