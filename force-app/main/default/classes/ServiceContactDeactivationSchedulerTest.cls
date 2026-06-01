/**
 * @description       : Tests ServiceContactDeactivationScheduler
 * @author            : Lars Østergaard
 * @group             : 
 * @last modified on  : 07-20-2020
 * @last modified by  : Lars Østergaard
 * Modifications Log 
 * Ver   Date           Author            Modification
 * 1.0   17-Juli-2020   Lars Østergaard   Initial Version, SFT-1172
**/
@isTest
public without sharing class ServiceContactDeactivationSchedulerTest{
    @isTest
    public static void myScheduleTest(){
        final String CRON_EXP = '0 5 6 ? * 1 *'; 

        Test.startTest(); 
        String jobId = System.schedule('ServiceContactDeactivationBatchTest', CRON_EXP, new ServiceContactDeactivationScheduler());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression, 'cron expression should match'); 
        System.assertEquals(0, ct.TimesTriggered, 'job should not be run yet');
    }
}