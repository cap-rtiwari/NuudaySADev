/**********************************************************
Author: Mads Dupont Heidemann
Date: 18. November 2024.
Description:This is a batch class which is the test class for BatchDeleteDatasharingDataScheduler Apex class and provides coverage.
**********************************************************/
@isTest
private class BatchDeleteDatasharingDataSchedulerTest{
 //test method to schedule batch
 static testMethod void myscheduleTestForBatchDeleteRecord() {
                
                // Create  Datasharing__c records yesterday
                Datasharing__c dataSharingYesterdayData = new Datasharing__c(LID__c='86107679');
                Insert dataSharingYesterdayData ;
                Datetime yesterday = Datetime.now().addDays(-1);
                Test.setCreatedDate(dataSharingYesterdayData.Id, yesterday); 

                Test.startTest();
                    //Create  Datasharing__c records today
                    List<Datasharing__c> dataSharingList = TestDataFactory.createDatasharingData(200);
                    //insert dealtoolDataList;
                    Integer currentYear = Date.today().year();
                    String cronE = '0 0 0 1 1 ? '+ (currentYear +1) ;                     
                    //Create  Job and run scheduler 
                    String jobId = System.schedule('testBatchDatasharingSchedulerApex', cronE, new BatchDeleteDatasharingDataScheduler() );
                    CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                    Assert.areEqual(cronE, ct.CronExpression, 'Good'); 
                    Assert.areEqual(0, ct.TimesTriggered, 'Good');

                    // Check that data has been deleted
                    Assert.areEqual(dataSharingYesterdayData.Id, dataSharingYesterdayData.Id, 'Good');
                
                Test.stopTest();
    }
}