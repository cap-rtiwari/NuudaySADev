/**********************************************************
Author: Mads Dupont Heidemann
Date: 1 Apr 2022
Description:This is a batch class which is the test class for BatchDeleteLandlineDataScheduler Apex class and provides coverage
**********************************************************/

@isTest
public with sharing class BatchDeleteLandlineDataSchedulerTest {

    static testMethod void myscheduleTestForBatchDeleteRecord() {
        Test.startTest();
                  //Create  Landline records
                  List<Landline_data__c> landlineDataList = TestDataFactory.createLandlineData(200);
                  insert landlineDataList;
                  Integer currentYear = Date.today().year();
                  String CRON_EXP  = '0 0 0 1 1 ? '+ (currentYear +1) ;  
                  //Create  Job and run scheduler 
                  String jobId = System.schedule('testBatchDeleteLandlineDataSchedulerApex', CRON_EXP, new BatchDeleteLandlineDataScheduler() );
                  CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                  Assert.areEqual(CRON_EXP, ct.CronExpression); 
                  Assert.areEqual(0, ct.TimesTriggered);
                 
          Test.stopTest();
  }

}