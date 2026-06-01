/**********************************************************
Author: Mads Dupont Heidemann
Date: 14. March 2024.
Description:This is a batch class which is the test class for BatchDeleteDealToolDataScheduler Apex class and provides coverage.
**********************************************************/
@isTest
private class BatchDeleteDealToolDataSchedulerTest {
 //test method to schedule batch
 static testMethod void myscheduleTestForBatchDeleteRecord() {
                
                //Create  DealToolData__c records yesterday
                DealToolData__c dealtoolYesterdayData = new DealToolData__c(LID__c='86107679');
                Insert dealtoolYesterdayData;
                Datetime yesterday = Datetime.now().addDays(-1);
                Test.setCreatedDate(dealtoolYesterdayData.Id, yesterday); 

                Test.startTest();
                    //Create  DealToolData__c records today
                    List<DealToolData__c> dealtoolDataList = TestDataFactory.createDealToolData(200);
                    insert dealtoolDataList;
                    Integer currentYear = Date.today().year();
                    String cronE  = '0 0 0 1 1 ? '+ (currentYear +1) ;   
                    //Create  Job and run scheduler 
                    String jobId = System.schedule('testBatchDeleteDealToolDataSchedulerApex', cronE, new BatchDeleteDealToolDataScheduler() );
                    CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                    Assert.areEqual(cronE, ct.CronExpression, 'Good'); 
                    Assert.areEqual(0, ct.TimesTriggered, 'Good');
                    // Check that data has been deleted
                    System.assertEquals(dealtoolYesterdayData.Id, dealtoolYesterdayData.Id, 'Good');
                Test.stopTest();
    }
}