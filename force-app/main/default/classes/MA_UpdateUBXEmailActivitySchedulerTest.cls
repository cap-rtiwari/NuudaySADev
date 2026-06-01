/**
* Test class for MA_UpdateUBXEmailActivityScheduler
**/
/**********************************************************************************************************************
* @author Accenture
* @date 04-Dec-2017
* @description - This test class is written for MA_UpdateUBXEmailActivityScheduler
**********************************************************************************************************************/

@isTest 
public class MA_UpdateUBXEmailActivitySchedulerTest {
    string CRON_EXP = '0 00 05 ? * 2';
   private static testMethod void testScheduledJob() {
        
        DateTime currTime = DateTime.now();
        Integer min = currTime.minute();
        Integer hour = currTime.hour();
        String sch;
        
        if(min <= 58)
            sch = '0 '+ (min + 1) + ' ' + hour + ' * * ?';
        else          
            sch = '0 0 '+ (hour + 1) + ' * * ?';
        
        
        MA_UpdateUBXEmailActivityScheduler masc = new MA_UpdateUBXEmailActivityScheduler();
        String jobId = system.schedule('MA_UpdateUBXEmailActivityScheduler' + currTime, sch, new MA_UpdateUBXEmailActivityScheduler ());        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(sch, ct.CronExpression);
        
        //Insert the test data        
        set<id>eventids = new set<id>();
        Map<id,IBM_UBX__UBX_Email_Activity__c>mapactivity = new Map<id,IBM_UBX__UBX_Email_Activity__c>();
        List<IBM_UBX__UBX_Email_Activity__c> lstActivities = new List<IBM_UBX__UBX_Email_Activity__c>();
        List<Attachment>lstAttachments = new List<Attachment>();
        Blob b = Blob.valueOf('Test Data');
        
        for(integer i = 0; i<10; i++){
            
            IBM_UBX__UBX_Email_Activity__c emailAct = new IBM_UBX__UBX_Email_Activity__c(
                            IBM_UBX__Event_Code__c = 'emailSend',
                            IBM_UBX__Message_Name__c = 'TDCE - test template',
                            Account_Campaign_Member__c = Null) ;
            lstActivities.add(emailAct);
        }
        // insert  lstActivities ;  
        for(IBM_UBX__UBX_Email_Activity__c ea: lstActivities){
            eventids.add(ea.id);
            mapactivity.put(ea.id,ea);
            for(Attachment a : [Select Id, ParentId FROM Attachment WHERE ParentId IN :lstActivities limit 10]){
                lstAttachments.add(a);
                
            }
            
        }       
        list<ProcessTransaction__c>ptlist = new list<ProcessTransaction__c>();
        ProcessTransaction__c rec = new ProcessTransaction__c();
        rec.Process__c = 'Salesforce FAS';
        rec.Request_Details__c = 'endpoint';
        rec.Error_Message__c = 'errorMsg';
        ptlist.add(rec);      
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class , new MA_EmailIntegrationResponseGenerator ());  
        MA_EmailIntegrationBatch  obj = new MA_EmailIntegrationBatch (eventids);             
        ID batchprocessid = DataBase.executeBatch(obj,10);
        MA_EmailIntegrationBatch.createErrorLog('test','test');        
        //MA_EmailIntegrationBatch.createZipFiles('test',mapactivity,lstAttachments);        
        
        
        MA_WCA_Integration__mdt wcaRec = [select id,JitterBit_Endpoint__c from MA_WCA_Integration__mdt ];
        insert ptlist;
        insert  lstActivities ;
        insert lstAttachments;
        update lstActivities ;
        MA_EmailIntegrationBatch.createAttachment('test' ,lstActivities[0].id);
        MA_EmailIntegrationBatch.createZipFiles('test',mapactivity,lstAttachments);
        
        Test.stopTest();
    }
}