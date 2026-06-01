/**********************************************************
Author: Mads Dupont Heidemann
Date: 30 Jan 2023
SFT-7229
Description:This is a batch class which is the test class for BatchDeletePriceAgreementsDataScheduler Apex class and provides coverage
**********************************************************/

@isTest
public with sharing class BatchDeletePriceAgreementSchedulerTest {

    static testMethod void myscheduleTestForBatchDeleteRecord() {
        Test.startTest();
                  //Create  Price Agreement records
                  List<Price_Agreement__c> priceAgreementDataList = TestDataFactory.createPriceAgreementData(100);
                  insert priceAgreementDataList;
                  Integer currentYear = Date.today().year();
                  String CRON_EXP = '0 0 0 1 1 ? '+ (currentYear +1) ; 
                  //Create  Job and run scheduler 
                  String jobId = System.schedule('testBatchDeletePriceAgreementDataSchedulerApex', CRON_EXP, new BatchDeletePriceAgreementScheduler() );
                  CronTrigger ct = [select id, CronExpression, TimesTriggered, NextFireTime from CronTrigger where id = :jobId];
                  Assert.areEqual(CRON_EXP, ct.CronExpression); 
                  Assert.areEqual(0, ct.TimesTriggered);
                 
          Test.stopTest();
  }

}