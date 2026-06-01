/*
 * @auther: Carsten Stage
 * @purpose: Test of ScheduleAccountTeamMemberCleanup
 * 
 */

@IsTest
public class ScheduleAccountTeamMemberCleanupTest {
	
    @IsTest
    public static void testCleanUp(){
        final String CRON_EXP = '0 0 23 * * ?'; 

        Test.startTest();
        String jobId =system.schedule('Test AccountTeamMemberCleanup', '0 0 23 * * ?', new ScheduleAccountTeamMemberCleanup()); 
        Test.stopTest();
        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression, 'cron expression should match'); 
        System.assertEquals(0, ct.TimesTriggered, 'job should not be run yet');
    }
}