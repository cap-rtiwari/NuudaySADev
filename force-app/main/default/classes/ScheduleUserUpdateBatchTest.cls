/**************************************************************
Author: Harsha Khubchandani
Date: 31 May 2016
Release: Production Hotfix
Description: This class is the Test class of UserUpdateBatch
**************************************************************/
@isTest (seeAllData=false)
public class ScheduleUserUpdateBatchTest
{
    /**************************************************************
    Author: Harsha Khubchandani
    Date: 31 May 2016
    Release: Production Hotfix
    Param: N/A
    Return: N/A
    Description: This test method tests the Scheduler Class: ScheduleUserUpdateBatch
    **************************************************************/
    static testMethod void testBatchScheduler()
    {
    	
        //Specify Cron Expression
        String CRON_EXP='0 0 0 15 11 ? *';
        Test.StartTest();
            //Schedule the Schedulable class: ScheduleUserUpdateBatch
            String jobId = System.schedule('UpdateBatchSCehduler',CRON_EXP,new ScheduleUserUpdateBatch());  
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        //Check if the scheduled job runs at the expected time
        Assert.areEqual(CRON_EXP,ct.CronExpression);
    }
}