@isTest
private class Test_SchedulerEmailArchive {

    @isTest
    static void testScheduler() {
        // Set up a test context
        Test.startTest();

        // Schedule the job to run once
        String cronExp = '0 0 0 1 1 ? 2050'; // January 1, 2050 at 00:00:00
        String jobId = System.schedule('Test Email Archival Scheduler', cronExp, new Scheduler_BatchEmailArchive());

        // Get the scheduled job
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];

        System.assertEquals('0 0 0 1 1 ? 2050', ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);

        Test.stopTest();
    }
}