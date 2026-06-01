@IsTest
public class ScheduleAccCampMemUpdStatPrioTest {

    @IsTest
    public static void testScheduling(){
        // Setting the schedule
        String CRON_EXP = '0 0 * * * ?';
        String jobId;
        
        // Execute
        Test.startTest();
        jobId = System.schedule('ScheduleAccCampMemUpdStatPrioTest', CRON_EXP, new ScheduleAccCampMemUpdStatPrio());
        Test.stopTest();
        
        // Assert
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, ct.CronExpression);
        
        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);
    }
}