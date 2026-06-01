/**
 * Test class for MA_DeleteLeadValidationsSchedule
 **/
/**********************************************************************************************************************
 * @author Accenture
 * @date 04-Dec-2017
 * @description - This test class is written for MA_DeleteLeadValidationsSchedule
 **********************************************************************************************************************/

@isTest 
public class MA_DeleteLeadValidationsScheduleTest {
    

Public static string CRON_EXP = '0 00 05 ? * 2';
    static testMethod void testScheduledJob() 
    {
         
          
           List<Lead_Validation__c > leadVallst = new list<Lead_Validation__c  >() ;
            for(integer i=0;i<200;i++)             
                {
                 leadVallst.add(new Lead_Validation__c ( Expiration_Date__c = date.Today() - 130));
                   
                }  
                
              insert leadVallst ;
              
              DateTime currTime = DateTime.now();
              Integer min = currTime.minute();
              Integer hour = currTime.hour();
              String sch;

            if(min <= 58)
                sch = '0 '+ (min + 1) + ' ' + hour + ' * * ?';
            else          
                sch = '0 0 '+ (hour + 1) + ' * * ?';

            Test.startTest();
            
            String jobId = system.schedule('MA_DeleteLeadValidationsSchedule' + currTime, sch, new MA_DeleteLeadValidationsSchedule ());        
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
            System.assertEquals(sch, ct.CronExpression);
          
            Test.stopTest();
    }
}