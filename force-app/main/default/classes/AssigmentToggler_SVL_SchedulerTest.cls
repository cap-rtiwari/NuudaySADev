/****************************************************************************************
* @author: Vishal Nayak
* @date: 5 March 2020
*
*@Jira Number: SFT-2855
*
*@test class: AssigmentToggler_SVL_SchedulerTest
*@purpose: Testing contents of AssigmentToggler_SVL_Scheduler	
*
* Modification Log : 
* ---------------------------------------------------------------------------------------
* Developer                     Date                Description
* -----------------------       -------------       ----------------
*
****************************************************************************************/

@isTest
private class AssigmentToggler_SVL_SchedulerTest {
 //test method to schedule batch
    static testMethod void myscheduleTest() {
        Test.startTest();
        String CRON_EXP = '0 05 * * * ?';  
        String jobId = System.schedule('AssigmentToggler_SVL_Scheduler', CRON_EXP, new AssigmentToggler_SVL_Scheduler() );
        CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression); 
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}