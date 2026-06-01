@istest
public with sharing class AccountBatchSchedulerTest {
    @IsTest
    static void accountbatchSchedulerTestMethod(){
        
        User u=[Select id,LastName from user where id=:UserInfo.getuserId()];
        String jobId;
        Test.startTest();
        System.runAs(u){
            AccountBatchScheduler accBatchSch=new AccountBatchScheduler();
            string sch='0 1 * * * ?';
            jobId=system.Schedule('Test Quote update',sch,AccBatchSch);
            // Get the information from the CronTrigger API object
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
                            NextFireTime
                            FROM CronTrigger WHERE id = :jobId];
            // Verify the expressions are the same
            System.assertEquals('0 1 * * * ?',ct.CronExpression,'Cron expression is wrong');

            // Verify the job has not run
            System.assertEquals(0, ct.TimesTriggered,'Cron shouldnt have triggered');            

        }
        Test.stopTest();

        
    }
}